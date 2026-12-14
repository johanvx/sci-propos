"""Validate generated sci-propos PowerPoint templates (.potx) and decks (.pptx).

Uses only the Python standard library:
  python3 powerpoint/source/validate.py powerpoint/presentation-sans.potx powerpoint/presentation-serif.potx
"""

import argparse
import re
import xml.etree.ElementTree as ET
from pathlib import Path
from zipfile import ZipFile

P = {
    "p": "http://schemas.openxmlformats.org/presentationml/2006/main",
    "a": "http://schemas.openxmlformats.org/drawingml/2006/main",
}

EXPECTED_LAYOUTS = {
    "Title",
    "Title Split",
    "Section",
    "Content",
    "Content with Subtitle",
    "Two Columns",
    "Title Only",
    "Blank",
}


def placeholders(root):
    for shape in root.findall(".//p:sp", P):
        ph = shape.find(".//p:ph", P)
        if ph is not None:
            yield shape, ph


def rect(shape):
    off = shape.find("p:spPr/a:xfrm/a:off", P)
    ext = shape.find("p:spPr/a:xfrm/a:ext", P)
    if off is None or ext is None:
        return None
    x, y = int(off.get("x")), int(off.get("y"))
    return x, y, x + int(ext.get("cx")), y + int(ext.get("cy"))


def validate(path: Path):
    errors = []
    with ZipFile(path) as z:
        names = set(z.namelist())
        for name in sorted(names):
            if name.endswith(".xml") or name.endswith(".rels"):
                try:
                    ET.fromstring(z.read(name))
                except ET.ParseError as exc:
                    errors.append(f"{name}: invalid XML ({exc})")
        ct = z.read("[Content_Types].xml").decode("utf-8")
        if path.suffix == ".potx" and "presentationml.template.main+xml" not in ct:
            errors.append("missing .potx template main content type")

        layouts = {}
        for name in sorted(names):
            if re.fullmatch(r"ppt/slideLayouts/slideLayout\d+\.xml", name):
                root = ET.fromstring(z.read(name))
                lname = root.find("p:cSld", P).get("name")
                layouts[name] = (lname, root)

        # Ensure master has no placeholder [Logo] boxes or chrome clutter
        master = ET.fromstring(z.read("ppt/slideMasters/slideMaster1.xml"))
        if master.findall(".//p:spTree/p:sp", P):
            errors.append("slide master contains unexpected static shapes")

        is_deck_template = path.name.startswith("presentation-")
        if is_deck_template:
            found_names = {lname for lname, _ in layouts.values()}
            if found_names != EXPECTED_LAYOUTS:
                errors.append(f"layout set mismatch: got {sorted(found_names)}")

            num_positions = set()
            for _, (lname, root) in layouts.items():
                for shape, ph in placeholders(root):
                    if ph.get("type") == "sldNum":
                        r = rect(shape)
                        num_positions.add(r)
            if len(num_positions) != 1:
                errors.append(f"inconsistent slide-number positions across layouts: {num_positions}")

        slides = [n for n in sorted(names) if re.fullmatch(r"ppt/slides/slide\d+\.xml", n)]
        if not slides:
            errors.append("contains zero slides")
        if is_deck_template and len(slides) != 1:
            errors.append(f"starter template should have 1 clean title slide, found {len(slides)}")

    if errors:
        raise AssertionError(f"{path}:\n  - " + "\n  - ".join(errors))
    print(f"PASS {path}: {len(slides)} slide(s), {len(layouts)} layout(s)")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("files", nargs="+", type=Path)
    args = ap.parse_args()
    for p in args.files:
        validate(p)
