"""Build a private, offline visual catalogue. Never modifies the source asset pack."""
from pathlib import Path
from collections import Counter
import argparse
import csv
import hashlib
import json
import re
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]


def directory_index(records):
    folders = {}
    for item in records:
        parts = item['folder'].split('/') if item['folder'] else []
        for depth in range(len(parts) + 1):
            key = '/'.join(parts[:depth])
            folder = folders.setdefault(key, dict(path=key, name=parts[depth-1] if depth else 'Asset pack', count=0, direct=0, samples=[]))
            folder['count'] += 1
            if depth == len(parts):
                folder['direct'] += 1
            if item['thumb'] and len(folder['samples']) < 3:
                folder['samples'].append(item['id'])
    return list(folders.values())


def monster_families(source, output, records):
    lookup = {item['path']: item for item in records}
    descriptions = {
        'Wildlings': 'Goblins, orcs and their bigger allies. A ready-made raider faction.',
        'Undead': 'Skeletons, vampires and other creatures of the grave.',
        'Infernal': 'Demons, imps and hellish creatures. A natural fire-themed group.',
        'Frostlands': 'Cold-climate creatures, icy constructs and frost giants.',
        'Dragons': 'Five dragon creatures, ranging from small wyrmlings to ancient dragons.',
        'Bog Dwellers': 'Swamp creatures, reptiles and strange marsh monsters.',
        'Desertic': 'Desert creatures, mummies and beings associated with sand and heat.',
        'Feywild': 'Woodland spirits, fey and magical forest creatures.',
        'Loyalists': 'Knights, wizards and their allied creatures.',
        'Medieval Manuscripts': 'Unusual creatures inspired by medieval manuscript imagery.',
        'Yokai': 'Japanese-inspired creatures and warriors.',
    }
    result = []
    # These are actual named parent folders with per-monster subfolders.
    # Do not infer allegiances from color or mix unrelated animation sheets.
    for folder in sorted((source / '1x').iterdir()):
        if not folder.is_dir() or folder.name not in descriptions:
            continue
        members = []
        for creature in sorted(folder.iterdir()):
            if not creature.is_dir():
                continue
            sheets = sorted(creature.glob('*idle*.png'))
            if not sheets:
                continue
            sheet = sheets[0]
            item = lookup[sheet.relative_to(source).as_posix()]
            # This set's idle sheets have four columns and four directions.
            # Keep source sheets intact and extract only a browsing thumbnail.
            with Image.open(sheet) as im:
                assert im.width % 4 == 0 and im.height % 4 == 0
                frame = im.convert('RGBA').crop((0, 0, im.width//4, im.height//4))
                box = frame.getbbox()
                if box:
                    frame = frame.crop(box)
                preview = 'thumbs/monster-' + item['hash'] + '.png'
                frame.save(output / preview)
                width, height = frame.size
            variants = {}
            for scale in ['1x', '2x', '3x']:
                key = '/'.join([scale, folder.name, creature.name])
                if any(r['folder'] == key for r in records):
                    variants[scale] = key
            members.append(dict(name=creature.name, preview=preview, width=width, height=height,
                                source=item['id'], folders=variants))
        if members:
            result.append(dict(name=folder.name, description=descriptions[folder.name],
                               folder='1x/' + folder.name, members=members))
    return result


def scale_of(relative, width, height):
    text = relative.lower().replace('×', 'x')
    for part in text.split('/'):
        match = re.match(r'^([123])x(?:\b|\s|$)', part)
        if match:
            return match[1] + 'x'
    for size, scale in [(16, '1x'), (32, '2x'), (48, '3x')]:
        if re.search(rf'\b{size}\s*x\s*{size}\b', text):
            return scale
    # Frame dimensions in names, e.g. Gnome_idle (16x24).
    match = re.search(r'\((16|32|48)x\d+\)', text)
    if match:
        return {16: '1x', 32: '2x', 48: '3x'}[int(match[1])]
    if width == height and width in [16, 32, 48]:
        return {16: '1x', 32: '2x', 48: '3x'}[width]
    return 'shared'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', type=Path, default=Path('C:/AssetpackTuin'))
    parser.add_argument('--output', type=Path, default=ROOT / 'art/reference/tuin-assets')
    args = parser.parse_args()
    source, output = args.source.resolve(), args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    (output / '.gdignore').touch()
    thumbs = output / 'thumbs'
    thumbs.mkdir(exist_ok=True)
    records, errors = [], []
    paths = sorted((p for p in source.rglob('*') if p.is_file()), key=lambda p: p.as_posix().casefold())
    for index, path in enumerate(paths):
        relative = path.relative_to(source).as_posix()
        suffix = path.suffix.lower()
        kind = 'Images' if suffix in ['.png', '.gif', '.jpg', '.jpeg', '.webp', '.bmp'] else 'Fonts' if suffix in ['.ttf', '.otf'] else 'Documents' if suffix in ['.txt', '.md', '.pdf'] else 'Archives' if suffix == '.zip' else 'Other'
        digest = hashlib.sha256(path.read_bytes()).hexdigest()
        width = height = frames = 0
        thumbnail = ''
        if kind == 'Images':
            try:
                with Image.open(path) as im:
                    width, height = im.size
                    frames = getattr(im, 'n_frames', 1)
                    thumbnail = f'thumbs/{digest}.png'
                    target = output / thumbnail
                    if not target.exists():
                        preview = im.convert('RGBA')
                        preview.thumbnail((192, 144), Image.Resampling.NEAREST)
                        preview.save(target, optimize=True)
            except Exception as error:
                errors.append({'path': relative, 'error': str(error)})
                thumbnail = ''
        scale = scale_of(relative, width, height)
        parts = relative.split('/')
        folder = '/'.join(parts[:-1])
        top = parts[0] if len(parts) > 1 else 'Pack overview'
        text = relative.lower()
        sheet = kind == 'Images' and (any(word in text for word in ['spritesheet', 'sprite sheet', 'reference', 'full)', 'icon sheet', 'ui assets']) or (width > 192 and height > 192))
        if '/characters/' in text and re.search(r'_(idle|walk)', text):
            sheet = True
        records.append(dict(id=index, name=path.name, path=relative, folder=folder,
                            top=top, kind=kind, scale=scale, width=width, height=height,
                            frames=frames, bytes=path.stat().st_size, hash=digest,
                            sheet=sheet, thumb=thumbnail, url=path.as_uri(),
                            folder_url=path.parent.as_uri(), absolute=str(path)))
        if (index + 1) % 4000 == 0:
            print(f'Indexed {index + 1:,} / {len(paths):,}', flush=True)
    counts = Counter(item['scale'] for item in records)
    metadata = dict(source=str(source), files=len(records), images=sum(r['kind'] == 'Images' for r in records),
                    bytes=sum(r['bytes'] for r in records), unique=len({r['hash'] for r in records}),
                    scales=dict(counts), errors=errors)
    families = monster_families(source, output, records)
    metadata['monster_families'] = len(families)
    metadata['grouped_monsters'] = sum(len(f['members']) for f in families)
    payload = {'meta': metadata, 'items': records, 'folders': directory_index(records), 'families': families}
    (output / 'catalogue.js').write_text('window.ASSET_CATALOGUE=' + json.dumps(payload, ensure_ascii=True, separators=(',', ':')) + ';', encoding='utf-8')
    with (output / 'inventory.csv').open('w', newline='', encoding='utf-8-sig') as file:
        writer = csv.DictWriter(file, fieldnames=records[0].keys())
        writer.writeheader()
        writer.writerows(records)
    (output / 'summary.json').write_text(json.dumps(metadata, indent=2), encoding='utf-8')
    for name in ['index.html', 'gallery.css', 'gallery.js']:
        template = 'atlas-template.html' if name == 'index.html' else name
        (output / name).write_bytes((ROOT / 'tools/asset_index' / template).read_bytes())
    (output / 'README.txt').write_text('Open index.html in your browser. No server or internet required.\nUse Folder Explorer for the original directory tree. Monster Families shows 11 original groups and 55 creatures side by side. These are source folder relationships; descriptions suggest themes, not gameplay rules.\nOriginal assets remain in ' + str(source) + '.\nOnly thumbnails and catalogue files are stored here.\nScale tabs use folder/name labels; actual image dimensions are shown separately.\nSprite sheets can contain multiple frames, so 1x does not always mean a whole 16x16 image.\nIdentical means identical file contents, not merely a similar appearance.\n', encoding='utf-8')
    print(json.dumps(metadata, indent=2))
    print(output / 'index.html')
    if errors:
        raise SystemExit('Some images could not be decoded; see summary.json')


if __name__ == '__main__':
    main()
