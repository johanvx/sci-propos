"""Build examples/solver-benchmark/talk.pptx directly from powerpoint/presentation-sans.potx.

Demonstrates pure-human usage of the 8 minimalist PowerPoint layouts, native
charts (inheriting the template's Theme Colors), and booktabs three-line tables.

Usage:
  uv run --with python-pptx python examples/solver-benchmark/build_talk_pptx.py
"""

import os
import shutil
import tempfile
import zipfile
from pathlib import Path

from pptx import Presentation
from pptx.chart.data import CategoryChartData
from pptx.dml.color import RGBColor
from pptx.enum.chart import XL_CHART_TYPE, XL_LABEL_POSITION
from pptx.enum.text import PP_ALIGN
from pptx.oxml.xmlchemy import OxmlElement
from pptx.util import Pt

ROOT = Path(__file__).resolve().parents[2]
TEMPLATE = ROOT / "powerpoint" / "presentation-sans.potx"
OUT = Path(__file__).resolve().parent / "talk.pptx"

INK = RGBColor(0x14, 0x14, 0x14)
SEC = RGBColor(0x47, 0x48, 0x4C)
MUTED = RGBColor(0x5E, 0x61, 0x6D)
SUBTLE = RGBColor(0xB2, 0xBB, 0xBE)


def open_potx_as_pptx(potx_path: Path):
    """Convert .potx content-type to .pptx in a temp file so python-pptx opens it cleanly."""
    tmp = tempfile.mkdtemp()
    copy_path = os.path.join(tmp, "base.pptx")
    with zipfile.ZipFile(potx_path, "r") as zin, zipfile.ZipFile(copy_path, "w", zipfile.ZIP_DEFLATED) as zout:
        for item in zin.infolist():
            data = zin.read(item.filename)
            if item.filename == "[Content_Types].xml":
                data = data.replace(
                    b"presentationml.template.main+xml",
                    b"presentationml.presentation.main+xml",
                )
            zout.writestr(item, data)
    return copy_path, tmp


def layout_by_name(prs, name):
    for lay in prs.slide_layouts:
        if lay.name == name:
            return lay
    raise KeyError(f"layout not found: {name}")


def set_cell_border(cell, side, pt=None, hex_color="141414"):
    tcPr = cell._tc.get_or_add_tcPr()
    tag = f"a:ln{side}"
    for existing in tcPr.findall(f"{{{tcPr.nsmap['a']}}}ln{side}"):
        tcPr.remove(existing)
    ln = OxmlElement(tag)
    if pt is None:
        ln.append(OxmlElement("a:noFill"))
    else:
        ln.set("w", str(int(round(pt * 12700))))
        fill = OxmlElement("a:solidFill")
        clr = OxmlElement("a:srgbClr")
        clr.set("val", hex_color)
        fill.append(clr)
        ln.append(fill)
    tcPr.append(ln)


def style_booktabs_table(table):
    nrows = len(table.rows)
    ncols = len(table.columns)
    for r in range(nrows):
        for c in range(ncols):
            cell = table.cell(r, c)
            cell.fill.background()
            set_cell_border(cell, "L", None)
            set_cell_border(cell, "R", None)
            set_cell_border(cell, "T", 1.5 if r == 0 else None, "141414")
            set_cell_border(cell, "B", 0.6 if r == 0 else (1.5 if r == nrows - 1 else None), "47484C" if r == 0 else "141414")
            p = cell.text_frame.paragraphs[0]
            p.alignment = PP_ALIGN.LEFT if c == 0 else PP_ALIGN.RIGHT
            for run in p.runs:
                run.font.size = Pt(16)
                run.font.color.rgb = INK
                run.font.bold = (r == 0)


def main():
    base_pptx, tmp = open_potx_as_pptx(TEMPLATE)
    try:
        prs = Presentation(base_pptx)

        # Slide 1: reuse starter Title slide
        s1 = prs.slides[0]
        s1.placeholders[0].text = "Second-Order Implicit Transport Solver"
        s1.placeholders[1].text = ""
        s1.placeholders[2].text = "Ada Lovelace and Alan Turing\nInstitute of Computational Engineering · December 2026"

        # Slide 2: Section divider
        s2 = prs.slides.add_slide(layout_by_name(prs, "Section"))
        s2.placeholders[1].text = "01"
        s2.placeholders[0].text = "Formulation and Verification"

        # Slide 3: Two Columns
        s3 = prs.slides.add_slide(layout_by_name(prs, "Two Columns"))
        s3.placeholders[0].text = "Implicit discretization preserves local conservation"
        tf_l = s3.placeholders[1].text_frame
        tf_l.text = "Second-order cell-centered finite-volume fluxes"
        for line in ("Implicit BDF2 time integration", "Machine-precision flux balance (< 1e-15)"):
            tf_l.add_paragraph().text = line
        tf_r = s3.placeholders[2].text_frame
        tf_r.text = "GMRES linear solver (tolerance 1e-10)"
        for line in ("Chebyshev-smoothed algebraic multigrid (AMG)", "Eliminates explicit stability restriction"):
            tf_r.add_paragraph().text = line

        # Slide 4: Content with Subtitle + native horizontal bar chart
        s4 = prs.slides.add_slide(layout_by_name(prs, "Content with Subtitle"))
        s4.placeholders[0].text = "Wall-clock runtime at matched accuracy"
        s4.placeholders[1].text = "Implicit BDF2 + AMG cuts runtime by 2.3× compared with explicit RK4"
        chart_data = CategoryChartData()
        chart_data.categories = ["Explicit RK4", "BDF2 + ILU(0)", "BDF2 + AMG"]
        chart_data.add_series("Time (s)", (3.2, 2.4, 1.4))
        chart_shape = s4.shapes.add_chart(
            XL_CHART_TYPE.BAR_CLUSTERED, Pt(120), Pt(150), Pt(720), Pt(300), chart_data,
        )
        chart = chart_shape.chart
        chart.has_legend = False
        plot = chart.plots[0]
        plot.has_data_labels = True
        plot.data_labels.position = XL_LABEL_POSITION.OUTSIDE_END
        plot.data_labels.number_format = '0.0" s"'
        plot.data_labels.font.size = Pt(14)
        plot.data_labels.font.color.rgb = INK
        series = plot.series[0]
        for idx, color in enumerate((SUBTLE, SUBTLE, INK)):
            pt = series.points[idx]
            pt.format.fill.solid()
            pt.format.fill.fore_color.rgb = color
        chart.value_axis.visible = False
        chart.value_axis.has_major_gridlines = False
        chart.category_axis.tick_labels.font.size = Pt(15)
        chart.category_axis.tick_labels.font.color.rgb = INK

        # Slide 5: Title Only + booktabs three-line table
        s5 = prs.slides.add_slide(layout_by_name(prs, "Title Only"))
        s5.placeholders[0].text = "Linear-solver scaling on 256 cores"
        rows = [
            ("Preconditioner", "Setup (s)", "Solve (s)", "Iterations", "Memory (GB)"),
            ("Block Jacobi", "0.05", "14.80", "312", "1.1"),
            ("ILU(0)", "0.42", "6.20", "118", "1.9"),
            ("AMG (Chebyshev)", "0.85", "1.92", "31", "2.4"),
        ]
        tbl_shape = s5.shapes.add_table(len(rows), 5, Pt(96), Pt(165), Pt(768), Pt(180))
        tbl = tbl_shape.table
        for r_idx, row in enumerate(rows):
            for c_idx, val in enumerate(row):
                tbl.cell(r_idx, c_idx).text = val
        style_booktabs_table(tbl)

        # Slide 6: Content summary
        s6 = prs.slides.add_slide(layout_by_name(prs, "Content"))
        s6.placeholders[0].text = "Summary"
        tf = s6.placeholders[1].text_frame
        tf.text = "Exact second-order spatial convergence (p = 2.00) verified from 32² to 256²."
        for line in (
            "Wall-clock runtime cut by 2.3× relative to explicit RK4 at matched L2 error.",
            "Strong-scaling efficiency remains 87% at 4 096 cores with AMG preconditioning.",
        ):
            tf.add_paragraph().text = line

        prs.save(str(OUT))
        print(f"wrote {OUT} ({len(prs.slides)} slides)")
    finally:
        shutil.rmtree(tmp)


if __name__ == "__main__":
    main()
