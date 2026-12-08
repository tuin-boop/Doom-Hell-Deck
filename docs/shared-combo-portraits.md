# Shared Combo opponent portraits and Karen

Monster Combos uses the Poker opponent artwork: 16 Goblins, 16 Orcs, 16 Ogres, and all 23 named rare guests including Karen. Rare encounters have a shared 5% chance; race/name/index selection uses cosmetic RNG only. Portraits use the same inward flip mapping and integer pixel scaling. A framed upper-right panel shows the rival name, floating portrait and turn status without overlapping the Joker drawer or table.

Identity stays fixed between rounds and survives save/resume. A won stage selects a new opponent when continuing after the stage shop. Tied stages retain their opponent. Saved portrait index is optional; legacy saves derive a stable index from saved name/race/stage. Legacy imp/tuin/baron aliases remain supported.

Karen is extra guest index 22, available in both Poker and Combo rare pools. Her supplied pixels are preserved. No scoring or opponent strategy changes.

Atlas images are flattened to their selected face before CanvasTexture wrapping; otherwise Godot samples the whole atlas in that path. The cropped textures are cached.

Validation: source tests cover 2,000 selections (111 rare), all race pools, gameplay RNG isolation, stable rounds, save/load, old saves without index, next-stage refresh and panel layout. Poker portrait regression passed. Actual Godot 4.7.2 release loads all 71 portraits, matches Karen source pixels and each flattened face, and renders Goblin/Orc/Ogre/Karen/Riley in Combo plus Karen in Poker. Captures inspected; isolated profiles only.

Build: builds/OgreAndOdds-SharedPortraits.exe and builds/OgreAndOdds.exe. Captures: captures/combo-rival-*.png and captures/poker-rival-karen.png.
