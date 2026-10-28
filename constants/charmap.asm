; SimAnt text encoding: one byte = one tile of the 8x8 font (gfx/font/font.png, 16 tiles per row).
; Rows $20-$7F follow ASCII, so plain ca65 strings ("...") assemble to the right tiles with the
; default identity mapping. The glyphs that differ from ASCII, and the non-ASCII tiles, are listed here.
;
;  $00       TX_BLANK   empty tile; popups put 9 of them where the picture is drawn
;  $01-$05   UI graphics (meter dots, colour swatches)
;  $06-$0D   window frame pieces (TX_BOX_*)
;  $0E-$1F   UI graphics (cursor, icons, sub-window bar)
;  $20-$3F   ' ! 「 」 $ % & ' ( ) × + , - . /  0-9 : ; 左 = 右 ?   ($22/$23 are Japanese quotes,
;            $2A is a multiplication sign, $3C/$3E are the kanji left/right)
;  $40-$5A   @ A-Z
;  $5B-$5F   meter/bar tiles (used as tile,attribute pairs in the status meters)
;  $60       the Yellow Ant icon
;  $61-$7A   a-z
;  $7B-$7F   meter/bar tiles
;  $80-$AF   hiragana あ..ゅ, small kana, 、 。 ゛ ゜ ー (leftover from the Japanese release; unused by the US text)
;  $B0-$DF   katakana ア..ュ (unused by the US text)
;  $E0-$FD   more icons/graphics
;  $FE       TX_NEXT    new line
;  $FF       TX_END     end of string

TX_BLANK            = $00
TX_BOX_TOP          = $06
TX_BOX_BOTTOM       = $07
TX_BOX_LEFT         = $08
TX_BOX_RIGHT        = $09
TX_BOX_TOP_LEFT     = $0A
TX_BOX_BOTTOM_LEFT  = $0B
TX_BOX_TOP_RIGHT    = $0C
TX_BOX_BOTTOM_RIGHT = $0D
TX_QUOTE_OPEN       = $22	; 「
TX_QUOTE_CLOSE      = $23	; 」
TX_TIMES            = $2A	; ×
TX_LEFT             = $3C	; 左
TX_RIGHT            = $3E	; 右
TX_YELLOW_ANT       = $60
TX_NEXT             = $FE
TX_END              = $FF
