# Ogre & Odds resource cleanup

The active game no longer reads or packages Doom WADs, the selected Doom/Wolf monster packs, Daisy, Doom opponent portraits, old commander portraits, the Doom scenery, or sampled NashGore voxels. The hidden Hell Deck beta entry and battle launches have been retired. Historical Hellatro executables and GitHub releases have not been changed.

## Replacements

- Eighteen original synthesized WAV effects, generated reproducibly by `tools/generate_game_sounds.py`, replace the WAD sound cues. Existing card, chip, pack, score-fire and ogre-voice presentation sounds remain.
- Original diamond rune motes replace scoring projectiles. Procedural six-color gemstone particles replace sampled gore voxels. Charge and refill icons are original SVGs; the static background option uses original felt artwork.
- Ogre and Goblin replace Baron and Imp opponent portraits. The supplied Tuin portrait stays. The three opponents retain equal selection chances; the old saved portrait identifiers map to the replacements.
- All twenty monsters retain high-quality and original 16-bit styles. Active Joker artwork is unchanged, with filenames updated to its actual new identities. Terminator remains as requested.

Current saves use `%APPDATA%\Godot\app_userdata\Ogre & Odds`. The first launch copies existing run/profile/training/settings files from the older folder when their new counterparts do not exist; it does not alter or delete the originals.

Retired resources are preserved locally under the ignored `art/originals/retired-hell-deck` directory, which Godot does not import. They are outside the active asset tree and excluded from exports. Original audio can be auditioned in `tools/sound_preview/index.html`.

## Validation

- Resource audit: no WADs in active assets, no archive loaders, no missing fixed resource references, no original Doom audio keys in the sound bank.
- Gameplay checks: current Jokers, all monster families, named-team clarity, removed Border Guard, all pack covers, ogre speech, all tutorial chapters, combo group links, both artwork styles and persistent settings.
- Native checks: hover rendering, rune/gem celebration capture, and decoded output from six representative original effects.
- Preservation check: all 61 historical local Hellatro executables retain their recorded sizes and timestamps.

This records the Doom cleanup; it does not change the provenance of the separately retained presentation library, soundtrack, supplied artwork or guest character.
