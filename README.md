# DOOM: Hell Deck

A Godot 4 card game with two modes: **Hell Deck (alpha)**, a four-lane tactical battler, and **Hellatro (beta)**, an endless combo-building duel with Jokers, shops and boss objectives.

## Windows download

Download the Windows ZIP from [Releases](https://github.com/tuin-boop/Doom-Hell-Deck/releases), extract it, and run **Hellatro.exe**. No Godot or .NET installation is required.

Place your own **DOOM2.WAD** beside the EXE for the original Doom monster sprites and sounds. The commercial IWAD is not included in the public download or repository. The game also checks the supported Steam installation path, and `DOOM_WAD` can specify another location.

## v0.4.2 — Chips, Card Finishes & Suits

- Both players receive 5 chips per round and can earn up to 5 more through combos. Animated chip stacks and sounds accompany earnings; pack prices use chips. Stage-card Supply stays separate.
- Packs tear open with foil fragments and staggered reveals. Cursor-driven card perspective replaces the old tilt, with expanded animated finishes.
- Ordinary cards are slightly beige with dark lettering, suit symbols and outlined sprites. Specials and Jokers keep full-color backgrounds with contrasting outlined text. Romero's Wild card has a rainbow treatment.
- Suits match existing damage types: Bullet/Spades, Fire/Hearts, Rocket/Diamonds, Melee/Clubs and Energy/Stars. Existing combo rules remain; sorting, the tutorial and Field Guide explain them.
- Hold left click while Jokers count for 2.75x speed. Tutorial pages wait for Next. Includes the new Windows game icon.

Validation includes all 28 tutorial chapters, chip economy, counting speed, CPU build and God advisor checks, contrast across 2,610 Joker/edition combinations and every special palette, catalog rendering, and native selection/drag checks. The earlier 100-round chip symmetry report documents its limits; it does not establish equal strength for every build.

## v0.4.0 — Special Cards & AI Battles

- Separate personal draw decks with the same 69-card starting composition. Stage-shop purchases stay in their buyer's deck across rounds and saves.
- Six shared special-card offers after each cleared stage; 12 Supply each, up to two purchases. Standard / Rare / Legendary cost 4 / 6 / 8. Regular Joker shops now use chips (see v0.4.2).
- 29 special effects across 17 monsters and three strengths: 1,479 possible offers. Thief is excluded. Pickpocket swaps only ordinary cards temporarily; Guardian blocks swaps and sabotage. Full patterned backgrounds and animated effects identify each style.
- **JOHNROMEROAI** toggles spectator play: AI controls both sides, drafts, shops and round/stage progression. Type it again to take control. Guide and inspection views pause it; defeat stops it. It defaults off for a fresh or resumed run.
- Updated God hints, CPU build choices and illustrated Field Guide entries for special cards and personal decks.
- Compact always-visible scores; hold **Space** for run details, the last combo, Jokers and powers. Tools, the deck and round effects are grouped on the left.
- Right-click the deck stack to enlarge its card-back artwork with a card sound; click or Escape to close.
- Baron, Tuin and Imp opponents have equal selection chances. Baron has varied short names; portraits glance around while anchored to the table rim.
- Frieren and Carla card backs, additional result pictures, redesigned high scores, clearer combo explanations and overlapping boss-objective recognition.

Validation includes 500 simulated stage matches (1,936 rounds), 547,374 runtime checks, 1,264 independent boss-deduction checks, focused special-card/save tests, and AI spectator tests. This validates tested rules and finds balance signals; it does not establish that every individual card is equally strong. Late-stage CPU pressure remains intentionally difficult.

## v0.3.0 — Hellatro beta

- Saved endless runs, high scores, a guided tutorial and a tabbed Field Guide with illustrated combos and stage unlocks.
- Animated green table, CRT treatment, larger readable pixel text, card sorting and a flying 3D guide.
- New named teams, Triple Crossfire, rare card effects, two discard actions per round and stronger combo evolution on the shared table.
- Select cards and **right-click** to check that selection's combo and expected points. Chance Jokers use averages; the check does not search your whole hand.
- Hold **Space** for Jokers and the power row: Hammer clears the table; Reload draws two cards without passing; Overcharge charges only the cards currently held for a bonus on the next new combo, never extensions.
- After Last Draw, choose to play, discard or **Finish Turn**. The game does not announce whether your hand contains a combo.
- CPU shop decisions now consider build synergy, edition upgrades, Mime ordering and legendary +15 family upgrades, with the same costs, tier unlocks and pack limits as the player.
- Smaller Joker and portrait textures; original local artwork backups are excluded from the repository and release.

The sections below also document the tactical Hell Deck mode and earlier development systems.

## Screenshots

![Choose a match mode](docs/screenshots/main-menu.png)

![Six commanders, including Synapse](docs/screenshots/commanders.png)

![Guided deck building](docs/screenshots/deck-help.png)

| Squad battle | Cacodemon hero ability |
| --- | --- |
| ![Squad battle](docs/screenshots/squad-battle.png) | ![Cacodemon swoop](docs/screenshots/hero-ability.png) |

![Side-view Cyberdemon battle](docs/screenshots/side-view-battle.png)

Screenshots show staged in-game moments using the full local asset setup.

## Main menu

The game opens on a title screen with Play, Deck Builder, Choose Character, Options and Quit. During a match, MENU or Escape asks whether to leave. Confirming ends the match without a victory reward; Keep Playing cancels. There is no Resume Match option. Play and the victory screen's Next Match button open a Built Deck / Random Cards chooser. Deck and character changes apply to the next match. Matches remain in memory only; quitting ends the match, while decks and settings stay saved.

Options save master volume, fullscreen and the side-view Battle View setting automatically. Escape backs out of Options, and returns through the deck-building screens.

## Run

Open `project.godot` in Godot 4 and press F6 to run the main scene, or run `Play.ps1`. The launcher uses `godot` on PATH, otherwise the Godot installation in the neighbouring ISODOOMVOXEL project. No C#/.NET SDK is required by this GDScript project.

Original Doom assets are read from the local Steam installation:

`C:/Program Files (x86)/Steam/steamapps/common/Ultimate Doom/base/doom2/DOOM2.WAD`

The loader falls back to `base/DOOM.WAD`. Set the `DOOM_WAD` environment variable to override the path. Doom II supplies the expanded original monster roster. The selected Mega Monster Mix assets have already been extracted into `assets/monsters`; normal play does not require the ZIP or extraction tools.

## Controls and battle rules

- Each match begins with an opening-hand redraw: click any of the five cards to mark it for replacement, then confirm once. Rejected copies return to the deck only after replacements are drawn; another copy of the same card may still appear. Kept cards stay in hand. The CPU also redraws expensive or Soul-cost opening cards, without revealing its hand. Redraws retain the existing draw director and cost no resources.
- **COMBAT HISTORY** opens a clickable, paginated timeline of revealed events (up to 2,000 per match). Damage details include shields, armour, counters and before/after HP. It is also accessible from victory/defeat screens; history resets on the next match.
- **ENERGY CURVE** in the Armory or the guided builder's card/review steps charts the current working deck, including duplicate copies and unsaved edits. It shows battle Energy costs, average cost, cheap cards and expensive cards; deck points and Soul requirements remain separate.

- Drag a card from your hand to a friendly lane, or click the card then click a lane. Drag event/weapon cards onto the table to cast them. Right-click or Escape cancels selection.
- Hover a card to inspect its abilities, damage type, weaknesses, resistances and level. Cards you cannot afford are darkened.
- Space or **END TURN** resolves the player attacks, CPU deployments and CPU attacks. The CPU's future cards and intent remain hidden.
- Unblocked attacks damage the opposing controller's **Health**. Unit **HP** is separate. A match starts with 30 player Health; the opposing commander gains up to 10 additional Health across wins.
- Decks contain 20 cards. Each side starts with five cards, draws two per round, and has a six-card hand limit. Discard reshuffles when the deck runs out. A full hand does not consume a draw.
- Start with 3 Energy. Maximum Energy increases every second round to 8 and refills each round. Kills grant the player Souls; **SURGE** spends 3 Souls for 2 Energy.
- Newly deployed units wait through their first attack phase. Only Spectre and its existing rarity variants have Ambush. Resurrection and generated tokens also wait.
- Weakness adds 2 damage; resistance subtracts 1, with minimum damage 1. A shield blocks its next hit. Armor reduces each unblocked hit by 1, also to a minimum of 1.
- Arch-vile can spend 3 Souls to resurrect a fallen unit, with a two-turn cooldown. Carmack shields adjacent allies on deployment. Romero grants an extra Soul on his kills.
- BFG costs 6 Energy and deals 4 damage to each enemy unit. It and Medikit exhaust once per copy per match. Medikit restores up to 6 Health. Soul Harvest costs 1 Energy for 3 Souls.

Winning grants credits and a choice of three collection rewards. Collection, deck, credits and wins are stored in Godot's `user://collection.json`. Current prototype collections grant three copies of every card, including newly added cards, so they can be tested without grinding. Existing deck choices and progression are preserved when collections expand. Deck changes apply to the next match.

## Armory and selected monsters

The Armory contains **145 collection cards**: the original 25 cards, 57 original-monster rarity variants, and the user's 63 selected Mega Monster Mix actors. Original IDs 0-81 remain unchanged; selected actors occupy IDs 82-144. Old saves gain three copies of each new card without changing their decks, wins or credits.

Use **ARMORY > NEW 63** to filter to the new monsters. **USE MIX STARTER** explicitly loads a 20-card sample deck containing ice and cyber squad pieces. This never replaces a saved deck automatically. Remove a copy before adding another when the deck is full; **SAVE DECK / RETURN** requires exactly 20 cards.

All 63 selected actors are listed in `scripts/selected_roster.tsv`, including Helmet Man, Akimbo Zombie, Cryogenic Scientist, the selected Imp variants, cyber bruisers, Cacodemons, Revenants, Mancubi, Arachnotrons, Barons, Masterminds and Cyberdemons. Their card stats and abilities are defined in `scripts/monster_roster.gd`. Exact actor IDs, asset source paths and import coverage are recorded in `reports/selected-monsters-import.json`.

The selected pack provides **1054 front/side idle and attack frames and 143 sound clips**. Actor palette translations are baked into sprites; ghost opacity is lifted for readability on the dark board. Appropriate original Doom sounds fill events without an extractable custom pack sound. Native projectile sprites are used where importable; other attacks retain Doom fireball, plasma and rocket fallbacks. Source-mod Doom damage and Health values are replaced with card-game stats, not copied literally.

Rebuild selected assets with `scripts/import_selected_monsters.py`, using Python with Pillow, ffmpeg, the original local ZIP and Doom II IWAD. The importer reads DECORATE/SNDINFO as data and never executes mod scripts. The original ZIP is not modified.

## Match levels and Prism cards

Levels belong to drawn copies during a match, not persistent collection progression. Held cards keep their level and cost, so holding one is a decision about timing and combinations. Recycled copies receive a fresh roll without compounding previous upgrades.

| Round | Normal unit levels |
|---|---|
| 1 | Level 1 |
| 2-4 | Level 1, with 25% chance of level 2 |
| 5-8 | Levels 2-5 |
| 9-14 | Levels 3-7 |
| 15 onward | Levels 5-9 |

Being at least 8 Health behind gives a 25% chance of one additional level, capped at 9. Both sides use the same rules. No more than two level 8+ cards occur in a rolling five unit draws.

Level milestones add HP, modest attack and Energy cost, capped at 8 Energy. Multi-strike units gain at most 1 attack from levels. Level 5 adds another resistance. Weapons and events do not level. Level variants never enter collection saves or rewards.

**Level 10 / Prism** has a 0.3% chance per eligible unit draw from round 12, at most once per side per match and subject to the high-level streak cap. Comeback assistance never increases its odds. It adds a Prism name, animated rainbow border, multicolour arrival particles and 1 additional damage against units.

Original-monster Rare variants have a first-hit shield, Elite variants have armor, and Mythic variants have an extra strike and a 2-Soul cost. Rarity and match level are distinct systems.

## Reinforcement and squads

Drag a compatible monster onto an occupied friendly lane to reinforce it once. Monsters of the same family reinforce each other. Cross-family groups include Zombieman/Shotgun Guy/SS, Pinky/Spectre and Baron/Hell Knight. The drawn supporting card costs its full Energy/Souls and enters discard. Tokens cannot receive reinforcement.

The resident retains its identity, rarity, readiness, damage already taken, shield state and cooldown. It gains 1 attack and 2 current/max HP and adopts the higher level. Reinforcement does not refresh a shield or grant an extra attack.

The **SQUADS / LEVELS** button lists **18 formations across two pages**. Members must occupy distinct lanes, in any order, and be alive together. Only members receive the bonus. It locks onto those units when End Turn starts and lasts through that combat even if a teammate dies. CPU squads formed during deployment lock before CPU attacks. Bonuses are recalculated after combat; replacements do not inherit a dead member's locked bonus. Active members have animated rainbow borders, glow and SQUAD +1 labels. This does not bypass summon delay. Identical bonus types do not stack. New monsters count as their original family for legacy formations.

Legacy formations: Siege Crew (Bruiser + Chaingunner + Mancubus), Dead Patrol, Hellfire Battery, Night Hunt, Sky Swarm, Blood Brothers, Rocket Choir, Plasma Web, Iron Legion, Soul Coven, UAC Strike Team and Hell Gate Guard. Bruiser means Hell Knight or Baron of Hell. Exact recipes and effects are shown in the guide.

Selected-monster formations:

| Squad | Members |
|---|---|
| Cryogenic Cell | Cryogenic Scientist + Frost Imp + Cryocubus |
| Cyber Siege | Cyber Knight + Tech Gunner + Cyber Mancubus |
| Akimbo Patrol | Akimbo Zombie + Akimbo Commando + Quad Sergeant |
| Void Choir | Void Pinky + Dark Cacodemon + Ghost Revenant |
| Heavy Metal | Metalfoot + Minigunner + Demolitron |
| Cardinal Court | Lesser Cardinal + Great Cardinal + Hierophant |

Squads grant either 1 attack or 1 additional damage against units. Active cards display a link badge, and forming a squad produces a particle effect. The shared AI evaluates formation damage and reinforcement, plus a small value for holding missing combo pieces.

## New monster traits

- **Ice / Chill:** Cryogenic Scientist, Frost Imp and Cryocubus reduce the damaged main target's attack by 1, minimum 1, for its next complete attack phase. Shields prevent chill; it does not stack; summon delay does not consume it.
- **Drain:** Blood Fiend, Tentacle Commando and Revenant Ghoul heal their controller by 1 per damaging main hit, including direct Health attacks. Shielded hits do not heal. Applies to both factions.
- **Soul Harvester:** player-controlled kills grant one extra Soul. The CPU does not currently have Soul abilities.
- Other additions use armor, first-hit shields, multi-strike, homing, splash and death-spawn rules. Large cards are priced for the current 8-Energy ceiling.

## CPU and draw director

The CPU uses a 20-card deck, real hand, discard and Energy budget. It can play multiple cards and reinforce occupied lanes. Bounded lookahead considers survival, damage types, shields, armor, homing, splash, lethal attacks, squads, chill and drain. Six slots in each encounter deck use selected monsters, varying with wins while maintaining a cost curve. The AI does not read the player's hidden hand. CPU event cards and Soul abilities are not implemented.

Both sides have independent seeded draw directors with identical rules. The director selects only copies present in its own pile. When ordinary alternatives remain, it limits powerful-card streaks, prefers an ordinary draw when two powerful cards are held, discourages consecutive Mythics and repeated copies, and gives mild relief after a powerful-card drought. History survives reshuffles and resets on a new match. If no ordinary alternative exists, a legal draw is still allowed. Round-based level rolls are applied after selecting a copy.

These rules smooth streaks; they do not guarantee equal deck strength or a comeback.

## Hell Collapse

From round 15, both controllers take simultaneous Health damage each round: 1 at rounds 15-17, 2 at 18-20, 3 at 21-23, 4 at 24-26 and 5 from round 27. Lethal damage is checked after each simultaneous tick. If both reach zero together, the match is a draw without win rewards. The HUD shows the countdown and current pressure.

This prevents endless recycling, but the earlier 100-match test found too much reliance on Collapse. Levels, reinforcement, squads and the expanded roster were added afterward and need fresh balance testing. Historical reports describe the builds tested at that time.

## Presentation and audio

Tiny5 pixel text, a supplied hellscape background, card lift/tilt/slam effects, rarity borders, animated artwork, Doom projectiles, hit flashes and destruction particles keep play on the tabletop. Unaffordable cards darken while retaining a readable price.

**BATTLE VIEW: ON/OFF** toggles cinematic clashes and is saved separately in `user://settings.cfg`. During a monster-versus-monster attack, board cards dissolve into embers, enlarged side-facing monsters fight on a shared horizontal ground line, and surviving cards reform. Unblocked attacks on either controller's Health stay on the card table. The toggle cannot change mid-attack and does not change combat rules.

Original attacks use front rotation 1 or nondirectional rotation 0; cinematic sprites use side rotation 3, including mirrored paired lumps. First attacks have at least a 0.60-second wind-up, 0.38-second impact hold and 0.30-second return. Bullet/projectile travel adds 0.28/0.44 seconds. Follow-up strikes are shorter. The attacker returns before the defender performs its full counter animation, projectile, impact and recovery; cards reform afterward. Creatures without side art retain their available fallback portrait.

The WAD loader decodes the original DMX sound bank. Independent audio voices allow attacks, impacts and monster cries to overlap; simultaneous duplicate splash sounds are coalesced. Summoning uses monster sight sounds, attacks use weapon/monster sounds, and wounded or destroyed units play pain/death sounds. Selected pack sounds extend this bank.

## Validation and captures

Replace `Godot` below with your installed executable path. All test modes protect normal collection saves.

```text
Godot --headless --path . -- --smoke-test
Godot --headless --path . --fixed-fps 60 --script scripts/levels_test.gd -- --balance-test
Godot --headless --path . --fixed-fps 60 --script scripts/selected_roster_test.gd -- --balance-test
Godot --headless --path . --fixed-fps 60 --script scripts/balance_test.gd -- --balance-test
```

The smoke suite covers combat, input/dragging, summons, audio, original rarity variants, migration, rewards and cinematic parity. Level tests cover distribution, all formations, reinforcement and CPU behaviour. Selected-roster tests deploy and attack with every selected actor, validate four animation banks and audio, and check level-10 identity, old saves, chill, shield blocking, drain, Soul Harvester, filtered Armory, sample deck and CPU decks.

The balance runner normally plays 50 matches across five decks with ten shared seeds. `--holdout` uses a separate seed set; `--hundred` plays 100 matches with twenty shared seeds. Reports are written to `reports/balance-final-training.json`, `balance-final-holdout.json` or `balance-100-matches.json`. The bots use real battle code, accelerated animations, shared unit-placement search and player-only event heuristics. This is an asymmetric encounter test, not a human difficulty estimate. Existing HTML/CSV reports are historical snapshots, not automatically regenerated prose.

Capture a rendered screen using `--path . -- --capture`. Add these flags:

- `--selected-pack`: selected monster battle showcase.
- `--selected-pack --pack-armory`: the NEW 63 Armory filter.
- `--levels`: level cards and rainbow Prism borders.
- `--combo-guide`: formation guide.
- `--showcase --effects`: projectile/attack effects.
- `--cinematic`: side-view monster clash.
- `--armory`, `--founders`, `--new-roster`, `--variants`, `--summons`, `--drag-demo` or `--inspect`: earlier feature showcases.

Screenshots are saved under `captures/`.

## Monster catalogue

Open `reports/monster-catalogue/index.html` for 552 pictured Mega Monster Mix entries across 18 families. Search, filter, select favourites and copy/download the shortlist. It includes concrete summoned and alternate forms; abstract bases and invisible spawners are excluded. Palette/effect-dependent catalogue previews are labelled. `monsters.csv` and `monsters.json` preserve actor IDs and source references.

The 63 shortlisted monsters are now playable; the remaining catalogue entries have not been added. Rebuild the catalogue with `scripts/build_monster_catalogue.py` using Python/Pillow and the original local ZIP/IWAD. No archive script is executed.



## Saved decks and deck-building rules

Open **Armory ÃƒÂ¢Ã¢â‚¬Â Ã¢â‚¬â„¢ My Decks** to create, rename, edit, select or delete up to eight decks. **New Empty Deck** asks for a name; **UAC Starter** and **Monster Mix Starter** create complete decks. Delete asks for confirmation and keeps at least one deck. **Show Deck Cards** filters the Armory to the cards currently included. Incomplete decks can be saved as drafts; only legal decks can be selected for battle. Changes apply next match.

Every deck uses exactly **20 cards** and at most **120 deck points**. Points are a construction limit, separate from Energy spent during battle. Each card costs `2 + Energy + rarity surcharge`: Common +0, Rare +3, Epic +5, Legendary/Elite +6, Mythic +9. Copy limits are 3 Common, 2 Rare and 1 of every other rarity, also limited by copies owned. A deck can contain at most 6 Epic/Legendary/Elite/Mythic cards combined, including at most 2 Mythics. Match levels are earned through draws and cannot be preloaded into decks. These are initial deck-building limits, not a claim of finished match balance.

Existing saves migrate without losing credits, collection or the old deck. Old decks that violate the new rules stay available as drafts, with a legal starter available for battles. Drafts and names persist across restarts. With eight invalid drafts, the game uses its built-in starter until a legal deck is selected.

CPU decks use five squad themes (Cryogenic Cell, Cyber Siege, Akimbo Patrol, Void Choir and Heavy Metal), retain their three-card combo, and vary supporting units within an Energy curve. CPU lists obey the same construction rules. Tests generate 100 seeded CPU lists and check their legality, squad membership and reproducibility; these are deck-generation checks, not 100 simulated matches.


Armory **Deck Combos** evaluates the working deck, including unsaved edits. Green names are included, red names are missing, and rainbow recipes have all their pieces in the deck. Each recipe lists missing members; click it to filter the Armory to matching cards, then use **Clear Squad Filter** to return. This does not claim the bonus is active in battle: members still need to be drawn and deployed together. CPU deck generation has a 35% chance to look for a legal support-card swap that increases its number of complete combos while preserving its core three-card theme. Its combat planner already evaluates squad damage and held combo pieces.


## Retaliation

Every direct monster attack receives one counter from its targeted defender: **half the defender's current Attack, rounded up**. Snapshot Attack before the hit, including reinforcement, squad attack bonuses and Chill. The counter happens even if the defender dies or blocks the hit with a shield. Counter damage ignores armor. A shield is consumed to absorb 1 counter damage; it still blocks a normal incoming hit completely. Weakness/resistance and Prism damage bonuses are not added to counter damage. Counter damage does not trigger another counter, splash, drain, Chill or special kill bonuses. Normal destruction and death-spawn rules still apply. Every strike can provoke a counter; an attacker killed by a counter loses its remaining strikes. Direct controller Health attacks, splash recipients and events such as BFG do not provoke counters. Both factions follow the same rules, and the CPU predicts counter damage when choosing moves. Combat displays a COUNTER label and impact effect.


Balance tuning after the first retaliation/squad sample: Mythic unit Soul cost is now **2**, with Energy costs unchanged. Minigunner costs **3 Energy** (was 4), Cryocubus **4** (was 5), and Cyber Mancubus **5** (was 6); deck-point costs follow those changes. Armor still reduces normal attacks by 1 but cannot reduce retaliation. Shields still block normal hits, but consume themselves to absorb only 1 retaliation damage. Both sides and CPU predictions use these rules.


The balance harness also supports `--balance-test --diverse-hundred`: 100 distinct legal player-side decks across ten styles, one match each, versus 100 distinct seeded CPU lists. It uses fresh match seeds 2026101800-2026101899 and saves `reports/balance-100-distinct-decks.json`. Each test deck has at least five units costing at most 2 Energy. Styles receive ten samples each; this is broad coverage, not a reliable individual-deck win rate. Full card lists and runtime card definitions are saved with the results.


### Repeated balance audits

Current durability tuning adds 1 base HP to selected Monster Mix units and armored units, once per card even when both conditions apply. Fire and Rocket weakness bonuses are +1; other damage types receive +2 against their weakness. Normal damage, direct Health attacks and retaliation still use their existing rules.

Run both independent audit shards with `--balance-test --audit --shard=0 --audit-tag=baseline` and `--balance-test --audit --shard=1 --audit-tag=baseline` through `scripts/balance_test.gd`. Together they test the existing 100 distinct lists five times each against the same five seeded CPU lists (500 matches). Add `--fresh --audit-tag=fresh` to each shard for 100 newly generated lists and unseen match seeds. These commands do not modify normal saves.

Run `python scripts/report_balance_audit.py baseline fresh` afterward to validate list legality and opponent coverage and write the comparison report. The practical screening target is 40-70% score per style (draws count half), no timeouts, at most 10% draws and at most 20% Hell Collapse finishes. It is an automated prototype playtest target, not a guarantee for every custom deck or human matchup.

For a second opponent sample, add `--audit-round=2` and use distinct tags `baseline-r2` / `fresh-r2`. This preserves the lists and adds 1000 to match seeds. Compare all four batches with `python scripts/report_balance_audit.py baseline fresh baseline-r2 fresh-r2`; the report retains every batch and adds pooled results, without mixing different card definitions.

Latest completed audit (13 October 2026): 2,000 games across 200 distinct player-side decks and 20 seeded CPU lists, covering all five CPU formations. Pooled style scores were 54.8-64.8% (draws count half); the final 500-game batch also passed independently. There were 47 draws, zero timeouts, and 255 Hell Collapse finishes; average length was 12.70 rounds. Current stats were retained after validation. Full results and limitations: `reports/balance-audit-report.txt`.

### Save a hand card for a squad

Right-click a card in your hand to toggle a cyan **SAVED FOR SQUAD** reminder. Each duplicate copy can be marked separately, including unaffordable cards. The marker stays with that copy across turns and hand rearrangements. It is a reminder, not a play lock: you may still drag the card to play or reinforce, consuming its marker. A new match clears all markers. Right-click during a drag still cancels the drag.

### Squad Starter and visible CPU reinforcement

Armory > My Decks > Squad Starter creates a separate 20-card preset with affordable repeated units and five complete squad recipes. Use Deck selects it for the next match; Edit Cards and Rename let you customize it. Existing decks are preserved. In 50 paired CPU matchups it won 36 games (13 losses, 1 draw), versus 26 wins for the original UAC Starter (21 losses, 3 draws). See `reports/starter-and-reinforcement-report.txt` for the sample and limitations.

CPU reinforcements now reveal the supporting card, pause for identification, and move onto their highlighted target before applying the bonus. Both monster names are shown. No hidden cards are revealed ahead of the committed move.

### Attack presentation timing and pack projectiles

Attacks now use at least 0.60 seconds of anticipation (0.42 on repeat strikes), extending for longer frame sequences, plus longer projectile travel and recovery. Minigunner includes its previously omitted MissileLoop E/F frames and shows four timed tracers per strike with repeated attack sounds. Its three actual strikes, damage and retaliation rules are unchanged. The pack importer extracts native front/side projectile and impact sprites for 46 selected monsters, including Dark/Frost/Pyro Imps and the Minigunner; other attacks retain fallbacks. These sprites are read as data, without executing mod code.


### Wolfenstein bosses

Three cards from the supplied Wolfenstein archives are appended as collection IDs 145Ã¢â‚¬â€œ147. Existing decks and collection progress are preserved; old collections receive the new cards. Find them at the end of the Armory, including the NEW 66 filter. CPU deck generation can select them under the existing deck rules.

- **Mecha-Hitler**: Legendary, 7 Energy, 2 Attack, 7 Health, two attacks and Armor 1. The first hit that reaches half starting Health breaks his suit, discards excess damage and leaves him at half Health (rounded up). He then uses the unarmored sprites and has no armor. Reinforcement never restores the suit. Shields block before this rule; retaliation and splash can break the suit too. Later hits can kill normally. CPU simulations share the same damage rule.
- **Dr. Schabbs**: Rare, 3 Energy, 2 Attack, 4 Health. Uses his rotating needle projectile; an unshielded hit applies the existing -1 Attack debuff for the target's next combat phase.
- **Hans Grosse**: Epic, 4 Energy, 2 Attack, 6 Health. Twin chaingun attacks and Bullet resistance.

All three have front/side idle and attack animations, original summon/attack/death audio, and levels 1Ã¢â‚¬â€œ10. Mecha-Hitler's unarmored form belongs to the same card. Rebuild assets with `scripts/import_wolf_bosses.py`; archive scripts are read as data, never executed. Supplied credits are preserved under `assets/wolf_bosses/credits`. Validation: `scripts/wolf_roster_test.gd` with `--balance-test`; optional `--visual-test` captures the roster. These are initial card costs, not a new statistical balance claim.

Demolitron uses its Missile2 minigun sprites and chaingun audio: 4 Energy, 2 Attack, 6 Health at level 1, two bullet barrages with alternating barrel tracers and no splash. Each barrage resolves one hit and one counter. Squad bonuses remain unchanged.


### Guided deck builder

Open **Armory > My Decks > Guided Deck Builder**. Choose up to three squads (optional), pick suggested cards using the rarity filters, then review and name the new deck. Click a picked name to remove one copy. Hover over a suggested card for its ability. Suggestions prioritize missing squad roles and a mix of early units, mid-cost fighters and heavier threats; they enforce ownership, copy limits, rarity caps and the 120-point budget. “Fill With Suggestions” fills available slots without replacing your choices. Suggestions are starting points, not a promise of an optimal deck.

The review screen shows complete/missing chosen squads, cheap-unit count and premium count. You can save an incomplete draft, return to Edit Cards in the Armory, rename it, and explicitly choose Use Deck when ready. Cancelling the guide creates no deck; saving creates a separate entry without overwriting existing decks or changing the active battle deck. The library still holds up to eight decks. Tests: `scripts/deck_guide_test.gd` covers all 18 squad seeds, fill, ownership, filters, UI additions/removals, naming and activation.


### Rarity budget update (14 October 2026)
Premium-heavy selections may exhaust 120 points before 20 cards. They remain unfinished drafts and cannot enter battle. The guided builder separates deck points from battle Energy on every suggestion and picked row, shows the remaining budget and rarity caps, and calculates the cheapest finish. Auto-fill preserves manual choices and reserves completion budget when possible. Existing over-budget decks remain saved drafts; the refreshed UAC starter costs 95 points. Generated CPU decks obey the same rules. Combat stats and Energy are unchanged. Checks: deck_budget_test.gd, deck_test.gd, deck_guide_test.gd, combat smoke tests, and --budget-hundred (100 distinct decks/matches).

## Commanders

Choose Ashfang (Imp), Oculus (Cacodemon), Iron Tyrant (Cyberdemon), Goremaw (Pinky), or Captain Graves (Marine). The character chooser opens the first time you launch with no saved character. Click CHANGE CHARACTER below your portrait to change the selection for the next match. Each match randomly picks one of the other four commanders as your opponent; the opponent portrait and name appear beside their Health at the top.

Each commander now has a hero power costing **5 Souls, once per round**. Click your portrait then an enemy card or enemy Health, or drag the portrait to that target. Right-click or Escape cancels without spending Souls. Hover the portrait for the rules. No friendly fire or retaliation; normal unit shields and armour apply, and base damage does not add type weaknesses. The CPU earns one Soul for each player unit killed and uses the same powers and costs before its attacks. Selection is saved with your collection; changing it during a match applies next match.

| Commander | Power |
| --- | --- |
| Ashfang | Hellfire Hex: 3 damage; surviving original unit loses 1 ATK for its next attack phase. |
| Oculus | Swoop and Bite: 3 damage; heal your hero for 1. |
| Iron Tyrant | Siege Barrage: 2 to a unit and each adjacent unit, or 3 to the opposing hero. |
| Goremaw | Bone Crusher: 4 to a unit, or 2 to the opposing hero. |
| Captain Graves | Rocket Strike: 3 to a unit plus 1 to adjacent units, or 3 to the opposing hero. |

These powers have functional and animation tests, but are new balance changes; earlier balance reports predate hero powers.

When your power becomes available, your portrait briefly wiggles with a purple pulse and POWER READY label. The reminder repeats every 20 seconds of idle play while affordable and unused; menus, targeting and combat pause it. Both heroes shake and emit short-lived pixel blood when their Health is damaged, including direct attacks, hero powers and Hell Collapse. Reactions follow talking or attacking portraits and do not consume combat randomness.

Battle announcements and large headings use the original red STCFN message glyphs decoded from your local Doom WAD. Animated text uses linear filtering, eased entrances, staggered letters and subtle waves. Small stats retain Tiny5 for readability. Opposing commanders enlarge near the centre with a slight random offset and tilt, speak in larger red lettering, and follow a curved return path to their Health display and have individual opening, advantage, danger, victory and defeat lines. Mid-match reactions have a 12-second cooldown and each situation triggers once per match; results always receive a final line. This presentation consumes no combat randomness and adds no waits to combat. Missing WAD glyphs fall back to the readable UI font.


## Asset credits

This is an unofficial fan-made prototype. Doom and its original characters, artwork and sounds belong to their respective owners. Additional monster art and sounds originate from Mega Monster Mix and the supplied Wolfenstein boss packs; included pack credits are retained under `assets/wolf_bosses/credits`. Tiny5 font licensing is included with the font assets. No blanket license is granted here for third-party assets.

## Export

Developed and tested with Godot 4.7.2. Install the matching Windows export template and point the preset's custom release template at `windows_release_x86_64.exe` (or use the installed default template). **Windows Share** excludes the local IWAD and documentation captures; **Windows Demo** can include local runtime data. Export presets embed the project data in the EXE.

## Quick-play presentation and Daisy

Matches remain standalone; there is no campaign. After the opening redraw, both commanders slam into a short matchup screen with individual challenge lines. Click Fight or press Space, Enter or Escape to skip; it also finishes automatically.

Victory, defeat and draw screens show your strongest completed squad (ranked by combined ATK), largest actual single hit, and card name with the most kills. Shield blocks and overkill do not inflate the damage highlight. Counter and splash kills count for their source card; hero powers can earn biggest hit but are not counted as card kills.

During your turn, click the skulls, lava falls or lower building painted into the existing background. The supplied `assets/backgrounds/hellscape-glow-mask.png` restricts red illumination to the skull eyes and marked architectural/lava details. There are no added tabletop toy sprites. Lava details continuously breathe on a slow nine-second cycle, while the skull eyes glow briefly at staggered intervals. Clicks add a temporary pulse. Effects stay behind the cards/UI, including during combat; foreground controls take click priority. These cosmetic interactions are disabled during combat, menus and card selection/dragging and do not alter gameplay resources or combat RNG.

**Daisy** is card 148: Epic, 2 Energy, 1 ATK, 3 HP, melee, Ambush and a first-hit shield. Daisy + Doomguy form **Bunny Guard**, granting the standard +1 damage against units squad bonus. She is available in the Armory, rewards and normal roster pools, including level variants. Existing base card IDs remain unchanged.

Daisy sprites and bite audio were extracted from the supplied `Doom_Deluxe_Beta1.pk3`; attribution from the mod credits the sprites to the Skulltag Team and the actor to Sergeant_Mark_IV. See `assets/daisy/SOURCE.txt`. Mod scripts are not executed. Card stats are new prototype values, not a completed balance study.


## Ranged weapon cards

Click a weapon, then click a monster (or drag onto it). The moving red arrow previews actual damage, including shields, armour, burst hits and adjacent splash. Right-click or Escape cancels without spending Energy. Hero powers use the same aiming arrow. Weapons do not trigger retaliation and exhaust after use; both players obey the same damage rules. Generated CPU decks can include a small weapon package.

| Weapon | Energy | Effect |
| --- | ---: | --- |
| Pistol | 2 | 2 damage |
| Shotgun | 3 | 3 damage |
| Plasma Gun | 4 | 4 damage |
| Super Shotgun | 5 | 6 damage |
| Chaingun | 5 | Five 1-damage hits; each hit checks shields and armour |
| Rocket Launcher | 6 | 5 damage plus 2 to each occupied adjacent lane |
| BFG 9000 | 7 | 4 damage to all enemy monsters |

Targeted weapons can hit a monster on either board; they cannot target heroes. No chainsaw or melee weapon cards. The BFG remains a board-wide event. A burst stops when its original victim dies, so it cannot continue into a newly spawned replacement.

Weapon checks: `scripts/weapons_test.gd` compares live damage and previews for both sides against ordinary, shielded, armoured, transforming and death-spawning monsters. `scripts/balance_test.gd -- --balance-test --weapon-hundred` runs 100 side-swapped matches across seven individual weapon packages and three mixed packages; add `--weapon-holdout` for fresh seeds. Balance results are AI estimates, not proof of human-play balance.


## Synapse and Random Cards

Synapse is the sixth selectable commander, using the supplied Arachnotron portrait. Plasma Volley costs 5 Souls once per round: target a monster to hit it and up to two other occupied enemy lanes for 1 damage each, or target the enemy hero for 3 damage. Extra targets are the nearest occupied lanes, with lower lanes breaking ties. Target previews show the additional victims; shields apply, and no victim counters.

Starting a match opens a choice between Built Deck and Random Cards. Random Cards gives both sides independently sampled 20-card decks from the full collection roster, regardless of ownership, copy caps or deck points. Cards start at level one, draw weighting is disabled, and both heroes start at 30 Health. Normal Energy/Soul costs, hand limits, exhaust and discard recycling still apply. Neither mode overwrites a saved deck.
## Hell Meld

Choose **Hell Meld** on the main menu for a separate five-round card-shedding mode. Each side starts with five cards drawn from 17 classic Doom monster identities, with four copies each. No rarity variants, combat abilities, or Energy payments apply.

Play identical monsters, different monsters sharing a damage type, consecutive printed costs, or two pairs. There is one shared combination in the centre. The next player must extend it to earn the added points. Either side may instead draw at least one card, refill to a minimum hand of three when stock allows, and pass at any time, even with a legal combo; the centre cards are discarded and their opponent leads a fresh combination. Earned points remain. Every round lasts ten turns per player. The highest round score wins; equal scores draw regardless of cards left. Emptying a hand does not end the round: draw on later turns to keep playing. The CPU prioritizes points rather than shedding cards. Round winners earn 30 bonus points. Most rounds won takes the match, then total points breaks a tie.

Spot combinations yourself: no automatic highlights, move solver or live score preview. Click to select a group, then drag it into the centre; **Play Selection** also commits. Invalid or outside drops keep your cards. The eighteen-page **Field Guide** illustrates patterns with monster cards, requirements and upgrade scores. Successful plays reveal the owner, name, animated points and first sightings; extensions get a larger burst and award only the points increase. Reveals finish before the CPU acts or round results appear.

Pairs can become Double Trouble (25), Hell House (45), Twin Legions (65), or War Council (four of either identity; 25 + 20 per card beyond four). Type gatherings and consecutive-cost marches start at 20 and gain 20 per added card, with stronger names. Five cards covering all five damage types form Apocalypse (65). AI searches the same rules, including five-card plays.

The main menu opens with **Hell Deck** (battle setup, built/random decks, deck builder, hero choice) and **Hell Meld** (start immediately). Options and Quit remain shared.

Hell Meld now has a clickable draw pile, animated opening deal and face-down CPU draws. Drawing takes one card and passes, clearing the centre; an empty pile allows a pass without drawing. Card landings have a brief impact flash, shake and pixel sparks, with larger bursts for upgrades. Doom shotgun-cock, pickup, punch, explosion and power-up cues follow draws, slams and reveals; master volume still applies. Background ambience remains silent.

Each Hell Meld round selects one shared modifier: Firestorm (+5 per newly played Fire card), Escalation (+8 per centre extension), or War Bands (+10 per named-team play). Both sides also get the same temporary relic with separate once-per-round charges: Berserk (first extension +15), Soul Sphere (first play of at least three cards +12), or Lucky Shell (first play after drawing/passing +10). Relics trigger automatically and reset each round. All bonuses are included in AI evaluation and shown in the reveal; shared pile values remain base points so bonuses cannot be claimed twice through extensions.

Named teams each score 35: Boss Alliance (Cyberdemon, Spider Mastermind, Baron), Hell Royalty (Baron, Hell Knight, Arch-Vile), and Sky Terror (Lost Soul, Cacodemon, Pain Elemental). All three identities are required. Additional copies of any team member extend it for +15 base points per card. The illustrated guide includes all teams, modifiers and relic rules.

Hell Meld now includes one John Romero Joker (alternate pixel portrait) alongside the 68 classic monster cards. It substitutes for one missing identity; the highest-scoring legal base pattern is chosen, and its resolved identity locks while in the centre. The table shows who Romero represents. Wild cards themselves do not earn Firestorm bonuses.

Apocalypse now extends with another complete set of five damage types: Double Apocalypse totals 150 (+85), and each further complete set adds 85. Three pairs form Triple Threat (65), with larger groups becoming Legion Council. Two of each of at least three consecutive ranks form Double March (70, +30 per additional paired rank); identical pairs are recognized as the pair-family pattern first. Added named teams: Iron Patrol (Zombieman, Chaingunner, Revenant), Furnace Guard (Imp, Baron, Mancubus), Soul Coven (Arch-Vile, Lost Soul, Pain Elemental), and Heavy Metal (Arachnotron, Spider Mastermind, Cyberdemon). AI searches up to six cards and uses the same wildcard and extension rules.

Special Hell Meld reveals now choreograph the centre cards: Apocalypse orbits, teams hop in formation, runs ripple, pairs dance, and a played Romero spins. Doom fireballs, plasma and rockets circle or streak across the table with trails and a final spark burst. Effects end before the next action and do not alter cards or scoring.

Hell Meld cheat: type `johnromerogod` while in the mode to toggle legal-play wiggles and gold outlines. It works without a text box, ignores letter case, and starts off in each new match. Hints follow the current centre and only display on your turn; there is no automatic play.

Match Powers displays the shared automatic bonus, illustrated enhanced monsters, and all six combo-family upgrade totals. Choose upgrades between rounds. Morph and Copy have been removed for both players. Blue Keycard gives +10 for a one-card extension; Magician Arch-Vile gives +15 when playing Romero in a valid combo.

Local music selection: reports/music-picker/index.html contains 974 60-second OGG previews converted from the provided SNES jukebox's SPC songs, with searchable metadata, favourites and JSON export. Original SPC files are retained alongside previews; no songs are installed into the game automatically.

## Hell Radio

Hell Meld now includes 20 personal support Jokers. Draft one of three offers at match start and after each between-round hand upgrade. Keep up to three; replace a chosen slot or skip when full. Both sides have independent slots, and all effects reset for a new match. The collection shows every rule; hover owned cards for growth/progress. Click two of your slots on an idle player turn to swap them (Mime copies the preceding slot, above it on the table). Romero remains a WILD monster card, separate from support Jokers.

Art lives at assets/jokers/<stable_id>.png. Joker Imp, Vampire Imp, Cowboy Doomguy and Lucky Imp use supplied portraits; the other 16 show numbered placeholders. assets/jokers/catalogue.json lists all names, effects and filenames for future art. Restart after adding a PNG. No generated replacement art is required. Cards use pointer-responsive rotation, skew, foreshortening and shadows; Hell Deck cards also tilt in deck menus.

Vampire drains one played species' enhancement for its owner until the next round, while retaining its accumulated +3 bonuses through the match. This is species-based because Hell Meld's enhancement rules apply to all copies of a species. Lucky rolls only on committed plays; AI previews use expected value. Berserker multiplies after additions. Mime copies only fixed conditional score bonuses, excluding growth, chance, other Mimes, multipliers and extra actions. Personal bonuses never alter the shared combination's base value. Tests cover all 20 effects, preview purity, independent ownership, draft/replacement, resets and 100 complete rounds; balance values remain provisional.

The game now includes 51 unique music scores from the locally installed DOOM and DOOM II WADs, in two albums. Open RADIO from the main menu or press F8 during idle gameplay. Choose album order, shuffle within an album, or shuffle all installed music. Clicking an album starts it; clicking a track plays it immediately. Shuffle avoids immediate repeats. Play/pause, Next, Stop, separate music volume, album/track paging and keyboard search are included. Mode, chosen album, volume and on/off state save locally. Music continues through both game modes and menus; the master volume still applies.

WAD MUS scores are rendered through the local TimGM6mb SoundFont as OGG tracks, playing one complete score plus its release tail. These are synthesized renditions, not original audio recordings. Rebuild with scripts/build_doom_radio.py (tinysoundfont and ffmpeg required). Only the current OGG stream is loaded. The radio library is embedded in the demo export; no external player is needed at runtime. The previous SNES library is archived under reports/radio-archive, excluded from exports.

Choose Donkey Kong music in reports/donkey-kong-picker/index.html: 58 previews from Donkey Kong Country 2 and 3, with search, album filters, saved checkboxes and JSON export. The user's 21 selections are installed alongside the 51 DOOM scores (72 tracks total). Wrinkly's Save Cave is the repeating menu theme, including startup and deck building; it is excluded from gameplay playlists. Matches use the chosen radio album/shuffle mode. Returning home restores the menu theme, respecting music pause/stop and volume settings. Radio previews in the menu are temporary. Full-length renders and the source PK3 remain outside the exported game for future selections.

Match Powers lists full upgrade family names and points per play; hover each entry for its qualifying combinations and stacked bonus. Round-win messages distinguish your hand from the CPU's hand, and each round awards its win bonus at most once.

UI polish: passive scoring effects are labeled MATCH BONUS (Fire Affinity, Chain Reaction, Team Spirit), distinct from the Romero Joker card. Hell Meld has a discreet bottom-right F8 radio control. Menu buttons have animated edge highlights and hover glow; larger panels have ember accents. Hover controls for explanations, or cards and Match Powers entries for rule details. Romero has a circulating rainbow border; Gilded and Charged cards have gold and cyan edge sparks.


### Hellatro: shop, editions and run rewards

Each round still grants a free Joker and unlocks one slot (up to five). Both
players then receive 8 shop credits, separate from match points. Credits carry
between rounds. The Demon Shop offers buy/sell, escalating rerolls, and three
once-per-shop packs: Joker (4 credits), Edition (3), and Upgrade (3). Each pack
reveals three choices and grants one. Sell a Joker before replacing a full slot.
The CPU uses the same income, prices and slot limits.

Eight animated editions add small bonuses: Bloodstained, Golden, Plasma,
Holographic, Haunted, Infernal, Frozen and Void. One edition per Joker; replacement
does not stack. Hover for exact rules. Editions resolve as separate scoring beats.

Three rare rule Jokers bring the roster to 50: Rift Walker allows one missing
March rank; Hell Recruiter lets Imp replace one missing team member; Prism Core
allows one off-type monster in a Type Gathering. Existing character artwork is
reused for these three. The opponent needs its own rule Joker to extend a pattern
that would otherwise be illegal for them.

Rounds 3 and 5 have combo-objective bosses. Each player must complete their own
two- or three-family checklist within the boss round. An unfinished checklist
loses 10% per missing goal for three-goal bosses, or 15% per missing goal for
two-goal bosses (maximum 30%). The score deduction rounds down, once, before
deciding the winner and adding the win bonus. Only new combos started on a clear table count; extensions still score points but do not complete objectives;
only the scored family counts. The CPU pursues its own objectives too.
Between-round route and upgrade
choices have been removed: Next Round continues to the normal Joker/shop flow.
Round bonuses and relics are automatic and shared. Permanent family upgrades
are available through Combo Upgrade packs in the shop.

The final screen has a Run Recap: best play, direct Joker contributions, families,
records and newly unlocked cosmetic backs. Select backs in Options > Hellatro
Card Backs or from the recap. Scream King unlocks with a match win; Sleepy Mancubus
with five draw/pass turns in a completed match; Pirate Cacodemon with ten
extensions. Golden Slayer requires 1,000 points and Prism five combo families.
These cosmetics do not change gameplay. Profile data lives in Godot's user data
folder in `hellatro_profile.cfg`. Add future art through
`assets/card_backs/catalogue.json`; see the adjacent README.txt.


### Hellatro endless runs (current rules)

Hellatro is now a saved endless run of best-of-five stages. First to three round
wins clears the stage. After five rounds, round wins decide, then stage points;
an exact tie replays the stage. Losing ends the run. Wins let you continue with
Jokers, editions, credits and family upgrades. Stage scores reset, but cumulative
run score continues. Run score and best appear during play; the menu shows best,
furthest stage and last result. Unfinished runs resume with identical hands,
RNG state, shop stock and paid pack choices.

CPU gains +3 per scoring play per extra stage. Both players gain +2 per extra
stage on extensions or four-plus-card plays. Bosses occur every round from stage
3. New combos: Double Crossfire at stage 2 (4 distinct monsters, 2 of each of 2 damage
types; 45 base points), Twin Trinity at stage 3 (two triples; 90), Chaos March at
stage 4 (4+ distinct ranks with exactly one skipped rank; 55 plus 20 per extra).

Packs explain their rewards before purchase, then shake, split and burst into
staggered reveals. One purchase per type per shop across all tiers. Reaching
stage 2 permanently unlocks Rare packs; stage 4 unlocks Legendary packs.

| Pack | Standard | Rare | Legendary |
| --- | --- | --- | --- |
| Joker | 4 CR: pick 1 of 3 weighted offers | 7 CR: 3 Uncommon/Rare offers | 10 CR: 3 Rare offers |
| Edition | 3 CR: pick 1 of 3 editions | 5 CR: pick 1 of 5 | 7 CR: pick 1 of all 8 |
| Upgrade | 3 CR: +5 to a family | 5 CR: +10 | 8 CR: +15 |

Legendary is the pack tier; its Joker rarity guarantee is Rare. Editions replace
an old edition without changing the normal Joker ability. Upgrade packs offer
three families. Stage 2 also unlocks the purple Abyssal Pirate card back; stage
4 unlocks the gold Hell Sovereign variant. Both reuse supplied artwork and are
cosmetic.

Checks: endless_run_test.gd covers saving, paid choices and stage transitions;
endless_ui_test.gd renders the new screens. Thirty seeded automated runs covered
188 rounds, clearing 19 stages and reaching stage 6. This checks functionality,
not human difficulty balance.

Interface font: **m6x11plus by Daniel Linssen** — https://managore.itch.io/m6x11 (free to use with attribution).


Hellatro training: choose How to Play on the Hellatro menu card for a 28-chapter guided practice course. It covers real drag/drop plays, extensions, refills, sort modes, named teams, wild cards, Joker triggers and editions, packs, trades, family upgrades, bosses, relics, Break the Table, stage progression and reference tools. Practice uses a separate table and does not spend the saved run's resources.

Extension scoring: both players earn half the combo base increase, rounded down.
The table retains its full value; Joker, card, round, relic and upgrade bonuses
are added at full strength. A 10-to-30 Imp extension earns 10 base points.

Select cards and press Discard to replace them one for one. Both players get two
discard actions per round; each action may replace multiple cards. The turn and
table are preserved. Replacements require enough cards in the remaining deck.
Discarding does not activate Draw/Pass bonuses or extra-draw effects.

The tenth turn is Final Play: one Last Draw refills/clears the table without
ending that turn. Remaining discards still work. A legal final combo must be
played; Finish Turn is available only when no legal play remains. Both players
use the same rule. Mother's Brood is two Arachnotrons and one Spider Mastermind.

Hellatro extensions keep every card already on the table. Added cards may change the combo category if the whole table forms a valid combo with a strictly higher base value. The extension earns half the base increase, rounded down; bonuses remain full. Extensions never complete boss objectives. Example: Arachnotron pair (10) + Spider Mastermind becomes Mother's Brood (35), earning 12 base points.

JOHNROMEROGOD ranks legal plays using net points, both boss penalties, missing objectives, turns remaining and a bounded search of combos kept in your hand. Rainbow marks the best current legal play; highest immediate points are labelled separately. It can recommend Break the Table before a fresh combo, including the point cost, without treating that combo as a legal extension. Advice uses public state and your hand, never CPU cards or deck order. Chance uses expected values; future draws and opponent moves are unknown.

Music now plays automatically: five Balatro tracks during gameplay, and Wrinkly's Save Cave on the main menu. Soundtrack volume remains in Options. The radio screen and F8 shortcut have been removed. Round introductions and new-stage reminders wait for a click on Next; the bonus/relic page waits for Start Round.
## Latest local changes: chips and card finishes

Ordinary Hellatro monster cards use slightly beige card stock, black names/ranks, dark damage-type labels, subtle printed damage emblems and crisp black sprite outlines. Special cards and Jokers retain their colored faces and finishes without white label panels. Original sprite files remain unchanged.

Damage types also have playing-card suits: Fire Hearts, Rocket Diamonds, Bullet Spades, Melee Clubs, Energy Stars. Corner pips and matching watermarks help identify Flushes. Sort cycles through value, suit and monster; suits are visual aliases for the existing types, with identical scoring, wild-card behavior and CPU rules.

Additional original effects include Infernal flames, red debuff markings for drained monster enhancements, desaturated spent powers and once-per-round Jokers, oily Void highlights, reflective relic/reward surfaces, boss vortices, pack smoke and localized reveal flashes. Cursed cards keep their own curse treatment; status visuals do not change game rules. Hovered Hellatro monster and Joker cards project the whole face as a subdivided perspective mesh, preserving text, tooltips and selection hit areas. Resting cards no longer rock on an idle timer.

Hellatro shops use chips: both players get 5 each round and can earn up to 5 more from combo base gains (10+: 1 chip; 40+: 2; 75+: 3). Extensions use their reduced base gain. Chips carry over; score points and Stage Card Shop Supply remain separate. The voxel stacks use green 1, yellow 5, red 25, purple 125 and cyan 625, with chip clicks during stacking and denomination changes.

Joker packs cost 5/9/13 chips, edition packs 4/6/9, and combo packs 4/6/10. CPU purchases use the same prices. Existing saved credits become chips at the same numeric value. Chip earnings and their round cap are saved.

The game includes original GPU foil, holographic, rainbow and negative finishes, plus a dissolving pack wrapper and staggered card reveals. To rebuild the Windows icon template, run `tools/build_windows_icon_template.py` before exporting; the original template remains intact.

Shop Jokers can be reserved for free, one per player. Reservations keep the exact Joker, edition and price through rerolls, later shops and save/resume. Buy or release it, or reserve another to replace it. The CPU can reserve useful upgrades and save toward them using the same prices. Void portraits alternate between their original and inverted artwork through a slow spectral wipe; their gameplay bonus stays unchanged.

When no possible additions can strengthen the table, its cards dissolve into glowing fragments after scoring. Both decks, Wild cards, rule Jokers and recoverable discards are checked; a blocked current hand alone does not clear it. Points, the last-combo record and the next player's turn remain intact. The proof search runs incrementally to keep play responsive.

Combo names distinguish the recipes: Firing Line is 2 Bullet + 1 Fire (25 base); Double Crossfire is four different monsters, 2 of each of two damage types (40 base, or 45 from stage 2); Triple Crossfire is six different monsters, 2 of each of three types (75 base). Covering Fire stays 1 Bullet + 1 Melee. Existing saves translate the old Crossfire and Balanced Crossfire labels automatically.

How to Play now opens a learning menu with the guided tutorial and a randomized 10-question Combo Quiz. The quiz deals animated example hands, offers four unique answers, explains the highest-scoring combo, and waits for Next after feedback. It uses stage-1 base rules without Joker bonuses, and an isolated random generator and sandbox keep real run state unchanged. After answering, hover any choice for its recipe and a comparison with the cards shown, including lower-scoring combos that also fit. Help stays hidden until you answer. Keyboard 1–4 can select answers; Escape returns to the learning menu.

Button tooltips describe their actual actions, including changing prices, settings and practice screens. Disabled gameplay controls explain what is missing instead of showing the old generic grey-controls message. Unknown future controls stay silent until proper help is supplied.

Presentation effects now heat the active score box during big combos, kick counting Jokers in time with their hit sounds, and flip an upgraded Joker from its old edition through the card back to its new face. Upgrade, boss-goal and round-win stamps land with an impact ring. Round allowances count up with flying chips, and brief translucent color wipes mark screen changes, boss introductions and legendary pack openings. The effects do not change scores, currency, upgrade costs or turn rules. Escape can skip the short upgrade flip.

The Coin Shop (The Vault) is available from the main menu and the in-game Space drawer. Earn one permanent coin per 1,000 new run-score points; partial progress carries between runs. A persistent run ID and score high-water mark prevent duplicate earnings after saves, reloads or penalties. Existing profiles receive starting coin credit for their previous best run, and keep their owned card backs. Helmet Doomguy costs 5 coins and Terminator costs 10; purchasing either opens that Joker family to both players' future offers. Card backs can also be bought and equipped here. Party Mastermind's animated skin costs 8 coins and does not change its existing +12-for-four-cards ability. Purchased animated skins can be removed or re-equipped without losing unlocks. Original images and GIFs remain backed up under art/originals.

The table background uses an original texture-free liquid-marbling shader, with stepped pixel edges and light grain. Its continuous visual clock avoids jumps as colors ease between green play, purple shops, red bosses and gold victories/Vault. Large scoring beats add a bounded, subtle pulse; the visual state does not consume gameplay RNG or change scores. The existing Table Swirl option still selects this background or the illustrated scenery.

Each scoring Joker now winds up, tilts in perspective and swooshes into the played cards. Its coin/hit sound and displayed bonus begin at contact, followed by colored particles and a recoil. Edition beats reuse the same full Joker face with its current skin and edition. Burst colors use independent visual randomness. The shared reveal clock keeps impacts, displayed totals and sound cues aligned at normal or 2.75x counting speed; actual scoring rules are unchanged.

## Engine acknowledgment

Made with Godot Engine, available under the MIT license. See the [Godot Engine license and third-party notices](https://godotengine.org/license/). This acknowledgment is also included in the game package as `assets/GODOT-LICENSE.txt`.

