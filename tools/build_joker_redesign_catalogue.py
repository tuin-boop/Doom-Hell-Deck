"""Build a picture-and-ability checklist for the next Joker artwork pass."""
from pathlib import Path
from urllib.parse import quote
import csv
import html
import json

root = Path(__file__).resolve().parents[1]
all_items = json.loads((root / 'reports/joker-catalogue.json').read_text(encoding='utf-8'))
items = [item for item in all_items if not item['variant']]
assert len(items) == 26
cards = []
markdown = ['# Joker artwork checklist', '', '26 base Jokers. The 104 variants inherit these base illustrations. Abilities below use the new monster families. Current artwork, names and abilities are updated alongside the game.', '']
for number, item in enumerate(items, 1):
    art = root / item['art']
    assert art.exists(), art
    url = quote('../' + item['art'], safe='/')
    esc = lambda key: html.escape(str(item[key]))
    recent = item['id'] in [0, 1, 2, 3, 4, 5, 7, 19, 20, 21, 25, 28, 40, 295, 300, 305, 310, 315, 320, 325, 330, 335, 340, 56, 57]
    label = 'Current artwork'
    cards.append(f'''<article data-search="{html.escape((item['name']+' '+item['ability']).lower(), quote=True)}" data-id="{item['id']}"><a class="picture" href="{url}" target="_blank"><img loading="lazy" src="{url}" alt="{esc('name')}" class="{'smooth' if item['id'] in [37,38,290] else ''}"></a><div class="body"><small>#{number} · ID {item['id']} · {esc('rarity')}</small><h2>{esc('name')}</h2><p>{esc('ability')}</p><span class="status {'recent' if recent else ''}">{label}</span><label><input type="checkbox" data-id="{item['id']}"> Add to my redesign list</label><details><summary>Artwork file</summary><code>{html.escape(item['art'])}</code></details></div></article>''')
    markdown += [f"## {number}. {item['name']} — ID {item['id']}", '', item['ability'], '', f"Artwork: `{item['art']}`", '']
style = '''body{margin:0;background:#122322;color:#eee9da;font:15px/1.5 system-ui}header{padding:30px 4vw;background:#1a3330;border-bottom:1px solid #446257}h1{margin:0;color:#f1ce86;font-size:32px}header p{max-width:950px;color:#b1c6b8}input[type=search]{font:inherit;padding:12px;width:min(560px,90%);background:#102723;border:1px solid #648978;border-radius:8px;color:#fff}button{padding:12px;background:#d5b16b;color:#192a24;border:0;border-radius:8px;font:inherit;cursor:pointer;margin:8px}main{display:grid;grid-template-columns:repeat(auto-fill,minmax(265px,1fr));gap:20px;padding:25px 4vw}article{border:1px solid #405e50;border-radius:11px;overflow:hidden;background:#1b302c}article[hidden]{display:none}.picture{height:220px;display:flex;align-items:center;justify-content:center;background:repeating-conic-gradient(#2c3b38 0% 25%,#263431 0% 50%) 0/18px 18px}.picture img{image-rendering:pixelated;max-height:190px;max-width:90%;object-fit:contain;min-height:110px}.picture img.smooth{image-rendering:auto}.body{padding:17px}small{color:#9eb9a8;font-size:11px}h2{font-size:19px;color:#f1ce86;margin:7px 0}article p{font-size:14px;min-height:65px}.status{display:block;color:#a6bbb0;font-size:11px;border-top:1px solid #405e50;padding-top:10px}.recent{color:#a7e6ac}label{display:block;margin:13px 0;font-size:12px}input[type=checkbox]{accent-color:#e7c476}details{font-size:11px;color:#b6c8bd}code{display:block;overflow-wrap:anywhere;padding-top:8px}#count{font-size:13px;color:#afc5b6}a{color:#f1ce86}'''
script = r'''const search=document.querySelector('#search');const checks=[...document.querySelectorAll('input[type=checkbox]')];let saved=[];try{saved=JSON.parse(localStorage.getItem('joker-redesign-list')||'[]')}catch{}checks.forEach(c=>{c.checked=saved.includes(Number(c.dataset.id));c.onchange=()=>{localStorage.setItem('joker-redesign-list',JSON.stringify(checks.filter(c=>c.checked).map(c=>Number(c.dataset.id))));filter()}});function filter(){let n=0;document.querySelectorAll('article').forEach(card=>{card.hidden=!card.dataset.search.includes(search.value.toLowerCase());if(!card.hidden)n++});document.querySelector('#count').textContent=n+' Jokers shown · '+checks.filter(c=>c.checked).length+' selected for redesign'}search.oninput=filter;document.querySelector('#export').onclick=()=>{let rows=checks.filter(c=>c.checked).map(c=>{let a=c.closest('article');return a.querySelector('h2').textContent+' (ID '+c.dataset.id+')\n'+a.querySelector('p').textContent});let a=document.createElement('a');let url=URL.createObjectURL(new Blob([rows.join('\n\n')],{type:'text/plain'}));a.href=url;a.download='my-joker-redesign-list.txt';a.click();setTimeout(()=>URL.revokeObjectURL(url),2000)};filter();'''
page = f'''<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Ogre &amp; Odds — Joker artwork checklist</title><style>{style}</style></head><body><header><h1>Your 26 Jokers · artwork checklist</h1><p>Each base Joker, its current picture and its ability. The 104 upgrade variants reuse these illustrations. Names, artwork and abilities match the current game and use the new monster families.</p><input id="search" type="search" placeholder="Search a Joker or ability…" aria-label="Search Jokers"><button id="export">Export my redesign list</button><p id="count"></p><a href="joker-redesign.csv">Download full CSV</a> · <a href="joker-redesign.md">Plain text list</a></header><main>{''.join(cards)}</main><script>{script}</script></body></html>'''
(root / 'docs/joker-redesign.html').write_text(page, encoding='utf-8')
(root / 'docs/joker-redesign.md').write_text('\n'.join(markdown), encoding='utf-8')
with (root / 'docs/joker-redesign.csv').open('w', newline='', encoding='utf-8-sig') as file:
    writer = csv.DictWriter(file, fieldnames=['id', 'name', 'rarity', 'ability', 'art'])
    writer.writeheader()
    writer.writerows({key: item[key] for key in writer.fieldnames} for item in items)
catalogue = [dict(id=Path(item['art']).stem, name=item['name'], effect=item['ability'], art=item['art'].removeprefix('assets/jokers/'), art_available=True, rarity=item['rarity'].lower()) for item in items]
(root / 'assets/jokers/catalogue.json').write_text(json.dumps(catalogue, indent=2), encoding='utf-8')
print('Created 26 illustrated Joker entries, Markdown list, CSV and artwork checklist')
