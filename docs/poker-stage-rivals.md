# Poker stage rivals

Each stage has a fresh Goblin, Orc or Ogre rival. The first 18 names do not repeat, and the first nine strategy themes do not repeat. These are deterministic for the run without consuming the card-dealing random stream. The player retains their entire build and gold. The rival keeps its build between duel rounds and is replaced only after the solo boss is defeated.

| Stage | Rank | Starting gold | Starting Jokers | Maximum discard searches per round | Hand upgrade cap |
|---|---|---:|---:|---:|---:|
| 1 | Rookie | 6 | 0 | 2 | 2 |
| 2 | Challenger | 10 | 2 | 3 | 3 |
| 3 | Veteran | 12 | 3 | 4 | 5 |
| 4 | Expert | 14 | 4 | 4 | 6 |
| 5 | Champion | 16 | 5 | 4 | 7 |
| 6+ | Master | 18–26 | 5 | Up to available discards | Stage + 2 |

Search limits constrain AI decisions; they do not reduce the player's four discards. Later rivals receive fixed training at stage entry: all hand levels rise by `1 + floor((stage - 1) × 0.6)`, with a stronger primary and secondary hand. The primary starts at level 1 in stage 1, level 2 in stage 2, then stage + 2. Editions appear gradually (Foil from stage 2, Holographic from stage 4, Prismatic from stage 5); Joker stamps start at stage 3, silver at stage 5 and gold at stage 7. A later Vampire or Professor begins with some earned growth rather than resetting to an uncharged starter. These visible assets use normal scoring and remain subject to normal caps. No training value depends on the player's build, score, gold or hand. Strategy themes cover pairs, straights, full houses, diamonds, spades, clubs, low ranks, face cards and balanced builds. Shop planning favors the rival's theme but still evaluates its actual deck and build. Selling and replacement remain available.

Existing saves preserve the current opponent and its rules until the next stage. New runs use the gentler first stage immediately. No existing save is reset or rewritten by this change.

Validation: stage transitions preserve the player and reset only the rival, within-stage continuity, save/resume and legacy migration, unique names/themes, rising starting builds, upgrade/search limits, and unchanged gameplay RNG. The 200 independent-shop fairness regression passes. Full-run balance results are in `reports/poker-stage-rivals-100-summary.json` (original) and `reports/poker-stage-rivals-final-100-summary.json` (revised). These are AI benchmarks rather than estimates of human win rates.
