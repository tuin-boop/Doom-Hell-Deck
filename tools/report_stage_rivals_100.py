from pathlib import Path
import json,statistics,collections,sys,hashlib
label=sys.argv[1] if len(sys.argv)>1 else "stage-rivals-100"
root=Path(__file__).resolve().parents[1]
rows=[json.loads(line) for p in root.glob('reports/poker-progression-'+label+'-*.jsonl') for line in p.read_text(encoding='utf-8').splitlines()]
assert len(rows)==100 and sorted(r['index'] for r in rows)==list(range(100))
assert len({r['seed'] for r in rows})==100
rows.sort(key=lambda r:r['index'])
stages=[]
for stage in range(1,max(r['stage_reached'] for r in rows)+1):
 reached=[r for r in rows if r['stage_reached']>=stage]
 duels=[d for r in rows for d in r['duels'] if d['stage']==stage]
 bosses=[b for r in rows for b in r['boss_attempts'] if b['stage']==stage]
 decisive=[d for d in duels if d['winner']>=0]
 ratios=[d['scores'][1]/max(1,d['scores'][0]) for d in duels]
 stages.append({'stage':stage,'reached':len(reached),'cpu_match_losses':sum(r['stage_reached']==stage and r['loss_to']=='cpu' for r in rows),'boss_attempts':len(bosses),'boss_wins':sum(b['won'] for b in bosses),'boss_losses':sum(not b['won'] for b in bosses),'duel_rounds':len(duels),'cpu_round_win_percent':round(100*sum(d['winner']==1 for d in decisive)/len(decisive),1) if decisive else None,'median_cpu_player_score_ratio':round(statistics.median(ratios),2) if ratios else None,'median_cpu_score':statistics.median(d['scores'][1] for d in duels) if duels else None,'median_player_score':statistics.median(d['scores'][0] for d in duels) if duels else None,'median_failed_boss_target_fraction':round(statistics.median(b['score']/b['target'] for b in bosses if not b['won']),3) if any(not b['won'] for b in bosses) else None})
best=max(rows,key=lambda r:(r['stage_reached'],r['bosses_defeated'],r['score']))
report={'date':'2026-12-08','runs':len(rows),'build':'OgreAndOdds-RivalBalance.exe source' if label=='stage-rivals-final-100' else label,'median_stage':statistics.median(r['stage_reached'] for r in rows),'mean_stage':round(statistics.mean(r['stage_reached'] for r in rows),2),'furthest_stage':best['stage_reached'],'most_bosses_defeated':max(r['bosses_defeated'] for r in rows),'end_causes':dict(collections.Counter(r['loss_to'] for r in rows)),'rounds':sum(r['rounds'] for r in rows),'decisions':sum(r['decisions'] for r in rows),'stages':stages,'best_run':best,'source_sha256':hashlib.sha256((root/'scripts/poker_stage_rivals.gd').read_bytes()).hexdigest() if label=='stage-rivals-final-100' else None,'method':'100 unique seeded fresh runs, current shop buying/selling and legal hand/discard AI on both sides; current rookie search limits and fresh stage rivals; real bosses, normal gold, zero starting Jokers. Skip only cosmetic timing/audio and save writes. Stage cap 25.','limitations':'AI benchmark, not human win rate or proof of balance. Later stages contain only surviving runs; small samples cannot establish a smooth late-game curve.'}
(root/('reports/poker-'+label+'-summary.json')).write_text(json.dumps(report,indent=2),encoding='utf-8')
print(json.dumps({k:v for k,v in report.items() if k!='best_run'},indent=2))
print('BEST',json.dumps({k:best[k] for k in ['index','seed','stage_reached','score','highest_hand','loss_to']}))
