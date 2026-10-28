# SimAnt (SNES) songs and sound effects

There are 65 sequences (`SoundSongTable`, `$08:838B`, one `.addr` per song in bank $08). Music and SFX use the same format
(see SPC_DRIVER.md). A sound set's song list (`SoundSetN_Songs`) is uploaded back to back to ARAM `$1380+`, with a
pointer table at `$1300`. The game plays **slot k** of the current set by writing command `2*(k+1)` to an APU port:

* port 0 (`$2140`, music player, lowest priority): `PlayMusic` `$00:8E88` (A = command; skipped if `$33` = 0, music off)
* port 1/2/3 (`$2141-3`, SFX players): `PlaySfx1/2/3` `$00:8E97/$8E9D/$8EA3` (Y = port). Each call toggles bit 0 from a
  per-port counter `$3B,y`, so the same command played twice in a row still restarts. Flags `$34-$36` = SFX on/off.
  `$00:8EBE` is a long-addressing copy for port 3. `$00:8EE0` plays on port 3 only if port 3 reads 0 (the previous SFX finished).
* port 2 is also written directly by `$03:E77A/$E7CF` (command `$42`). Many routines write 0 to all four ports (stop) before a set change.

The command, not the song id, is what the game code contains. So the same call site plays a different song depending on the loaded
set (slot `$16` is a per-set surface theme, and set 0 reuses the low slots for title/menu music).

"Where it plays" comes from logging every APU port write while replaying the play checkpoints' input logs
(`tools/collect.py`: tour_head, b1_win, b2_win, b3_long_win, b3_qdead, c1_head, c3_q10end, c2_ate). The screen was
captured 1 s after each music command and right after each SFX command (`tools/shots*.py`, `tools/montage*.png`).
Confidence: **high** = seen/heard in an unambiguous context; **med** = seen, but the context is inferred; **low** = never
triggered in the replays, so the name says only the slot. All 65 are referenced by a set except song 60.

## Command (slot) map

| command | slot | sets 1-10 | set 0 | set 11 |
|---|---|---|---|---|
| $02 | 0 | 0 `music_overview_map` | 12 `music_title` | 50 `music_set11_slot02` |
| $04 | 1 | 1 `music_black_nest` | 11 `music_game_start` | 23 `music_set11_slot04` |
| $06 | 2 | 2 `music_red_nest` | 10 `music_set0_slot06` | 49 `music_set11_slot06` |
| $08 | 3 | 3 `music_scenario_won` | 48 `music_main_menu` |  |
| $0A | 4 | 4 `music_slot0a_ingame` | 9 `music_ant_information` |  |
| $0C | 5 | 5 `music_behavior_control` | 24 `sfx_walk` |  |
| $0E | 6 | 6 `music_caste_control` | 24 `sfx_walk` |  |
| $10 | 7 | 7 `music_file_menu` | 24 `sfx_walk` |  |
| $12 | 8 | 8 `music_graphs` | 24 `sfx_walk` |  |
| $14 | 9 | 24 `sfx_walk` | 24 `sfx_walk` |  |
| $16 | 10 | per set: 1:13, 2:14, 3:15, 4:16, 5:17, 6:18, 7:19, 8:20, 9:21, 10:46 | 24 `sfx_walk` |  |
| $18 | 11 | 22 `music_house`, 24 `sfx_walk` | 24 `sfx_walk` |  |
| $1A | 12 | 24 `sfx_walk` | 24 `sfx_walk` |  |
| $1C | 13 | 25 `sfx_dig` | 24 `sfx_walk` |  |
| $1E | 14 | 27 `sfx_slot1e` | 24 `sfx_walk` |  |
| $20 | 15 | 28 `sfx_hungry` | 24 `sfx_walk` |  |
| $22 | 16 | 29 `sfx_slot22` | 24 `sfx_walk` |  |
| $24 | 17 | 31 `sfx_pick_up` | 24 `sfx_walk` |  |
| $26 | 18 | 32 `sfx_fight` | 24 `sfx_walk` |  |
| $28 | 19 | 34 `sfx_rain_warning` | 24 `sfx_walk` |  |
| $2A | 20 | 37 `sfx_slot2a` | 24 `sfx_walk` |  |
| $2C | 21 | 38 `sfx_cursor` | 38 `sfx_cursor` |  |
| $2E | 22 | 39 `sfx_select` | 39 `sfx_select` |  |
| $30 | 23 | 40 `sfx_eat` |  |  |
| $32 | 24 | 41 `sfx_slot32` |  |  |
| $34 | 25 | 42 `sfx_slot34` |  |  |
| $36 | 26 | 43 `sfx_recruit` |  |  |
| $38 | 27 | 44 `sfx_slot38` |  |  |
| $3A | 28 | 45 `sfx_slot3a` |  |  |
| $3C | 29 | per set: 1:24, 2:58, 3:24, 4:61, 5:56, 6:24, 7:24, 8:24, 9:24, 10:24 |  |  |
| $3E | 30 | per set: 1:24, 2:24, 3:24, 4:62, 5:26, 6:24, 7:24, 8:24, 9:26, 10:26 |  |  |
| $40 | 31 | per set: 1:24, 2:24, 3:24, 4:24, 5:57, 6:24, 7:24, 8:24, 9:30, 10:30 |  |  |
| $42 | 32 | 24 `sfx_walk`, 33 `sfx_full_game_ambient` |  |  |
| $44 | 33 | 24 `sfx_walk`, 35 `sfx_full_game_tick` |  |  |
| $46 | 34 | 24 `sfx_walk`, 36 `sfx_house` |  |  |
| $48 | 35 | 24 `sfx_walk`, 47 `sfx_slot48` |  |  |
| $4A | 36 | 51 `sfx_queen_destroyed` |  |  |
| $4C | 37 | 52 `music_yellow_ant_died` |  |  |
| $4E | 38 | 53 `sfx_slot4e` |  |  |
| $50 | 39 | 54 `sfx_slot50` |  |  |
| $52 | 40 | 55 `sfx_slot52` |  |  |
| $54 | 41 | 59 `sfx_slot54` |  |  |
| $56 | 42 | 63 `sfx_lay_eggs` |  |  |
| $58 | 43 | 64 `sfx_fed_by_nestmate` |  |  |

## All sequences

"tracks used" = which of the 8 track slots in the header are non-zero. Track n always drives DSP voice n.
SFX use tracks 4-7 (mostly 6/7), so a port-3 SFX steals those voices from the music.

| id | name | ROM | bytes | tracks used | set:command | where it plays (evidence) | conf. |
|---|---|---|---|---|---|---|---|
| 0 | `music_overview_map` | $08:A11B | 690 | 012345 | 1-10:$02 | slot $02 in game sets: Surface/Nest Overview and trail-scent map screens | high |
| 1 | `music_black_nest` | $08:9AB3 | 750 | 012345 | 1-10:$04 | slot $04: underground view of the black (player) colony | high |
| 2 | `music_red_nest` | $08:A3CF | 345 | 012345 | 1-10:$06 | slot $06: underground view of the red colony | high |
| 3 | `music_scenario_won` | $08:A52A | 295 | 012345 | 1-10:$08 | slot $08 in game sets; heard on port 3 with "Congratulations. Save your game", and when returning to the main menu before set 0 reloads | med |
| 4 | `music_slot0a_ingame` | $08:A653 | 236 | 012345 | 1-10:$0A | slot $0A in game sets (set 0 uses slot $0A for the Ant Information music); not heard | low |
| 5 | `music_behavior_control` | $08:A96A | 455 | 012345 | 1-10:$0C | slot $0C: Behavior Control panel | high |
| 6 | `music_caste_control` | $08:A741 | 551 | 012345 | 1-10:$0E | slot $0E: Caste Control panel | high |
| 7 | `music_file_menu` | $08:BF01 | 851 | 012345 | 1-10:$10 | slot $10: system/save menu ("Saving, please wait") | med |
| 8 | `music_graphs` | $08:BD96 | 361 | 012345 | 1-10:$12 | slot $12: History Graph and Status screens | high |
| 9 | `music_ant_information` | $08:C360 | 955 | 0123457 | 0:$0A | set 0 slot $0A: Ant Information (encyclopedia) | high |
| 10 | `music_set0_slot06` | $08:9DA3 | 886 | 01234567 | 0:$06 | set 0 slot $06; not heard in any replay | low |
| 11 | `music_game_start` | $08:C256 | 264 | 012345 | 0:$04 | set 0 slot $04: plays when a game is started, before the game sound set loads | med |
| 12 | `music_title` | $08:B5D1 | 1987 | 01234567 | 0:$02 | set 0 slot $02: title screen | high |
| 13 | `music_surface_set1` | $08:8C2C | 1494 | 0123457 | 1:$16 | slot $16 of set 1: yard (surface) theme, per-scenario variant (not heard) | med |
| 14 | `music_surface_set2` | $08:8766 | 1220 | 0123457 | 2:$16 | slot $16 of set 2 (not heard) | med |
| 15 | `music_surface_set3` | $08:9204 | 1110 | 0123457 | 3:$16 | slot $16 of set 3 (not heard) | med |
| 16 | `music_surface_set4` | $08:AF06 | 1228 | 0123457 | 4:$16 | slot $16 of set 4 (not heard) | med |
| 17 | `music_surface_set5` | $08:CAD7 | 978 | 012345 | 5:$16 | slot $16 of set 5 (not heard) | med |
| 18 | `music_surface_set6` | $08:C71D | 952 | 0123457 | 6:$16 | slot $16 of set 6: surface (scenario run b3) | high |
| 19 | `music_surface_set7` | $08:D804 | 1557 | 01234567 | 7:$16 | slot $16 of set 7: surface (tutorial, scenario run b1) | high |
| 20 | `music_surface_set8` | $08:CEAB | 1363 | 0123457 | 8:$16 | slot $16 of set 8: surface (scenario run b2) | high |
| 21 | `music_surface_full_game` | $08:965C | 1109 | 012345 | 9:$16 | slot $16 of set 9: surface in the full game | high |
| 22 | `music_house` | $08:AB33 | 977 | 012345 | 9,10:$18 | slot $18 of sets 9/10: inside the house (full game) | high |
| 23 | `music_set11_slot04` | $08:DE1B | 264 | 01234567 | 11:$04 | set 11 slot $04; not heard | low |
| 24 | `sfx_walk` | $08:EF1C | 30 | 6 | every slot that has no other sound in sets 0-10 (filler) | default filler for unused slots; port 3 via $00:8EE0 (only if port 3 idle) while the yellow ant walks | med |
| 25 | `sfx_dig` | $08:EF7C | 30 | 6 | 1-10:$1C | slot $1C, port 3 via $00:8EE0 while digging ("Dig!") | high |
| 26 | `sfx_slot3e_a` | $08:EE79 | 161 | 67 | 5,9,10:$3E | slot $3E of sets 5/9/10; called from $04:C6F8; not heard | low |
| 27 | `sfx_slot1e` | $08:EDA0 | 215 | 567 | 1-10:$1E | slot $1E; not heard | low |
| 28 | `sfx_hungry` | $08:EF9C | 64 | 6 | 1-10:$20 | slot $20, port 3: "The Yellow Ant is HUNGRY" | med |
| 29 | `sfx_slot22` | $08:EFDE | 30 | 6 | 1-10:$22 | slot $22; not heard | low |
| 30 | `sfx_human_coming` | $08:EFFE | 32 | 67 | 9,10:$40 | slot $40 of sets 9/10, port 2/3: "Human is coming!" | high |
| 31 | `sfx_pick_up` | $08:F020 | 32 | 6 | 1-10:$24 | slot $24, port 3 (frequent while moving the ant on the surface); rising portamento G9->C10 | low |
| 32 | `sfx_fight` | $08:F042 | 74 | 6 | 1-10:$26 | slot $26: yellow-vs-red fight cloud (heard, p1) | high |
| 33 | `sfx_full_game_ambient` | $08:F08E | 44 | 45 | 9,10:$42 | slot $42 of sets 9/10, port 2 from $03:E77A, constantly during the full game | low |
| 34 | `sfx_rain_warning` | $08:F0BC | 118 | 012345 | 1-10:$28 | slot $28: "It is about to rain" popup (heard, p1) | high |
| 35 | `sfx_full_game_tick` | $08:F134 | 30 | 6 | 9,10:$44 | slot $44 of sets 9/10, port 3, very frequent in the full game | low |
| 36 | `sfx_house` | $08:F154 | 28 | 7 | 9,10:$46 | slot $46 of sets 9/10, heard on entering the house view | low |
| 37 | `sfx_slot2a` | $08:F330 | 45 | 6 | 1-10:$2A | slot $2A; not heard | low |
| 38 | `sfx_cursor` | $08:F205 | 34 | 6 | 0-10:$2C | slot $2C: menu cursor move | high |
| 39 | `sfx_select` | $08:F229 | 55 | 6 | 0-10:$2E | slot $2E: menu confirm (A) | high |
| 40 | `sfx_eat` | $08:F3FB | 38 | 6 | 1-10:$30 | slot $30: "The Yellow Ant regained its strength" | high |
| 41 | `sfx_slot32` | $08:F284 | 30 | 6 | 1-10:$32 | slot $32; not heard | low |
| 42 | `sfx_slot34` | $08:F2A4 | 34 | 6 | 1-10:$34 | slot $34; not heard | low |
| 43 | `sfx_recruit` | $08:F2C8 | 38 | 6 | 1-10:$36 | slot $36: X button recruit (Recruit 5/10/All) menu | med |
| 44 | `sfx_slot38` | $08:F2F0 | 30 | 6 | 1-10:$38 | slot $38; not heard | low |
| 45 | `sfx_slot3a` | $08:F310 | 30 | 6 | 1-10:$3A | slot $3A; not heard | low |
| 46 | `music_surface_set10` | $08:D400 | 1026 | 012345 | 10:$16 | slot $16 of set 10 (not heard) | med |
| 47 | `sfx_slot48` | $08:F172 | 30 | 7 | 9,10:$48 | slot $48 of sets 9/10; called from $04:C1E7; not heard | low |
| 48 | `music_main_menu` | $08:E97D | 891 | 012345 | 0:$08 | set 0 slot $08: main menu (Full Game / Scenario / Tutorial / Ant Information) | high |
| 49 | `music_set11_slot06` | $08:B3D4 | 507 | 01234567 | 11:$06 | set 11 slot $06; not heard | low |
| 50 | `music_set11_slot02` | $08:DF25 | 2646 | 01234567 | 11:$02 | set 11 slot $02; 8 tracks, uses all 24 instruments (ending/demo?); not heard | low |
| 51 | `sfx_queen_destroyed` | $08:ECFA | 80 | 4567 | 1-10:$4A | slot $4A, port 3: "The Red Queen has been destroyed. Black ants rule" | high |
| 52 | `music_yellow_ant_died` | $08:ED4C | 82 | 01234567 | 1-10:$4C | slot $4C, port 0: "The Yellow Ant was defeated in battle by red ants" | high |
| 53 | `sfx_slot4e` | $08:F35F | 38 | 6 | 1-10:$4E | slot $4E; called from $04:A581/$04:A5C1; not heard | low |
| 54 | `sfx_slot50` | $08:F387 | 52 | 6 | 1-10:$50 | slot $50; not heard | low |
| 55 | `sfx_slot52` | $08:F3BD | 60 | 6 | 1-10:$52 | slot $52; not heard | low |
| 56 | `sfx_set5_slot3c` | $08:F192 | 30 | 7 | 5:$3C | set 5 slot $3C; not heard | low |
| 57 | `sfx_set5_slot40` | $08:F1B2 | 30 | 57 | 5:$40 | set 5 slot $40; not heard | low |
| 58 | `sfx_set2_slot3c` | $08:F1D2 | 49 | 5 | 2:$3C | set 2 slot $3C; not heard | low |
| 59 | `sfx_slot54` | $08:F262 | 32 | 6 | 1-10:$54 | slot $54; heard once in the full game | low |
| 60 | `sfx_unused_60` | $08:EF5C | 30 | 6 | - | in the song pointer table but in no set list | high |
| 61 | `sfx_set4_slot3c` | $08:F423 | 40 | 6 | 4:$3C | set 4 slot $3C; not heard | low |
| 62 | `sfx_set4_slot3e` | $08:F44D | 30 | 6 | 4:$3E | set 4 slot $3E; not heard | low |
| 63 | `sfx_lay_eggs` | $08:F46D | 94 | 4567 | 1-10:$56 | slot $56: Worker/Soldier/Breeder egg menu | med |
| 64 | `sfx_fed_by_nestmate` | $08:F4CD | 45 | 6 | 1-10:$58 | slot $58: "The Yellow Ant was fed by its nestmate" | high |

There is one unreferenced song record at `$08:EF3C`: 30 bytes, track 6 only, between songs 24 and 60. It is kept as raw bytes
(`audio/music/orphan_08_EF3C.bin`) because it is not in `SoundSongTable`.

## Source files

`audio/music/*.asm`, `audio/sfx/*.asm`: one file per sequence, named as above. They use the macros in `audio/audio_macros.inc`
(`note C4, 12`, `instrument n`, `call label`, ...). The track header is written as label differences, so sequences can be
edited freely. `audio/songs.asm` includes them in ROM order. `tools/build_audio.py` regenerates everything from the ROM
(rename a song in `tools/names.py`).

## Heard through the debug menu

The hidden debug menu (hold L+R on pad 1 and both buttons of a mouse in port 2 while the main menu opens)
plays the endings and has a sound tester. Every set:command played back as listed in `audio/tables.asm`;
song 60 is in no set.

| Song | Where |
|---|---|
| 10 (`music_set0_slot06`) | MARRIGE: scenario-win cutscene |
| 11 (`music_game_start`) | also GAME OVER (red swarm) |
| 23 | SCENARIO END: winter night |
| 49 | FULL END: humans flee the house |
| 50 | credits and THE END |

Commands past the end of a set's list play garbage: set 0 $32, $48, $56; set 11 $08, $0C, $0E, $14, $16, $22, $26.
