# Relatório em LaTeX

O arquivo relatorio-latex.tex contém o relatório completo, incluindo as transcrições do MATLAB. As imagens são lidas da pasta figs na raiz do repositório. O anexo incorpora as nove páginas de enunciado.pdf. Durante o desenvolvimento, as capturas do Command Window são lidas da mesma pasta de figuras. As tabelas usam longtable com títulos numerados, cabeçalhos repetidos e larguras próprias para cada conjunto de dados.

Na raiz do repositório, compile duas vezes com pdfLaTeX para estabilizar os marcadores.

```sh
pdflatex -interaction=nonstopmode -halt-on-error -output-directory=relatorio relatorio/relatorio-latex.tex
pdflatex -interaction=nonstopmode -halt-on-error -output-directory=relatorio relatorio/relatorio-latex.tex
```

Para gerar novamente o fonte a partir da versão integral em Markdown, use Pandoc 3 e Python 3.10 ou posterior.

```sh
python rascunho/montar_latex.py --pandoc pandoc
```

O arquivo relatorio-latex.pdf é a versão compilada. As fórmulas são editáveis no arquivo .tex.
