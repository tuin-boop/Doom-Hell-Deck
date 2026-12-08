# Simplified Poker layout

Poker's table now has an open centre, with no large table frame or repeated
selection instructions. The playing hand is 164 × 224 instead of 130 × 178
(about 26% larger). Player Jokers run across the top at 174 × 218 instead of
128 × 145. The rival's Joker portraits sit beside its score in the sidebar and
retain ability tooltips and activation effects.

A single left sidebar groups scores, share bars, larger Chips and Mult counters,
the current hand's points, remaining plays/discards, gold and menu controls.
Played cards are larger and land in the centre. Card-flight origins, discard
effects, Joker links, raised selection and sorting use the new geometry.
Joker activation amounts sit inside their cards, avoiding the boss-rule banner.

Selected cards rise 44 logical pixels while keeping their normal fan angle and
left-to-right stacking. Selection no longer adds a gold outline or changes the
stack according to click order. Matching reverse-order hit tests preserve the
visible top-left rank and suit corners. The selection fan test covers adjacent
cards selected in either order and selection identity after sorting.

Drag horizontally across the hand to sweep-select up to five cards. Starting
on a selected card sweeps cards out of the selection. Frozen hit regions and
segment sampling keep quick gestures stable as the cards rise; backtracking
does not toggle cards repeatedly. An upward drag retains group drag-to-play.

From the second shop onward, the second pack slot has a 40% chance to offer an
Upgrade Pack instead of a hand-level pack. It costs $4, reveals two random
eligible owned Joker/card upgrades and lets the player choose one. Each target
can receive three stamps: the supplied bronze, silver and gold graphics overlap
with the newest on top. Each Joker stamp adds +2 Mult when its ability triggers;
each card stamp adds +4 Mult when it scores, including retriggers. Upgrades last
for the run, are saved, and modify existing copies. The stamp slam and return
animation uses seal/impact sounds. Rival choices use only its own eligible targets.

Individual Joker ability tooltips take precedence over the row-order hint, which
is restricted to the YOUR JOKERS heading.

Holding Space opens the existing deck/rules/details inspector. Holding the Run
Info button does the same; releasing the pointer anywhere closes it. Game state
stays frozen while inspecting. Boss entrances and blocked-hand warnings remain.

Poker no longer displays Ogre tips or plays Ogre speech, including in its shop.
Other modes retain their guide. Shared Joker texture lookup supplies full cards
and compact rival portraits without changing their artwork or skin selection.

Validation: ten Poker/UI regression checks, the targeted simple-layout check,
the 26-base/130-identity active-Joker check and native captures of play,
selection, counting, inspector, boss entrance/rule and shop all passed.
Native uncapped render tests with five Jokers per side averaged 218 FPS at the
table, 199 FPS during dissolves and 200 FPS during Space transitions, on the
RTX 5070 at 1296 × 846. This measures rendering, not every possible play or GPU.
All sampled interactive frames stayed within the 60 FPS frame budget; individual
Space frames exceeded the tighter 144 FPS budget. Normal VSync is retained.

Captures: `captures/poker-simple-*.png`. Raw timings:
`reports/poker-ui-performance-simple.json`.
