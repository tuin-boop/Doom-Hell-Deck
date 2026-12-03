from pathlib import Path
import json, csv, html
root = Path(__file__).resolve().parents[1]
items = json.loads((root / 'reports/joker-catalogue.json').read_text(encoding='utf-8'))
out = root / 'docs/joker-catalogue.html'
base_count = sum(not item['variant'] for item in items)
rows = []
for item in items:
    esc = lambda name: html.escape(str(item[name]))
    rows.append(f'<tr data-variant="{int(item["variant"])}"><td>{esc("name")}<small>{esc("rarity")} · ID {item["id"]}</small></td><td>{esc("ability")}</td><td>{esc("base") if item["variant"] else "Base Joker"}</td><td>{esc("unlock")}</td></tr>')
out.write_text('''<!doctype html><meta charset="utf-8"><title>Ogre &amp; Odds — Joker catalogue</title>
<style>body{background:#102826;color:#eee8d7;font:16px/1.5 system-ui;margin:32px auto;max-width:1300px;padding:0 24px}h1{color:#f3c878}input,select{background:#1d3c39;color:#fff;border:1px solid #6c9e8d;border-radius:8px;padding:12px;margin:0 12px 20px 0;font:inherit}input{width:50%}table{width:100%;border-collapse:collapse}th{text-align:left;color:#f3c878;position:sticky;top:0;background:#102826}td,th{padding:14px;border-bottom:1px solid #32524b;vertical-align:top}td:first-child{min-width:220px;color:#a6e2ca}small{display:block;color:#a3b6b0}td:nth-child(2){width:48%}p{color:#bdcdc5}</style>
<h1>Ogre &amp; Odds Joker catalogue</h1>''' + f'<p>{base_count} base Jokers + {len(items)-base_count} variants = {len(items)} total. Edition upgrades are separate modifiers, not extra Joker identities.</p>' + '''<input id="search" placeholder="Search names, effects, damage types…"><select id="kind"><option value="base">Base Jokers</option><option value="all">All Jokers and variants</option><option value="variants">Variants only</option></select><p id="count"></p>
<table><thead><tr><th>Joker / rarity</th><th>Ability</th><th>Family</th><th>Availability</th></tr></thead><tbody>''' + ''.join(rows) + '''</tbody></table><script>
function filter(){let count=0;document.querySelectorAll('tbody tr').forEach(row=>{let variant=row.dataset.variant==='1';let show=row.textContent.toLowerCase().includes(search.value.toLowerCase())&&(kind.value==='all'||(kind.value==='base'?!variant:variant));row.hidden=!show;if(show)count++});document.getElementById('count').textContent=count+' Jokers shown'}search.oninput=filter;kind.onchange=filter;filter();</script>''', encoding='utf-8')
with (root/'docs/joker-catalogue.csv').open('w',newline='',encoding='utf-8-sig') as file:
    writer=csv.DictWriter(file,fieldnames=items[0].keys());writer.writeheader();writer.writerows(items)
assert len(items)==130 and base_count==26
print(out)
