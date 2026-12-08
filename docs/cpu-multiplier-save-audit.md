Saved CPU multiplier check
==========================

Read-only inspection of the saved Rukka the Orc run, Stage 1 / Round 4.
A workspace snapshot was used for the replay; the real save was not changed.

The CPU's first play was a level-3 Diamond Flush: 4♦, 10♦, Q♦, K♦, A♦.

| Component | Result |
| --- | --- |
| Level-3 Flush base | 95 Chips × 10 Mult |
| Five card values | +45 Chips |
| Greedy Joker: five scoring Diamonds | +75 Chips |
| Vampire growth before the hand | ×1.44 |
| Queen and King score | +0.08 to Vampire, reaching ×1.52 |
| Final calculation | 215 Chips × (10 × 1.52) = 3,268 points |

The final Mult counter was 15.2. The Vampire itself was ×1.52, with no edition
or stamps on either CPU Joker. The recorded hand level, cards and Joker
progress reproduced the saved 3,268 points exactly through the game scorer.
Full machine-readable event trace: reports/cpu-multiplier-audit.json.

Presentation changes
--------------------
The per-hand FX_victory stinger was removed; coin/card and Mult hit sounds stay.
Card beats are 0.65 s; active Joker beats 0.90 s; the final point transfer is
1.85 s. Holding left click still deliberately accelerates counting.
After the deck shuffle, round totals count gradually over 1.8 s, and rewards
count at 4 coins/s after a short lead-in. These are cosmetic numbers only;
actual scores, payouts and RNG are unchanged. Reloaded results show their
already-committed totals without paying again.
