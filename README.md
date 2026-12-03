# Ogre & Odds

A Godot 4 fantasy card game: build monster combinations, recruit Jokers, upgrade your deck and win best-of-five stages in an endless run.

## Windows download

Download **OgreAndOdds-v0.5.0-Windows.zip** from [Releases](https://github.com/tuin-boop/Doom-Hell-Deck/releases/tag/v0.5.0), extract it, and run **OgreAndOdds.exe**. No Godot or .NET installation is needed to play.

The repository retains its original name. **All previous Hellatro and Hell Deck releases remain available** in the [release history](https://github.com/tuin-boop/Doom-Hell-Deck/releases). Previous documentation is archived in [Hellatro v0.4.3 README](docs/hellatro-v0.4.3-README.md).

## v0.5.0 — Fantasy Cards & Ogre Guide

- New logo, fitted startup splash, Windows icon and compact animated 3D ogre guide.
- Twenty monster identities across Bog Dwellers, Desertic, Wildlings, Undead and Feywild. Each player starts with an identical 81-card personal deck; stage-shop purchases customize the buyer's future deck.
- Twenty-six active base Jokers and 104 upgraded variants, including the latest Cake and Voodoo Doll artwork. Terminator remains as the retained guest Joker.
- Nine medieval pack covers: Joker, spellbook Upgrade and Combo packs, each in green Standard, blue Rare and gold Legendary. Previews and opening effects preserve their proportions.
- Gold skull stamps identify rank-6+ Heavy cards. Smaller monster portraits, clearer lettering and family suit symbols.
- Named Teams show their monster recipes separately from Family Combos. Wild Alliance is **Feybound Pact**: Owlbear + Satyr + Orc. Reinforcement means extra copies of the listed members; its scoring is unchanged. Border Guard was removed.
- Fantasy round-bonus artwork, Round Charms and audible score-box fire.
- Typewriter captions with rapid, shuffled ogre gibberish. All 11 clips cycle in random order during a voiced message. A shared three-minute cooldown applies; captions continue silently during cooldown.
- Updated tutorial, quiz, Field Guide, CPU evaluation and God hints for the current roster.

See [release notes and validation](docs/releases/v0.5.0.md), the [illustrated Joker checklist](docs/joker-redesign.html) and the [complete Joker catalogue](docs/joker-catalogue.html).

For playing-card PNGs without Jokers, use the [small PHP artwork gallery](tools/card_graphics/README.md), or open its [standalone HTML preview](tools/card_graphics/index.html). It includes search, family filters, pixel zoom, enlargement and PNG downloads.

## Controls and help

- Left-click cards to select them; drag the selection onto the table or press **Play Selection**.
- Right-click a selection to inspect its combo and expected points. **Draw / Pass** refills your hand and clears the table. Sorting is free.
- Hold **Space** for run details, Jokers and powers. Hold left-click while Joker bonuses count for 2.75× speed.
- **How to Play** includes a 28-chapter tutorial and randomized combo quiz. The Field Guide explains recipes, families, upgrades and bosses.
- `JOHNROMEROGOD` toggles hints; `JOHNROMEROAI` toggles AI-versus-AI spectator play. `JOHNROMEROBETA` reveals the older Hell Deck mode.

## Saves and earlier versions

This build still uses the legacy Windows save folder: `%APPDATA%\Godot\app_userdata\DOOM- Hell Deck`.

`hellatro_run.cfg` contains the current run; `hellatro_profile.cfg` contains coins, unlocks and records. An older Hellatro EXE shares these files, and older builds may interpret newer saved card IDs differently. Back up the save folder before switching versions. Copying an EXE alone does not copy its saves.

## Optional legacy Doom resources

The public download and repository exclude **DOOM2.WAD**. The fantasy monster roster, Joker artwork, packs and ogre guide are bundled. Legacy artwork/sounds and the hidden Hell Deck mode can still use your own Doom resources: place your own `DOOM2.WAD` beside the EXE, use a supported Steam installation, or set `DOOM_WAD` to its path. This beta is the ongoing fantasy conversion, with retained guest/legacy content.

## Source and credits

Open `project.godot` with Godot 4.5 or later. Windows exports use the custom icon template prepared by `tools/build_windows_icon_template.py`; template binaries and exported builds are local build outputs. Native rendering/audio checks use Godot 4.5.2 on Windows.

Monster portraits and selected icons/cursors are by Franuka; see [asset credits](assets/FRANUKA-CREDITS.txt). Additional artwork is user-supplied or generated for this project. Audio provenance is recorded in [presentation sources](assets/presentation/SOURCE.txt).

Made with Godot Engine, available under the MIT license. See [Godot license and third-party notices](https://godotengine.org/license/) and the [bundled acknowledgment](assets/GODOT-LICENSE.txt).
