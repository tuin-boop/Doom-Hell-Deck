# Poker Duel

## Round and stage rules

- Both sides have separate 52-card decks and start with no Jokers. The player starts with $8; the first rival starts with $6. Ranks are 2–Ace; suits are Spades, Hearts, Diamonds and Clubs.
- Draw eight cards and select one to five. The highest applicable poker hand is used; only its scoring cards contribute card Chips.
- Four scoring plays and four discards per round, increased by redeemed vouchers. Playing and discarding refill the hand; the hand-size voucher adds a ninth card.
- Highest accumulated round points wins. Three duel wins qualify you for a solo boss. Three rival wins end the run. Ties replay the round.
- Both sides receive $5 plus $1 interest per $5 held (capped at $5), and the winner receives $2 extra. Money carries over within a stage.
- Each shop has independent offers for each side: two direct purchases and two choice packs. Each side can buy two items. Occasional vouchers cost $10. Rerolls start at $2 and do not reset the purchase limit.
- Five Joker slots, no duplicates. Sell owned Jokers for half price or choose a replacement before paying. Your cards, hand levels, Joker growth, vouchers and gold persist across stages.
- After defeating the solo boss, meet a fresh named rival with a new themed build. Rivals retain and improve their builds throughout their own stage. Early rivals have less gold and a smaller search budget; later rivals start with more Jokers, stronger hand levels and special editions. See [stage rivals](poker-stage-rivals.md).

## Scoring and effects

Base hand Chips and Mult increase with hand levels. Scoring cards add their ranks as Chips (faces 10, Ace 11). Card enhancements and held Steel apply, then Jokers count left to right. +Mult before ×Mult generally scores more. Swap two owned Jokers by clicking them during your turn. Card rows and Jokers stay visible throughout counting; Joker cards remain stationary while their labels, borders, particles and sounds react.

Foil Jokers add 50 Chips, Holographic +10 Mult, Prismatic ×1.5 Mult, Golden $2, when the Joker activates. Lucky Ogre previews use its exact chance-weighted expectation; actual rolls vary. Glitch uses its mean for previews. CPU planning uses those same estimates and considers every legal one-to-five-card subset of its hand. It cannot inspect either draw pile or the opponent's hand.

Enhanced cards: Foil +30 Chips, Enchanted +4 Mult, Prism ×1.5 Mult, Gold $1, Echo scores twice, Steel ×1.25 Mult while kept in hand. Extra copies can form Five of a Kind, Flush House or Flush Five.

## Boss rounds

After three duel wins, a preparation shop leads to a solo boss: no CPU hand or CPU score. Reach the displayed target within your available plays while following the boss decree. Defeating it awards $8 and advances to a fresh rival on the next stage. Targets and decrees become tougher as the run progresses. The opening screen explains the restriction before play. Blocked plays spend a play and score zero; debuffed cards can form hands but give no card Chips or effects.

## Controls and saves

Hold Space to slide in round details and Poker rules; release to hide them. Escape pauses, Enter plays, left-click selects, and dragging drops a selected hand on the table. Separate Sort by Rank and Sort by Suit buttons select a fixed mode. Suit sorting groups Spades, Hearts, Diamonds, then Clubs, with ranks descending within each group. Rank sorting places the highest rank on the left. The chosen order survives refills and save/resume. The hand forms a shallow overlapping fan, with larger paper-colored cards, mirrored corner ranks and four suit colors. Selection rises and lowers smoothly, sorting slides and rotates the same selected card identities into their new positions, and hit areas follow their visible rotation and draw order. Play and Discard flank a compact Sort Hand group. The deck stack on the right shows draw-pile cards remaining over total deck size. Shop receipts identify added Jokers, show hand-level changes and explain that new card copies are shuffled in next round. Hold left-click for 2.75× counting. JOHNROMEROGOD shows the best immediate hand; JOHNROMEROAI plays both seats, including shopping and round progression.

`poker_run.cfg` and `poker_profile.cfg` live in the current Godot user-data folder. Poker never loads or overwrites the Monster Combos run. Counting commits a play once before animation; resuming its saved count does not reapply points, purchases or Joker growth. Restarting one mode keeps the other mode's run and shared cosmetic unlocks.

Poker's run score and records are separate. The permanent Coin Shop remains shared; this initial Poker implementation does not award permanent coins.

## Poker Joker abilities

| Joker | Poker ability |
|---|---|
| Wildling | Wild Grin: +4 Mult on every scoring hand. |
| Vampire | Blood Pact: gain ×0.04 Mult for each scoring face card. Starts at ×1, grows for this run, capped at ×3. |
| Cowboy | Deadeye: +3 Mult for every scoring Spade. |
| Lucky Ogre | Lucky Break: a 1-in-4 chance of +20 Mult on each hand. |
| Greedy | Greedy Grin: +15 Chips per scoring Diamond. Earn $1 if at least two Diamonds score. |
| Professor | Research: each Straight or Straight Flush grows this Joker by +4 Mult, up to +40. Applies to those hands. |
| Swashbuckler | Loot: +2 Mult for each other Joker in your row. |
| Rockstar Ogre | Encore: +6 Mult when your hand type changes from your previous play. No bonus on your first play. |
| Mug of Beer | Another Round: +1 discard each round. Discarding readies +4 Mult for your next play; does not stack. |
| Golden Key | Key Turn: ×1.75 Mult when both a red suit and a black suit score. |
| Ammo Chest | Open Chest: +40 Chips on every hand. Every fourth scoring play also earns $3. |
| Clown Gnome | Odd Company: +6 Mult when at least three scoring cards have three different suits. Non-scoring cards do not count. |
| Glitch Ogre | Signal Swap: add a random +2 to +6 Mult. Previews and CPU planning use the average, +4. |
| Tennis Ogre | Rally: retrigger every scoring card once, including its enhancement. Larger hands get more retriggers. |
| Helmet | Hold Your Ground: ×1.5 Mult while behind in round points. |
| Terminator | Target Acquired: ×2 Mult on Four of a Kind, a Straight Flush or rarer hands; +8 Mult on Three of a Kind or a Full House. |
| Wildling Scout | Wild Pack: +8 Mult when at least two Clubs score. |
| Gnome | Small Fortune: +6 Mult when at least two scoring cards have ranks 2 through 5. |
| Porkchop | Feast: +30 Chips for each scoring card with rank 2 through 5. |
| Djinn’s Lamp | Three Wishes: ×1.75 Mult on your first three plays each round. |
| Mad Ogre | Seeing Red: +6 Mult while behind in round points. |
| Torch | Keep It Lit: each discard action banks +4 Mult for your next play, capped at +12. |
| Christmas Ogre | Stocking Filler: +1 Mult per card kept in hand, capped at +6. |
| Dagger | Quick Strike: +4 Mult when you play only one or two cards. A cheap boost for small hands. |
| Voodoo Doll | Grave Charm: +3 Mult for each scoring Diamond. |
| Cake | Birthday Treat: ×3 Mult on your third play each round. |

Design reference: [official Balatro FAQ](https://www.playbalatro.com/faq). Poker Duel uses its own CPU match rules, progression, implementation and adapted Joker effects.

## Counting presentation

CPU hands use a red table frame and a CPU HAND nameplate; your hands use blue. Each scored hand slides and fades off the table after its total is counted. Card-specific Joker bonuses hit their eligible scoring cards, with per-card Chips/Mult steps, a connecting trail, tilt, particles and a floating amount. Whole-hand bonuses wiggle the Joker. Retriggers and enhanced cards have their own scoring beats; counting does not modify a card's permanent upgrade. Numbers update on impact, Balatro chip/mult sounds rise in pitch through the count, and holding left-click retains the 2.75× speed option.

The speaker button beside Ogre Tips/Advice toggles only the Ogre voice and remembers the choice in settings. Text tips, music and scoring effects remain active.

Selecting cards gives a short, immediate Ogre announcement such as “You have a pair”, “You have a flush” or “You have a full house”. It changes when the hand type changes, recognizes Royal Flush separately, and does not restart just because you sort. Ogre tips remain below the score panel; boss rules are in the right-hand Space drawer.

## Round allowance and card feedback

Both sides have four scoring plays and four discard actions each round. Mug of Beer still grants one additional discard. The badges under each score show uses remaining; discarding spends one discard action, not one play. Earlier saved rounds receive their extra base discard once when loaded.

Cards enter the table one at a time, 80 ms apart, with an individual landing sound for every played card. Distinct card cues are allowed to overlap even during 2.75× counting. Selection, dealing, discarding and sorting use the existing card sounds; scoring and money payouts use chip/mult and coin hits. Music briefly ducks by 4 dB during the count, shuffle and payout without changing its saved volume.

At round end, both decks visibly gather, cut, riffle and square up before the results appear. Round income then counts up with coin sounds. This presentation never awards income a second time and uses no gameplay randomness.

Playing cards use a shared portrait box and baseline in both artwork styles. Transparent margins are excluded when fitting artwork, original sprites use integer enlargement, and the footer and suit symbols have reserved space. Opponents now use larger colored fantasy names such as Gribbit the Goblin or Varka the Orc, with no enemy portrait. These identities are cosmetic and use their own randomness.

## Card travel and visual examples

Both Poker rules views show five-card examples for all nine standard hands; cards outside the scoring hand are dimmed. Discards stagger into spinning off-screen throws. Replacement cards leave the draw pile one by one, flip face-up and settle into their sorted hand positions. The visible hand and deck counts follow these arrivals and departures. Played cards swoop from their actual hand positions, with per-card landing sounds, a bounce and a small impact ring.

Travel is presentation only: card removal, refills, discard spending and scoring commit once before the effect. Pausing freezes travel. Loading a saved action restores the committed hand without replaying costs or rewards. Inputs wait for card travel to settle; the opponent uses the same visible discard/deal sequence with hidden card faces.

## Deck inspection and pack persistence

Hold Space during play to inspect Remaining or Full Deck in the centre, with round details on the left and Poker rules on the right. Remaining counts only your draw pile; cards already drawn, including the hand, are faded. Rank/suit duplicates show a count. Gold borders mark upgraded copies, with upgrade details on hover. The match and card flights pause while inspecting; releasing Space returns to play.

Opening a pack commits its price and purchase once. Its predetermined two rewards and any pending Joker replacement are saved, so resuming cannot reroll the reward or charge again. A full Joker row requires an explicit replacement. The existing Monster Combos wrapper shake, rupture, dissolving foil, confetti and sounds are reused; the rewards fan out before becoming selectable.


Graphics and testing shortcuts
------------------------------
Options now separates Graphics, Audio, General, and Testing. Graphics has a saved
Card Anti-Aliasing toggle with a live preview. It defaults off for crisp pixel
art. On adds a thin feathered mesh around the outer paper silhouette. Interior
artwork, pips and rank glyphs retain their original texture sampling. Supported
renderers also use 4× 2D MSAA; the edge mesh works on Compatibility/OpenGL too.
Options is also available from the Poker pause menu.

During an active Poker run, F6 (or typing OGRESKIP) skips a round using normal
win/progression handling. F7 (or OGREBOSS) opens boss preparation for the current
stage; using it while already at a boss opens the following stage's boss.
These are testing shortcuts: they retain the current deck/Jokers and do not add
artificial points to the run score. Normal F6 round rewards still apply. The
Testing tab offers the same actions. Ended runs cannot be skipped or revived.

Boss rounds open with a full-screen, themed announcement: large emblem, game
logo, boss name and typewritten decree. Left-click anywhere (or Enter) after
the entrance begins to continue. Combat reminders show the boss name; hold
Space or hover the reminder to read the decree again.

Royal vouchers
--------------
Occasional 10-gold shop vouchers add a run-long extra hand card, discard, or
scoring play. Each is unique and uses one shop purchase, with a pack-style
opening, an explicit Redeem button, and a bonus announcement. See
[poker-vouchers.md](poker-vouchers.md) for mechanics and the Balatro reference list.

Selling Jokers
--------------
In the Poker shop, click an owned Joker to show its sale action on the right.
Click Sell to receive half its current shop price, rounded down to whole gold.
The current shop price includes the usual edition surcharge; stamps and grown
abilities do not increase its sale value. Escape or another click on the
selected Joker cancels the selection. Selling frees a Joker slot and does not
use one of the two shop purchases, even when both purchases are already spent.

The sold Joker's edition, stored growth and stamps leave with it. Other Jokers,
hand levels, vouchers, the rival and purchase history are retained. The Joker
flies toward the gold display with coin sounds and the remaining row slides
into its new positions. The saved transaction cannot pay twice after a reload.
Selling is unavailable while opening a pack/voucher, confirming a replacement,
or applying an upgrade.
