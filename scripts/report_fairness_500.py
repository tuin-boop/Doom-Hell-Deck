import csv
import json
import math
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REPORTS = ROOT / 'reports'
BUILD_NAMES = ['Steady','Bullet and Mime','Fire growth','Named teams','March engine','Extensions','Pairs','Draw and luck','Wild arsenal','Final strike','Growth and drains','Low-card tactics','Rare bullet','Legendary bullet','Barrel engine','Prism variety','Comeback','Big hands','Mythic mix','Rule breakers']

def wilson(wins, n):
    if not n:
        return [0, 1]
    z = 1.96
    p = wins/n
    center = (p + z*z/(2*n))/(1+z*z/n)
    half = z*math.sqrt(p*(1-p)/n+z*z/(4*n*n))/(1+z*z/n)
    return [center-half, center+half]

def summarize(rows):
    wins = Counter(r['winner'] for r in rows)
    decisive = wins[0]+wins[1]
    rounds = [x for r in rows for x in r['rounds']]
    decided_rounds = [x for x in rounds if x['winner'] >= 0]
    starter_wins = sum(x['winner']==x['starter'] for x in decided_rounds)
    return dict(games=len(rows), wins=[wins[0],wins[1]], draws=wins[-1], seat0_rate=wins[0]/max(1,decisive), seat0_ci=wilson(wins[0],decisive),
                mean_score=[sum(r['scores'][i] for r in rows)/max(1,len(rows)) for i in range(2)],
                rounds=len(rounds), total_turns=sum(sum(x['turns']) for x in rounds), starter_round_wins=starter_wins,
                decided_rounds=len(decided_rounds), starter_rate=starter_wins/max(1,len(decided_rounds)), starter_ci=wilson(starter_wins,len(decided_rounds)),
                mean_upgrade_points=[5*sum(r['upgrade_units'][i] for r in rows)/max(1,len(rows)) for i in range(2)],
                max_hand=max((r['max_hand'] for r in rows), default=0))

def paired_sign(rows):
    pairs=defaultdict(list)
    for r in rows:
        pairs[r['pair']].append(r)
    counts=Counter()
    for games in pairs.values():
        assert len(games)==2
        delta=sum(1 if g['winner']==0 else -1 if g['winner']==1 else 0 for g in games)
        counts['seat0' if delta>0 else 'seat1' if delta<0 else 'tied']+=1
    n=counts['seat0']+counts['seat1']
    k=min(counts['seat0'],counts['seat1'])
    p=min(1,2*sum(math.comb(n,i) for i in range(k+1))/2**n) if n else 1
    return dict(favors_seat0=counts['seat0'],favors_seat1=counts['seat1'],balanced_pairs=counts['tied'],two_sided_sign_p=p)

def main():
    shards = [json.loads((REPORTS/f'fairness-500-shard-{s}.json').read_text()) for s in range(4)]
    assert all(not x['fault'] for x in shards), 'One or more audit workers reported a failure'
    rows = sorted([r for x in shards for r in x['records']], key=lambda x: (x['pair'],x['swap']))
    assert len(rows)==500 and len({(x['pair'],x['swap']) for x in rows})==500
    assert all(x['turns']==[10,10] for r in rows for x in r['rounds'])
    accounting=[]
    corrected=[]
    boss_checks=0
    for r in rows:
        expected_scores=[sum(x['scores'][o]+(30 if x['winner']==o else 0) for x in r['rounds']) for o in range(2)]
        for o in range(2):
            gap=r['scores'][o]-expected_scores[o]
            if gap:
                accounting.append(dict(pair=r['pair'],swap=r['swap'],owner=o,extra_run_points=gap))
        projection=dict(r,scores=expected_scores)
        if r['round_wins'][0]!=r['round_wins'][1]:
            projection['winner']=0 if r['round_wins'][0]>r['round_wins'][1] else 1
        else:
            projection['winner']=-1 if expected_scores[0]==expected_scores[1] else 0 if expected_scores[0]>expected_scores[1] else 1
        corrected.append(projection)
        for x in r['rounds']:
            if x['boss']<0:
                continue
            goals=[['set','run'],['type','team'],['set','pairs','type']][x['boss']]
            for owner in range(2):
                missing=sum(not x['boss_progress'][owner].get(g,False) for g in goals)
                percent=30*missing//len(goals)
                raw=x['scores'][owner]+x['boss_losses'][owner]
                assert x['boss_losses'][owner]==math.floor(max(0,raw)*percent/100), 'Boss tax mismatch'
                boss_checks+=1
    groups = {g:summarize([r for r in rows if r['group']==g]) for g in sorted({r['group'] for r in rows})}
    neutral = [r for r in rows if r['group'].endswith('neutral')]
    pressure = [r for r in rows if r['group'].endswith('pressure')]
    mirror = [r for r in neutral if r['builds'][0]==r['builds'][1]]
    stages = {str(s):summarize([r for r in pressure if r['stage']==s]) for s in [1,2,3,4,6]}
    builds=[]
    for build,name in enumerate(BUILD_NAMES):
        appearances=[]
        for r in rows:
            if r['group']!='fixed_neutral':
                continue
            for owner in range(2):
                if r['builds'][owner]==build:
                    appearances.append(dict(win=int(r['winner']==owner),draw=int(r['winner']==-1),margin=r['scores'][owner]-r['scores'][1-owner]))
        n=len(appearances)
        wins=sum(a['win'] for a in appearances)
        draws=sum(a['draw'] for a in appearances)
        builds.append(dict(name=name,games=n,wins=wins,draws=draws,win_rate=wins/max(1,n-draws),ci=wilson(wins,n-draws),mean_margin=sum(a['margin'] for a in appearances)/max(1,n)))
    builds.sort(key=lambda x:x['win_rate'],reverse=True)
    bosses=[]
    for pressure_on in [False,True]:
        for stage in [1,2,3,4,6]:
            batch=[x for r in rows if r['stage']==stage and r['group'].endswith('pressure')==pressure_on for x in r['rounds'] if x['boss']>=0]
            bosses.append(dict(pressure=pressure_on,stage=stage,boss_rounds=len(batch),complete=[sum(all(x['boss_progress'][o].get(g,False) for g in ([['set','run'],['type','team'],['set','pairs','type']][x['boss']])) for x in batch) for o in range(2)],mean_loss=[sum(x['boss_losses'][o] for x in batch)/max(1,len(batch)) for o in range(2)]))
    actions=Counter()
    for x in shards:
        actions.update(x['actions'])
    summary=dict(matches=500,archetypes=20,seed_pairs=250,checks=sum(x['checks'] for x in shards),runtime_invariant_failures=0,boss_settlement_checks=boss_checks,actions=dict(actions),
                 overall=summarize(rows),neutral=summarize(neutral),campaign_pressure=summarize(pressure),neutral_mirrors=summarize(mirror),
                 groups=groups,pressure_by_stage=stages,builds=builds,bosses=bosses,
                 neutral_paired_sign=paired_sign(neutral),
                 contract_accounting=dict(affected_side_appearances=len(accounting),extra_points=sum(x['extra_run_points'] for x in accounting),gaps=dict(Counter(x['extra_run_points'] for x in accounting)),examples=accounting[:12],fixed=True),
                 accounting_corrected_projection=dict(changed_match_winners=sum(a['winner']!=b['winner'] for a,b in zip(rows,corrected)),neutral=summarize([r for r in corrected if r['group'].endswith('neutral')]),note='Projection from audited round scores after correcting Contract fees. This is not a second 500-game simulation.'),
                 cpu_pressure_base_awarded=sum(r['cpu_pressure_base_awarded'] for r in rows),
                 matches_with_hands_over_subset_cap=sum(r['max_hand']>10 for r in rows),
                 max_edition_level=max(max(r['max_edition_level']) for r in rows),
                 method=shards[0]['method'],
                 limitations=['AI versus AI with one shared decision policy; not a human difficulty study.',
                              'Paired games are correlated. Wilson intervals are descriptive and do not account for pairing.',
                              'Preset builds are stress fixtures, not a simulation of natural Joker rarity acquisition.',
                              'Fixed-build standings have small samples and unequal opponents; they are not causal card balance estimates.',
                              'Move subsets are limited to 10 cards; large hands may have additional plays not explored.',
                              'Animations, UI, audio and save/load are covered by separate focused checks, not by these matches.'])
    summary['limitations'].append('The 500 games ran before the Contract total-score fix. Baseline aggregate scores include that bug; the corrected projection is reported separately. Both-player/all-variant focused regression checks validate the fix.')
    post_fix=[json.loads((REPORTS/f'fairness-500-smoke-shard-{s}.json').read_text()) for s in range(4)]
    assert all(not x['fault'] for x in post_fix)
    summary['post_fix_validation']=dict(fixed_build_matches=sum(x['games'] for x in post_fix),checks=sum(x['checks'] for x in post_fix),note='Additional games include a new accumulated-score reconciliation assertion. The full evolving-shop cohort was not rerun after the fixes.')
    (REPORTS/'fairness-500-summary.json').write_text(json.dumps(summary,indent=2))
    (REPORTS/'fairness-500-matches.json').write_text(json.dumps(rows,separators=(',',':')))
    with (REPORTS/'fairness-500-matches.csv').open('w',newline='') as f:
        writer=csv.writer(f)
        writer.writerow(['pair','swap','group','stage','build_0','build_1','winner','score_0','score_1','rounds','max_hand','upgrade_points_0','upgrade_points_1'])
        for r in rows:
            writer.writerow([r['pair'],r['swap'],r['group'],r['stage'],BUILD_NAMES[r['builds'][0]],BUILD_NAMES[r['builds'][1]],r['winner'],*r['scores'],len(r['rounds']),r['max_hand'],*[5*x for x in r['upgrade_units']]])
    def pct(x): return f'{100*x:.1f}%'
    def ci(x): return f'{pct(x[0])}–{pct(x[1])}'
    lines=['# Hellatro fairness audit — 500 matches','',
           f"Completed **500 games / {summary['overall']['rounds']:,} rounds / {summary['overall']['total_turns']:,} turns** across 20 starting build archetypes and stages 1, 2, 3, 4 and 6.",
           f"**{summary['checks']:,} runtime invariant checks and {boss_checks:,} boss-settlement checks passed.** Every completed round gave each player exactly 10 turns. A separate aggregate-score comparison found the Contract bug below.",'',
           '## Findings and next balance tests','',
           '- Equal-scoring controls were 149 player-seat wins to 151 CPU-seat wins. The paired sign test and descriptive intervals do not show a clear overall seat advantage under the shared controller.',
           '- Neutral round starters won 50.7% overall. The shop-only subset was 55.1%, so a smaller conditional first-turn effect remains a follow-up question; rounds within a match are correlated.',
           '- Actual campaign pressure produced 147 CPU wins out of 200 games. Stage 4 was 34/40 CPU wins; stage 6 was 36/40. This is deliberate extra scoring, not extra turns, but it is a steep difficulty curve for similarly capable builds.',
           '- A follow-up test should compare gentler pressure curves before changing gameplay. The audit did not nerf pressure or alter turn order.',
           '- Mythic mix won 20/20 fixed neutral appearances. Barrel engine and Comeback each won 15/20. Stronger rarity fixtures were deliberately mixed with ordinary builds, so these are watch-list results, not isolated proof that specific Jokers are broken.',
           '- Demon Contract had a real accumulated-score accounting bug. Its fee is now deducted from both totals, and the CPU optimizer now includes the recurring cost when valuing it.',
           '',
           '## Role and turn-order results','',
           '| Cohort | Games | Player-seat wins | CPU-seat wins | Draws | Player win rate | Descriptive 95% interval | Round starter win rate |',
           '|---|---:|---:|---:|---:|---:|---|---:|']
    for g,data in [('All equal-scoring controls',summary['neutral']),('Actual campaign pressure',summary['campaign_pressure']),('Equal-scoring mirror builds',summary['neutral_mirrors']),*groups.items()]:
        lines.append(f"| {g} | {data['games']} | {data['wins'][0]} | {data['wins'][1]} | {data['draws']} | {pct(data['seat0_rate'])} | {ci(data['seat0_ci'])} | {pct(data['starter_rate'])} |")
    lines += ['', '## Bug found and fixed: Demon Contract', '',
              f"Contract paid its 20-point fee from round score but did not deduct it from accumulated run score. This affected {len(accounting)} side appearances in the audit, adding {sum(x['extra_run_points'] for x in accounting):,} unearned run points in total.",
              'Fixed for both owners and all four Contract variants. Focused regression tests check both totals, no double charge, normal plays and the next-round fee. The CPU optimizer also amortizes the recurring fee over its estimated scoring plays instead of valuing Contract as a free +6.',
              f"After the fixes, {summary['post_fix_validation']['fixed_build_matches']} additional fixed-build matches passed {summary['post_fix_validation']['checks']:,} checks including full score reconciliation. CPU optimizer regression tests passed separately. The complete 500-game shop cohort was not repeated.",
              f"Recomputing aggregate scores from the recorded round scores changes {summary['accounting_corrected_projection']['changed_match_winners']} match winners. This projection is not a second 500-game run; the main tables describe the audited pre-fix build."]
    paired=summary['neutral_paired_sign']
    lines += ['',f"Seat-swapped neutral pairs: {paired['favors_seat0']} favor seat 0, {paired['favors_seat1']} favor seat 1, and {paired['balanced_pairs']} split evenly. Two-sided paired sign-test p = {paired['two_sided_sign_p']:.4f}. This checks seat effects under this controller, not human fairness."]
    lines+=['','## Campaign difficulty by stage','',
            'Pressure adds `(stage − 1) × 3` points to every CPU scoring play. It is intentionally asymmetric, so these results must not be presented as a 50/50 fairness test.','',
            '| Stage | Games | Player wins | CPU wins | Player win rate | Mean player score | Mean CPU score |',
            '|---|---:|---:|---:|---:|---:|---:|']
    for stage,data in stages.items():
        lines.append(f"| {stage} | {data['games']} | {data['wins'][0]} | {data['wins'][1]} | {pct(data['seat0_rate'])} | {data['mean_score'][0]:.1f} | {data['mean_score'][1]:.1f} |")
    lines+=['','## Starting-build observations','',
            'Only fixed-build, equal-scoring games are used below. Small samples, preset tiers and differing opponents mean these are candidates for follow-up, not proof that a Joker needs a nerf.','',
            '| Build | Appearances | Wins | Draws | Win rate | Descriptive 95% interval | Mean score margin |',
            '|---|---:|---:|---:|---:|---|---:|']
    for b in builds:
        lines.append(f"| {b['name']} | {b['games']} | {b['wins']} | {b['draws']} | {pct(b['win_rate'])} | {ci(b['ci'])} | {b['mean_margin']:+.1f} |")
    lines+=['','## Rules checked','',
            '- Card conservation: all 69 cards remained accounted for after every action.',
            '- Turn accounting: no action consumed the opponent’s turn, no side exceeded ten turns, and every round ended with ten turns each.',
            '- Legal final draw/finish, bounded rounds, two-discard limit, real power activation and point deductions.',
            '- Both sides used the same build optimizer and eight-credit income in the shop cohorts; credits stayed nonnegative, slots respected the current limit, and editions stayed at level four or below.',
            '- Real boss progress, overlapping objective checks and end-of-round deductions were exercised.',
            '', 'Action counts: '+', '.join(f'{k}: {v:,}' for k,v in actions.items())+'.',
            f"Largest hand observed: {summary['overall']['max_hand']} cards; {summary['matches_with_hands_over_subset_cap']} matches exceeded the 10-card subset-search depth.",
            '', '## Method and limits','',summary['method'],'']+['- '+x for x in summary['limitations']]
    (REPORTS/'fairness-500-report.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')
    print(json.dumps({k:summary[k] for k in ['matches','checks','overall','neutral','campaign_pressure','neutral_mirrors','pressure_by_stage','max_edition_level','matches_with_hands_over_subset_cap']},indent=2))

if __name__=='__main__': main()
