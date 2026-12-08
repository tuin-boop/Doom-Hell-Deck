# Monster Combos art and Poker skins

Poker card skins set `MonsterFamilies.art_hidden` to suppress decorative monsters in Poker. Monster Combos mistakenly consulted that same flag in its creature drawing, name labels and printed paper surface. Selecting Crisp, Classic, Tuin Edition, PixelCards or Aspecs could therefore leave monster cards blank in the other mode.

Monster Combos now always draws its creature portraits, names and paper details. Poker keeps its independent skin flags and normal no-monster rendering. The original/high-quality artwork choice, card values, deck data and saves are preserved.

Reproduced and verified with Godot 4.7.2 release executables: before and after the fix, Crisp was selected and Monster Combos rendered both its live hand and all 20 normal cards through the real card-face/hover renderer. Every creature gained over 1,000 coloured portrait pixels relative to the blank pre-fix image. The subsequent Poker render retained its Crisp selection. Run `tools/verify_monster_art_isolation.py` against the native captures to check the comparison. Captures: `monster-combos-crisp-art-before.png`, `monster-combos-crisp-art-after.png`, `monster-combos-all-20-art-before.png`, `monster-combos-all-20-art-after.png`, and `poker-crisp-art-isolated.png` in `captures/`. No real run was loaded or modified.

Regression notes: card-art settings/gallery, Poker counting and round-history checks, seven-skin level-edge checks and Monster Combos sorting pass. The unrelated legacy `hell_meld_test.gd` could not run because it already contains an invalid spaced variable name (`grand alliance`, line 84); that old test was left unchanged. Release before/after rendering directly verifies this art correction.
