# Text

All of SimAnt's English text lives in bank `$01` (plus one pointer table in bank `$00`). There is no
compression and no dictionary: a string is a plain list of font tile numbers.

## Encoding

One byte is one 8x8 tile of the font (`gfx/font/font.png`, 16 tiles per row). Tiles `$20-$7F` are laid
out like ASCII, so the English text is ordinary ASCII and assembles from plain ca65 strings with the
default (identity) character mapping. `constants/charmap.asm` names the tiles that are not ASCII:

| bytes | meaning |
|---|---|
| `$00` | `TX_BLANK`, empty tile. Popups that show a picture start each line with `" "`, nine `TX_BLANK`, `" "`; the picture is drawn over those cells (`text_pic` / `line_pic`). |
| `$06-$0D` | window frame pieces (`TX_BOX_*`), used by the panel title boxes |
| `$22 $23` | Japanese quotes 「 」 (not `"` / `#`) |
| `$2A` | × |
| `$3C $3E` | kanji 左 (left) / 右 (right); the US text writes "(left)" / "(right)" instead |
| `$5B-$5F`, `$7B-$7F` | meter tiles, used as tile/attribute pairs in the status meters (`tilemap`) |
| `$60` | Yellow Ant icon |
| `$80-$DF` | hiragana and katakana, left over from the Japanese version; no US string uses them (only the debug font test) |
| `$FE` | `TX_NEXT`: new line |
| `$FF` | `TX_END`: end of string |

There are no other control codes: no variables, waits or page breaks. Numbers and names on screen
(populations, scores, slot data) are drawn by code, not through the text. Multi-page texts (story,
tutorial, encyclopedia) are separate strings selected by a pointer table or by code.

## Macros (`macros/text.asm`)

    text "First line"     ; bytes of the first line
    line "Next line"      ; TX_NEXT, then the line; `line` alone is an empty line
    done                  ; TX_END
    text_pic / line_pic   ; same, with the 11-tile picture gap in front
    tilemap $2C, "WEAK"   ; tile/attribute pairs
    textptr Label         ; 16-bit pointer (same bank)

Arguments can be a `{list}` of strings and tile constants.

## Pointer structures

* **Menus**: a count byte, that many `textptr`s, then the strings (`Menu*` labels in `text/main_menu.asm`,
  `text/game_menus.asm`, `text/encyclopedia_menu.asm`, `text/popups.asm`).
* **Plain pointer tables** (`*_Pointers`): scenario descriptions (`$01:9C20`), scent names (`$01:B18B`),
  area names (`$01:B1D7`), encyclopedia pages (`$01:C7F0`, 30 entries; the parallel table of page
  pictures at `$01:C7B4` points into banks `$05/$06` and is not text).
* **Tutorial**: `TutorialTextPointers` at `$00:E2C2`, 64 entries, read by `ldy $E2C2,x` at `$00:E2B0`.
  The last 10 entries point at `TextTutorial_End` (`$01:C778`, the byte after the last tutorial string).
* **Everything else** (story, ending, credits, popups, ticker) is addressed by immediate operands in code
  (`ldy #Text...` / `lda #Text...`).

## Files

| ROM | file | contents |
|---|---|---|
| `$01:80A2-$8142` | `text/main_menu.asm` | title menu, debug scenario-end menu (`MARRIGE`, `FULL END`...), save slot menu |
| `$01:86E8-$89C4` | `text/game_menus.asm` | in-game menus (recruit, dig, views, scents, panels, save, options, speed) |
| `$01:89E7-$8C1C` | `text/encyclopedia_menu.asm` | encyclopedia topics, debug font test, save slot names, debug sound test (`APU port0`...) |
| `$01:8F51-$98A2` | `text/ending.asm` | mating-flight story, win/lose texts, credits |
| `$01:9ACA-$9B49` | `text/area_names.asm` | area names (8-byte records) |
| `$01:9BAC-$9C03` | `text/history_labels.asm` | history graph labels |
| `$01:9C20-$9FB3` | `text/scenarios.asm` | scenario descriptions |
| `$01:9FC2-$B18A` | `text/popups.asm` | frames, panel labels, popups, death messages, status ticker |
| `$01:B18B-$C777` | `text/tutorial.asm` | scent/area name lists, tutorial |
| `$01:C7F0-$EB2E` | `text/encyclopedia.asm` | Ant Encyclopedia pages |
| `$00:E2C2-$E341` | `data/text/tutorial_pointers.asm` | tutorial pointer table |

They are checked as part of the whole-ROM `make compare`.

## Oddities

* Debug leftovers: the `MARRIGE` / `FULL END` / `SCENARIO END` / `GAME OVER` / `SOUND` menu, a font test
  screen (every tile `$00-$BF`), `DOBBY` / `DURRY`, and an APU sound test (`APU port0-3`, `Load SND`,
  `NOTE DATA`, `WAVE DATA`, `bytes left.`).
* `"TOMCAT SYSTEM   "` (the developer) sits unterminated after the credits at `$01:9893`.
* "THE END" and the "SimAnt" logo are graphics, not text.
