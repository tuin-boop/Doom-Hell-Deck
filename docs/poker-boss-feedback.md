# Visible Poker boss rounds

The saved round inspected during this report was stage 1, round 3, with The
Locksmith active. The player's three plays had scored only hand kind 5 (Flush).
The first Flush scores; further Flushes are blocked by that boss. The scoring
model already returned the correct reason, but the normal play UI concealed the
boss rule in the Space drawer and showed insufficient feedback.

Boss rounds now open with an animated full-screen entrance, large BOSS ROUND
heading, boss name, exact rule, impact/seal sounds and a Face the Boss button.
Click or Enter acknowledges it after a short entrance animation. No cards move,
CPU actions happen or resources are spent while it is open. The acknowledgement
is saved, and autoplay acknowledges automatically. Older active boss saves get
the entrance on their next entry.

The rule remains in a banner above the table. Selecting a blocked hand displays
its hand type, 0 POINTS, and the reason in the table; the Play button turns red
and says PLAY / 0 POINTS. The Ogre repeats the restriction. Counting also shows
the reason instead of a generic points label, and zero-point hands use a cancel
sound rather than victory/coin audio. The boss rules and scoring are unchanged.

Signal Swap's tooltip now says only what it does: add +2 to +6 Mult at random.
The CPU/preview expected-value implementation note has been removed from the UI.

Validation: `scripts/poker_boss_warning_test.gd` checks first-use Flush scoring
under all ten bosses, Locksmith repeats, Oathkeeper restrictions, the intro
pause/input/save lifecycle, early warnings and unchanged totals on blocked plays.
Ten existing Poker/UI regression checks passed. Native captures are available as
`captures/poker-boss-entrance.png`, `poker-boss-blocked-preview.png`, and
`poker-boss-blocked-count.png`.
