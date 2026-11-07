; Text queue, hex printing, FatalError and the NMI VRAM write list.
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
; Print $BE as 3 BCD digits in 2-row big font at X (tile base $8A); uses LC541 twice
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
; Queue one row of 3 digits from $C6/$C7 (hundreds 0 -> tile $0A) at tile base $8A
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
; Convert A to BCD (ByteToBcd) then queue as 2 digits at cursor X
QueueDecimalByte:  jsr     ByteToBcd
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
; Convert $BE to BCD (WordToBcd) and queue 3 digits, blank leading hundreds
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
; Queue low nibble of A as one hex digit at cursor X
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
; Write A as 2 hex digits to $0B00,x suppressing leading zeros via $97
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
; Write nibble (A) to $0B00,x; blank if zero and $97 clear, else set $97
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
; Advance wStatusBarField 0-5 and redraw one status-bar field (energy/pop/lives)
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
; Draw black colony label and energy bar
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
; Draw red colony label and energy bar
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
; Draw yellow ant energy bar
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
; Draw black population digits and label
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
; Draw red population digits and label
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
; Draw yellow ant lives count (or no-lives text) and label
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
; Queue horizontal bar of A/8 full tiles (max $27) with palette $8C at X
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
; Copy $FF-terminated string at bank01:Y to $0B00,x (terminator not copied)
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
; Queue text box top border row (width $77-$75+1) if $30 set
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
; Queue blank text box interior row with side borders if $30 set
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
; Queue text box bottom border row if $30 set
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
; Draw a text box at X width A and type byte text from bank01:Y ($FE newline $FF end)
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
; Text box loop: per-frame type text on current line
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
; Text box: terminate line, move down a row and extend box border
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
; Text box: terminate queue and return
OpenTextBox_Done:  sta     a:ABS16(wVramWriteList),x
        inx
        sta     a:ABS16(wVramWriteList),x
        inx
        stx     z:UIDP(wVramWriteListLen)
        jsr     WaitFrame
        rts

; ----------------------------------------------------------------------------
; Like OpenTextBox but text is 16-bit tile words ($FFFF end, $FFFE newline)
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
; Compare $FF-terminated bank01:X string with [A:Y]; carry set if equal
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
