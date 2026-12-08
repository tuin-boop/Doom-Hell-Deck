# Poker hand validation — 2026-12-03

The reported Full House showing as Pair could not be reproduced. A Full House requires five selected cards with printed ranks 3+2; monster artwork does not determine poker rank.

## Exhaustive evaluator checks

Production `poker_rules.gd` was compared with an independent fixed-histogram oracle for every standard one-to-five-card combination. The oracle uses a different representation from the production grouped-card evaluator and verifies both category and scoring-card indices.

| Selected cards | Cases |
|---|---:|
| 1 | 52 |
| 2 | 1,326 |
| 3 | 22,100 |
| 4 | 270,725 |
| 5 | 2,598,960 |

All passed. Five-card category counts also matched the independently derived rank/suit combination totals: 1,302,540 High Card; 1,098,240 Pair; 123,552 Two Pair; 54,912 Three of a Kind; 10,200 Straight; 5,108 Flush; 3,744 Full House; 624 Four of a Kind; 40 Straight Flush (including Royal Flush).

An additional 13,936 duplicate-card examples checked Five of a Kind, Flush House and Flush Five, bringing the total to **2,907,099 cases**. Ace-low straights, scoring subsets and Royal Flush naming are covered by these and the targeted Poker suite.

## Interface and scoring checks

Thirteen fixtures cover all twelve categories plus Royal Flush, each in all 120 card orders: **1,560 interface fixtures**. Tests select all five cards through actual mouse press/release handling, sort twice, verify stable selection, compare preview and played scores, and verify the same result for the CPU seat. Known base scores are asserted independently, without Jokers or upgrades. Full House AI selection also passes.

For the same 7–7–7–2–2 hand, selecting just 2–2 correctly previews Pair; selecting just 7–7–7 previews Three of a Kind; selecting all five previews and plays Full House. A native rendered check confirms the five raised cards, Full House preview and played table agree.

The preview now includes the selected-card count and keeps the detected hand visible during sorting. Play-button help explicitly distinguishes printed ranks from monster pictures.

Scripts: `poker_all_hands_test.gd`, `poker_hand_flow_test.gd`, and the existing Poker scoring/counting suites. Machine-readable exhaustive results: `reports/poker-all-hands.json`; interface results: `reports/poker-hand-flow.log`.
