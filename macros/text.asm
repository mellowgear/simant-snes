; Text macros. See docs/text.md and constants/charmap.asm.
;
; A string is a run of font tiles ($00-$7F, ASCII-aligned) ending in TX_END ($FF);
; TX_NEXT ($FE) starts a new line. Arguments may be a string or a {list} of strings and tile numbers.
;
;	text "First line"	; first line of a string
;	line "Second line"	; $FE, then the line (no argument: an empty line)
;	done			; $FF

.macro text string
	.ifnblank string
	.byte string
	.endif
.endmacro

.macro line string
	.byte TX_NEXT
	.ifnblank string
	.byte string
	.endif
.endmacro

.macro done
	.byte TX_END
.endmacro

; Popup lines drawn beside a picture: one blank tile, nine TX_BLANK cells that the picture covers, one blank tile.
.macro text_pic string
	.byte " ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "
	.ifnblank string
	.byte string
	.endif
.endmacro

.macro line_pic string
	.byte TX_NEXT
	text_pic string
.endmacro

; Tile/attribute pairs (raw BG tilemap rows in a text list, e.g. the status meters).
.macro tilemap attr, string
	.repeat .strlen(string), i
	.byte .strat(string, i), attr
	.endrepeat
.endmacro

.macro line_tilemap
	.byte TX_NEXT
.endmacro

; A 16-bit pointer to a text in the same bank.
.macro textptr label
	.word .loword(label)
.endmacro
