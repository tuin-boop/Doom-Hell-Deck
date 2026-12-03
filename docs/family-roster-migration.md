# Family roster migration

The live Ogre & Odds roster now uses 20 selected portraits from five original Franuka groups. Internal type tokens and legacy IDs remain stable for owned cards and special-card encoding. Visible labels use monster families.

| Family | Creatures and ranks |
|---|---|
| BOG DWELLERS | Slime 1, Medusa 2, Lizardfolk 3, Beholder 6 |
| DESERTIC | Mummy 1, Djinn 2, Anubis Warrior 4, Purple Worm 7 |
| WILDLINGS | Goblin 1, Orc 2, Cyclops 4, Ogre 5 |
| UNDEAD | Skeleton 1, Vampire 2, Lich 4, Death Knight 6 |
| FEYWILD | Pixie 1, Satyr 2, Dryad 3, Owlbear 5 |

Four copies of each monster plus one Wild card gives an 81-card starting deck per seat. Saved pre-family runs receive a `.before-families` backup; both future decks receive the three new identities equally. Existing round scores and turn counts remain intact. Invalid legacy tables clear into the discard pile.

The fantasy Joker pass retains 26 base Jokers and 104 upgraded variants. Their artwork and rules use the new families; the illustrated checklist is updated alongside the game.

Validation:

- Source and packed: 20 identities, five equal groups, ranks 1–7, pairs, Flushes, Marches, Apocalypse, named teams, special-copy decoding, family wording and save migration.
- All 28 tutorial chapters complete in the packed game.
- 500 randomized quiz questions and all post-answer explanations pass.
- God-advisor boss goals, extension exclusions, legal plans, state/RNG and information boundaries pass.
- 20 seeded AI matches / 100 rounds completed; 2,115 actions, ten turns per seat, no stalls. This is a functional regression check, not a full long-run balance study.
- Native game, all 20 cards, and browser-based Joker checklist visually inspected.

Included in the Ogre & Odds v0.5.0 release. Earlier Hellatro release downloads remain unchanged.
