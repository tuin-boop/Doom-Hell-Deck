# Standard monster artwork

All 20 normal monster portraits now use the supplied 256×256 sheet (16 exact 64×64 tiles) and four individual PNGs (Pixie, Satyr, Dryad, Owlbear). Monster IDs, points, families and rules are unchanged. Standard sprites use sharp filtering.

Removed original_16bit source sprites, import metadata and matching texture caches, along with the superseded detailed artwork for all twenty creatures. No temporary placeholder remains. The legacy 16-bit gallery choice is removed; remaining skin IDs are stable and old retro settings migrate to Monsters. Original flags remain inert for compatibility. Historical executables are retained. The final PCK excludes old original_16bit resources.

Tests: six-skin selection and retired-style migration; monster sorting; all 17 new Joker scoring regressions. Real Godot 4.7.2 release verified all twenty imported textures against opaque source pixels, confirmed original_16bit directory absent and legacy toggle ineffective, rendered actual Combo hand/hover faces plus all twenty cards, and verified Crisp Poker remains selected. Screenshots inspected. Tests used isolated profiles; user saves untouched.

Build: builds/OgreAndOdds-StandardMonsters.exe, copied to builds/OgreAndOdds.exe. All 17 newly approved Poker Jokers are included. Capture: captures/monster-combos-all-20-art-standard.png. Log: builds/release-standard-monsters.log.
