# Poker round breakdown

Every completed Poker duel and solo boss result has an optional Round Breakdown button centred inside the result panel. It opens a modal without advancing the round. Click a play on the left to inspect its actual cards, hand level, final Chips and Mult, points, and scoring steps. The list includes both players in play order; solo bosses show only the player and the boss target. Inactive Jokers appear grey, blocked boss plays show their exact warning, and the footer shows round penalties if applicable. Totals, best recorded hands, plays and discards used are also shown.

Mouse wheel, arrow keys and Previous/Next scroll long scoring traces. Close or Escape/Enter returns to the result. Underlying controls and autoplay stay suspended while the modal is open. The Ogre result remark also hides while inspecting the breakdown.

Scoring is not replayed for the interface: each successful `play` records a deep copy of its cards and the already-resolved scoring result before the usual save. This preserves actual random rolls, hand levels, card enhancements, stamp bonuses, growth, Joker order, retriggers and inactive effects. Records are optional save fields and survive counting save/resume without duplication. Starting a new round clears the log. Old saves without history retain their totals and display an explicit warning; plays made after updating are recorded normally. The interface never guesses missing past plays.

The result footer button is fully enclosed by either result-panel layout. The Run Info control now contains its Hold Click or Space shortcut, with a clear gap above Menu.

Validation: exact 852-point Royal Crown Flush, actual Loaded Dice totals, immutable play snapshots, eight-play round totals, counting save/resume without duplication, optional input controls without score/cash/RNG changes, legacy warning, next-round reset, blocked boss plays and long-trace scrolling. Counting, solo-boss and 25-duel regression suites pass. A Godot 4.7.2 release-template probe recorded eight plays and captured result, player/rival details, legacy state and a blocked solo-boss breakdown. Captures are `captures/round-breakdown-*.png`.
