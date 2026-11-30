# Initial chip economy check

Both seats receive 5 chips per round and may earn another 5 from scoring combos. Awards use base gain after the extension reduction: 10+ earns 1, 40+ earns 2, 75+ earns 3. Joker multipliers and the CPU stage-pressure bonus do not increase the award. Merchant cards retain their separate ability to earn a chip.

Pack prices (Standard/Rare/Legendary): Joker 5/9/13; edition 4/6/9; combo 4/6/10. Direct Joker prices rise by 25%, rounded up. Selling values and reroll costs are unchanged. Existing saved balances retain their numeric value; round earnings are serialized to prevent resetting the cap on resume. Stage Card Shop Supply is separate.

`scripts/chip_rounds_test.gd` ran 100 real animated AI-vs-AI rounds with matching Cowboy/Lucky Imp builds, alternating starting seat, no stage pressure, and deterministic gameplay seeds. Both players received ten turns in every round (2,000 turns total). No stalls or currency discrepancies occurred.

Player combo earnings: 485 chips, with the cap reached in 85 rounds. Opponent earnings: 487 chips, capped in 90 rounds. These results support implementation symmetry under this setup; they do not prove every build or shop strategy is balanced.

`scripts/chip_economy_test.gd` checks 5,001 denomination balances, award thresholds, identical per-seat caps, actual scoring commits, preview purity, allowance funding, pack prices/selection gating, purchase limits and saved earnings. CPU build choices, God hints, special-card commits, AI spectator play, all 28 tutorial chapters and 95 guide-page layouts also passed their focused checks.

Native rendering checks covered the four original GPU card finishes, all nine pack kind/rarity combinations, upgraded-Joker purchase/preview/cancel/resume/confirm, and chip stacks in the shop and on the board. Sound keys `BL_chips1` and `BL_chips2` use the existing presentation audio files.
