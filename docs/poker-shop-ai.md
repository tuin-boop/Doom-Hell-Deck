# Independent Poker shops

New Poker runs start with no Jokers on either side and $8 each. The two-purchase
limit and normal shop prices still apply.

Previously both sides received deep copies of the same four offers, including
identical pre-generated pack choices. Both sides also started with Wildling.
That combination made independent decisions appear to copy the player.

The rival now receives separately generated offers. Its private shop stream is
seeded by the saved run/shop seed, stage, round and its own reroll count. Human
pack choices, purchases and extra RNG calls do not change that stream. Existing
saved shared shops are separated when entered; existing earned builds remain.

The purchase planner evaluates its own deck's suit, low-rank and face-card
composition, existing Joker synergies and growth, editions, hand levels, current
public suit/face boss, affordability and replacement value. A stable soft
preference for sets, flushes, straights or flexibility breaks close choices;
existing investments can outweigh it. It reassesses after each purchase and
arranges additive Jokers before multiplicative ones. It can keep its money when
the available replacements are weaker.

Sealed packs are valued using the expected best of two choices from the reward
pool. The planner cannot inspect actual sealed contents. After paying, it chooses
the revealed reward that fits its own build, or skips if both are inferior.
The planner does not inspect the human's purchases, hand, draw-pile order or
Joker collection. The existing hand planner continues to maximize actual scoring
under the rival's purchased upgrades and Jokers.

Independent random inventories can occasionally overlap; there is no rule that
forces the rival to avoid something merely because the human bought it.

## Validation

`scripts/poker_shop_ai_test.gd` runs 200 seeded shops and checks private inventory
generation, independence from player actions, suit synergy, hand investment,
pack choices, weaker-replacement refusal, sealed-pack fairness, empty starts,
ordering and saved shop identity. All 200 seeds produced different inventories
and different Joker pack pairs for the two sides. Ten existing gameplay/UI
regression checks also passed. Native captures verify the empty starting row and
the rival's purchased build during play.
