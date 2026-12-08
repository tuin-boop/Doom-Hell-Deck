# Seventeen new Poker Jokers

Confirmed abilities; stable new IDs 357–373. All are Poker-only and available in both players’ shop and pack pools. Existing save IDs remain unchanged.

| ID | Name | Ability | Price | Rarity |
|---:|---|---|---:|---|
| 357 | BLACK CAT | Nine Lives: +9 Mult on your first play each round. | 5 | common |
| 358 | CRYSTAL BALL | Foresight: +3 Mult per scoring Ace. | 5 | uncommon |
| 359 | PHOENIX FEATHER | Rekindle: ×1.5 Mult when no discards remain. | 7 | rare |
| 360 | ANCIENT SPELLBOOK | Study: +1 Mult per level above 1 of the hand played, capped at +12. | 6 | uncommon |
| 361 | POISON APPLE | Poisoned Gift: +30 Chips when a 2 or 3 scores. Once per hand. | 4 | common |
| 362 | HAUNTED CANDLE | Last Light: +4 Mult per play already used this round, capped at +12. | 6 | uncommon |
| 363 | RAVEN WITH COIN | Finder’s Fee: earn $1 when a King scores. Once per hand. | 5 | common |
| 364 | GOLDEN BELL | Perfect Chime: +6 Mult when exactly five cards score. | 5 | uncommon |
| 365 | RABBIT’S FOOT | Lucky Escape: +20 Chips per discard remaining, capped at +80. | 5 | common |
| 366 | RUSTY ANCHOR | Hold Fast: +30 Chips if at least three cards remain in your hand after playing. | 4 | common |
| 367 | TREASURE MAP | X Marks the Spot: earn $2 on a Straight or Straight Flush. | 6 | uncommon |
| 368 | DRAGON CLAW | Royal Grasp: +15 Chips per scoring face card. | 5 | uncommon |
| 369 | STORM CLOUD | Thunderclap: +8 Mult on a Flush or Straight Flush. | 6 | uncommon |
| 370 | ICE CRYSTAL | Cold Precision: +6 Mult on Three of a Kind or Four of a Kind. | 5 | common |
| 371 | BROKEN CHAIN | Break Free: ×1.5 Mult on a Straight or Straight Flush. | 7 | rare |
| 372 | METEOR | Impact: +60 Chips on a Full House or Four of a Kind. | 6 | uncommon |
| 373 | FOUR-LEAF CLOVER | Lucky Four: +4 Mult per scoring 4. | 5 | common |

Scoring uses eligible scoring cards after boss debuffs. Crystal Ball, Dragon Claw and Clover target each matching card; Raven targets Kings and pays once per hand. Whole-hand effects use the existing Joker animation and audio. Spellbook reads the played hand’s actual level. Dynamic tooltips show first-play availability, no-discard readiness, Candle Mult and Rabbit Chips.

Validation: source test poker_nine_new_jokers_test.gd covers all seventeen triggers, boundaries, caps, nontriggers, level scaling, targeted hits, cash limits, debuffs/blocked plays, editions/stamps, traced versus preview score parity, shop inclusion for both owners, isolated save/load and immutable input. Existing counting, balance and Crown/Egg regressions passed before the second eight were added; the full seventeen test passed after all changes. The Godot 4.7.2 release probe checked seventeen trigger outcomes and compared all seventeen imported sprite textures with opaque source pixels. All artwork inspected in Crisp and original frames, four groups each. User saves untouched. No large balance simulation was run.

Build: builds/OgreAndOdds-SeventeenNewJokers.exe and builds/OgreAndOdds.exe. Release log: builds/release-seventeen-jokers.log. Captures: captures/nine-new-jokers-1-crisp.png through -4-crisp.png and matching -original.png.
