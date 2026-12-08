# Beer Mug, Professor, Swashbuckler and Cowboy artwork

The four supplied PNGs replace their existing files under `assets/jokers/`: `beer_mug.png`, `professor.png`, `swashbuckler.png`, `cowboy.png`. Existing IDs, ability definitions, rarity, editions, growth, stamps and saved ownership are unchanged. Variants that reuse those files inherit the replacement art.

Godot texture imports were regenerated and the four corresponding `.ctex` resources and import metadata are included in the packed build, alongside the source images. A Godot 4.7.2 release probe compared every opaque source pixel against the texture actually returned by `SupportJokers.texture_for`: Beer Mug 1,495, Professor 2,472, Swashbuckler 2,133, Cowboy 2,478 matching pixels. Native rendering was inspected in Crisp and original Joker frames. Captures: `captures/joker-art-refresh-crisp.png` and `captures/joker-art-refresh-original.png`.

This build also adds the requested rare Tuin portrait. The same release probe checks his natural seeded selection and stable appearance through another round and save/resume. The portrait/chatter suite and normal release startup pass with isolated profiles; the user save was not modified.
