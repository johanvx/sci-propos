"""Build minimalist sci-propos PowerPoint templates (.potx) in pure Python.

Produces a clean 1-slide starter template (Title slide only) backed by 8
essential layouts and an Office-native minimalist theme:
  1. Title                 — centered title, optional subtitle, author/date
  2. Title Split           — left-aligned metadata + right orienting picture
  3. Section               — clean section number + large section title
  4. Content               — single crisp title + full content canvas (text/chart/table/image)
  5. Content with Subtitle — title + concise takeaway line + content canvas
  6. Two Columns           — title + balanced left/right content columns
  7. Title Only            — title + completely open canvas for complex figures
  8. Blank                 — empty white canvas

Palette defaults to pure-black minimalist (#141414 on #FFFFFF) with Lettepa
low-chroma grays and high-contrast chart series colors. Pass `--accent 00561F`
to apply a single institutional color.

Usage:
  uv run --with python-pptx python make_template.py ../presentation-sans.potx
  uv run --with python-pptx python make_template.py --style serif ../presentation-serif.potx
  uv run --with python-pptx python make_template.py --accent 00561F ../presentation-custom.potx
"""

import argparse
import os
import re
import shutil
import tempfile
import uuid
import zipfile
from xml.sax.saxutils import escape

from pptx import Presentation
from pptx.util import Pt

P_NS = "http://schemas.openxmlformats.org/presentationml/2006/main"
A_NS = "http://schemas.openxmlformats.org/drawingml/2006/main"
R_NS = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"

SLIDE_W_PT = 960.0
SLIDE_H_PT = 540.0
EMU = lambda pt: int(round(pt * 12700))

COLORS = {
    "ink": "141414",
    "paper": "FFFFFF",
    "secondary": "47484C",
    "muted": "5E616D",
    "subtle": "B2BBBE",
    "rule": "C4CBCF",
    "surface": "F5F6F7",
    "chart_blue": "1661AB",
    "chart_red": "C21F30",
    "chart_bronze": "806332",
    "chart_cyan": "1E9EB3",
}

FONTS = {
    "sans": {"latin": "Arial", "ea": "DengXian", "code": "Consolas"},
    "serif": {"latin": "Georgia", "ea": "SimSun", "code": "Consolas"},
}


def normalize_hex(val):
    if not val:
        return None
    s = val.strip().lstrip("#").upper()
    if not re.fullmatch(r"[0-9A-F]{6}", s):
        raise ValueError(f"accent must be 6 hex digits, got {val!r}")
    return s


def sp_xml(
    shape_id, name, x, y, w, h, ph_attrs, prompt,
    size_pt, color_hex, bold=False, align="l", anchor="t",
    font_ref="+mn-lt", ea_ref="+mn-ea", bullet=False, is_field=None,
    shrink=False,
):
    ph_str = " ".join(f'{k}="{v}"' for k, v in ph_attrs.items())
    ph_tag = f"<p:ph {ph_str}/>" if ph_str else "<p:ph/>"
    sz = int(round(size_pt * 100))
    b_attr = ' b="1"' if bold else ' b="0"'
    bu_xml = '<a:buNone/>' if not bullet else ''
    fit_xml = '<a:normAutofit/>' if shrink else '<a:noAutofit/>'

    rpr = (
        f'<a:rPr lang="en-US" sz="{sz}"{b_attr} dirty="0">'
        f'<a:solidFill><a:srgbClr val="{color_hex}"/></a:solidFill>'
        f'<a:latin typeface="{font_ref}"/>'
        f'<a:ea typeface="{ea_ref}"/>'
        f'</a:rPr>'
    )
    if is_field == "slidenum":
        fid = "{" + str(uuid.uuid4()).upper() + "}"
        run_xml = (
            f'<a:fld id="{fid}" type="slidenum">{rpr}'
            f'<a:pPr algn="{align}"/>'
            f'<a:t>‹#›</a:t></a:fld>'
        )
    else:
        run_xml = f'<a:r>{rpr}<a:t>{escape(prompt)}</a:t></a:r>'

    # Level 1 default formatting inside placeholder lstStyle
    lvl_xml = (
        f'<a:lstStyle><a:lvl1pPr algn="{align}" marL="0" indent="0">'
        f'{bu_xml}'
        f'<a:defRPr sz="{sz}"{b_attr}>'
        f'<a:solidFill><a:srgbClr val="{color_hex}"/></a:solidFill>'
        f'<a:latin typeface="{font_ref}"/>'
        f'<a:ea typeface="{ea_ref}"/>'
        f'</a:defRPr></a:lvl1pPr></a:lstStyle>'
    ) if not bullet else "<a:lstStyle/>"

    return (
        f'<p:sp>'
        f'<p:nvSpPr>'
        f'<p:cNvPr id="{shape_id}" name="{escape(name)}"/>'
        f'<p:cNvSpPr><a:spLocks noGrp="1"/></p:cNvSpPr>'
        f'<p:nvPr>{ph_tag}</p:nvPr>'
        f'</p:nvSpPr>'
        f'<p:spPr>'
        f'<a:xfrm><a:off x="{EMU(x)}" y="{EMU(y)}"/><a:ext cx="{EMU(w)}" cy="{EMU(h)}"/></a:xfrm>'
        f'<a:prstGeom prst="rect"><a:avLst/></a:prstGeom>'
        f'</p:spPr>'
        f'<p:txBody>'
        f'<a:bodyPr lIns="0" tIns="0" rIns="0" bIns="0" anchor="{anchor}">{fit_xml}</a:bodyPr>'
        f'{lvl_xml}'
        f'<a:p><a:pPr algn="{align}">{bu_xml}</a:pPr>{run_xml}</a:p>'
        f'</p:txBody>'
        f'</p:sp>'
    )


def footer_shapes(accent_hex=None, start_id=90):
    """Bottom identity zone (left) + muted navigation zone (right) across numbered layouts."""
    ftr_clr = accent_hex or COLORS["muted"]
    ftr = sp_xml(
        start_id, "Footer", 48, 506, 420, 18,
        {"type": "ftr", "sz": "quarter", "idx": "10"},
        "", 12, ftr_clr, align="l", anchor="ctr",
    )
    num = sp_xml(
        start_id + 1, "Slide Number", 492, 506, 420, 18,
        {"type": "sldNum", "sz": "quarter", "idx": "11"},
        "‹#›", 12, COLORS["muted"], align="r", anchor="ctr", is_field="slidenum",
    )
    return ftr + num


def wrap_layout(name, layout_type, shapes_xml, show_master_sp=True):
    ms = "" if show_master_sp else ' showMasterSp="0"'
    return (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        f'<p:sldLayout xmlns:a="{A_NS}" xmlns:r="{R_NS}" xmlns:p="{P_NS}" type="{layout_type}" preserve="1"{ms}>'
        f'<p:cSld name="{escape(name)}">'
        f'<p:bg><p:bgPr><a:solidFill><a:srgbClr val="{COLORS["paper"]}"/></a:solidFill><a:effectLst/></p:bgPr></p:bg>'
        f'<p:spTree>'
        f'<p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr>'
        f'<p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/>'
        f'<a:chOff x="0" y="0"/><a:chExt cx="0" cy="0"/></a:xfrm></p:grpSpPr>'
        f'{shapes_xml}'
        f'</p:spTree>'
        f'</p:cSld>'
        f'<p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr>'
        f'</p:sldLayout>'
    )


def build_layouts(accent_hex, logo_reserve=120.0):
    title_clr = COLORS["ink"]
    x0, w = 48, 864
    title_w = w - logo_reserve
    col_gap = 28
    col_w = (w - col_gap) / 2

    title_bar = lambda: sp_xml(
        2, "Title", x0, 26, title_w, 42,
        {"type": "title"}, "Slide title",
        26, title_clr, bold=True, align="l", anchor="b",
        font_ref="+mj-lt", ea_ref="+mj-ea", shrink=True,
    )

    layouts = [
        (
            "Title", "title", False,
            sp_xml(2, "Title", x0 + 48, 150, w - 96, 84, {"type": "ctrTitle"}, "Presentation Title",
                   36, title_clr, bold=True, align="ctr", anchor="b", font_ref="+mj-lt", ea_ref="+mj-ea", shrink=True)
            + sp_xml(3, "Subtitle", x0 + 64, 246, w - 128, 36, {"type": "subTitle", "idx": "1"}, "",
                     20, COLORS["secondary"], align="ctr", anchor="t")
            + sp_xml(4, "Metadata", x0 + 64, 314, w - 128, 108, {"type": "body", "idx": "2"}, "Author Name\nInstitution · Date",
                     17, COLORS["secondary"], align="ctr", anchor="t"),
        ),
        (
            "Title Split", "title", False,
            sp_xml(2, "Title", x0, 126, 420, 110, {"type": "title"}, "Presentation Title",
                   34, title_clr, bold=True, align="l", anchor="b", font_ref="+mj-lt", ea_ref="+mj-ea", shrink=True)
            + sp_xml(3, "Metadata", x0, 258, 420, 150, {"type": "body", "idx": "1"}, "Author Name\nInstitution\nDate",
                     17, COLORS["secondary"], align="l", anchor="t")
            + sp_xml(4, "Picture", x0 + 452, 72, 412, 396, {"type": "pic", "idx": "2"}, "Insert figure or photograph",
                     14, COLORS["muted"], align="ctr", anchor="ctr"),
        ),
        (
            "Section", "secHead", True,
            sp_xml(2, "Section Number", x0, 198, w, 28, {"type": "body", "idx": "1"}, "01",
                   16, COLORS["muted"], bold=True, align="l", anchor="b")
            + sp_xml(3, "Section Title", x0, 232, w, 68, {"type": "title"}, "Section Title",
                     34, title_clr, bold=True, align="l", anchor="t", font_ref="+mj-lt", ea_ref="+mj-ea", shrink=True)
            + footer_shapes(accent_hex),
        ),
        (
            "Content", "obj", True,
            title_bar()
            + sp_xml(3, "Content", x0, 86, w, 404, {"idx": "1"}, "Click to add text, figure, table, or chart",
                     18, COLORS["ink"], align="l", anchor="t", bullet=True)
            + footer_shapes(accent_hex),
        ),
        (
            "Content with Subtitle", "obj", True,
            title_bar()
            + sp_xml(3, "Subtitle", x0, 74, w, 40, {"type": "body", "idx": "1"}, "Optional concise takeaway sentence",
                     17, COLORS["secondary"], align="l", anchor="t")
            + sp_xml(4, "Content", x0, 126, w, 364, {"idx": "2"}, "Click to add text, figure, table, or chart",
                     18, COLORS["ink"], align="l", anchor="t", bullet=True)
            + footer_shapes(accent_hex),
        ),
        (
            "Two Columns", "twoObj", True,
            title_bar()
            + sp_xml(3, "Left Column", x0, 86, col_w, 404, {"idx": "1"}, "Left column",
                     18, COLORS["ink"], align="l", anchor="t", bullet=True)
            + sp_xml(4, "Right Column", x0 + col_w + col_gap, 86, col_w, 404, {"idx": "2"}, "Right column",
                     18, COLORS["ink"], align="l", anchor="t", bullet=True)
            + footer_shapes(accent_hex),
        ),
        (
            "Title Only", "titleOnly", True,
            title_bar()
            + footer_shapes(accent_hex),
        ),
        (
            "Blank", "blank", False,
            "",
        ),
    ]
    return [(name, wrap_layout(name, ltype, xml, show_ms)) for name, ltype, show_ms, xml in layouts]


def build_tx_styles(accent_hex=None):
    title_clr = COLORS["ink"]
    levels = [
        (1, 1800, 180000, -180000, "•", 600),
        (2, 1600, 410000, -180000, "–", 400),
        (3, 1500, 640000, -180000, "·", 300),
        (4, 1400, 870000, -180000, "·", 200),
    ]
    body_lvls = []
    for lvl, sz, mar, ind, ch, spc in levels:
        body_lvls.append(
            f'<a:lvl{lvl}pPr marL="{mar}" indent="{ind}" algn="l" defTabSz="457200">'
            f'<a:lnSpc><a:spcPct val="120000"/></a:lnSpc>'
            f'<a:spcAft><a:spcPts val="{spc}"/></a:spcAft>'
            f'<a:buClr><a:srgbClr val="{COLORS["muted"]}"/></a:buClr>'
            f'<a:buChar char="{ch}"/>'
            f'<a:defRPr sz="{sz}" kern="1200">'
            f'<a:solidFill><a:srgbClr val="{COLORS["ink"]}"/></a:solidFill>'
            f'<a:latin typeface="+mn-lt"/><a:ea typeface="+mn-ea"/><a:cs typeface="+mn-cs"/>'
            f'</a:defRPr></a:lvl{lvl}pPr>'
        )
    return (
        "<p:txStyles>"
        "<p:titleStyle>"
        '<a:lvl1pPr algn="l">'
        '<a:buNone/>'
        '<a:defRPr sz="2600" b="1" kern="1200">'
        f'<a:solidFill><a:srgbClr val="{title_clr}"/></a:solidFill>'
        '<a:latin typeface="+mj-lt"/><a:ea typeface="+mj-ea"/><a:cs typeface="+mj-cs"/>'
        "</a:defRPr></a:lvl1pPr>"
        "</p:titleStyle>"
        "<p:bodyStyle>" + "".join(body_lvls) + "</p:bodyStyle>"
        "<p:otherStyle>"
        '<a:defPPr><a:defRPr lang="en-US"/></a:defPPr>'
        '<a:lvl1pPr algn="l"><a:buNone/><a:defRPr sz="1600">'
        f'<a:solidFill><a:srgbClr val="{COLORS["ink"]}"/></a:solidFill>'
        '<a:latin typeface="+mn-lt"/><a:ea typeface="+mn-ea"/>'
        "</a:defRPr></a:lvl1pPr>"
        "</p:otherStyle>"
        "</p:txStyles>"
    )


def patch_theme(xml, style, accent_hex):
    f = FONTS[style]
    theme_name = f"sci-propos {'Serif' if style == 'serif' else 'Sans'}"
    a1 = accent_hex or COLORS["ink"]
    hlink = accent_hex or COLORS["chart_blue"]
    scheme = (
        f'<a:clrScheme name="{theme_name}">'
        f'<a:dk1><a:srgbClr val="{COLORS["ink"]}"/></a:dk1>'
        f'<a:lt1><a:srgbClr val="{COLORS["paper"]}"/></a:lt1>'
        f'<a:dk2><a:srgbClr val="{COLORS["secondary"]}"/></a:dk2>'
        f'<a:lt2><a:srgbClr val="{COLORS["surface"]}"/></a:lt2>'
        f'<a:accent1><a:srgbClr val="{a1}"/></a:accent1>'
        f'<a:accent2><a:srgbClr val="{COLORS["subtle"]}"/></a:accent2>'
        f'<a:accent3><a:srgbClr val="{COLORS["chart_blue"]}"/></a:accent3>'
        f'<a:accent4><a:srgbClr val="{COLORS["chart_red"]}"/></a:accent4>'
        f'<a:accent5><a:srgbClr val="{COLORS["chart_bronze"]}"/></a:accent5>'
        f'<a:accent6><a:srgbClr val="{COLORS["chart_cyan"]}"/></a:accent6>'
        f'<a:hlink><a:srgbClr val="{hlink}"/></a:hlink>'
        f'<a:folHlink><a:srgbClr val="{COLORS["muted"]}"/></a:folHlink>'
        f'</a:clrScheme>'
    )
    xml = re.sub(r"<a:clrScheme\b[^>]*>.*?</a:clrScheme>", scheme, xml, flags=re.S)
    font_scheme = (
        f'<a:fontScheme name="{theme_name}">'
        f'<a:majorFont><a:latin typeface="{f["latin"]}"/><a:ea typeface="{f["ea"]}"/><a:cs typeface=""/></a:majorFont>'
        f'<a:minorFont><a:latin typeface="{f["latin"]}"/><a:ea typeface="{f["ea"]}"/><a:cs typeface=""/></a:minorFont>'
        f'</a:fontScheme>'
    )
    xml = re.sub(r"<a:fontScheme\b[^>]*>.*?</a:fontScheme>", font_scheme, xml, flags=re.S)
    xml = re.sub(r'(<a:theme\b[^>]*name=")[^"]*"', rf'\g<1>{theme_name}"', xml, count=1)
    return xml


def build_starter_slide_xml():
    """Minimal blank starter slide on layout 1 (Title) with live clickable placeholders."""
    def ph_sp(sid, name, ph_attrs):
        attrs = " ".join(f'{k}="{v}"' for k, v in ph_attrs.items())
        return (
            f'<p:sp>'
            f'<p:nvSpPr>'
            f'<p:cNvPr id="{sid}" name="{escape(name)}"/>'
            f'<p:cNvSpPr><a:spLocks noGrp="1"/></p:cNvSpPr>'
            f'<p:nvPr><p:ph {attrs}/></p:nvPr>'
            f'</p:nvSpPr>'
            f'<p:spPr/>'
            f'<p:txBody><a:bodyPr/><a:lstStyle/><a:p><a:endParaRPr lang="en-US"/></a:p></p:txBody>'
            f'</p:sp>'
        )

    shapes = (
        ph_sp(2, "Title", {"type": "ctrTitle"})
        + ph_sp(3, "Subtitle", {"type": "subTitle", "idx": "1"})
        + ph_sp(4, "Metadata", {"type": "body", "idx": "2"})
    )
    return (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        f'<p:sld xmlns:a="{A_NS}" xmlns:r="{R_NS}" xmlns:p="{P_NS}">'
        '<p:cSld><p:spTree>'
        '<p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr>'
        '<p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/>'
        '<a:chOff x="0" y="0"/><a:chExt cx="0" cy="0"/></a:xfrm></p:grpSpPr>'
        f'{shapes}'
        '</p:spTree></p:cSld>'
        '<p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr>'
        '</p:sld>'
    )


def build_template(out_path, style="sans", accent=None, logo_reserve=120.0, starter_slide=True):
    accent_hex = normalize_hex(accent)
    if logo_reserve < 0 or logo_reserve > 360:
        raise ValueError(f"logo_reserve must be between 0 and 360 pt, got {logo_reserve!r}")
    prs = Presentation()
    prs.slide_width = Pt(SLIDE_W_PT)
    prs.slide_height = Pt(SLIDE_H_PT)
    if starter_slide:
        prs.slides.add_slide(prs.slide_layouts[0])

    tmp = tempfile.mkdtemp()
    raw = os.path.join(tmp, "raw.pptx")
    prs.save(raw)

    work = os.path.join(tmp, "unpacked")
    with zipfile.ZipFile(raw, "r") as z:
        z.extractall(work)

    layouts = build_layouts(accent_hex, logo_reserve=logo_reserve)
    n_layouts = len(layouts)

    # Remove all old slideLayout files & rels, write our clean 8 layouts
    layouts_dir = os.path.join(work, "ppt", "slideLayouts")
    layouts_rels_dir = os.path.join(layouts_dir, "_rels")
    for fname in os.listdir(layouts_dir):
        fpath = os.path.join(layouts_dir, fname)
        if os.path.isfile(fpath):
            os.remove(fpath)
    for fname in os.listdir(layouts_rels_dir):
        os.remove(os.path.join(layouts_rels_dir, fname))

    layout_rel_xml = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideMaster" '
        'Target="../slideMasters/slideMaster1.xml"/>'
        '</Relationships>'
    )
    for idx, (_, xml) in enumerate(layouts, start=1):
        with open(os.path.join(layouts_dir, f"slideLayout{idx}.xml"), "w", encoding="utf-8") as f:
            f.write(xml)
        with open(os.path.join(layouts_rels_dir, f"slideLayout{idx}.xml.rels"), "w", encoding="utf-8") as f:
            f.write(layout_rel_xml)

    # Patch slideMaster1.xml: clean spTree (no decorative chrome, no [Logo] box), txStyles, sldLayoutIdLst
    master_path = os.path.join(work, "ppt", "slideMasters", "slideMaster1.xml")
    master_xml = open(master_path, encoding="utf-8").read()
    theme_name = f"sci-propos {'Serif' if style == 'serif' else 'Sans'}"
    master_xml = re.sub(r"<p:cSld[^>]*>", f'<p:cSld name="{theme_name}">', master_xml, count=1)
    clean_bg = f'<p:bg><p:bgPr><a:solidFill><a:srgbClr val="{COLORS["paper"]}"/></a:solidFill><a:effectLst/></p:bgPr></p:bg>'
    master_xml = re.sub(r"<p:bg>.*?</p:bg>", clean_bg, master_xml, flags=re.S)
    clean_tree = (
        '<p:spTree>'
        '<p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr>'
        '<p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/>'
        '<a:chOff x="0" y="0"/><a:chExt cx="0" cy="0"/></a:xfrm></p:grpSpPr>'
        '</p:spTree>'
    )
    master_xml = re.sub(r"<p:spTree>.*?</p:spTree>", clean_tree, master_xml, flags=re.S)
    layout_id_entries = "".join(
        f'<p:sldLayoutId id="{2147483649 + i}" r:id="rId{i + 1}"/>'
        for i in range(n_layouts)
    )
    master_xml = re.sub(
        r"<p:sldLayoutIdLst>.*?</p:sldLayoutIdLst>",
        f"<p:sldLayoutIdLst>{layout_id_entries}</p:sldLayoutIdLst>",
        master_xml,
        flags=re.S,
    )
    master_xml = re.sub(r"<p:txStyles>.*?</p:txStyles>", build_tx_styles(accent_hex), master_xml, flags=re.S)
    open(master_path, "w", encoding="utf-8").write(master_xml)

    # Patch slideMaster1.xml.rels
    master_rels_path = os.path.join(work, "ppt", "slideMasters", "_rels", "slideMaster1.xml.rels")
    rels = [
        f'<Relationship Id="rId{i + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideLayout" Target="../slideLayouts/slideLayout{i + 1}.xml"/>'
        for i in range(n_layouts)
    ]
    rels.append(
        f'<Relationship Id="rId{n_layouts + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/theme" Target="../theme/theme1.xml"/>'
    )
    open(master_rels_path, "w", encoding="utf-8").write(
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        + "".join(rels)
        + "</Relationships>"
    )

    # Patch theme1.xml (read before opening for write!)
    theme_path = os.path.join(work, "ppt", "theme", "theme1.xml")
    with open(theme_path, encoding="utf-8") as f:
        theme_xml = f.read()
    with open(theme_path, "w", encoding="utf-8") as f:
        f.write(patch_theme(theme_xml, style, accent_hex))

    # Clean starter slide1.xml if present
    slide1_path = os.path.join(work, "ppt", "slides", "slide1.xml")
    if starter_slide and os.path.exists(slide1_path):
        open(slide1_path, "w", encoding="utf-8").write(build_starter_slide_xml())

    # Patch [Content_Types].xml: remove obsolete slideLayout9+ overrides and convert to .potx
    ct_path = os.path.join(work, "[Content_Types].xml")
    ct = open(ct_path, encoding="utf-8").read()
    ct = re.sub(r'<Override PartName="/ppt/slideLayouts/slideLayout\d+\.xml"[^/]*/>', "", ct)
    layout_overrides = "".join(
        f'<Override PartName="/ppt/slideLayouts/slideLayout{i}.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideLayout+xml"/>'
        for i in range(1, n_layouts + 1)
    )
    ct = ct.replace("</Types>", layout_overrides + "</Types>")
    if out_path.endswith(".potx"):
        ct = ct.replace(
            "application/vnd.openxmlformats-officedocument.presentationml.presentation.main+xml",
            "application/vnd.openxmlformats-officedocument.presentationml.template.main+xml",
        )
    open(ct_path, "w", encoding="utf-8").write(ct)

    os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)
    if os.path.exists(out_path):
        os.remove(out_path)
    with zipfile.ZipFile(out_path, "w", zipfile.ZIP_DEFLATED) as zout:
        for root_dir, _, files in os.walk(work):
            for fname in sorted(files):
                full = os.path.join(root_dir, fname)
                arc = os.path.relpath(full, work)
                zout.write(full, arc)
    shutil.rmtree(tmp)
    print(f"wrote {out_path} ({n_layouts} layouts, style={style}, accent={accent_hex or 'none'}, logo_reserve={logo_reserve:g}pt)")


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("out", help="Output .potx or .pptx path")
    ap.add_argument("--style", default="sans", choices=["sans", "serif"])
    ap.add_argument("--accent", default=None, help="Optional institutional hex color for theme accent1 and left identity footer, e.g. 00561F")
    ap.add_argument("--logo-reserve", type=float, default=120.0, help="Right-side clearance (pt) on content slide titles for a top-right running logo (default: 120; 0 for full width)")
    args = ap.parse_args()
    build_template(args.out, style=args.style, accent=args.accent, logo_reserve=args.logo_reserve)


if __name__ == "__main__":
    main()
