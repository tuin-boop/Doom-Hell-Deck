# Upgraded hand edges

Only the scoring cards laid on the Poker table show level borders. Level 1 remains plain; levels 2–3 are blue, 4–6 purple, 7–9 gold, and 10+ have an animated rainbow rim. Rims follow each skin silhouette, add a restrained glow and travelling highlight, and leave all printed ranks, pips and artwork unchanged. They start when each card lands, follow its hits/idle motion, and fade when it clears. Kicker cards and blocked zero-point hands stay plain. Held cards, shop offers, guide examples, breakdown thumbnails, discard/deal flights and Jokers do not inherit these borders.

The played hand stores its actual level in the existing pending dictionary, so save/resume and clearing use the same level. Older counting saves fall back to the existing owner hand level. This is purely visual and does not change scoring, upgrades, RNG, sounds or counting speed. The table caption shows the hand and level; its base scoring beat separately displays base Chips and Mult.

Validation: tier boundaries and rainbow time/position changes; only scoring pair cards; all seven skin contours; unchanged scored points, money, progress and RNG; count save/resume, clearing and legacy fallback; zero-score suppression. The Godot 4.7.2 release renderer was checked at levels 1, 2, 4, 7 and 10, with two rainbow phases and all seven card skins. Captures are `captures/hand-level-edge-*.png`.
