# Poker UI frame-time audit

Measured on 4 December 2026 with Godot 4.5.2, OpenGL compatibility,
NVIDIA RTX 5070 / driver 616.64, a 144 Hz display, and a 1296 × 846 window
(1440 × 940 logical canvas).

| Render path | Before, average FPS | Rebuilt pack, average FPS | Rebuilt pack p99 frame time | Rebuilt pack longest steady frame |
| --- | ---: | ---: | ---: | ---: |
| Poker table | 144 | 209 | 5.42 ms | 5.58 ms |
| Pack dissolve | 41 | 299 | 4.25 ms | 4.47 ms |
| Space inspector opening/closing | 65 | 218 | 5.98 ms | 6.17 ms |

The first 60 frames are tracked separately. The rebuilt pack's first opening
peaked at 7.47 ms; the first inspector transition peaked at 12.44 ms.
All measured interactive frames fit the 16.67 ms budget for 60 FPS. Sustained
rendering in these scenarios fits the 6.94 ms budget for 144 FPS; isolated
first-use frames can still exceed that tighter budget.

These are uncapped rendering measurements, not a universal minimum-FPS promise.
Normal play keeps VSync enabled and follows the monitor refresh rate. Timing
excludes application startup. Gameplay is held still in the table/dissolve
benchmarks; inspector animation is stepped at 144 Hz. GPU rendering, main-canvas
redraw, effect viewports and presentation are included. The benchmark does not
measure every hand, resolution or GPU.

## Changes

- Replace hundreds of per-frame dissolve polygons with a shader and a cached
  deterministic noise texture. This also removes polygon triangulation errors.
- Compile/render finish effects at startup, then update only visible surfaces.
  This removed the roughly 58 ms first-pack shader hitch in the native test.
- Cache static inspector deck/rules pages at double resolution. Slide their
  textures during transitions; keep buttons, hover help and live scores active.
  Invalidate on deck, pile, enhancement, hand count, tab, boss or font changes.
- Prewarm inspector contents while choosing a play or browsing the shop.
- Batch each pixel-art suit into one reusable mesh; cache text wrapping, paper
  styles and deterministic confetti data. Keep larger animated text.
- Skip drawing fully hidden table/shop content behind opaque overlays.

## Verification

Ten gameplay/UI checks passed: pack shop, card travel, hand layout, sorting,
card lineup, balance, polish, feedback, counting and poker rules. Native captures
were inspected for pack dissolve, suit shapes, remaining/full deck and rules.
A native test against the rebuilt embedded pack verifies panel reuse and
invalidation, complete/transparent dissolve alpha, unchanged RNG and suit mesh
geometry. Release EXE startup also passed (`--quit-after 120`, exit code 0).

Reproduce the rendering benchmark with `builds/profile-poker-ui.gd`.
Raw baseline and rebuilt-pack results are in
`reports/poker-ui-performance-baseline.json` and
`reports/poker-ui-performance-packed.json`.
