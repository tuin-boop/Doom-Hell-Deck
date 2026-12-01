# Button help audit

The shared button helper now describes each fixed control and handles dynamic prices, pack editions, settings, collection pages and practice screens. The old generic fallback is removed; unknown labels do not invent a tooltip. Empty artwork buttons and quiz answers keep the richer help supplied by their own screens.

The audit extracted button calls throughout the scripts and checked 152 distinct fixed labels, then added representative generated labels for prices, settings, tiers, editions, powers and final-turn actions. `scripts/button_help_test.gd` checks coverage, context-sensitive quiz/navigation text and real reasons for disabled gameplay and purchase controls.

The final fixture set covers 191 labels across the main menu, shops, quiz, tutorial, settings, collections and Hell Deck controls. The High Scores tooltip was also rendered and inspected in the native game. Quiz answer-specific help passed its separate 500-question check.
