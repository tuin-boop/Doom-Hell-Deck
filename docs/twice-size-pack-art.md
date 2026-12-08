# New pack sprites at 2x

Replaced poker-joker.png and poker-hand-upgrade.png with the supplied pixel art. Transparent outer margins are trimmed only at runtime. Visible Joker artwork is 77×118, rendered at 154×236 logical pixels; hand upgrade art is 76×118, rendered at 152×236. Both use nearest filtering and fit the existing 238-high shop slots. Window/viewport scaling still applies normally. Opening animation starts from the same 2x dimensions and retains its intentional anticipation scale/tilt. Boost and Combo wrappers keep existing sizes.

Pack dissolve now unwraps CanvasTexture to its diffuse image before binding the shader sampler, preventing white wrappers.

Validated source pixels, exact dimensions, nearest filter and shop containment in the actual Godot 4.7.2 release. Shop, both opening states and both dissolves captured and inspected. Existing pack-shop transaction/resume and Combo pack-art regressions passed. No gameplay or pricing changes; isolated test profiles only.

Build: builds/OgreAndOdds-NewPackArt.exe, also builds/OgreAndOdds.exe. Captures: captures/twice-packs-shop.png and captures/twice-pack-joker-opening.png, -rupture.png plus level equivalents.
