"""Build minimalist Swiss-grid PowerPoint poster templates (.potx) in pure Python.

Sizes:
  - a0     : 841 x 1189 mm portrait (2 columns)
  - 48x36  : 48 x 36 in landscape (3 columns)
  - 16:9   : 48 x 27 in e-poster (4 columns)

Usage:
  uv run --with python-pptx python make_poster.py a0 ../posters/poster-a0-sans.potx
  uv run --with python-pptx python make_poster.py 48x36 --style serif ../posters/poster-48x36-serif.potx
  uv run --with python-pptx python make_poster.py 16:9 --accent 00561F ../posters/poster-16x9-accent.potx
"""

import argparse
import math
import os
import shutil
import tempfile
import zipfile

from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.text import MSO_ANCHOR, PP_ALIGN
from pptx.util import Inches, Pt

from make_template import COLORS, FONTS, normalize_hex, patch_theme

SIZES = {
    "a0": (841 / 25.4, 1189 / 25.4, 2),
    "48x36": (48.0, 36.0, 3),
    "16:9": (48.0, 27.0, 4),
}


def rgb(hex_str):
    return RGBColor(int(hex_str[0:2], 16), int(hex_str[2:4], 16), int(hex_str[4:6], 16))


def add_textbox(slide, x, y, w, h, text, font, size_pt, color_hex, bold=False, align=PP_ALIGN.LEFT, anchor=MSO_ANCHOR.TOP):
    box = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = box.text_frame
    tf.word_wrap = True
    tf.vertical_anchor = anchor
    tf.margin_left = tf.margin_right = tf.margin_top = tf.margin_bottom = 0
    lines = text.split("\n")
    for idx, line in enumerate(lines):
        p = tf.paragraphs[0] if idx == 0 else tf.add_paragraph()
        p.alignment = align
        run = p.add_run()
        run.text = line
        run.font.name = font
        run.font.size = Pt(size_pt)
        run.font.bold = bold or (len(lines) > 1 and idx == 0)
        run.font.color.rgb = rgb(COLORS["ink"] if (len(lines) > 1 and idx == 0) else color_hex)
    return box


def add_rect(slide, x, y, w, h, fill_hex, border_hex=None, border_pt=0.8):
    sh = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(x), Inches(y), Inches(w), Inches(h))
    sh.fill.solid()
    sh.fill.fore_color.rgb = rgb(fill_hex)
    if border_hex:
        sh.line.color.rgb = rgb(border_hex)
        sh.line.width = Pt(border_pt)
    else:
        sh.line.fill.background()
    sh.shadow.inherit = False
    return sh


def build_poster(size_key, out_path, style="sans", accent=None):
    w_in, h_in, ncols = SIZES[size_key]
    accent_hex = normalize_hex(accent)
    head_clr = accent_hex or COLORS["ink"]
    font = FONTS[style]["latin"]

    scale = math.sqrt((w_in * 25.4 * h_in * 25.4) / (841 * 1189))
    z_title = round(78 * scale)
    z_auth = round(34 * scale)
    z_aff = round(27 * scale)
    z_head = round(40 * scale)
    z_body = round(28 * scale)
    z_cap = round(23 * scale)
    z_small = round(20 * scale)

    m = (38 * scale) / 25.4
    g = (28 * scale) / 25.4
    content_w = w_in - 2 * m

    prs = Presentation()
    prs.slide_width = Inches(w_in)
    prs.slide_height = Inches(h_in)
    blank = prs.slide_layouts[6]
    slide = prs.slides.add_slide(blank)

    # Clean white background
    bg = slide.background.fill
    bg.solid()
    bg.fore_color.rgb = rgb(COLORS["paper"])

    # Header band
    title_h = (z_title * 1.15 * 2) / 72.0
    y = m
    add_textbox(slide, m, y, content_w, title_h, "Poster Title", font, z_title, COLORS["ink"], bold=True)
    y += title_h + (z_title * 0.25) / 72.0
    auth_h = (z_auth * 1.3) / 72.0
    add_textbox(slide, m, y, content_w, auth_h, "First Author¹, Second Author²", font, z_auth, COLORS["ink"], bold=True)
    y += auth_h + (z_aff * 0.2) / 72.0
    aff_h = (z_aff * 1.35) / 72.0
    add_textbox(slide, m, y, content_w, aff_h, "¹Department, Institution · ²Laboratory, City", font, z_aff, COLORS["secondary"])
    y += aff_h + g * 0.65

    # Thin structural header rule
    rule_h = max(0.015, (1.2 * scale) / 72.0)
    add_rect(slide, m, y, content_w, rule_h, COLORS["rule"])
    y += g * 0.85

    # Bottom band reserved height
    foot_h = (z_small * 4.5) / 72.0
    foot_top = h_in - m - foot_h
    add_rect(slide, m, foot_top - g * 0.45, content_w, rule_h, COLORS["rule"])
    add_textbox(slide, m, foot_top, content_w * 0.45, foot_h,
                "Contact\nFirst Author · author@institution.edu", font, z_small, COLORS["secondary"])
    add_textbox(slide, m + content_w * 0.48, foot_top, content_w * 0.52, foot_h,
                "References\n[1] Author et al., Journal 48, 112–128 (2026).", font, z_small, COLORS["secondary"])

    # Clean column grid
    col_w = (content_w - (ncols - 1) * g) / ncols
    col_h = foot_top - g * 1.0 - y
    titles = ["1. Motivation", "2. Method", "3. Key Results", "4. Conclusions"]

    for c in range(ncols):
        cx = m + c * (col_w + g)
        if ncols == 2:
            secs = [titles[c * 2], titles[c * 2 + 1]]
        elif ncols == 3:
            secs = [titles[0], titles[1]] if c == 0 else ([titles[2]] if c == 1 else [titles[3]])
        else:
            secs = [titles[c]]

        sec_h = (col_h - g * (len(secs) - 1)) / len(secs)
        sy = y
        for stitle in secs:
            hh = (z_head * 1.35) / 72.0
            add_textbox(slide, cx, sy, col_w, hh, stitle, font, z_head, head_clr, bold=True)
            by = sy + hh + (z_body * 0.4) / 72.0
            bh = (z_body * 3.0) / 72.0
            add_textbox(slide, cx, by, col_w, bh, "Concise text or key equations.", font, z_body, COLORS["ink"])
            fig_y = by + bh + (z_body * 0.5) / 72.0
            fig_h = max(1.0, sy + sec_h - fig_y - (z_cap * 1.8) / 72.0)
            if fig_h >= 2.0:
                box = add_rect(slide, cx, fig_y, col_w, fig_h, COLORS["surface"], border_hex=COLORS["rule"], border_pt=1.0 * scale)
                tf = box.text_frame
                tf.vertical_anchor = MSO_ANCHOR.MIDDLE
                p = tf.paragraphs[0]
                p.alignment = PP_ALIGN.CENTER
                r = p.add_run()
                r.text = "Figure or Table"
                r.font.name = font
                r.font.size = Pt(z_cap)
                r.font.color.rgb = rgb(COLORS["muted"])
            sy += sec_h + g

    tmp = tempfile.mkdtemp()
    raw = os.path.join(tmp, "raw.pptx")
    prs.save(raw)

    os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)
    with zipfile.ZipFile(raw, "r") as zin, zipfile.ZipFile(out_path, "w", zipfile.ZIP_DEFLATED) as zout:
        import re
        clean_tree = (
            '<p:spTree>'
            '<p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr>'
            '<p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/>'
            '<a:chOff x="0" y="0"/><a:chExt cx="0" cy="0"/></a:xfrm></p:grpSpPr>'
            '</p:spTree>'
        )
        for item in zin.infolist():
            data = zin.read(item.filename)
            if item.filename == "ppt/theme/theme1.xml":
                data = patch_theme(data.decode("utf-8"), style, accent_hex).encode("utf-8")
            elif item.filename == "ppt/slideMasters/slideMaster1.xml":
                s = data.decode("utf-8")
                s = re.sub(r"<p:spTree>.*?</p:spTree>", clean_tree, s, flags=re.S)
                data = s.encode("utf-8")
            elif item.filename == "[Content_Types].xml" and out_path.endswith(".potx"):
                data = data.replace(
                    b"application/vnd.openxmlformats-officedocument.presentationml.presentation.main+xml",
                    b"application/vnd.openxmlformats-officedocument.presentationml.template.main+xml",
                )
            zout.writestr(item, data)
    shutil.rmtree(tmp)
    print(f"wrote {out_path} ({size_key}, {ncols} cols, style={style}, accent={accent_hex or 'none'})")


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("size", choices=list(SIZES.keys()))
    ap.add_argument("out", help="Output .potx or .pptx path")
    ap.add_argument("--style", default="sans", choices=["sans", "serif"])
    ap.add_argument("--accent", default=None, help="Optional institutional hex color, e.g. 00561F")
    args = ap.parse_args()
    build_poster(args.size, args.out, style=args.style, accent=args.accent)


if __name__ == "__main__":
    main()
