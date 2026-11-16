# Full Game win

How the Full Game is won and what plays after. **Seen via RAM edit** (play run x1): the strength grids were set
to 48 black sections plus one mixed section, and the game's own code did the rest. People have won it by normal
play; our own legit runs got rows 3-6 black (play runs c1-c9).

## Trigger

- The yard pass (`engine/fullgame/sections.asm`) rescores every section except the current one about every
  1000-1300 frames. Score = +3 for each of self (twice), N, E, S, W holding black, -3 for each holding red; black
  strength += score, red -= score; 0 or less is wiped. The current section takes its live population counts.
- `FullGameHandler` (`home/game_over.asm`) ends the game when B.Area (`$7E02ED`) = 49 and R.Area (`$7E02EF`) = 0.
  `wEndFlags` bit 3 is not involved (its path needs `wFullGameFlagEB4E`, which is never set).
- There is no human counter: "drove out the humans" is only text.

## Sequence

| Mode | What plays |
|---|---|
| $23 | mosaic out of the current view |
| — | popup $0D: "Congratulations! You conquered the entire yard. You defeated the red ants and drove out the humans. Life is good, if you're a bug!" (waits for A) |
| $36-$38 | iris out; "YUCK! Ants!!!": family and dog run past the fence (`ending/fence_yard`, `fleeing_humans`) |
| $39 | house on the hill darkens step by step: "We did it!!", "We drove them out of the house!" |
| $3A-$3B | black ant swarm: "No one can stop us now!", "This will be a paradise for black ants!" |
| $40-$41 | credits |
| $42-$43 | SimAnt logo, pan down to the forest, THE END (held for good; no input leaves it) |

Music: song 49 from the iris out, song 50 for the credits and THE END. The save in SRAM is not touched.

The debug menu's FULL END (see `docs/bugs_and_glitches.md`, Debug menu) starts at mode $36, without the
mosaic and the popup.
