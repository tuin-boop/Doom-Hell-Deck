# Poker rival balance: 100 paired full runs

Tested 8 December 2026. All 100 original runs and all 100 final runs completed. An intermediate 100-run candidate was also tested before smoothing the stage-two jump. Each comparison uses the same seeds. First-stage duel records match exactly across all 100 paired runs. No user save was loaded or modified.

The original fresh-rival implementation was too weak after the opening: the CPU won only 4.9% of stage-three rounds and almost none at stages four and five. The player carried accumulated levels, editions, stamps and growth while each rival started undertrained.

The revised rivals have fixed stage-based training, more coherent starting assets, and gradually introduced stamps, editions and growth. Stage two begins below its upgrade cap to avoid the sharper jump seen in the intermediate candidate. Normal card, Joker and scoring rules still apply. The CPU cannot read the player hand or draw pile; stage training does not inspect the player build or score.

| Stage | Runs reaching it, revised | CPU round wins, original | CPU round wins, revised |
|---|---:|---:|---:|
| 1 | 100 | 22.3% | 22.3% |
| 2 | 83 | 12.8% | 36.0% |
| 3 | 52 | 4.9% | 38.6% |
| 4 | 34 | 0.5% | 20.5% |
| 5 | 27 | 0.0% | 38.0% |
| 6 | 16 | 2.8% | 22.2% |
| 7 | 13 | 0.0% | 19.6% |
| 8 | 6 | 0.0% | 14.3% |
| 9 | 3 | — | 0.0% |
| 10 | 1 | — | 0.0% |

Final sample: 1,459 rounds and 15,688 play/discard decisions. Median stage reached: 3 (original: 6). Furthest: stage 10, with nine bosses defeated; original furthest was stage 8. The best final run scored 11,149,954, with a highest single hand of 336,681. All runs ended naturally, below the stage-25 safety cap. Of final runs, 78 ended against a CPU and 22 against a boss. These are run-ending causes, not individual round win rates.

Assessment: the revised early rivals have a meaningful chance to win without making the first stage harder. The observed progression is not strictly monotonic: stage four remains a softer matchup, and late-stage survivors still overpower some rivals. Only six runs reached stage eight and three reached stage nine, so the late-game curve remains uncertain. Bosses were unchanged; the stage-seven hand lock still challenges the benchmark, but stronger builds that survive more competitive duels can pass it.

This is an AI-versus-AI benchmark with normal shops, spending, selling, discards, Jokers, vouchers and solo bosses. It skips cosmetic waits, sound and save writes. The player agent uses short-term scoring and discard heuristics, so these results are not human win rates or a guarantee of balance. Later-stage samples contain only surviving builds.

Reproduce: `python tools/run_stage_rivals_100.py --label stage-rivals-final-100`, then `python tools/report_stage_rivals_100.py stage-rivals-final-100`. Run with the configured Python runtime if Python is not on PATH. The runner uses isolated profiles. Raw seeded results and JSON summaries are under `reports/`.

Build: `builds/OgreAndOdds-RivalBalance.exe`. Stage spawning, save continuity, independent shops, CPU trading and solo-boss regression checks passed; the packed build passed stage-rival tests and launch verification.
