; In: X = row<<8 | column. Start a run in wVramWriteList at VRAM row*32 + column, high byte ORed
; with wTextMapHigh. Output: X = list offset for the data words.
TextCursorToVram:
        rep     #$20
        .a16
        txa
        sep     #$20
        .a8
        asl     a
        asl     a
        asl     a
        rep     #$20
        .a16
        lsr     a
        lsr     a
        lsr     a
        sep     #$20
        .a8
        ldx     z:UIDP(wVramWriteListLen)
        sta     a:ABS16(wVramWriteList),x
        inx
        xba
        ora     z:UIDP(wTextMapHigh)
        sta     a:ABS16(wVramWriteList),x
        inx
        rts

; ----------------------------------------------------------------------------
; In: X = position, Y = $FF-terminated string in bank $01. Queue it with attribute wTextAttr.
; Changes wTextPtr, wVramWriteListLen.
QueueText01:
        jsr     TextCursorToVram
        sty     z:UIDP(wTextPtr)
        lda     #$01
        sta     z:UIDP(wTextPtr+2)
        ldy     #$0000
@Loop:  lda     [wTextPtr-$7E0100],y
        iny
        cmp     #$FF
        beq     @terminator
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        bra     @Loop
@terminator:  sta     a:ABS16(wVramWriteList),x
        inx
        sta     a:ABS16(wVramWriteList),x
        inx
        stx     z:UIDP(wVramWriteListLen)
        rts

; ----------------------------------------------------------------------------
; In: A = byte, X = position. Prints A as two hex digits with D=$0100, B=0 and returns (long);
; nothing fatal happens here (?).
FatalError:
        tay
        phd
        lda     #$01
        xba
        lda     #$00
        tcd
        phb
        lda     #$00
        pha
        plb
        tya
        jsr     QueueHexByte
        plb
        pld
        rtl
; In: Y = value, X = position. Print 3 decimal digits in the 2-row big font: top row from tile
; wBigDigitBase, bottom row from +$10. A zero hundreds digit shows tile $0A (blank).
QueueBigDecimal3:  sty     z:UIDP(wMulDivA)
        jsr     WordToBcd
        phx
        jsr     QueueBigDigitsRow
        rep     #$20
        .a16
        pla
        clc
        adc     #$0100
        tax
        lda     z:UIDP(wBigDigitBase)
        clc
        adc     #$0010
        sta     z:UIDP(wBigDigitBase)
        sep     #$20
        .a8
        jsr     QueueBigDigitsRow
        rep     #$20
        .a16
        lda     z:UIDP(wBigDigitBase)
        sec
        sbc     #$0010
        sta     z:UIDP(wBigDigitBase)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; One row of the 3 big digits in wMulDivResult (BCD) at X, tiles wBigDigitBase + digit.
QueueBigDigitsRow:  jsr     TextCursorToVram
        lda     z:UIDP(wMulDivResult+1)
        and     #$0F
        bne     @nonZeroHundreds
        lda     #$0A
@nonZeroHundreds:  clc
        adc     z:UIDP(wBigDigitBase)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wBigDigitBase+1)
        clc
        adc     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wMulDivResult)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     z:UIDP(wBigDigitBase)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wBigDigitBase+1)
        clc
        adc     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wMulDivResult)
        and     #$0F
        clc
        adc     z:UIDP(wBigDigitBase)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wBigDigitBase+1)
        clc
        adc     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     #$FF
        sta     a:ABS16(wVramWriteList),x
        inx
        sta     a:ABS16(wVramWriteList),x
        inx
        stx     z:UIDP(wVramWriteListLen)
        rts

; ----------------------------------------------------------------------------
; In: A = byte (0-99), X = position. Print 2 decimal digits (ByteToBcd, then QueueHexByte).
QueueDecimalByte:  jsr     ByteToBcd
; In: A = byte, X = position. Print it as 2 hex digits with wTextAttr.
QueueHexByte:
        pha
        jsr     TextCursorToVram
        lda     #$00
        xba
        pla
        pha
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tay
        lda     HexDigits,y
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        pla
        and     #$0F
        tay
        lda     HexDigits,y
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     #$FF
        sta     a:ABS16(wVramWriteList),x
        inx
        sta     a:ABS16(wVramWriteList),x
        inx
        stx     z:UIDP(wVramWriteListLen)
        rts

; ----------------------------------------------------------------------------
; In: Y = value, X = position. Print 3 decimal digits, a zero hundreds digit as a space.
QueueDecimal3:  sty     z:UIDP(wMulDivA)
        jsr     WordToBcd
        jsr     TextCursorToVram
        lda     #$00
        xba
        lda     z:UIDP(wMulDivResult+1)
        and     #$0F
        bne     @hundredsDigit
        lda     #$20
        bra     @storeHundreds
@hundredsDigit:  tay
        lda     HexDigits,y
@storeHundreds:  sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wMulDivResult)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tay
        lda     HexDigits,y
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wMulDivResult)
        and     #$0F
        tay
        lda     HexDigits,y
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     #$FF
        sta     a:ABS16(wVramWriteList),x
        inx
        sta     a:ABS16(wVramWriteList),x
        inx
        stx     z:UIDP(wVramWriteListLen)
        rts

; ----------------------------------------------------------------------------
; In: A = nibble, X = position. Print one hex digit.
QueueHexNibble:  pha
        jsr     TextCursorToVram
        lda     #$00
        xba
        pla
        and     #$0F
        tay
        lda     HexDigits,y
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     #$FF
        sta     a:ABS16(wVramWriteList),x
        inx
        sta     a:ABS16(wVramWriteList),x
        inx
        stx     z:UIDP(wVramWriteListLen)
        rts

; ----------------------------------------------------------------------------
; '0'-'9', 'A'-'F'. The 24 bytes after it are an unreferenced code fragment read as data.
HexDigits:
        .byte   $30
        .byte   $31
        .byte   $32
        .byte   $33
        .byte   $34
        .byte   $35
        .byte   $36
        .byte   $37
        .byte   $38
        .byte   $39
        .byte   $41
        .byte   $42
        .byte   $43
        .byte   $44
        .byte   $45
        .byte   $46
        .byte   $EB
        .byte   $A9
        .byte   $00
        .byte   $EB
        .byte   $A8
        .byte   $B9
        .byte   $98
        .byte   $D7
        .byte   $C2
        .byte   $20
        .byte   $0A
        .byte   $0A
        .byte   $0A
        .byte   $18
        .byte   $69
        .byte   $CA
        .byte   $9A
        .byte   $A8
        .byte   $E2
        .byte   $20
        .byte   $20
        .byte   $2C
        .byte   $C8
        .byte   $60
; In: A = byte, X = wTextBuffer offset. Append 2 hex digits, leading zeros as spaces while
; wHexDigitShown is 0. X advances.
BufferHexByteNoLead:  pha
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        jsr     BufferHexNibbleNoLead
        pla
        and     #$0F
        jsr     BufferHexNibbleNoLead
        rts

; ----------------------------------------------------------------------------
; In: A = nibble. Append one digit to wTextBuffer,x; a space while it and all before are 0.
; Sets wHexDigitShown at the first nonzero digit.
BufferHexNibbleNoLead:  xba
        lda     z:UIDP(wHexDigitShown)
        bne     @leadDone
        lda     #$00
        xba
        bne     @firstNonZero
        lda     #$20
        bra     @storeChar
@firstNonZero:  inc     z:UIDP(wHexDigitShown)
        bra     @hexDigit
@leadDone:  lda     #$00
        xba
@hexDigit:  and     #$0F
        tay
        lda     HexDigits,y
@storeChar:  sta     a:ABS16(wTextBuffer),x
        inx
        rts

; ----------------------------------------------------------------------------
; Unreferenced: store B (or a space before the first digit) to wTextBuffer,x
        xba
        lda     z:UIDP(wHexDigitShown)
        bne     @keepChar
        lda     #$20
        bra     @putChar
@keepChar:  xba
@putChar:  sta     a:ABS16(wTextBuffer),x
        inx
        rts

; ----------------------------------------------------------------------------
; Redraw the next status-bar field (wStatusBarField cycles 0-5 through StatusBarJumpTable); each
; view loop calls it once a pass, so the bar refreshes over 6 passes.
UpdateStatusBar:  lda     #$00
        xba
        inc     z:UIDP(wStatusBarField)
        lda     z:UIDP(wStatusBarField)
        cmp     #$06
        bcc     @noWrap
        lda     #$00
        sta     z:UIDP(wStatusBarField)
@noWrap:  asl     a
        tax
        jmp     (StatusBarJumpTable,x)
; Jump table for UpdateStatusBar fields
StatusBarJumpTable:  .addr   StatusBar_BlackEnergy
        .addr   StatusBar_RedEnergy
        .addr   StatusBar_YellowEnergy
        .addr   StatusBar_BlackPopulation
        .addr   StatusBar_RedPopulation
        .addr   StatusBar_YellowLives
; ----------------------------------------------------------------------------
; Black colony swatch at row $1A col 1 and its energy bar (wBlackColonyEnergy/2, 6 tiles).
StatusBar_BlackEnergy:  lda     #$2C
        sta     z:UIDP(wTextAttr)
        ldx     #$1A01
        ldy     #.loword(TextStatusBar_Swatch)
        jsr     QueueText01
        lda     #$30
        sta     z:UIDP(wBarMax)
        lda     #$24
        sta     z:UIDP(wTextAttr)
        ldx     #$1A03
        lda     f:wBlackColonyEnergy
        lsr     a
        jsr     QueueEnergyBar
        rts

; ----------------------------------------------------------------------------
; Red colony icon at row $1A col $15 and its energy bar (wRedColonyEnergy/2, 6 tiles).
StatusBar_RedEnergy:  lda     #$20
        sta     z:UIDP(wTextAttr)
        ldx     #$1A15
        ldy     #.loword(TextStatusBar_AntIcon)
        jsr     QueueText01
        lda     #$30
        sta     z:UIDP(wBarMax)
        ldx     #$1A17
        lda     f:wRedColonyEnergy
        lsr     a
        jsr     QueueEnergyBar
        rts

; ----------------------------------------------------------------------------
; Yellow ant energy bar at row $1A col $0E (wYellowEnergy/2, 6 tiles).
StatusBar_YellowEnergy:  lda     #$28
        sta     z:UIDP(wTextAttr)
        lda     #$30
        sta     z:UIDP(wBarMax)
        ldx     #$1A0E
        lda     f:wYellowEnergy
        lsr     a
        jsr     QueueEnergyBar
        rts

; ----------------------------------------------------------------------------
; Black population (wBlackPopulation, 3 digits, no blanking) and swatch on row $19.
StatusBar_BlackPopulation:  lda     #$2C
        sta     z:UIDP(wTextAttr)
        rep     #$20
        .a16
        lda     f:wBlackPopulation
        sta     z:UIDP(wMulDivA)
        sep     #$20
        .a8
        jsr     WordToBcd
        ldx     #$1904
        lda     z:UIDP(wMulDivResult+1)
        jsr     QueueHexNibble
        ldx     #$1905
        lda     z:UIDP(wMulDivResult)
        jsr     QueueHexByte
        ldx     #$1902
        ldy     #.loword(TextStatusBar_Swatch)
        jsr     QueueText01
        rts

; ----------------------------------------------------------------------------
; Red population (3 digits) and icon on row $19.
StatusBar_RedPopulation:  lda     #$2C
        sta     z:UIDP(wTextAttr)
        rep     #$20
        .a16
        lda     f:wRedPopulation
        sta     z:UIDP(wMulDivA)
        sep     #$20
        .a8
        jsr     WordToBcd
        ldx     #$191B
        lda     z:UIDP(wMulDivResult+1)
        jsr     QueueHexNibble
        ldx     #$191C
        lda     z:UIDP(wMulDivResult)
        jsr     QueueHexByte
        lda     #$20
        sta     z:UIDP(wTextAttr)
        ldx     #$1919
        ldy     #.loword(TextStatusBar_AntIcon)
        jsr     QueueText01
        rts

; ----------------------------------------------------------------------------
; Yellow ant lives (2 digits) at row $1A col $0B, or the no-lives text when wYellowLives < 0.
StatusBar_YellowLives:  lda     #$2C
        sta     z:UIDP(wTextAttr)
        lda     a:ABS16(wYellowLives)
        bmi     @noLives
        ldx     #$1A0B
        lda     a:ABS16(wYellowLives)
        jsr     QueueDecimalByte
        bra     @drawLabel
@noLives:  ldx     #$1A0C
        ldy     #.loword(TextStatusBar_NoLives)
        jsr     QueueText01
@drawLabel:  lda     #$28
        sta     z:UIDP(wTextAttr)
        ldx     #$1A0A
        ldy     #.loword(TextStatusBar_AntIcon)
        jsr     QueueText01
        rts

; ----------------------------------------------------------------------------
; In: A = length in pixels, X = position, wBarMax = maximum (pixels). Draws wBarMax/8 tiles: full
; $FF, the partial one $F7+remainder, then empty $F7. A is clamped to wBarMax.
QueueEnergyBar:  cmp     z:UIDP(wBarMax)
        bcc     @clamped
        lda     z:UIDP(wBarMax)
@clamped:  sta     z:UIDP(wScratch65)
        lda     z:UIDP(wBarMax)
        lsr     a
        lsr     a
        lsr     a
        sta     z:UIDP(wScratch65+1)
        jsr     TextCursorToVram
@fullLoop:  lda     z:UIDP(wScratch65)
        sec
        sbc     #$08
        bcc     @partialCell
        sta     z:UIDP(wScratch65)
        lda     #$FF
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        dec     z:UIDP(wScratch65+1)
        beq     @terminate
        bra     @fullLoop
@partialCell:  clc
        adc     #$FF
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        dec     z:UIDP(wScratch65+1)
@emptyLoop:  lda     z:UIDP(wScratch65+1)
        beq     @terminate
        lda     #$F7
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        dec     z:UIDP(wScratch65+1)
        bra     @emptyLoop
@terminate:  lda     #$FF
        sta     a:ABS16(wVramWriteList),x
        inx
        sta     a:ABS16(wVramWriteList),x
        inx
        stx     z:UIDP(wVramWriteListLen)
        rts

; ----------------------------------------------------------------------------
; NMI: write every run in wVramWriteList (address, words until $FFFF) to VRAM; empty the list.
; A data word $FFFF would end its run early.
NmiFlushVramList:
        rep     #$20
        .a16
        ldx     #$0000
@blockLoop:  cpx     z:UIDP(wVramWriteListLen)
        beq     @listEnd
        lda     a:ABS16(wVramWriteList),x
        inx
        inx
        sta     VMADDL
@dataLoop:  lda     a:ABS16(wVramWriteList),x
        inx
        inx
        cmp     #$FFFF
        beq     @blockLoop
        sta     VMDATAL
        bra     @dataLoop
@listEnd:  lda     #$0000
        sta     z:UIDP(wVramWriteListLen)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; In: Y = string in bank $01, X = wTextBuffer offset. Copy it without the $FF; X advances.
CopyStringToBuffer:  sty     z:UIDP(wTextPtr)
        lda     #$01
        sta     z:UIDP(wTextPtr+2)
        ldy     #$0000
@Loop:  lda     [wTextPtr-$7E0100],y
        iny
        cmp     #$FF
        bne     @copyChar
        rts

; ----------------------------------------------------------------------------
@copyChar:  sta     a:ABS16(wTextBuffer),x
        inx
        bra     @Loop
        rts

; ----------------------------------------------------------------------------
; In: X = position of the first inner cell. If wTextBoxBorders, queue the top border one column to
; the left: corner $0A, (wBoxRight-wBoxLeft+1) x $06, corner $0C.
DrawTextBoxTopEdge:  lda     a:ABS16(wTextBoxBorders)
        bne     @boxEnabled
        rts

; ----------------------------------------------------------------------------
@boxEnabled:  dex
        jsr     TextCursorToVram
        lda     #$0A
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wBoxRight)
        sec
        sbc     z:UIDP(wBoxLeft)
        clc
        adc     #$01
        sta     z:UIDP(wScratch6E)
@Loop:  lda     #$06
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        dec     z:UIDP(wScratch6E)
        bne     @Loop
        lda     #$0C
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     #$FF
        sta     a:ABS16(wVramWriteList),x
        inx
        sta     a:ABS16(wVramWriteList),x
        inx
        stx     z:UIDP(wVramWriteListLen)
        rts

; ----------------------------------------------------------------------------
; If wTextBoxBorders, queue one box row: side $08, spaces, side $09.
DrawTextBoxMiddleRow:  lda     a:ABS16(wTextBoxBorders)
        bne     @boxEnabled
        rts

; ----------------------------------------------------------------------------
@boxEnabled:  dex
        jsr     TextCursorToVram
        lda     #$08
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wBoxRight)
        sec
        sbc     z:UIDP(wBoxLeft)
        clc
        adc     #$01
        sta     z:UIDP(wScratch6E)
@Loop:  lda     #$20
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        dec     z:UIDP(wScratch6E)
        bne     @Loop
        lda     #$09
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     #$FF
        sta     a:ABS16(wVramWriteList),x
        inx
        sta     a:ABS16(wVramWriteList),x
        inx
        stx     z:UIDP(wVramWriteListLen)
        rts

; ----------------------------------------------------------------------------
; If wTextBoxBorders, queue the bottom border: $0B, $07..., $0D.
DrawTextBoxBottomEdge:  lda     a:ABS16(wTextBoxBorders)
        bne     @boxEnabled
        rts

; ----------------------------------------------------------------------------
@boxEnabled:  dex
        jsr     TextCursorToVram
        lda     #$0B
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wBoxRight)
        sec
        sbc     z:UIDP(wBoxLeft)
        clc
        adc     #$01
        sta     z:UIDP(wScratch6E)
@Loop:  lda     #$07
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        dec     z:UIDP(wScratch6E)
        bne     @Loop
        lda     #$0D
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     #$FF
        sta     a:ABS16(wVramWriteList),x
        inx
        sta     a:ABS16(wVramWriteList),x
        inx
        stx     z:UIDP(wVramWriteListLen)
        rts

; ----------------------------------------------------------------------------
; In: X = top-left inner cell (column, row = wBoxTop), A = width, Y = string in bank $01.
; Draw the box and type the text one line per frame, growing the box a row at each line break or
; when a line reaches wBoxRight. Changes wBoxLeft/Top/Right, wTextX/Y, wTextPtr.
OpenTextBox:  stx     z:UIDP(wBoxLeft)
        stx     z:UIDP(wTextX)
        clc
        adc     z:UIDP(wBoxLeft)
        dec     a
        sta     z:UIDP(wBoxRight)
        sty     z:UIDP(wTextPtr)
        lda     #$01
        sta     z:UIDP(wTextPtr+2)
        jsr     SetVramIncAfterHigh
        jsr     WaitFrame
        lda     z:UIDP(wBoxTop)
        dec     a
        xba
        lda     z:UIDP(wBoxLeft)
        tax
        jsr     DrawTextBoxTopEdge
        lda     z:UIDP(wBoxTop)
        xba
        lda     z:UIDP(wTextX)
        tax
        jsr     DrawTextBoxMiddleRow
        lda     z:UIDP(wBoxTop)
        inc     a
        xba
        lda     z:UIDP(wTextX)
        tax
        jsr     DrawTextBoxBottomEdge
; Text box loop: type the current line (one per frame).
OpenTextBox_NextChunk:  jsr     WaitFrame
        ldx     z:UIDP(wTextX)
        jsr     TextCursorToVram
@Loop:  lda     [wTextPtr-$7E0100]
        inc     z:UIDP(wTextPtr)
        bne     @noPtrCarry
        inc     z:UIDP(wTextPtr+1)
@noPtrCarry:  cmp     #$FF
        beq     OpenTextBox_Done
        cmp     #$FE
        beq     OpenTextBox_NewLine
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        inc     z:UIDP(wTextX)
        lda     [wTextPtr-$7E0100]
        cmp     #$FE
        bne     @checkLineEnd
        inc     z:UIDP(wTextPtr)
        bne     @newLineNoCarry
        inc     z:UIDP(wTextPtr+1)
@newLineNoCarry:  bra     OpenTextBox_NewLine
@checkLineEnd:  lda     z:UIDP(wBoxRight)
        cmp     z:UIDP(wTextX)
        bcs     @Loop
; Text box: end the run, move to the next row and extend the box by one row.
OpenTextBox_NewLine:  lda     #$FF
        sta     a:ABS16(wVramWriteList),x
        inx
        sta     a:ABS16(wVramWriteList),x
        inx
        stx     z:UIDP(wVramWriteListLen)
        lda     z:UIDP(wBoxLeft)
        sta     z:UIDP(wTextX)
        inc     z:UIDP(wTextY)
        ldx     z:UIDP(wTextX)
        jsr     DrawTextBoxMiddleRow
        lda     z:UIDP(wTextY)
        inc     a
        xba
        lda     z:UIDP(wTextX)
        tax
        jsr     DrawTextBoxBottomEdge
        bra     OpenTextBox_NextChunk
; Text box: end the run and return after a frame.
OpenTextBox_Done:  sta     a:ABS16(wVramWriteList),x
        inx
        sta     a:ABS16(wVramWriteList),x
        inx
        stx     z:UIDP(wVramWriteListLen)
        jsr     WaitFrame
        rts

; ----------------------------------------------------------------------------
; As OpenTextBox but the text is 16-bit tilemap words ($FFFF end, $FFFE new line), written as is.
OpenTextBoxWords:  stx     z:UIDP(wBoxLeft)
        stx     z:UIDP(wTextX)
        clc
        adc     z:UIDP(wBoxLeft)
        dec     a
        sta     z:UIDP(wBoxRight)
        sty     z:UIDP(wTextPtr)
        lda     #$01
        sta     z:UIDP(wTextPtr+2)
        jsr     SetVramIncAfterHigh
        jsr     WaitFrame
        lda     z:UIDP(wTextY)
        dec     a
        xba
        lda     z:UIDP(wTextX)
        tax
        jsr     DrawTextBoxTopEdge
        jsr     WaitFrame
        ldx     z:UIDP(wTextX)
        jsr     DrawTextBoxMiddleRow
        lda     z:UIDP(wTextY)
        inc     a
        xba
        lda     z:UIDP(wTextX)
        tax
        jsr     DrawTextBoxBottomEdge
@lineLoop:  jsr     WaitFrame
        ldx     z:UIDP(wTextX)
        jsr     TextCursorToVram
@wordLoop:  lda     [wTextPtr-$7E0100]
        inc     z:UIDP(wTextPtr)
        bne     @noCarryLo
        inc     z:UIDP(wTextPtr+1)
@noCarryLo:  xba
        lda     [wTextPtr-$7E0100]
        inc     z:UIDP(wTextPtr)
        bne     @noCarryHi
        inc     z:UIDP(wTextPtr+1)
@noCarryHi:  cmp     #$FF
        bne     @putWord
        xba
        cmp     #$FF
        beq     @endOfText
        cmp     #$FE
        beq     @newLine
        bra     @wordLoop
@putWord:  xba
        sta     a:ABS16(wVramWriteList),x
        inx
        xba
        sta     a:ABS16(wVramWriteList),x
        inx
        inc     z:UIDP(wTextX)
        lda     z:UIDP(wBoxRight)
        inc     a
        cmp     z:UIDP(wTextX)
        bcs     @wordLoop
@newLine:  lda     #$FF
        sta     a:ABS16(wVramWriteList),x
        inx
        sta     a:ABS16(wVramWriteList),x
        inx
        stx     z:UIDP(wVramWriteListLen)
        jsr     WaitFrame
        lda     z:UIDP(wBoxLeft)
        sta     z:UIDP(wTextX)
        inc     z:UIDP(wTextY)
        ldx     z:UIDP(wTextX)
        jsr     DrawTextBoxMiddleRow
        lda     z:UIDP(wTextY)
        inc     a
        xba
        lda     z:UIDP(wTextX)
        tax
        jsr     DrawTextBoxBottomEdge
        bra     @lineLoop
@endOfText:  sta     a:ABS16(wVramWriteList),x
        inx
        sta     a:ABS16(wVramWriteList),x
        inx
        stx     z:UIDP(wVramWriteListLen)
        jsr     WaitFrame
        rts

; ----------------------------------------------------------------------------
        ; Unreferenced: queue the single tile A at position X
        pha
        jsr     TextCursorToVram
        pla
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     z:UIDP(wTextAttr)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     #$FF
        sta     a:ABS16(wVramWriteList),x
        inx
        sta     a:ABS16(wVramWriteList),x
        inx
        stx     z:UIDP(wVramWriteListLen)
        rts

; ----------------------------------------------------------------------------
; In: X = $FF-terminated string in bank $01, A:Y = other string. Output: carry set if the other
; string starts with it. Changes wTextPtr, wSaveSlotPtr.
CompareStringPrefix:  sty     z:UIDP(wSaveSlotPtr)
        sta     z:UIDP(wSaveSlotPtr+2)
        stx     z:UIDP(wTextPtr)
        lda     #$01
        sta     z:UIDP(wTextPtr+2)
        ldy     #$0000
@Loop:  lda     [wTextPtr-$7E0100],y
        cmp     #$FF
        bne     @notEnd
        sec
        rts

; ----------------------------------------------------------------------------
@notEnd:  cmp     [wSaveSlotPtr-$7E0100],y
        beq     @nextChar
        clc
        rts

; ----------------------------------------------------------------------------
@nextChar:  iny
        bra     @Loop
