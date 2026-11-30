"""Monta o relatório com as transcrições e gera um DOCX com equações nativas."""

import argparse
import re
import subprocess
from pathlib import Path
from zipfile import ZipFile

from docx import Document
from docx.enum.style import WD_STYLE_TYPE
from docx.enum.table import WD_CELL_VERTICAL_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor


ROOT = Path(__file__).resolve().parents[1]
REPORT = ROOT / "relatorio"
LOG_TOKEN = re.compile(r"\{\{log:([a-z0-9_]+)\}\}")
# Conferências com constantes digitadas ficam no log original, fora do relatório.
COMPARACOES_EXCLUIDAS = {
    "q0_parametros": ("referencia =", "diferenca = obtido"),
    "q1_modelo": ("ref_den =", "dif_den =", "dif_polos =", "dif_zero ="),
    "q2a": ("dif_24h =",),
    "q3_modelo": ("refs =", "delta = [pG;"),
    "q4a": ("dif_inercias =", "dif_polos =", "dif_ganho ="),
}


def oxml(parent, tag, attributes=None):
    element = OxmlElement(f"w:{tag}")
    for key, value in (attributes or {}).items():
        element.set(qn(f"w:{key}"), str(value))
    parent.append(element)
    return element


def incluir_transcricao(match):
    path = ROOT / "logs" / f"{match.group(1)}.txt"
    log = path.read_text(encoding="utf-8-sig").strip()
    if not log.startswith(">> "):
        raise ValueError(f"Transcrição MATLAB inválida: {path}")
    log = re.sub(r'<a href="matlab:[^\r\n]*?">([^<\r\n]*)</a>', r"\1", log)
    comandos = re.split(r"(?m)(?=^>> )", log)
    excluidas = COMPARACOES_EXCLUIDAS.get(match.group(1), ())
    return "\n\n".join(
        f"~~~text\n{bloco.rstrip()}\n~~~" for bloco in comandos
        if bloco.strip() and not bloco.lstrip().startswith(
            tuple(">> " + comando for comando in excluidas)
        )
    )


def criar_template(pandoc, path):
    with path.open("wb") as output:
        subprocess.run([pandoc, "--print-default-data-file=reference.docx"], stdout=output, check=True)

    doc = Document(path)
    for section in doc.sections:
        section.page_width, section.page_height = Cm(21), Cm(29.7)
        section.left_margin, section.right_margin = Cm(2.1), Cm(2.1)
        section.top_margin, section.bottom_margin = Cm(1.85), Cm(1.85)
        section.footer_distance = Cm(0.8)
        section.different_first_page_header_footer = True
        p = section.footer.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        oxml(p._p, "fldSimple", {"instr": "PAGE"})

    for name in ("Normal", "Body Text", "First Paragraph", "Caption"):
        style = doc.styles[name]
        style.font.name = "Cambria"
        style.font.size = Pt(11 if name != "Caption" else 9.5)
        style.paragraph_format.space_after = Pt(6)
        style.paragraph_format.line_spacing = 1.1

    # Blocos centralizados com a hierarquia e os espaços da capa do Lab 2.
    estilos_capa = (
        ("Capa Brasão", 11, 18, 4, False),
        ("Capa Instituição", 19, 0, 5, True),
        ("Capa Vínculo", 13, 0, 1, False),
        ("Capa Categoria", 17, 49, 2, True),
        ("Title", 24, 0, 8, True),
        ("Capa Equipe", 12, 47, 7, True),
        ("Capa Nome", 12, 0, 2, False),
        ("Capa Semestre", 12, 34, 0, False),
        ("Capa Local", 12, 190, 0, False),
    )
    for name, size, before, after, bold in estilos_capa:
        style = doc.styles["Title"] if name == "Title" else doc.styles.add_style(name, WD_STYLE_TYPE.PARAGRAPH)
        if name != "Title":
            style.base_style = doc.styles["Normal"]
        style.font.name = "Cambria"
        style.font.color.rgb = RGBColor(0, 0, 0)
        style.font.size = Pt(size)
        style.font.bold = bold
        style.font.italic = False
        fmt = style.paragraph_format
        fmt.alignment = WD_ALIGN_PARAGRAPH.CENTER
        fmt.space_before, fmt.space_after = Pt(before), Pt(after)
        fmt.line_spacing = 1
        fmt.keep_with_next = False
    doc.styles["Heading 1"].paragraph_format.page_break_before = True
    for level in range(1, 5):
        style = doc.styles[f"Heading {level}"]
        style.font.name = "Cambria"
        style.font.size = Pt(17 if level == 1 else 13)
        style.font.bold = True
        style.font.color.rgb = RGBColor(0, 0, 0)
        style.paragraph_format.keep_with_next = True

    code = next((style for style in doc.styles if style.name.lower() == "source code"), None)
    if code is None:
        code = doc.styles.add_style("Source Code", WD_STYLE_TYPE.PARAGRAPH)
    code.font.name = "Consolas"
    code.font.size = Pt(8.25)
    code.paragraph_format.line_spacing = 1
    code.paragraph_format.space_before = Pt(2)
    code.paragraph_format.space_after = Pt(5)
    code.paragraph_format.keep_together = True
    doc.save(path)


def formatar_tabelas(path):
    doc = Document(path)
    for paragraph in doc.paragraphs:
        texto = paragraph.text.strip()
        if re.match(r"^Tabela [0-9]+\.", texto):
            paragraph.paragraph_format.keep_with_next = True
        if texto in ("Premissas e convenções", "Conclusão geral"):
            paragraph.paragraph_format.page_break_before = False
        if texto.startswith("Na Figura") or ("(Figura " in texto and not texto.startswith("Figura ")):
            paragraph.paragraph_format.keep_together = True
    for table in doc.tables:
        properties = table._tbl.tblPr
        borders = oxml(properties, "tblBorders")
        for edge in ("top", "left", "bottom", "right", "insideH", "insideV"):
            oxml(borders, edge, {"val": "single", "sz": 4, "color": "D9D9D9"})
        for index, row in enumerate(table.rows):
            cs = row._tr.get_or_add_trPr()
            oxml(cs, "cantSplit")
            if index == 0:
                oxml(cs, "tblHeader")
            for cell in row.cells:
                cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
                if index == 0:
                    oxml(cell._tc.get_or_add_tcPr(), "shd", {"fill": "E8EDF2"})
                for paragraph in cell.paragraphs:
                    paragraph.paragraph_format.space_before = Pt(2)
                    paragraph.paragraph_format.space_after = Pt(2)
                    if len(table.rows) <= 12 and index < len(table.rows) - 1:
                        paragraph.paragraph_format.keep_with_next = True
    doc.save(path)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("pandoc", type=Path)
    args = parser.parse_args()

    fontes = ("abertura", "q1", "q2", "q3", "q4", "command_window")
    texto = "\n\n".join((REPORT / f"{fonte}.md").read_text(encoding="utf-8-sig").strip() for fonte in fontes)
    texto = LOG_TOKEN.sub(incluir_transcricao, texto)
    md = REPORT / "relatorio.md"
    md.write_text(texto + "\n", encoding="utf-8")

    tmp = REPORT / ".tmp"
    tmp.mkdir(exist_ok=True)
    template = tmp / "referencia.docx"
    criar_template(args.pandoc, template)
    docx = REPORT / "relatorio.docx"
    subprocess.run(
        [args.pandoc, md, "--fail-if-warnings", "-o", docx, "--resource-path=.;figs", f"--reference-doc={template}"],
        check=True, cwd=ROOT,
    )
    formatar_tabelas(docx)
    with ZipFile(docx) as archive:
        xml = archive.read("word/document.xml")
        assert b"<m:oMath" in xml and b"{{log:" not in xml, "Equações ou logs ausentes no DOCX"
        print(f"Equações nativas no DOCX: {xml.count(b'<m:oMath>')}")


if __name__ == "__main__":
    main()
