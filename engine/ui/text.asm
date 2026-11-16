; Bitmap text: PrintWrappedText (word wrap), DrawChar (1bpp font $06:E600), data bank helpers.
; ----------------------------------------------------------------------------
; Draw a text string into the bitmap buffer, wrapping at the box width; line spacing 10 px.
; In: A = box width in px, X = left x, Y = string address in bank $01, wTextY = top, wTextColor.
; String: $FF end, $FE new line, other bytes are glyph numbers. A wrap happens only at the first glyph
; past the right edge that isn't "," or "." (so punctuation can hang); there is no word-boundary search.
; Out: wBoxBottom = y of the last line, wTextLines = line breaks, wTextX/Y reset to wBoxLeft/wBoxTop.
PrintWrappedText:
        .a8
        stz     z:UIDP(wTextLines)
        stx     z:UIDP(wBoxLeft)
        stx     z:UIDP(wTextX)
        clc
        adc     z:UIDP(wBoxLeft)
        dec     a
        sta     z:UIDP(wBoxRight)
        sty     z:UIDP(wTextPtr)
        lda     #$01
        sta     z:UIDP(wTextPtr+2)
        jsl     PushDataBank7E
@Loop:  lda     [wTextPtr-$7E0100]
        inc     z:UIDP(wTextPtr)
        bne     @Skip
        inc     z:UIDP(wTextPtr+1)
@Skip:  sta     z:UIDP(wTextChar)
        cmp     #$FF
        beq     @Skip4
        cmp     #$FE
        beq     @Skip2
        cmp     #$2C            ; "," and "." never start a new line
        beq     @Skip3
        cmp     #$2E
        beq     @Skip3
        lda     z:UIDP(wTextX)
        cmp     z:UIDP(wBoxRight)
        bcc     @Skip3
@Skip2:  lda     z:UIDP(wBoxLeft)
        sta     z:UIDP(wTextX)
        lda     z:UIDP(wTextY)
        clc
        adc     #$0A
        sta     z:UIDP(wTextY)
        inc     z:UIDP(wTextLines)
        lda     z:UIDP(wTextChar)
        cmp     #$FE
        beq     @Loop
@Skip3:  jsr     DrawChar
        jsr     AdvanceTextX
        bra     @Loop
@Skip4:  lda     z:UIDP(wTextY)
        sta     z:UIDP(wBoxBottom)
        lda     z:UIDP(wBoxLeft)
        sta     z:UIDP(wTextX)
        lda     z:UIDP(wBoxTop)
        sta     z:UIDP(wTextY)
        jsl     PopDataBank
        rtl
; Move the pen one 8 px cell right.
AdvanceTextX:  lda     z:UIDP(wTextX)
        clc
        adc     #$08
        sta     z:UIDP(wTextX)
        rts

; ----------------------------------------------------------------------------
; Plot glyph wTextChar (8x8 1bpp, font at $06:E600) at (wTextX, wTextY) in wTextColor; set bits only,
; clear bits leave the bitmap as it is. Preserves wTextX/Y.
DrawChar:  lda     z:UIDP(wTextX)
        pha
        lda     z:UIDP(wTextY)
        pha
        stz     z:UIDP(wGlyphBitsLeft)
        lda     a:ABS16(wTextColor)
        jsl     SetBitmaskBytes
        jsr     GlyphOffset
        lda     #$07
        sta     z:UIDP(wScratch6F)
@Loop:  lda     #$07
        sta     z:UIDP(wScratch70)
@Loop2:  jsr     NextGlyphBit
        bcc     @Skip
        phx
        lda     #$00
        xba
        lda     z:UIDP(wTextX)
        tax
        lda     z:UIDP(wTextY)
        tay
        jsl     PlotPixel
        plx
@Skip:  inc     z:UIDP(wTextX)
        dec     z:UIDP(wScratch70)
        bpl     @Loop2
        lda     z:UIDP(wTextX)
        sec
        sbc     #$08
        sta     z:UIDP(wTextX)
        inc     z:UIDP(wTextY)
        dec     z:UIDP(wScratch6F)
        bpl     @Loop
        pla
        sta     z:UIDP(wTextY)
        pla
        sta     z:UIDP(wTextX)
        rts

; ----------------------------------------------------------------------------
; Out: carry = next font bit, MSB first; X walks the font and reloads wGlyphByte every 8 bits.
NextGlyphBit:  dec     z:UIDP(wGlyphBitsLeft)
        bpl     @Skip
        lda     $6E600,x
        inx
        sta     z:UIDP(wGlyphByte)
        lda     #$07
        sta     z:UIDP(wGlyphBitsLeft)
@Skip:  asl     z:UIDP(wGlyphByte)
        rts

; ----------------------------------------------------------------------------
; Out: X = wTextChar * 8 (offset of the glyph in the font).
GlyphOffset:  lda     #$00
        xba
        lda     z:UIDP(wTextChar)
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        tax
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; Save DB in wSavedDataBank and set DB = $7E. Paired with PopDataBank (not nestable).
PushDataBank7E:
        phb
        pla
        sta     z:UIDP(wSavedDataBank)
        lda     #$7E
        pha
        plb
        rtl
; Restore DB from wSavedDataBank.
PopDataBank:
        lda     z:UIDP(wSavedDataBank)
        pha
        plb
        rtl
