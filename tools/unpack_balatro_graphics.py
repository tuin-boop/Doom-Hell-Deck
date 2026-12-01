"""Extract original PNGs into a private, Godot-ignored inspection gallery."""
from pathlib import Path, PurePosixPath
from urllib.parse import quote
import csv
import html
import zipfile
from PIL import Image

root = Path(__file__).resolve().parents[1]
source = Path(r'C:/Program Files (x86)/Steam/steamapps/common/Balatro/Balatro.exe')
target = root / 'art/reference/balatro-graphics'
target.mkdir(parents=True, exist_ok=True)
(target / '.gdignore').write_text('')
records = []
with zipfile.ZipFile(source) as archive:
    for member in archive.infolist():
        if not member.filename.lower().endswith('.png'):
            continue
        relative = PurePosixPath(member.filename)
        if relative.is_absolute() or '..' in relative.parts:
            raise ValueError(f'Unsafe archive path: {relative}')
        output = target.joinpath(*relative.parts)
        output.parent.mkdir(parents=True, exist_ok=True)
        output.write_bytes(archive.read(member))
        with Image.open(output) as image:
            width, height = image.size
            image.verify()
        records.append(dict(path=relative.as_posix(), name=relative.name, width=width,
                            height=height, bytes=member.file_size,
                            scale='2x' if '/2x/' in member.filename else '1x',
                            category='Collaboration' if '/collabs/' in member.filename else 'Core'))
with (target / 'inventory.csv').open('w', newline='', encoding='utf-8-sig') as file:
    writer = csv.DictWriter(file, fieldnames=records[0].keys())
    writer.writeheader()
    writer.writerows(records)
cards = []
for item in records:
    url = quote(item['path'], safe='/')
    name = html.escape(item['name'])
    search = html.escape(item['path'].lower(), quote=True)
    cards.append(f'''<article data-search="{search}" data-scale="{item['scale']}" data-category="{item['category']}">
    <a class="preview" href="{url}" target="_blank"><img loading="lazy" src="{url}" alt="{name}"></a>
    <a href="{url}" target="_blank">{name}</a><small>{item['scale']} · {item['width']} × {item['height']} · {item['bytes']:,} bytes</small></article>''')
page = '''<!doctype html><html lang="en"><meta charset="utf-8"><title>Balatro graphics gallery</title>
<style>body{margin:0;background:#141124;color:#eee8fa;font:16px/1.5 system-ui}header{padding:28px 4vw;background:#211936;position:sticky;top:0;z-index:1;box-shadow:0 6px 20px #0006}h1{margin:0;color:#ffcc77}p{margin:8px 0 16px;color:#c5bdd7}input,select{font:inherit;background:#302447;border:1px solid #82729d;border-radius:8px;padding:10px;color:#fff;margin:0 12px 0 0}input{width:min(380px,65vw)}main{display:grid;grid-template-columns:repeat(auto-fill,minmax(280px,1fr));gap:20px;padding:28px 4vw}article{background:#251d35;border:1px solid #534565;border-radius:12px;padding:12px}article[hidden]{display:none}.preview{display:flex;height:280px;align-items:center;justify-content:center;overflow:hidden;border-radius:8px;background:repeating-conic-gradient(#39404b 0% 25%,#262d36 0% 50%) 0/20px 20px;margin-bottom:12px}.preview img{max-width:100%;max-height:100%;object-fit:contain;image-rendering:pixelated}a{color:#ffd78d;overflow-wrap:anywhere}small{display:block;color:#b9afc9}#count{display:inline-block;margin-left:10px}</style>
<header><h1>Balatro graphics</h1><p>136 original PNG files from your installed copy. Click a graphic to view the full sprite sheet. No artwork was changed.</p>
<input id="search" placeholder="Search Jokers, boosters, chips, UI…"><select id="scale"><option value="1x">1× graphics</option><option value="2x">2× graphics</option><option value="all">Both sizes</option></select><select id="category"><option value="all">All categories</option><option value="Core">Core graphics</option><option value="Collaboration">Collaborations</option></select><span id="count"></span></header><main>'''
page += ''.join(cards)
page += '''</main><script>const search=document.getElementById('search'),scale=document.getElementById('scale'),category=document.getElementById('category');function filter(){let count=0;document.querySelectorAll('article').forEach(card=>{const show=card.dataset.search.includes(search.value.toLowerCase())&&(scale.value==='all'||scale.value===card.dataset.scale)&&(category.value==='all'||category.value===card.dataset.category);card.hidden=!show;if(show)count++});document.getElementById('count').textContent=count+' graphics shown'}[search,scale,category].forEach(el=>el.addEventListener('input',filter));filter();</script></html>'''
(target / 'index.html').write_text(page, encoding='utf-8')
assert len(records) == 136
print(f'Extracted and verified {len(records)} PNGs, {sum(item["bytes"] for item in records):,} bytes')
print(target / 'index.html')
