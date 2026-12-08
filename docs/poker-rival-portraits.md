# Rival portraits and guest duelists

The four supplied 256×256 transparent sheets are preserved unchanged in `assets/rivals/`. Runtime AtlasTextures select one of sixteen 64×64 tiles per sheet; no resampling or repainting is baked into the assets. The selected portrait is stable for the current stage and save. Selected asymmetric faces are mirrored to face the table. Framed top-right portraits float gently and give a small talking movement; the player Joker row uses the same compact layout as solo bosses to keep all five slots clear.

Normal rivals remain Goblins, Orcs and Ogres. Independently of the gameplay RNG, each new stage has a 5% chance of a guest Duelist replacing its usual race. Guests receive the same stage build, budget and difficulty. Their names map to the supplied sheet in reading order:

| Row | Names, left to right |
|---|---|
| 1 | Aiko, Mei, Hana, Rin |
| 2 | Yuna, Akari, Yuki, Rei |
| 3 | Emi, Nana, Mika, Hina |
| 4 | Sakura, Sumire, Kaori, Sora |

Portraits appear during normal duels, leaving solo boss art intact. Each race has twelve short lines across opening, own-play and player-play pools. A round opening speaks with 70% probability; completed hands can trigger a remark with 55% probability after a minimum nine seconds of visible fight time since the previous line. Repeated hand events and consecutive identical lines are suppressed. Text types in with the existing randomized voice clips, quieter than the main effects. The Audio Ogre voice setting also mutes rival voices. Pausing, menus, Space details and solo bosses suspend chatter. All portrait choices and speech randomness are separate from gameplay RNG.

Validation: all 64 atlas regions, all 16 guest name mappings, deterministic selections, 110 guests in 2,000 stage entries (5.5%), cooldown/dedup, voice playback/mute, pause/Space/solo suppression, reset, Joker layout and unchanged gameplay RNG. Stage-rival and counting regressions also pass. Native captures are in `captures/rival-portrait-1.png` through `rival-portrait-4.png`.

Release correction: the image load must execute outside `assert`, since release templates strip assertion expressions. Verified all 64 tiles have actual nontransparent pixel data in the Godot 4.7.2 release template and captured Rukka the Orc from that renderer (`captures/rukka-release-portrait-fixed.png`). The release probe uses explicit checks rather than assertions.

Direction review: all 64 portraits were rendered in a Godot 4.7.2 release gallery before changing orientation. The Orc and Ogre pools now mirror every sheet tile. Goblin settings are unchanged. Mika (row 3, column 3, guest index 10) retains her existing left-facing mirror; other girls are unchanged. Before/after gallery captures are `captures/directions-before-*.png` and `captures/directions-after-*.png`. The Goblin and Duelist portrait grids were verified pixel-identical before and after the group change.

Additional rare guests: Elise (blonde ponytail) and Clara (brown hair) use the supplied standalone PNGs unchanged, bringing the pool to 66 portraits and 18 named Duelists. Their original aspect ratios are preserved at an integer pixel scale. The overall guest chance remains 5% per stage, shared across all 18 guests. Portraits remain stable throughout the stage; a round win does not reroll them. Both were selected through the real seeded rare-rival generator and verified in a Godot 4.7.2 release build through another round and save/resume. Captures: `captures/rare-guest-elise.png` and `captures/rare-guest-clara.png`.

Piper is an additional named rare Duelist, bringing the totals to 67 portraits and 19 guest names. The combined rare-rival chance remains 5% per stage. Her 63×69 PNG is preserved unchanged and rendered at a sharp integer scale without stretching. The release probe verifies actual random selection, pixel data, stable appearance between rounds and save/resume. Capture: `captures/rare-guest-piper.png`.

Tuin joins the rare Duelist pool under his requested name, bringing it to 20 guest names and 68 total portraits. His supplied transparent PNG is unchanged at `assets/rivals/tuin.png`; the combined rare-rival chance remains 5% per stage. Release validation covers random selection, pixel data, stable portrait between rounds and save/resume. Capture: `captures/rare-guest-tuin.png`.
