CPU shop selling
================

The CPU compares its normal buys and vouchers with a sell-and-buy upgrade.
It can sell one owned Joker, or two when both are needed to afford a specific
visible Joker offer. Each sold Joker returns half its shop price, rounded down,
including the normal edition surcharge. Stamps do not raise sale value.
Sales do not spend a purchase; the new Joker spends one of the usual two picks.

The planner compares the whole current build with the resulting build using
public representative hands. It includes saved growth, editions, stamps, hand
levels, held gold and scoring order. A candidate needs at least 5% projected
improvement. If an affordable Joker fits an empty slot, it buys without selling.
The shortlist is bounded at six sale combinations per visible Joker offer.
Projection caches are shared with normal purchase planning; cash-independent
rows reuse projections when only the wallet differs.

It evaluates its own deck and build, the public boss and visible offers. Player
purchases, live hands, draw-pile order and sealed pack contents are excluded.
CPU actions remain hidden in the shop; its resulting Jokers appear in play.
The same planner is available to the existing autoplay test mode.

Sale and purchase commit together. The offered item, current build and wallet
must still match the plan. Invalid or stale plans spend nothing. A failed grant
restores the original row, cash and Joker metadata. Successful trades remove
retired editions/growth/stamps, grant the new Joker, charge its full price and
save the final transaction once. Solo bosses still have no CPU shop actions.

Validation
----------
- Single-sale fixture: sell Golden Goose for 2, add 6 held gold, buy an 8-gold
  Djinn's Lamp. The projected whole-build score rises about 48% in that fixture.
- Two-sale financing, exact cash/purchase ledger, no duplicate payout or stale
  commit, saved ownership, grown/stamped asset protection, no needless sale.
- Forty varied builds: 24 projected upgrades accepted in the deterministic
  screening set. This checks planning invariants, not overall win-rate balance.
- Existing 200 independent shops, sealed-pack fairness, Professor replacement
  regression, player selling and 25-duel-round regression pass.
