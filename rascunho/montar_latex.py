"""Gera o fonte LaTeX a partir do relatório integral com as transcrições."""
import argparse
import json
import re
import subprocess
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[1]
RELATORIO = RAIZ / "relatorio"
LARGURAS = [
    (.26, .19, .18, .18, .19), (.46, .27, .27), (.46, .24, .30),
    (.26, .17, .19, .19, .19), (.66, .34), (.31, .22, .21, .26),
    (.39, .18, .20, .23), (.48, .17, .17, .18), (.49, .24, .27),
    (.39, .19, .21, .21), (.51, .23, .26), (.37, .22, .22, .19),
    (.37, .36, .27),
]
CAPA = {
    "Capa Brasão": (r"\begin{titlepage}\centering\thispagestyle{empty}", r"\vspace{0.4cm}"),
    "Capa Instituição": (r"{\Large\bfseries", r"\par}\smallskip"),
    "Capa Vínculo": (r"{\large", r"\par}\vfill"),
    "Capa Categoria": (r"{\large\bfseries", r"\par}"),
    "Title": (r"{\huge\bfseries", r"\par}\vfill"),
    "Capa Equipe": (r"{\large\bfseries", r"\par}\smallskip"),
    "Capa Nome": ("", r"\medskip"),
    "Capa Semestre": ("", r"\vfill"),
    "Capa Local": ("", r"\end{titlepage}"),
}
PREAMBULO = r"""
\usepackage{float}
\AtBeginDocument{\renewcommand{\tablename}{Tabela}}
\usepackage{caption}
\usepackage{listings}
\usepackage{colortbl}
\usepackage{etoolbox}
\floatplacement{figure}{H}
\captionsetup{font=small,labelfont=bf,labelsep=period}
\captionsetup[figure]{labelformat=empty}
\definecolor{tabelacab}{HTML}{E8EEF4}
\newcommand{\CabecalhoTabela}{\rowcolor{tabelacab}}
\AtBeginEnvironment{longtable}{\small\renewcommand{\arraystretch}{1.27}%
  \setlength{\tabcolsep}{5pt}}
\lstnewenvironment{ComandosMATLAB}{
  \lstset{basicstyle=\small\ttfamily,columns=fullflexible,keepspaces=true,
    breaklines=true,breakatwhitespace=false,showstringspaces=false,
    literate={á}{{\'a}}1 {à}{{\`a}}1 {â}{{\^a}}1 {ã}{{\~a}}1
             {é}{{\'e}}1 {ê}{{\^e}}1 {í}{{\'i}}1
             {ó}{{\'o}}1 {ô}{{\^o}}1 {õ}{{\~o}}1
             {ú}{{\'u}}1 {ç}{{\c c}}1
             {Á}{{\'A}}1 {É}{{\'E}}1 {Í}{{\'I}}1
             {Ó}{{\'O}}1 {Ú}{{\'U}}1 {Ç}{{\c C}}1,
    aboveskip=3pt,belowskip=3pt}}
{}
\graphicspath{{./}{../}}
\setlength{\emergencystretch}{3em}
\DeclareUnicodeCharacter{03B6}{\ensuremath{\zeta}}
\DeclareUnicodeCharacter{207B}{\textsuperscript{-}}
\DeclareUnicodeCharacter{2076}{\textsuperscript{6}}
\DeclareUnicodeCharacter{2078}{\textsuperscript{8}}
\DeclareUnicodeCharacter{2212}{\ensuremath{-}}
\newcommand{\MarcaAtendido}{\ensuremath{\checkmark}}
"""


def executar(argumentos, entrada=None):
    return subprocess.run(argumentos, cwd=RAIZ, input=entrada, text=True,
                          encoding="utf-8", capture_output=True, check=True).stdout


def latex(texto):
    return {"t": "RawBlock", "c": ["latex", texto]}


def preparar_documento(documento):
    blocos = documento["blocks"]
    saida = []
    legenda = None
    tabelas = 0
    for bloco in blocos:
        tipo, dados = bloco["t"], bloco["c"]
        if tipo == "Div":
            atributos, corpo = dados
            estilo = dict(atributos[2]).get("custom-style")
            if estilo in CAPA:
                comeco, fim = CAPA[estilo]
                saida.extend([latex(comeco), *corpo, latex(fim)])
                continue
        if tipo == "Para" and dados[:1] == [{"t": "Str", "c": "Tabela"}]:
            if len(dados) > 3 and re.fullmatch(r"\d+\.", dados[2].get("c", "")):
                legenda = (int(dados[2]["c"][:-1]), dados[4:])
                continue
        if tipo == "Table":
            tabelas += 1
            assert legenda and legenda[0] == tabelas
            dados[1] = [None, [{"t": "Plain", "c": legenda[1]}]]
            for coluna, largura in zip(dados[2], LARGURAS[tabelas-1], strict=True):
                coluna[1] = {"t": "ColWidth", "c": largura}
            legenda = None
        if tipo == "Header" and dados[0] == 1:
            texto = dados[2][0].get("c")
            if texto in {"Questão", "Apêndice"}:
                saida.append(latex(r"\clearpage"))
        saida.append(bloco)
    assert tabelas == len(LARGURAS) and legenda is None
    saida.append(latex(r"""
\clearpage
\section*{Anexo A --- Enunciado original do professor}
\addcontentsline{toc}{section}{Anexo A --- Enunciado original do professor}
As nove páginas a seguir reproduzem o documento fornecido na disciplina, com os diagramas e os dados das quatro questões.
\IfFileExists{enunciado.pdf}{\def\ArquivoEnunciado{enunciado.pdf}}{%
  \def\ArquivoEnunciado{../enunciado.pdf}}
\begin{center}
\includegraphics[page=1,width=\textwidth,height=.79\textheight,keepaspectratio]{\ArquivoEnunciado}
\end{center}
\newcount\PaginaEnunciado
\PaginaEnunciado=2
\loop
  \clearpage
  \noindent\makebox[\textwidth]{%
    \includegraphics[page=\the\PaginaEnunciado,width=\textwidth,height=.96\textheight,keepaspectratio]{\ArquivoEnunciado}}
  \advance\PaginaEnunciado by 1
\ifnum\PaginaEnunciado<10
\repeat
"""))
    documento["blocks"] = saida


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--pandoc", default="pandoc")
    args = ap.parse_args()
    tmp = RELATORIO / ".tmp"
    tmp.mkdir(exist_ok=True)
    header = tmp / "latex-preambulo.tex"
    header.write_text(PREAMBULO, encoding="utf-8")
    markdown = (RELATORIO / "relatorio.md").read_text(encoding="utf-8")
    documento = json.loads(executar([args.pandoc, "-f", "markdown", "-t", "json"], markdown))
    preparar_documento(documento)
    tex = executar([args.pandoc, "-f", "json", "-t", "latex", "-s", "--no-highlight",
                    "--include-in-header", str(header), "-V", "papersize=a4",
                    "-V", "fontsize=11pt", "-V", "geometry:margin=2.25cm",
                    "-V", "colorlinks=true", "-V", "linkcolor=black"],
                   json.dumps(documento, ensure_ascii=False))
    tex = tex.replace(r"\begin{verbatim}", r"\begin{ComandosMATLAB}")
    tex = tex.replace(r"\end{verbatim}", r"\end{ComandosMATLAB}")
    tex = tex.replace(r"\usepackage{bookmark}",
                      r"\IfFileExists{bookmark.sty}{\usepackage{bookmark}}{\usepackage{hyperref}}")
    tex = tex.replace("✔", r"\MarcaAtendido{}")
    tex = tex.replace(r"\toprule\noalign{}", "\\toprule\\noalign{}\n\\CabecalhoTabela")
    # O limite vertical preserva a legenda dos diagramas altos na mesma página.
    tex = tex.replace(r"height=\textheight", r"height=.77\textheight")
    (RELATORIO / "relatorio-latex.tex").write_text(tex, encoding="utf-8")


if __name__ == "__main__":
    main()
