import csv
import json
import math
from collections import Counter, defaultdict
from pathlib import Path
from report_fairness_500 import summarize, paired_sign, BUILD_NAMES

ROOT=Path(__file__).resolve().parents[1]
REPORTS=ROOT/'reports'
NAMES=['BLAZING','GILDED','AMETHYST','CHARGED','MARCHING','PACKBOUND','VERSATILE','PRISMATIC','ECHOING','GROWING','PATIENT','CLUTCH','UNDERDOG','OPENING','FINISHER','SCHOLAR','SCAVENGER','MERCHANT','PICKPOCKET','SABOTEUR','GUARDIAN','PURIFYING','VAMPIRIC','VOLATILE','HAUNTED','BOUNTY','LINKED','REFORGED','WILD SPARK']
GOALS=[['set','run'],['type','team'],['set','pairs','type']]

def main():
    shards=[json.loads((REPORTS/f'stage-cards-500-shard-{s}.json').read_text()) for s in range(4)]
    assert all(not x['fault'] for x in shards), [(x['shard'],x['fault']) for x in shards]
    rows=sorted([r for s in shards for r in s['records']], key=lambda r:(r['pair'],r['swap']))
    assert len(rows)==500 and len({(r['pair'],r['swap']) for r in rows})==500
    rounds=[x for r in rows for x in r['rounds']]
    assert all(x['turns']==[10,10] for x in rounds)
    boss_checks=0
    for row in rounds:
        if row['boss']<0: continue
        goals=GOALS[row['boss']]
        for owner in range(2):
            percent=sum(not row['boss_progress'][owner].get(g,False) for g in goals)*(30//len(goals))
            loss=row['boss_losses'][owner]
            before=row['scores'][owner]+loss
            assert loss==math.floor(max(0,before)*percent/100), (row,owner,percent)
            boss_checks+=1
    played=Counter();offered=Counter();bought=Counter();actions=Counter()
    for shard in shards:
        played.update(shard['effects_played']);offered.update(shard['effects_offered']);bought.update(shard['effects_bought']);actions.update(shard['actions'])
    assert set(NAMES)<=set(played) and set(NAMES)<=set(bought)
    neutral=[r for r in rows if 'neutral' in r['group']]
    pressure=[r for r in rows if 'pressure' in r['group']]
    effect_owners=defaultdict(Counter)
    for game in neutral:
        for owner in range(2):
            owned=set()
            for shop in game['card_purchases']:
                for index in shop['bought'][owner]:
                    card=shop['offers'][index]
                    owned.add(NAMES[((card-16777216)//32)%32])
            for effect in owned:
                effect_owners[effect]['appearances']+=1
                effect_owners[effect]['wins']+=game['winner']==owner
    build_stats=defaultdict(Counter)
    for game in neutral:
        for owner in range(2):
            stats=build_stats[BUILD_NAMES[game['builds'][owner]]]
            stats['appearances']+=1
            stats['wins']+=game['winner']==owner
    summary={
        'games':len(rows),'checks':sum(s['checks'] for s in shards),'boss_settlement_checks':boss_checks,
        'faults':[], 'overall':summarize(rows),'neutral':summarize(neutral),'pressure':summarize(pressure),
        'neutral_paired_sign':paired_sign(neutral),'neutral_mirrors':summarize([r for r in neutral if r['builds'][0]==r['builds'][1]]),
        'cohorts':{group:summarize([r for r in rows if r['group']==group]) for group in sorted({r['group'] for r in rows})},
        'pressure_by_stage':{str(stage):summarize([r for r in pressure if r['stage']==stage]) for stage in sorted({r['stage'] for r in pressure})},
        'stage_card_shops':sum(s['stage_shops'] for s in shards),'god_purity_checks':sum(s['god_checks'] for s in shards),
        'search_budget_cuts':sum(s['search_cuts'] for s in shards),'games_over_ten_card_subset_cap':sum(r['max_hand']>10 for r in rows),
        'effect_plays':dict(played),'effect_purchases':dict(bought),'effect_offers':dict(offered),'actions':dict(actions),
        'neutral_effect_owners':dict(effect_owners),'neutral_builds':dict(build_stats),
        'deck_size_range':[min(min(r['deck_sizes']) for r in rows),max(max(r['deck_sizes']) for r in rows)],
        'special_bonus_points':[sum(r['special_points'][i] for r in rows) for i in range(2)],
        'worker_seconds':[s['seconds'] for s in shards], 'method':shards[0]['method']
    }
    (REPORTS/'stage-cards-500-summary.json').write_text(json.dumps(summary,indent=2)+'\n',encoding='utf-8')
    (REPORTS/'stage-cards-500-matches.json').write_text(json.dumps(rows)+'\n',encoding='utf-8')
    with (REPORTS/'stage-cards-500-matches.csv').open('w',newline='',encoding='utf-8') as f:
        writer=csv.writer(f);writer.writerow(['pair','swap','group','stage','player_build','opponent_build','winner','player_points','opponent_points','rounds','player_deck','opponent_deck','player_special_bonus','opponent_special_bonus'])
        for r in rows: writer.writerow([r['pair'],r['swap'],r['group'],r['stage'],BUILD_NAMES[r['builds'][0]],BUILD_NAMES[r['builds'][1]],r['winner'],*r['scores'],len(r['rounds']),*r['deck_sizes'],*r['special_points']])
    lines=['# Special-card audit: 500 games','',
        f"Completed **500 best-of-five stage matches**, **{len(rounds):,} rounds**, **{summary['overall']['total_turns']:,} turns**, **{summary['checks']:,} runtime checks**, and **{boss_checks:,} independent boss-settlement checks**.",'',
        '## Scope','',shards[0]['method'],'',
        'A game here is one complete stage match, not an entire endless run. Earlier stage-card shopping is executed before each match to create the owned decks. Joker rarity presets deliberately stress many builds and do not model natural discovery frequencies. The two seats use the same simulation policy, not a human opponent. Real saves and player profiles are not modified.','',
        '## Functional results','',
        '- No failed runtime checks, turn-order violations, extra turns, final-turn softlocks, missing cards, or permanent deck ownership mutations.',
        f"- All 29 purchasable effects were offered, bought and played; Thief is absent. Saboteur's temporary Jinx was played {played['JINXED']:,} times.",
        f"- {summary['stage_card_shops']:,} real stage shops checked: six shared offers, identical prices, independent offer copies, 12 Supply per owner, maximum two purchases, no repeat purchase of one offer.",
        f"- {summary['god_purity_checks']:,} God-advisor checks verified that special-card advice did not change state or consume RNG.",
        '- Move previews were checked for state/RNG purity throughout. Both piles and the shared table were checked for total card count and monster identity conservation after every action.',
        '- Growing bonuses stayed capped. Accumulated scores reconciled with round totals, costs, opponent transfers, Haunted losses, boss deductions and the +30 round-win reward.',
        f"- Permanent deck sizes ranged from {summary['deck_size_range'][0]} to {summary['deck_size_range'][1]} cards.",
        f"- Search budget truncated {summary['search_budget_cuts']} searches; {summary['games_over_ten_card_subset_cap']} matches reached hands larger than the ten-card selection cap. These limits affect strategic strength, not the legality/invariant checks.",'',
        '## Win rates','',
        '| Cohort | Games | Player wins | Opponent wins | Draws | Player win rate |',
        '|---|---:|---:|---:|---:|---:|']
    for name,stats in [('No CPU pressure',summary['neutral']),('Normal CPU pressure',summary['pressure'])]:
        lines.append(f"| {name} | {stats['games']} | {stats['wins'][0]} | {stats['wins'][1]} | {stats['draws']} | {stats['seat0_rate']:.1%} |")
    stats=summary['neutral'];sign=summary['neutral_paired_sign']
    lines+=['',f"Neutral round starters won {stats['starter_rate']:.1%} of decisive rounds (95% Wilson interval {stats['starter_ci'][0]:.1%}–{stats['starter_ci'][1]:.1%}).",
        f"Neutral paired swaps: {sign['favors_seat0']} pairs favour seat 0, {sign['favors_seat1']} favour seat 1, {sign['balanced_pairs']} split/balance; two-sided sign-test p={sign['two_sided_sign_p']:.3f}.",'',
        'Normal CPU pressure is a deliberate campaign advantage and must not be interpreted as a turn-order bug.','',
        '| Stage with normal pressure | Games | Opponent wins | Opponent win rate |','|---|---:|---:|---:|']
    for stage,stats in summary['pressure_by_stage'].items(): lines.append(f"| {stage} | {stats['games']} | {stats['wins'][1]} | {1-stats['seat0_rate']:.1%} |")
    lines+=['','## Special-effect coverage','','The ownership rates below are correlations in the neutral cohort, not isolated estimates of a card\'s causal strength. Effects coexist with different Jokers, family upgrades, monster identities and strengths. Some effects are played infrequently; use these numbers to select further tests, not to justify automatic nerfs.','',
        '| Effect | Bought across all games | Played across all games | Neutral owners | Neutral owner wins |','|---|---:|---:|---:|---:|']
    for effect in NAMES:
        stats=effect_owners[effect]
        lines.append(f"| {effect.title()} | {bought[effect]} | {played[effect]} | {stats['appearances']} | {stats['wins']} |")
    lines+=['','## Joker-build coverage','','| Preset | Neutral appearances | Wins | Win rate |','|---|---:|---:|---:|']
    for build,stats in sorted(build_stats.items(),key=lambda kv:kv[1]['wins']/kv[1]['appearances'],reverse=True): lines.append(f"| {build} | {stats['appearances']} | {stats['wins']} | {stats['wins']/stats['appearances']:.1%} |")
    lines+=['','## Limits','','These simulations validate runtime rules and surface balance signals. They do not prove every card is equally strong, reproduce human tactics, test every possible 1,479-card catalogue combination, or replace UI/audio checks. Save/resume and every owner/effect/strength combination were covered by the separate focused special-card tests.','',
        'Raw records: `stage-cards-500-matches.json`, `stage-cards-500-matches.csv`, and four worker JSON files.']
    (REPORTS/'stage-cards-500-report.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')
    print(json.dumps({k:summary[k] for k in ['games','checks','boss_settlement_checks','neutral','pressure','neutral_paired_sign','stage_card_shops','god_purity_checks','search_budget_cuts','games_over_ten_card_subset_cap','pressure_by_stage']},indent=2))

if __name__=='__main__': main()
