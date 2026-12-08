# Poker balance audit — 3 December 2026

## Method

600 simulated best-of-five matches: 200 baseline, 200 first-pass tuning, and 200 final verification. The final pass repeats the baseline seeds, seat-swapped matchups and loadout configurations. Each pass covers all 26 Poker Jokers. The real Poker controller, hand evaluator, score engine, CPU subset planner, discard actions, growth, card refills and boss rules run without animation delays. A match ends at three round wins; ties replay, with a 12-round guard.

Each 200-match pass contains 104 isolated-Joker-versus-starter matches and 96 mixed-build matches with three or five Jokers per side. Both sides receive the same hand-upgrade level (1 or 3 for isolated tests; 1–3 for mixed builds). Some mixed rows include a Prismatic edition. All ten bosses occur in the corpus. Fixed loadouts deliberately remove shop randomness; these are combat balance tests, not predictions of live player win rates. Economy and rarity are not simulated as purchases.

Per-Joker observations overlap when a build contains several Jokers, and the isolated samples are small. Win rates below are screening signals, not independent causal estimates or proof of perfect balance. Marginal score is the expected score removed by taking one Joker out of the selected hand, with other effects retained.

## Changes

- **ROCKSTAR OGRE**: Encore: +6 Mult when your hand type changes from your previous play. No bonus on your first play.
- **MUG OF BEER**: Another Round: +1 discard each round. Discarding readies +4 Mult for your next play; does not stack.
- **CLOWN GNOME**: Odd Company: +6 Mult when at least three scoring cards have three different suits. Non-scoring cards do not count.
- **GLITCH OGRE**: Signal Swap: add a random +2 to +6 Mult. Previews and CPU planning use the average, +4.
- **TENNIS OGRE**: Rally: retrigger every scoring card once, including its enhancement. Larger hands get more retriggers.
- **TERMINATOR**: Target Acquired: ×2 Mult on Four of a Kind, a Straight Flush or rarer hands; +8 Mult on Three of a Kind or a Full House.
- **GNOME**: Small Fortune: +6 Mult when at least two scoring cards have ranks 2 through 5.
- **MAD OGRE**: Seeing Red: +6 Mult while behind in round points.
- **CHRISTMAS OGRE**: Stocking Filler: +1 Mult per card kept in hand, capped at +6.
- **DAGGER**: Quick Strike: +4 Mult when you play only one or two cards. A cheap boost for small hands.

Dagger now costs $3 (was $5); Christmas Ogre costs $6 (was $8). CPU purchase valuations and saved shop prices follow the changes. The discard stop threshold now scales with hand levels, so a modest upgraded pair no longer clears a fixed early-game 350-point threshold.

The Clown Gnome trigger counts only scoring cards. Terminator recognizes the triplet inside a Full House. Tennis Ogre retriggers all scoring cards and their enhancements, making larger hands valuable. Monster Combos abilities are unchanged.

## Final versus baseline

| Joker | Build appearances | Baseline win rate | Final win rate | Pair share before → after |
|---|---:|---:|---:|---:|
| WILDLING | 140 | 56.4% | 70.0% | 27.3% → 13.4% |
| VAMPIRE | 32 | 34.4% | 71.9% | 30.8% → 14.0% |
| COWBOY | 28 | 39.3% | 46.4% | 36.9% → 8.3% |
| LUCKY OGRE | 40 | 55.0% | 65.0% | 38.6% → 14.3% |
| GREEDY JOKER | 36 | 52.8% | 41.7% | 29.5% → 12.3% |
| PROFESSOR | 40 | 25.0% | 37.5% | 27.8% → 14.1% |
| SWASHBUCKLER | 32 | 53.1% | 62.5% | 32.6% → 10.7% |
| ROCKSTAR OGRE | 40 | 47.5% | 30.0% | 35.3% → 14.2% |
| MUG OF BEER | 34 | 41.2% | 35.3% | 39.0% → 15.6% |
| GOLDEN KEY | 28 | 64.3% | 53.6% | 38.6% → 17.5% |
| AMMO CHEST | 32 | 71.9% | 53.1% | 35.9% → 20.2% |
| CLOWN GNOME | 34 | 47.1% | 38.2% | 56.8% → 12.7% |
| GLITCH OGRE | 28 | 71.4% | 64.3% | 32.0% → 11.8% |
| TENNIS OGRE | 26 | 23.1% | 38.5% | 39.9% → 18.6% |
| HELMET | 32 | 56.2% | 34.4% | 37.4% → 21.9% |
| TERMINATOR | 36 | 25.0% | 41.7% | 27.7% → 14.2% |
| WILDLING SCOUT | 28 | 35.7% | 57.1% | 31.5% → 11.4% |
| GNOME | 30 | 73.3% | 46.7% | 25.0% → 16.2% |
| PORKCHOP | 42 | 61.9% | 64.3% | 27.5% → 10.0% |
| DJINN'S LAMP | 32 | 28.1% | 43.8% | 37.5% → 16.9% |
| MAD OGRE | 30 | 80.0% | 63.3% | 38.3% → 12.6% |
| TORCH | 38 | 39.5% | 57.9% | 21.1% → 14.1% |
| CHRISTMAS OGRE | 30 | 63.3% | 26.7% | 44.1% → 15.8% |
| DAGGER | 46 | 41.3% | 17.4% | 62.6% → 28.1% |
| VOODOO DOLL | 30 | 63.3% | 40.0% | 35.3% → 11.5% |
| CAKE | 32 | 40.6% | 46.9% | 33.1% → 13.1% |

## Hand-level safeguards

- A standard Dagger with the highest possible pair loses to even the lowest plain Full House at equal hand levels 1–10.
- King pair + Dagger: **510 → 180**. Plain 8–8–8–4–4 Full House: **288**.
- On a controlled eight-card fixture containing a Full House, all 26 individual standard Jokers choose the complete Full House. This is a regression fixture, not a universal rule that a Full House always wins.
- A non-scoring third-suit filler cannot activate Clown Gnome.
- Full House triggers five Tennis Ogre retriggers and Terminator’s triplet bonus.
- Traced animation results and silent score calculations agree across all 26 Jokers and all five editions (130 cases).

Strong specialist builds, rare editions and upgraded cards can still let a lower hand beat an unbuilt higher hand. That remains part of Chips × Mult scoring; the changes remove cheap, easy subset bonuses that made throwing away a stronger hand the default.

## Artifacts

Full per-match seeds, lineups, round results, Joker statistics and hand-ladder fixtures are in `reports/poker-balance-baseline.json`, `reports/poker-balance-balanced.json` and `reports/poker-balance-final.json`. Reproduce with `python builds/run_poker_balance.py <label> 200`; original baseline Joker and AI source snapshots are in `reports/poker-jokers-before-balance.txt` and `reports/poker-ai-before-balance.txt`. The final runner uses the checked-in current rules; reproducing the baseline requires the recorded source snapshots. `scripts/poker_balance_test.gd` guards the important hand and trigger relationships.
