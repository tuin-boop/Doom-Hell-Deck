Poker hand rewards
==================

Starting values continue to match the supplied reference. Level growth now
preserves the hand hierarchy at equal levels for base Chips, Mult and their
product. Cards, enhancements and Joker builds still contribute to final scores.

| Hand | Level 1 Chips × Mult | Gain per level |
| --- | --- | --- |
| High Card | 5 × 1 | +10 Chips, +1 Mult |
| Pair | 10 × 2 | +15 Chips, +1 Mult |
| Two Pair | 20 × 2 | +20 Chips, +1 Mult |
| Three of a Kind | 30 × 3 | +20 Chips, +2 Mult |
| Straight | 30 × 4 | +30 Chips, +3 Mult |
| Flush | 35 × 4 | +30 Chips, +3 Mult |
| Full House | 40 × 4 | +35 Chips, +3 Mult |
| Four of a Kind | 60 × 7 | +40 Chips, +4 Mult |
| Straight Flush | 100 × 8 | +50 Chips, +5 Mult |
| Five of a Kind | 120 × 12 | +60 Chips, +6 Mult |
| Flush House | 140 × 14 | +70 Chips, +7 Mult |
| Flush Five | 160 × 16 | +80 Chips, +8 Mult |

For example, Full House starts at 40 × 4, then 75 × 7 at level 2,
then 110 × 10 at level 3, before card/Joker bonuses. Its old level gain
was +25 Chips and +2 Mult. All existing saved hand levels are retained.

Holding Space now shows current levels and starting Chips/Mult in the right
hand guide, with the same current values on the Poker Rules page. The static
guide cache refreshes when any hand level changes.

Crisp Joker titles and edition labels are larger; Torn Joker's title and
rarity/edition text are enlarged too, while the printed JOKER side letters
and existing art placement remain intact.

Validation checks all twelve tiers at levels 1–100, strict increases on every
level, the actual Full House scoring trace, saved levels, Dagger versus Full
House, and all current Joker/edition trace combinations. Visual captures cover
both guides, larger labels and live cache invalidation.
