"""Validate slide-to-layout correspondence and geometry in generated decks.

Run with the Python standard library only:
  uv run --no-project python validate.py ../presentation-sans.potx ../presentation-serif.potx

This check catches defects that visual review can miss. It does not replace an
application render or font-overflow review.
"""
import argparse
import re
import xml.etree.ElementTree as ET
from pathlib import Path
from zipfile import ZipFile

P = {
    'p': 'http://schemas.openxmlformats.org/presentationml/2006/main',
    'a': 'http://schemas.openxmlformats.org/drawingml/2006/main',
}
F = 960 / 841.89
EMU = lambda pt: pt * F * 12700


def placeholders(root):
    for shape in root.findall('.//p:sp', P):
        ph = shape.find('.//p:ph', P)
        if ph is not None:
            yield shape, ph


def rectangle(shape):
    off = shape.find('p:spPr/a:xfrm/a:off', P)
    ext = shape.find('p:spPr/a:xfrm/a:ext', P)
    if off is None or ext is None:
        return None
    x, y = int(off.get('x')), int(off.get('y'))
    return x, y, x + int(ext.get('cx')), y + int(ext.get('cy'))


def shape_name(shape):
    node = shape.find('p:nvSpPr/p:cNvPr', P)
    return node.get('name', '') if node is not None else ''


def validate(path):
    errors = []
    with ZipFile(path) as z:
        names = set(z.namelist())
        def read(name):
            return z.read(name)

        layouts = {}
        for name in names:
            if re.fullmatch(r'ppt/slideLayouts/slideLayout\d+\.xml', name):
                root = ET.fromstring(read(name))
                layouts[name] = (root.find('p:cSld', P).get('name'), root)

        layout_xml = b'\n'.join(read(name) for name in layouts)
        if b'Source / credit line' in layout_xml:
            errors.append('a layout retains the detached credit prompt')
        if '2 Section ·'.encode() in layout_xml:
            errors.append('a layout retains the old footer dot')

        number_positions = set()
        for name, (kind, root) in layouts.items():
            locator = None
            number = None
            for shape, ph in placeholders(root):
                rect = rectangle(shape)
                if ph.get('type') == 'sldNum':
                    number = rect
                    number_positions.add(rect[:2] if rect else None)
                elif ph.get('type') == 'ftr':
                    locator = rect
            if locator and number:
                gap = number[0] - locator[2]
                if abs(gap - EMU(23)) > 2000:
                    errors.append(f'{kind}: locator-number gap is {gap / EMU(1):.2f} pt, not 23 pt')
        if len(number_positions) > 1:
            errors.append(f'numbered layouts use different slide-number positions: {number_positions}')

        master = ET.fromstring(read('ppt/slideMasters/slideMaster1.xml'))
        if not any('Header logo' in shape_name(shape) for shape in master.findall('.//p:sp', P)):
            errors.append('the master lacks its independent header logo')

        for name, (kind, root) in layouts.items():
            if kind not in ('Title', 'Title with Image'):
                continue
            logos = [rectangle(shape) for shape in root.findall('.//p:sp', P) if shape_name(shape).startswith('Title logo')]
            title = next((rectangle(shape) for shape, ph in placeholders(root) if ph.get('type') == 'title'), None)
            if not logos:
                errors.append(f'{kind}: no independent title logo')
            elif title and max(box[3] for box in logos) > title[1]:
                errors.append(f'{kind}: a title logo overlaps the title box')

        slide_count = 0
        for name in sorted(names):
            match = re.fullmatch(r'ppt/slides/(slide\d+)\.xml', name)
            if not match:
                continue
            slide_count += 1
            rels_name = f'ppt/slides/_rels/{match.group(1)}.xml.rels'
            rels = read(rels_name).decode()
            target = re.search(r'Target="\.\./slideLayouts/(slideLayout\d+\.xml)"', rels)
            if not target:
                errors.append(f'{name}: no layout relationship')
                continue
            layout_name = f'ppt/slideLayouts/{target.group(1)}'
            kind, layout = layouts[layout_name]
            layout_ph = {ph.get('idx'): ph.get('type', 'body') for _, ph in placeholders(layout)}
            root = ET.fromstring(read(name))
            for shape, ph in placeholders(root):
                idx, actual = ph.get('idx'), ph.get('type', 'body')
                expected = layout_ph.get(idx)
                if expected is None:
                    if actual != 'sldNum':
                        errors.append(f'{name}: {kind} has no placeholder idx {idx} ({actual})')
                elif actual != expected:
                    errors.append(f'{name}: idx {idx} is {actual}, but {kind} declares {expected}')
            if kind in ('Title', 'Title with Image'):
                logos = [rectangle(shape) for shape in layout.findall('.//p:sp', P) if shape_name(shape).startswith('Title logo')]
                title = next((rectangle(shape) for shape, ph in placeholders(root) if ph.get('type') == 'title'), None)
                if logos and title and max(box[3] for box in logos) > title[1]:
                    errors.append(f'{name}: a title logo overlaps the existing title box')
            footer_y = min((rectangle(shape)[1] for shape, ph in placeholders(root)
                            if ph.get('type') == 'ftr' and rectangle(shape)), default=EMU(446))
            for shape in root.findall('.//p:sp', P):
                if re.fullmatch(r'Footnote \d+', shape_name(shape)):
                    box = rectangle(shape)
                    if box and box[3] > footer_y - EMU(5) + 2000:  # allow coordinate rounding
                        errors.append(f'{name}: {shape_name(shape)} reaches the footer')
            if path.name == 'talk.pptx' and name == 'ppt/slides/slide8.xml':
                text = ''.join(root.itertext())
                if 'formazin standards[1] up to 1000 NTU' not in text:
                    errors.append('slide 8: the ISO marker is not attached to formazin standards')

        if path.name.startswith('presentation-') and 'Title and Content with Footnotes' not in {kind for kind, _ in layouts.values()}:
            errors.append('the dedicated footnotes layout is missing')
        if 'grid' in path.name or 'vertical' in path.name:
            title_layout = next(root for kind, root in layouts.values() if kind == 'Title')
            count = sum(shape_name(shape).startswith('Title logo') for shape in title_layout.findall('.//p:sp', P))
            if count != 3:
                errors.append(f'multi-logo build has {count} title logos instead of 3')

    if slide_count == 0:
        errors.append('no slides')
    if errors:
        raise AssertionError(f'{path}:\n  - ' + '\n  - '.join(errors))
    print(f'PASS {path}: {slide_count} slides, {len(layouts)} layouts, placeholder and geometry checks')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('decks', nargs='+', type=Path)
    args = parser.parse_args()
    for deck in args.decks:
        validate(deck)
