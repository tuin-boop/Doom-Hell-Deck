# Poker round-score feedback

Poker uses matching blue and purple score boxes, the rival's identity, large
totals, and bars showing each player's share of the combined round score.
Bars follow displayed counting values rather than jumping to the final score.

Fire celebrates exceptional individual scoring hands. For each player:

- Threshold = max(300, 1.6 × median of their last eight completed positive hands).
- The threshold is fixed before counting the next hand and stored with that play.
- Heat = smoothstep(threshold, 2.5 × threshold, current counted hand points),
  capped by the hand's final awarded points. No heat at or below the threshold.
- Only that player's score box ignites, alongside Chips and Mult. Existing fire
  audio follows the same heat. Flames fade after counting and reset on the next
  scoring play, avoiding a weak rival hand inheriting someone else's flames.
- Round totals never generate fire. The cosmetic history carries between rounds
  and saves, resets for a new run, and does not affect scores, AI or RNG.

For example, typical 1,000-point hands raise the threshold to 1,600. A 2,400-point
hand creates moderate fire; 4,000 reaches full intensity. A single extreme outlier
does not dominate the median. With no history, the starting threshold is 300.

Validation: `scripts/poker_score_fire_test.gd`, ten existing Poker/UI regression
checks, and native normal/fire screenshots in `captures/poker-score-*.png`.
