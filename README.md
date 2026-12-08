# Ogre & Odds

A Godot fantasy card game with two modes: **Monster Combos** and **Poker Duel**. Build a Joker collection, upgrade your deck and survive increasingly difficult stages.

## Windows download

Download **OgreAndOdds-v0.6.0-Windows.zip** from the [v0.6.0 release](https://github.com/tuin-boop/Doom-Hell-Deck/releases/tag/v0.6.0), extract it and run **OgreAndOdds.exe**. No Godot or .NET installation is needed.

The repository retains its original name. [Previous Hellatro and Hell Deck releases](https://github.com/tuin-boop/Doom-Hell-Deck/releases) remain available unchanged.

## v0.6.0 — Poker Duel & Fantasy Refresh

- Poker Duel: Chips × Mult scoring, 55 Poker Jokers, four plays and four discards, competing CPU builds, solo target-score bosses and separate high scores.
- Shops with direct offers, choice packs, permanent card/hand/Joker upgrades, half-price sales and occasional $10 vouchers.
- Sequential scoring animations and audio, targeted Joker effects, hand-level rarity edges, round breakdowns and boss celebrations.
- Twenty standard pixel-art monsters and shared named opponent portraits, with rare guests including Riley and Karen. Opponents remain consistent throughout each stage.
- Six Poker skins with matching backs, sharp new pack art at 2× size, graphics/audio settings and save management.
- Monster Combos retains its own run, coin shop, Field Guide, named teams and five monster families.
- Retired hidden Hell Deck mode, old monster art sets and WAD-dependent content removed. No Doom WAD is required.

See the [release notes and validation](docs/releases/v0.6.0.md), [Poker rules](docs/poker-mode.md), [new Joker abilities](docs/seventeen-new-poker-jokers.md) and [shared portraits](docs/shared-combo-portraits.md).

## Controls

**Poker:** select one to five cards; Enter plays them. Use Discard, or sort by rank/suit. Drag across cards to select several. Hold Space to inspect run information, remaining cards and poker rules. Jokers count left to right; click two to swap their order. Hold left-click for faster counting.

**Monster Combos:** select cards and drag them onto the table or press Play Selection. Right-click a selection to inspect its combo and expected points. Draw / Pass refills the hand. Hold Space for run details and Jokers. The Field Guide explains recipes, families, upgrades and bosses.

Each mode has its own resumable run. Save-management controls are in Options. `JOHNROMEROGOD` toggles hints and `JOHNROMEROAI` toggles spectator autoplay.

## Saves

Current builds save to `%APPDATA%\Godot\app_userdata\Ogre & Odds`. Legacy saves/settings migrate where supported. Existing monster and Joker IDs are preserved, and retired art settings fall back to the standard artwork. Player saves are not included in downloads.

## Source and credits

Open `project.godot` with Godot 4.5 or later. Release rendering is checked with the native Windows Godot 4.7.2 export template. Generated builds and local test profiles are excluded from Git.

Monster portraits and selected icons/cursors are by Franuka; see [asset credits](assets/FRANUKA-CREDITS.txt). Additional artwork is user-supplied or generated for this project. Audio provenance, including retained third-party presentation audio, is recorded in [presentation sources](assets/presentation/SOURCE.txt).

Made with Godot Engine under the MIT license. See [Godot license and third-party notices](https://godotengine.org/license/) and the [bundled acknowledgment](assets/GODOT-LICENSE.txt).
