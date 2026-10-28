; SNES mouse detection and reading.
MouseBiosString:
        .byte   $53
        .byte   $54
        .byte   $41
        .byte   $52
        .byte   $54
        .byte   $20
        .byte   $4F
        .byte   $46
        .byte   $20
        .byte   $4D
        .byte   $4F
        .byte   $55
        .byte   $53
        .byte   $45
        .byte   $20
        .byte   $42
        .byte   $49
        .byte   $4F
        .byte   $53
; wait for auto-joypad read then update mouse state for ports 2 and 1
ReadMousePorts:  lda     HVBJOY
        and     #$01
        bne     ReadMousePorts
        ldx     #$0001
        lda     JOY2L
        jsr     UpdateMousePort
        dex
        lda     JOY1L
        jsr     UpdateMousePort
        rts

; ----------------------------------------------------------------------------
; X = port, A = JOYxL: detect mouse signature, reset or update state
UpdateMousePort:  sta     a:ABS16(wMouseButtonsHeld),x
        and     #$0F
        cmp     #$01
        beq     @mousePresent
        stz     a:ABS16(wMouseConnected),x
        stz     a:ABS16(wMouseDeltaX),x
        stz     a:ABS16(wMouseDeltaY),x
        stz     a:ABS16(wMouseButtonsHeld),x
        stz     a:ABS16(wMouseButtonsPressed),x
        stz     a:ABS16(wMouseButtonsPrev),x
        rts

; ----------------------------------------------------------------------------
@mousePresent:  lda     a:ABS16(wMouseConnected),x
        bne     @readReport
        lda     #$01
        sta     a:ABS16(wMouseConnected),x
        rts

; ----------------------------------------------------------------------------
@readReport:  ldy     #$0010
@Loop:  lda     JOYSER0,x
        lsr     a
        rol     a:ABS16(wMouseDeltaX),x
        rol     a:ABS16(wMouseDeltaY),x
        dey
        bne     @Loop
        lda     a:ABS16(wMouseSpeedSetting)
        sta     z:UIDP(wScratch69)
        jsr     RotateMouseSpeedBits
        jsr     RotateMouseSpeedBits
        lda     a:ABS16(wMouseButtonsHeld),x
        stz     a:ABS16(wMouseButtonsHeld),x
        rol     a
        rol     a:ABS16(wMouseButtonsHeld),x
        rol     a
        rol     a:ABS16(wMouseButtonsHeld),x
        lda     a:ABS16(wMouseButtonsPrev),x
        eor     #$FF
        and     a:ABS16(wMouseButtonsHeld),x
        sta     a:ABS16(wMouseButtonsPressed),x
        lda     a:ABS16(wMouseButtonsHeld),x
        sta     a:ABS16(wMouseButtonsPrev),x
        rts

; ----------------------------------------------------------------------------
; rotate mouse speed bits while $69 counter nonzero
RotateMouseSpeedBits:  lda     z:UIDP(wScratch69)
        beq     @decCounter
        lda     a:ABS16(wMouseDeltaX),x
        asl     a
        bcc     @noCarryY
        ora     #$80
@noCarryY:  sta     a:ABS16(wMouseDeltaX),x
        lda     a:ABS16(wMouseDeltaY),x
        asl     a
        bcc     @noCarryX
        ora     #$80
@noCarryX:  sta     a:ABS16(wMouseDeltaY),x
@decCounter:  dec     z:UIDP(wScratch69)
        rts

; ----------------------------------------------------------------------------
; X = port: strobe mouse to step sensitivity until it matches target
CycleMouseSensitivity:  lda     a:ABS16(wMouseConnected),x
        beq     @notConnected
        ldy     #$0100
@Loop:  lda     #$01
        sta     JOYSER0
        lda     JOYSER0,x
        stz     JOYSER0
        lda     #$01
        sta     JOYSER0
        lda     #$00
        sta     JOYSER0
        sta     a:ABS16(wMouseSpeedRead),x
        lda     JOYSER0,x
        lda     JOYSER0,x
        lda     JOYSER0,x
        lda     JOYSER0,x
        lda     JOYSER0,x
        lda     JOYSER0,x
        lda     JOYSER0,x
        lda     JOYSER0,x
        lda     JOYSER0,x
        lda     JOYSER0,x
        lda     JOYSER0,x
        lsr     a
        rol     a:ABS16(wMouseSpeedRead),x
        lda     JOYSER0,x
        lsr     a
        rol     a:ABS16(wMouseSpeedRead),x
        lda     a:ABS16(wMouseSpeedRead),x
        cmp     a:ABS16(wMouseSpeedTarget),x
        beq     @done
        dey
        bne     @Loop
@notConnected:  lda     #$80
        sta     a:ABS16(wMouseSpeedRead),x
@done:  rts

; ----------------------------------------------------------------------------
MouseBiosString2:
        .byte   $4D
        .byte   $4F
        .byte   $44
        .byte   $49
        .byte   $46
        .byte   $49
        .byte   $45
        .byte   $44
        .byte   $20
        .byte   $46
        .byte   $52
        .byte   $4F
        .byte   $4D
        .byte   $20
        .byte   $53
        .byte   $48
        .byte   $56
        .byte   $43
        .byte   $20
        .byte   $4D
        .byte   $4F
        .byte   $55
        .byte   $53
        .byte   $45
        .byte   $20
        .byte   $42
        .byte   $49
        .byte   $4F
        .byte   $53
        .byte   $20
        .byte   $56
        .byte   $65
        .byte   $72
        .byte   $31
        .byte   $2E
        .byte   $30
        .byte   $30
        .byte   $45
        .byte   $4E
        .byte   $44
        .byte   $20
        .byte   $4F
        .byte   $46
        .byte   $20
        .byte   $4D
        .byte   $4F
        .byte   $55
        .byte   $53
        .byte   $45
        .byte   $20
        .byte   $42
        .byte   $49
        .byte   $4F
        .byte   $53
; render next of 8 overview-map strips ($B0) into bitmap buffer
DrawOverviewStrip:  lda     z:UIDP(wOverviewStrip)
        inc     a
        and     #$07
        sta     z:UIDP(wOverviewStrip)
        clc
        adc     #$01
        sta     z:UIDP(wNmiVramJob)
        lda     z:UIDP(wOverviewStrip)
        asl     a
        asl     a
        asl     a
        sta     z:UIDP(wCellY)
        clc
        adc     #$30
        sta     z:UIDP(wOverviewDest+1)
        stz     z:UIDP(wOverviewDest)
        lda     #$7E
        sta     z:UIDP(wOverviewDestBank)
        stz     z:UIDP(wCellX)
        jsl     f:CellIndex128
        stx     z:UIDP(wOverviewCell128)
        jsl     f:CellIndexScent
        stx     z:UIDP(wOverviewCellScent)
        jsl     f:CellIndex64
        stx     z:UIDP(wOverviewCell64)
        lda     #$01
        sta     z:UIDP(wOverviewPassCount)
@Loop:  lda     #$03
        sta     z:UIDP(wOverviewGroupCount)
@groupLoop:  lda     #$1F
        sta     z:UIDP(wOverviewCellCount)
@cellLoop:  rep     #$20
        .a16
        lda     #$0000
        ldy     #$0002
        sta     [wOverviewDest-$7E0100],y
        ldy     #$0012
        sta     [wOverviewDest-$7E0100],y
        sep     #$20
        .a8
        lda     #$C0
        sta     z:UIDP(wOverviewColor)
        jsr     OverviewCellColour
        sta     z:UIDP(wOverviewPixelBits)
        ldy     #$0002
        jsr     PlotOverviewPixelPair
        ldy     #$0012
        jsr     PlotOverviewPixelPair
        inc     z:UIDP(wOverviewCell128)
        bne     @b4NoCarry1
        inc     z:UIDP(wOverviewCell128+1)
@b4NoCarry1:  inc     z:UIDP(wOverviewCell64)
        bne     @b8NoCarry1
        inc     z:UIDP(wOverviewCell64+1)
@b8NoCarry1:  lsr     z:UIDP(wOverviewColor)
        lsr     z:UIDP(wOverviewColor)
        jsr     OverviewCellColour
        sta     z:UIDP(wOverviewPixelBits)
        ldy     #$0002
        jsr     PlotOverviewPixelPair
        ldy     #$0012
        jsr     PlotOverviewPixelPair
        inc     z:UIDP(wOverviewCell128)
        bne     @b4NoCarry2
        inc     z:UIDP(wOverviewCell128+1)
@b4NoCarry2:  inc     z:UIDP(wOverviewCellScent)
        bne     @b6NoCarry1
        inc     z:UIDP(wOverviewCellScent+1)
@b6NoCarry1:  inc     z:UIDP(wOverviewCell64)
        bne     @b8NoCarry2
        inc     z:UIDP(wOverviewCell64+1)
@b8NoCarry2:  lsr     z:UIDP(wOverviewColor)
        lsr     z:UIDP(wOverviewColor)
        jsr     OverviewCellColour
        sta     z:UIDP(wOverviewPixelBits)
        ldy     #$0002
        jsr     PlotOverviewPixelPair
        ldy     #$0012
        jsr     PlotOverviewPixelPair
        inc     z:UIDP(wOverviewCell128)
        bne     @b4NoCarry3
        inc     z:UIDP(wOverviewCell128+1)
@b4NoCarry3:  inc     z:UIDP(wOverviewCell64)
        bne     @b8NoCarry3
        inc     z:UIDP(wOverviewCell64+1)
@b8NoCarry3:  lsr     z:UIDP(wOverviewColor)
        lsr     z:UIDP(wOverviewColor)
        jsr     OverviewCellColour
        sta     z:UIDP(wOverviewPixelBits)
        ldy     #$0002
        jsr     PlotOverviewPixelPair
        ldy     #$0012
        jsr     PlotOverviewPixelPair
        inc     z:UIDP(wOverviewCell128)
        bne     @b4NoCarry4
        inc     z:UIDP(wOverviewCell128+1)
@b4NoCarry4:  inc     z:UIDP(wOverviewCellScent)
        bne     @b6NoCarry2
        inc     z:UIDP(wOverviewCellScent+1)
@b6NoCarry2:  lda     z:UIDP(wOverviewCellCount)
        cmp     #$10
        bne     @stepB8
        rep     #$20
        .a16
        lda     z:UIDP(wOverviewCell64)
        sec
        sbc     #$003F
        sta     z:UIDP(wOverviewCell64)
        sep     #$20
        .a8
        bra     @nextRow
@stepB8:  inc     z:UIDP(wOverviewCell64)
        bne     @nextRow
        inc     z:UIDP(wOverviewCell64+1)
@nextRow:  rep     #$20
        .a16
        lda     z:UIDP(wOverviewDest)
        clc
        adc     #$0020
        sta     z:UIDP(wOverviewDest)
        sep     #$20
        .a8
        dec     z:UIDP(wOverviewCellCount)
        bmi     @groupDone
        jmp     @cellLoop

; ----------------------------------------------------------------------------
@groupDone:  lda     z:UIDP(wOverviewDest+1)
        sec
        sbc     #$04
        sta     z:UIDP(wOverviewDest+1)
        lda     z:UIDP(wOverviewDest)
        clc
        adc     #$04
        sta     z:UIDP(wOverviewDest)
        lda     z:UIDP(wOverviewGroupCount)
        and     #$01
        beq     @noScentRewind
        rep     #$20
        .a16
        lda     z:UIDP(wOverviewCellScent)
        sec
        sbc     #$0040
        sta     z:UIDP(wOverviewCellScent)
        sep     #$20
@noScentRewind:  .a8
        dec     z:UIDP(wOverviewGroupCount)
        bmi     @passDone
        jmp     @groupLoop

; ----------------------------------------------------------------------------
@passDone:  lda     z:UIDP(wOverviewDest+1)
        clc
        adc     #$04
        sta     z:UIDP(wOverviewDest+1)
        lda     z:UIDP(wOverviewDest)
        sec
        sbc     #$10
        sta     z:UIDP(wOverviewDest)
        dec     z:UIDP(wOverviewPassCount)
        bmi     @done
        jmp     @Loop

; ----------------------------------------------------------------------------
@done:  rts

; ----------------------------------------------------------------------------
; OR colour $92 into [$B1],Y and next byte per bits of $BD
PlotOverviewPixelPair:  lsr     z:UIDP(wOverviewPixelBits)
        bcc     @secondPixel
        lda     [wOverviewDest-$7E0100],y
        ora     z:UIDP(wOverviewColor)
        sta     [wOverviewDest-$7E0100],y
@secondPixel:  iny
        lsr     z:UIDP(wOverviewPixelBits)
        bcc     @done
        lda     [wOverviewDest-$7E0100],y
        ora     z:UIDP(wOverviewColor)
        sta     [wOverviewDest-$7E0100],y
@done:  rts

; ----------------------------------------------------------------------------
