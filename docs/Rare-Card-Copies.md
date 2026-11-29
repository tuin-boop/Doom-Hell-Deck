# Rare cards and Spider Dominion

Spider Dominion is two Spider Masterminds and one Arachnotron: 35 base points. Additional copies of either member reinforce it for +15 each. It uses Named Teams upgrades and appears in the Field Guide and John Romero God hints. Spider Nest can extend into it.

Starting in stage 2, each new 69-card round deck contains exactly three or four special copies. This cap never increases with later stages. Romero stays unchanged. The shared deck is shuffled before dealing: both players draw from the same pool and use the same effects. A marked monster still has its usual rank, identity and printed damage type.

| Effect | Probability among specials | Effect when newly played |
| --- | ---: | --- |
| Golden | 30% | +4 points |
| Amethyst | 30% | +8 for starting a new combo; none on extensions |
| Prismatic | 25% | Matches the other cards' damage type for a Flush of 3+ cards; the resulting type locks on the table |
| Cursed | 8% | Lose half that card's equal share of the play's base gain, rounded up |
| Leech-marked | 7% | Opponent receives +4 points; the player's score is unchanged |

Curses apply to the base increase earned by the current play, before other bonuses. For example, an Imp pair earns 10 base: one Cursed Imp loses 3 (half of its 5-point share, rounded up), leaving 7 plus normal bonuses. Existing table cards do not trigger again on extensions. Multiple curses each lose their own share; total loss cannot exceed the base gain.

Prismatic changes only Flush eligibility. It cannot replace a missing named monster, rank, pair or Apocalypse damage type. Printed damage types still drive other bonuses and Joker abilities. Romero's chosen identity remains locked, including within Prismatic Flushes.

Effects are stored in each card token and persist through sorting, drawing, table animations and saved runs. Cursed and Leech-marked cards cannot be discarded by either player. A selection containing one is rejected without spending a discard use or replacing any cards. Golden, Amethyst and Prismatic copies can still be discarded. Existing saves load normally and receive the new rare-copy distribution on the next round. Hover marked cards for details. Flowing colored ribbons, glints and red veins identify the five effects.

Run `scripts/card_traits_test.gd` with Godot headless for scoring, identity, rarity and save checks.
