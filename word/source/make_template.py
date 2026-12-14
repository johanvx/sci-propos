"""Build minimalist sci-propos Word report templates (.dotx) with python-docx.

Features:
  - Pure-black minimalist palette by default, with optional single institutional
    accent (`--accent 00561F`).
  - True OOXML multi-level automatic heading numbering (1, 1.1, 1.1.1) bound to
    Heading 1 / Heading 2 / Heading 3.
  - Native Equation style with centered + right-aligned tab stops for `(1)`.
  - Three-Line Table (booktabs) style with repeating header rows.
  - Clean English (`en`) and Simplified Chinese (`zh-Hans`) typography.

Usage:
  uv run --with python-docx python make_template.py ../report-en.dotx
  uv run --with python-docx python make_template.py --paper us-letter ../report-en-letter.dotx
  uv run --with python-docx python make_template.py --lang zh-Hans ../report-zh.dotx
  uv run --with python-docx python make_template.py --accent 00561F ../report-custom.dotx
"""

import argparse
import os
import shutil
import tempfile
import zipfile
from xml.etree import ElementTree as ET

from docx import Document
from docx.enum.style import WD_STYLE_TYPE
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_TAB_ALIGNMENT
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls, qn
from docx.shared import Cm, Inches, Pt, RGBColor


def parse_hex(value):
    s = value.strip().lstrip("#")
    if len(s) != 6:
        raise ValueError(f"accent must be a 6-digit hex color, got {value!r}")
    return s.upper(), RGBColor(int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16))


def set_fonts(style, latin, ea):
    rpr = style.element.get_or_add_rPr()
    rf = rpr.find(qn("w:rFonts"))
    if rf is None:
        rf = OxmlElement("w:rFonts")
        rpr.insert(0, rf)
    for k in ("w:ascii", "w:hAnsi", "w:cs"):
        rf.set(qn(k), latin)
    rf.set(qn("w:eastAsia"), ea)
    for k in ("w:asciiTheme", "w:hAnsiTheme", "w:eastAsiaTheme", "w:cstheme"):
        if rf.get(qn(k)) is not None:
            del rf.attrib[qn(k)]


def add_shading(element, fill_hex):
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), fill_hex)
    element.append(shd)


def add_borders(parent, spec, color="141414"):
    tag = "w:tblBorders" if parent.tag.endswith("tblPr") else "w:tcBorders"
    b = OxmlElement(tag)
    for side, sz, side_color in spec:
        e = OxmlElement(f"w:{side}")
        e.set(qn("w:val"), "single" if sz else "nil")
        if sz:
            e.set(qn("w:sz"), str(sz))
            e.set(qn("w:space"), "0")
            e.set(qn("w:color"), side_color or color)
        b.append(e)
    parent.append(b)


def build_numbering_xml():
    """Create a clean 3-level decimal numbering definition bound to Heading 1-3."""
    return f"""<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:numbering {nsdecls("w")}>
  <w:abstractNum w:abstractNumId="1">
    <w:multiLevelType w:val="multilevel"/>
    <w:lvl w:ilvl="0">
      <w:start w:val="1"/>
      <w:numFmt w:val="decimal"/>
      <w:pStyle w:val="Heading1"/>
      <w:suff w:val="space"/>
      <w:lvlText w:val="%1"/>
      <w:lvlJc w:val="left"/>
    </w:lvl>
    <w:lvl w:ilvl="1">
      <w:start w:val="1"/>
      <w:numFmt w:val="decimal"/>
      <w:pStyle w:val="Heading2"/>
      <w:suff w:val="space"/>
      <w:lvlText w:val="%1.%2"/>
      <w:lvlJc w:val="left"/>
    </w:lvl>
    <w:lvl w:ilvl="2">
      <w:start w:val="1"/>
      <w:numFmt w:val="decimal"/>
      <w:pStyle w:val="Heading3"/>
      <w:suff w:val="space"/>
      <w:lvlText w:val="%1.%2.%3"/>
      <w:lvlJc w:val="left"/>
    </w:lvl>
  </w:abstractNum>
  <w:num w:numId="1">
    <w:abstractNumId w:val="1"/>
  </w:num>
</w:numbering>"""


def inject_numbering_and_dotx(raw_docx, out_path):
    """Add word/numbering.xml + relationships and optionally convert to .dotx."""
    numbering_xml = build_numbering_xml().encode("utf-8")
    ns_ct = "http://schemas.openxmlformats.org/package/2006/content-types"
    ns_rel = "http://schemas.openxmlformats.org/package/2006/relationships"
    num_type = "application/vnd.openxmlformats-officedocument.wordprocessingml.numbering+xml"
    num_rel_type = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/numbering"

    ET.register_namespace("", ns_ct)

    with zipfile.ZipFile(raw_docx, "r") as zin, zipfile.ZipFile(out_path, "w", zipfile.ZIP_DEFLATED) as zout:
        has_numbering = "word/numbering.xml" in zin.namelist()
        for item in zin.infolist():
            data = zin.read(item.filename)
            if item.filename == "[Content_Types].xml":
                text = data.decode("utf-8")
                if out_path.endswith(".dotx"):
                    text = text.replace(
                        "wordprocessingml.document.main+xml",
                        "wordprocessingml.template.main+xml",
                    )
                if not has_numbering and "/word/numbering.xml" not in text:
                    override = f'<Override PartName="/word/numbering.xml" ContentType="{num_type}"/>'
                    text = text.replace("</Types>", override + "</Types>")
                data = text.encode("utf-8")
            elif item.filename == "word/_rels/document.xml.rels" and not has_numbering:
                text = data.decode("utf-8")
                rel = f'<Relationship Id="rIdSpNum1" Type="{num_rel_type}" Target="numbering.xml"/>'
                text = text.replace("</Relationships>", rel + "</Relationships>")
                data = text.encode("utf-8")
            elif item.filename == "word/numbering.xml":
                data = numbering_xml
            zout.writestr(item, data)
        if not has_numbering:
            zout.writestr("word/numbering.xml", numbering_xml)


def add_page_field(paragraph, color_rgb, size_pt=9.0):
    run = paragraph.add_run()
    for kind, text in (("begin", None), (None, "PAGE"), ("end", None)):
        if kind:
            fc = OxmlElement("w:fldChar")
            fc.set(qn("w:fldCharType"), kind)
            run._r.append(fc)
        else:
            it = OxmlElement("w:instrText")
            it.set(qn("xml:space"), "preserve")
            it.text = text
            run._r.append(it)
    run.font.size = Pt(size_pt)
    run.font.color.rgb = color_rgb


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("out", help="Output .dotx or .docx path")
    ap.add_argument("--paper", default="a4", choices=["a4", "us-letter"])
    ap.add_argument("--lang", default="en", choices=["en", "zh-Hans"])
    ap.add_argument("--accent", default=None, help="Optional single institutional hex color, e.g. 00561F")
    args = ap.parse_args()

    is_zh = args.lang == "zh-Hans"
    body_latin, head_latin, code_latin = "Cambria", "Calibri", "Consolas"
    body_ea, head_ea = "SimSun", "DengXian"

    INK = RGBColor(0x14, 0x14, 0x14)
    SECONDARY = RGBColor(0x47, 0x48, 0x4C)
    MUTED = RGBColor(0x5E, 0x61, 0x6D)
    SURFACE_HEX = "F5F6F7"
    if args.accent:
        ACCENT_HEX, ACCENT = parse_hex(args.accent)
    else:
        ACCENT_HEX, ACCENT = "141414", INK

    doc = Document()
    sec = doc.sections[0]
    sec.different_first_page_header_footer = True
    if args.paper == "a4":
        sec.page_width, sec.page_height = Cm(21), Cm(29.7)
        for side in ("left_margin", "right_margin", "top_margin", "bottom_margin"):
            setattr(sec, side, Cm(2.5))
        body_width = Cm(16.0)
    else:
        sec.page_width, sec.page_height = Inches(8.5), Inches(11.0)
        for side in ("left_margin", "right_margin", "top_margin", "bottom_margin"):
            setattr(sec, side, Inches(1.0))
        body_width = Inches(6.5)

    def para_style(
        name, latin, ea, size, bold=False, italic=False, color=INK,
        before=0, after=6, keep=False, align=None, line=1.18, first_line_chars=0,
    ):
        existing = [s.name for s in doc.styles]
        st = doc.styles[name] if name in existing else doc.styles.add_style(name, WD_STYLE_TYPE.PARAGRAPH)
        set_fonts(st, latin, ea)
        f = st.font
        f.size, f.bold, f.italic, f.color.rgb = Pt(size), bold, italic, color
        pf = st.paragraph_format
        pf.space_before, pf.space_after, pf.keep_with_next = Pt(before), Pt(after), keep
        pf.line_spacing = line
        if align is not None:
            pf.alignment = align
        if first_line_chars:
            ppr = st.element.get_or_add_pPr()
            ind = OxmlElement("w:ind")
            ind.set(qn("w:firstLineChars"), str(first_line_chars))
            ppr.append(ind)
        return st

    # Core paragraph styles
    para_style(
        "Normal", body_latin, body_ea, 10.5,
        after=5 if is_zh else 7,
        align=WD_ALIGN_PARAGRAPH.JUSTIFY,
        line=1.28 if is_zh else 1.18,
        first_line_chars=200 if is_zh else 0,
    )
    para_style("Body Flush", body_latin, body_ea, 10.5, after=6, align=WD_ALIGN_PARAGRAPH.JUSTIFY, line=1.25 if is_zh else 1.18)

    title_st = para_style("Title", head_latin, head_ea, 19, bold=True, color=INK, after=6, keep=True, align=WD_ALIGN_PARAGRAPH.LEFT, line=1.08)
    for b in title_st.element.findall(".//" + qn("w:pBdr")):
        b.getparent().remove(b)

    para_style("Subtitle", head_latin, head_ea, 12.5, color=SECONDARY, after=10, keep=True, align=WD_ALIGN_PARAGRAPH.LEFT)
    para_style("Document Meta", head_latin, head_ea, 9.5, bold=True, color=ACCENT if args.accent else MUTED, after=4, keep=True, align=WD_ALIGN_PARAGRAPH.LEFT)
    para_style("Byline", body_latin, body_ea, 10.5, color=SECONDARY, after=2, align=WD_ALIGN_PARAGRAPH.LEFT)
    para_style("Summary Heading", head_latin, head_ea, 10.5, bold=True, color=INK, before=12, after=4, keep=True, align=WD_ALIGN_PARAGRAPH.LEFT)

    # Numbered Headings 1-3 bound to numId=1
    for lvl, (size, before, after) in enumerate(((14, 16, 6), (12, 13, 5), (10.5, 11, 4)), start=1):
        st = para_style(
            f"Heading {lvl}", head_latin, head_ea, size, bold=True, color=INK,
            before=before, after=after, keep=True, align=WD_ALIGN_PARAGRAPH.LEFT, line=1.08,
        )
        ppr = st.element.get_or_add_pPr()
        numpr = OxmlElement("w:numPr")
        ilvl = OxmlElement("w:ilvl")
        ilvl.set(qn("w:val"), str(lvl - 1))
        numid = OxmlElement("w:numId")
        numid.set(qn("w:val"), "1")
        numpr.append(ilvl)
        numpr.append(numid)
        ppr.append(numpr)

    # Unnumbered heading for References / Acknowledgments
    para_style("Unnumbered Heading", head_latin, head_ea, 14, bold=True, color=INK, before=16, after=6, keep=True, align=WD_ALIGN_PARAGRAPH.LEFT)

    # Equation style: Tab -> centered equation -> Tab -> right-aligned (1)
    eq_st = para_style("Equation", body_latin, body_ea, 10.5, before=8, after=8, align=WD_ALIGN_PARAGRAPH.LEFT, line=1.15)
    eq_st.paragraph_format.tab_stops.add_tab_stop(body_width // 2, WD_TAB_ALIGNMENT.CENTER)
    eq_st.paragraph_format.tab_stops.add_tab_stop(body_width, WD_TAB_ALIGNMENT.RIGHT)

    # Captions, bibliography, code, lists
    para_style("Caption", body_latin, body_ea, 9.5, color=SECONDARY, before=6, after=8, align=WD_ALIGN_PARAGRAPH.CENTER)
    bib = para_style("Bibliography", body_latin, body_ea, 9.5, color=INK, after=4, align=WD_ALIGN_PARAGRAPH.JUSTIFY, line=1.15)
    bib.paragraph_format.left_indent = Cm(0.75)
    bib.paragraph_format.first_line_indent = Cm(-0.75)

    code_st = para_style("Code", code_latin, body_ea, 9.0, color=INK, before=6, after=6, align=WD_ALIGN_PARAGRAPH.LEFT, line=1.12)
    code_st.paragraph_format.left_indent = Cm(0.25)
    code_st.paragraph_format.right_indent = Cm(0.25)
    add_shading(code_st.element.get_or_add_pPr(), SURFACE_HEX)

    for name in ("List Bullet", "List Number"):
        st = para_style(name, body_latin, body_ea, 10.5, after=3, align=WD_ALIGN_PARAGRAPH.JUSTIFY, line=1.22 if is_zh else 1.15)
        st.paragraph_format.first_line_indent = Pt(0)

    # Character style for caption label
    lab = doc.styles.add_style("Caption Label", WD_STYLE_TYPE.CHARACTER)
    set_fonts(lab, head_latin, head_ea)
    lab.font.bold = True
    lab.font.color.rgb = INK

    # Three-Line Table (booktabs) style
    styles_el = doc.styles.element
    tbl = OxmlElement("w:style")
    tbl.set(qn("w:type"), "table")
    tbl.set(qn("w:styleId"), "ThreeLineTable")
    for tag, val in (("w:name", "Three-Line Table"), ("w:basedOn", "TableNormal"), ("w:uiPriority", "40")):
        e = OxmlElement(tag)
        e.set(qn("w:val"), val)
        tbl.append(e)
    tbl.append(OxmlElement("w:qFormat"))

    ppr = OxmlElement("w:pPr")
    sp = OxmlElement("w:spacing")
    sp.set(qn("w:before"), "40")
    sp.set(qn("w:after"), "40")
    ppr.append(sp)
    tbl.append(ppr)
    rpr = OxmlElement("w:rPr")
    szel = OxmlElement("w:sz")
    szel.set(qn("w:val"), "19")
    rpr.append(szel)
    tbl.append(rpr)

    tblpr = OxmlElement("w:tblPr")
    add_borders(tblpr, (
        ("top", 10, "141414"), ("left", 0, None), ("bottom", 10, "141414"),
        ("right", 0, None), ("insideH", 0, None), ("insideV", 0, None),
    ))
    mar = OxmlElement("w:tblCellMar")
    for side, w in (("left", 110), ("right", 110), ("top", 50), ("bottom", 50)):
        e = OxmlElement(f"w:{side}")
        e.set(qn("w:w"), str(w))
        e.set(qn("w:type"), "dxa")
        mar.append(e)
    tblpr.append(mar)
    tbl.append(tblpr)

    first_row = OxmlElement("w:tblStylePr")
    first_row.set(qn("w:type"), "firstRow")
    frpr = OxmlElement("w:rPr")
    frpr.append(OxmlElement("w:b"))
    first_row.append(frpr)
    ftc = OxmlElement("w:tcPr")
    add_borders(ftc, (("top", 10, "141414"), ("bottom", 4, "47484C")))
    first_row.append(ftc)
    tbl.append(first_row)
    styles_el.append(tbl)

    # Header & Footer on pages 2+ (page 1 stays clean)
    hp = sec.header.paragraphs[0]
    hp.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    hrun = hp.add_run("技术报告" if is_zh else "Technical Report")
    hrun.font.name = head_latin
    hrun.font.size = Pt(8.5)
    hrun.font.color.rgb = MUTED

    fp = sec.footer.paragraphs[0]
    fp.alignment = WD_ALIGN_PARAGRAPH.CENTER
    add_page_field(fp, MUTED)

    # Clean, concise ready-to-edit skeleton (zero green didactic prose)
    def add_p(text, style="Normal"):
        return doc.add_paragraph(text, style=style)

    def add_caption(label, text):
        p = doc.add_paragraph(style="Caption")
        r = p.add_run(label)
        r.style = doc.styles["Caption Label"]
        p.add_run(("　" if is_zh else ". ") + text)
        return p

    if is_zh:
        add_p("技术报告 · TR-2026-01", "Document Meta")
        add_p("报告标题", "Title")
        add_p("第一作者、第二作者", "Byline")
        add_p("单位名称 · 2026年12月", "Byline")
        add_p("摘要", "Summary Heading")
        add_p("简要概括研究目标、核心方法、主要定量结果及结论。", "Body Flush")
        add_p("引言", "Heading 1")
        add_p("在此撰写背景、问题界定与报告范围。")
        add_p("方法", "Heading 1")
        add_p("控制方程", "Heading 2")
        add_p("方程居中排版，右侧自动对齐编号：")
        add_p("\t∂u/∂t + ∇·F(u) = S(u)\t(1)", "Equation")
        add_p("结果与讨论", "Heading 1")
        add_p("主要定量对比见表 1。")
        add_caption("表 1", "基准算例误差与计算耗时对比。")
        headers = ("方案", "自由度数", "L2 误差", "耗时 (s)")
        rows_data = (("基准方案", "16 384", "1.20 × 10⁻³", "4.1"), ("改进方案", "16 384", "2.61 × 10⁻⁴", "1.9"))
        concl_h, concl_p, ref_h, ref_p = "结论", "总结目标达成情况与后续工作。", "参考文献", "[1] 作者. 论文题目. 期刊名称, 2026, 48: 112–128."
    else:
        add_p("Technical Report · TR-2026-01", "Document Meta")
        add_p("Report Title", "Title")
        add_p("First Author and Second Author", "Byline")
        add_p("Department, Institution · December 2026", "Byline")
        add_p("Summary", "Summary Heading")
        add_p("Concise summary of scope, method, quantitative results, and conclusions.", "Body Flush")
        add_p("Introduction", "Heading 1")
        add_p("State the objective, scope, and technical context of the work.")
        add_p("Method", "Heading 1")
        add_p("Governing Equations", "Heading 2")
        add_p("Use the Equation style (Tab, equation, Tab, number) for centered numbered equations:")
        add_p("\t∂u/∂t + ∇·F(u) = S(u)\t(1)", "Equation")
        add_p("Results", "Heading 1")
        add_p("Quantitative benchmark results are summarized in Table 1.")
        add_caption("Table 1", "Benchmark error and wall-clock runtime comparison.")
        headers = ("Method", "DOFs", "L2 Error", "Time (s)")
        rows_data = (("Baseline", "16 384", "1.20 × 10⁻³", "4.1"), ("Proposed", "16 384", "2.61 × 10⁻⁴", "1.9"))
        concl_h, concl_p, ref_h, ref_p = "Conclusions", "Summarize whether each objective was met and note any limitations.", "References", "[1] A. Author and B. Author, “Article title,” Journal Name 48, 112–128 (2026)."

    t = doc.add_table(rows=1 + len(rows_data), cols=4)
    t.style = "Three-Line Table"
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    t.autofit = True
    look = OxmlElement("w:tblLook")
    look.set(qn("w:val"), "0020")
    look.set(qn("w:firstRow"), "1")
    look.set(qn("w:noHBand"), "1")
    look.set(qn("w:noVBand"), "1")
    t._tbl.tblPr.append(look)

    # Mark header row as repeating across page breaks
    trpr = t.rows[0]._tr.get_or_add_trPr()
    trpr.append(OxmlElement("w:tblHeader"))

    nrows = 1 + len(rows_data)
    col_widths = (Cm(4.6), Cm(3.4), Cm(4.4), Cm(3.6)) if args.paper == "a4" else (Inches(1.85), Inches(1.4), Inches(1.8), Inches(1.45))
    for i, row in enumerate((headers,) + rows_data):
        for j, val in enumerate(row):
            cell = t.cell(i, j)
            cell.width = col_widths[j]
            cell.text = val
            tcpr = cell._tc.get_or_add_tcPr()
            add_borders(tcpr, (
                ("top", 10 if i == 0 else 0, "141414"),
                ("left", 0, None),
                ("bottom", 4 if i == 0 else (10 if i == nrows - 1 else 0), "47484C" if i == 0 else "141414"),
                ("right", 0, None),
            ))
            cp = cell.paragraphs[0]
            cp.alignment = WD_ALIGN_PARAGRAPH.LEFT if j == 0 else WD_ALIGN_PARAGRAPH.RIGHT
            cp.paragraph_format.space_before = Pt(3)
            cp.paragraph_format.space_after = Pt(3)
            cp.paragraph_format.first_line_indent = Pt(0)
            for r in cp.runs:
                r.font.size = Pt(9.5)
                if i == 0:
                    r.bold = True

    add_p(concl_h, "Heading 1")
    add_p(concl_p)
    add_p(ref_h, "Unnumbered Heading")
    add_p(ref_p, "Bibliography")

    doc.core_properties.title = "sci-propos report template"
    doc.core_properties.author = ""

    tmp = tempfile.mkdtemp()
    raw = os.path.join(tmp, "raw.docx")
    doc.save(raw)
    os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
    inject_numbering_and_dotx(raw, args.out)
    shutil.rmtree(tmp)
    print("wrote", args.out)


if __name__ == "__main__":
    main()
