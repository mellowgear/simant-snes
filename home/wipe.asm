; SetObjSizeTable, and the iris wipe (window HDMA) used between screens.

; A = OBSEL value: picks the small/large sprite sizes (bits 5-7) into $3E/$40/$42
SetObjSizeTable:  .a8
        xba
        lda     #$00
        xba
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        and     #$0E
        tax
        rep     #$20
        .a16
        lda     ObjSizeTable_A,x
        sta     z:UIDP(wSpriteHalfSize)
        lda     ObjSizeTable_B,x
        sta     z:UIDP(wSpriteHalfSizeLarge)
        lda     ObjSizeTable_C,x
        sta     z:UIDP(wSpriteSize42)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
ObjSizeTable_A:
        .byte   $04
        .byte   $00
        .byte   $04
        .byte   $00
        .byte   $04
        .byte   $00
        .byte   $08
        .byte   $00
        .byte   $08
        .byte   $00
        .byte   $10
        .byte   $00
ObjSizeTable_B:
        .byte   $08
        .byte   $00
        .byte   $10
        .byte   $00
        .byte   $20
        .byte   $00
        .byte   $10
        .byte   $00
        .byte   $20
        .byte   $00
        .byte   $20
        .byte   $00
ObjSizeTable_C:
        .byte   $10
        .byte   $00
        .byte   $20
        .byte   $00
        .byte   $40
        .byte   $00
        .byte   $20
        .byte   $00
        .byte   $40
        .byte   $00
        .byte   $40
        .byte   $00
; Close a window iris (radius wPointBackupX $B0 -> 0, 2 per frame), then forced blank.
IrisWipeOut:  jsr     WaitFrame
        jsr     SetupWipeWindows
        ldy     #$00B0
        sty     z:UIDP(wPointBackupX)
        jsr     UpdateWipeWindow
        jsr     WaitFrame
        jsr     StartWipeHdma
@Loop:  jsr     WaitFrame
        jsr     UpdateWipeWindow
        lda     z:UIDP(wPointBackupX)
        sec
        sbc     #$02
        sta     z:UIDP(wPointBackupX)
        bne     @Loop
        lda     #$80
        sta     INIDISP
        rts

; ----------------------------------------------------------------------------
; Open: screen on at full brightness, radius 2 -> $B0, then windows off.
IrisWipeIn:  jsr     WaitFrame
        jsr     SetupWipeWindows
        ldy     #$0002
        sty     z:UIDP(wPointBackupX)
        jsr     UpdateWipeWindow
        jsr     WaitFrame
        jsr     StartWipeHdma
        jsr     WaitFrame
        lda     #$0F
        sta     INIDISP
@Loop:  jsr     WaitFrame
        jsr     UpdateWipeWindow
        lda     z:UIDP(wPointBackupX)
        clc
        adc     #$02
        sta     z:UIDP(wPointBackupX)
        cmp     #$B0
        bne     @Loop
        stz     W12SEL
        stz     W34SEL
        stz     WOBJSEL
        rts

; ----------------------------------------------------------------------------
; Window 1 masks BG1-4 and OBJ outside the iris (?), main and sub screen.
SetupWipeWindows:  lda     #$33
        sta     W12SEL
        sta     W34SEL
        lda     #$03
        sta     WOBJSEL
        lda     #$00
        sta     WBGLOG
        lda     #$00
        sta     WOBJLOG
        lda     #$1F
        sta     TMW
        sta     TSW
        rts

; ----------------------------------------------------------------------------
; HDMA ch1 -> WH0 and ch2 -> WH1, indirect tables at $7E:0057/$0064 pointing at the edge
; rows in wGfxBuffer1+$200/+$300. Enables channels 1-2.
StartWipeHdma:  stz     HDMAEN
        lda     #$C0
        sta     a:ABS16(wWipeHdmaTable)
        sta     a:ABS16(wWipeHdmaTable+3)
        sta     a:ABS16(wWipeHdmaTable+6)
        lda     #$A0
        sta     a:ABS16(wWipeHdmaTable+9)
        stz     a:ABS16(wWipeHdmaTable+$C)
        lda     #$C0
        sta     a:ABS16(wWipeHdmaTable+$D)
        sta     a:ABS16(wWipeHdmaTable+$10)
        sta     a:ABS16(wWipeHdmaTable+$13)
        lda     #$A0
        sta     a:ABS16(wWipeHdmaTable+$16)
        stz     a:ABS16(wWipeHdmaTable+$19)
        ldy     #$2200
        sty     a:ABS16(wWipeHdmaTable+1)
        ldy     #$2240
        sty     a:ABS16(wWipeHdmaTable+4)
        ldy     #$2280
        sty     a:ABS16(wWipeHdmaTable+7)
        ldy     #$22C0
        sty     a:ABS16(wWipeHdmaTable+$A)
        ldy     #$2300
        sty     a:ABS16(wWipeHdmaTable+$E)
        ldy     #$2340
        sty     a:ABS16(wWipeHdmaTable+$11)
        ldy     #$2380
        sty     a:ABS16(wWipeHdmaTable+$14)
        ldy     #$23C0
        sty     a:ABS16(wWipeHdmaTable+$17)
        lda     #$40
        sta     DMAP1
        lda     #$26
        sta     BBAD1
        ldx     #$0057
        stx     A1TL1
        lda     #$7E
        sta     A1B1
        sta     DASB1
        lda     #$40
        sta     DMAP2
        lda     #$27
        sta     BBAD2
        ldx     #$0064
        stx     A1TL2
        lda     #$7E
        sta     A1B2
        sta     DASB2
        lda     #$06
        sta     HDMAEN
        rts

; ----------------------------------------------------------------------------
; Rebuild the 224 per-line window edges for a circle of radius wPointBackupX centred on
; screen (midpoint stepping in wRatioA/B/C). Lines outside it get left $80 > right $7F (empty).
UpdateWipeWindow:  ldx     #$00DF
        lda     #$7F
@clearLoop:  sta     f:wGfxBuffer1+$100,x
        inc     a
        sta     f:wGfxBuffer1,x
        dec     a
        dex
        bpl     @clearLoop
        rep     #$20
        .a16
        stz     z:UIDP(wRatioA)
        lda     z:UIDP(wPointBackupX)
        sta     z:UIDP(wRatioB)
        asl     a
        inc     a
        sta     z:UIDP(wMode7Angle)
        stz     z:UIDP(wRatioC)
@spanLoop:  lda     z:UIDP(wRatioA)
        asl     a
        inc     a
        clc
        adc     z:UIDP(wRatioC)
        sta     z:UIDP(wRatioC)
        inc     z:UIDP(wRatioA)
        jsr     IrisWipeSpanB
        jsr     IrisWipeSpanC
        lda     z:UIDP(wRatioC)
        cmp     z:UIDP(wMode7Angle)
        bcc     @nextSpan
        sec
        sbc     z:UIDP(wRatioB)
        sec
        sbc     z:UIDP(wRatioB)
        inc     a
        sta     z:UIDP(wRatioC)
        dec     z:UIDP(wRatioB)
        jsr     IrisWipeSpanA
        jsr     IrisWipeSpanD
@nextSpan:  lda     z:UIDP(wRatioB)
        cmp     z:UIDP(wRatioA)
        bcs     @spanLoop
        sep     #$20
        .a8
        lda     #$24
        sta     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
        rep     #$20
; iris wipe: set window span for row $70-$A6
IrisWipeSpanA:  .a16
        lda     #$0070
        sec
        sbc     z:UIDP(wRatioB)
        bpl     @leftOk
        rts

; ----------------------------------------------------------------------------
@leftOk:  tax
        lda     #$0080
        sec
        sbc     z:UIDP(wRatioA)
        bpl     @rightOk
        lda     #$0000
@rightOk:  sep     #$20
        .a8
        sta     f:wGfxBuffer1,x
        rep     #$20
        .a16
        lda     #$0080
        clc
        adc     z:UIDP(wRatioA)
        cmp     #$0100
        bcc     @widthOk
        lda     #$00FF
@widthOk:  sep     #$20
        .a8
        sta     f:wGfxBuffer1+$100,x
        rep     #$20
        .a16
        rts

; ----------------------------------------------------------------------------
; iris wipe: set window span for row $70-$A4
IrisWipeSpanB:  lda     #$0070
        sec
        sbc     z:UIDP(wRatioA)
        bpl     @leftOk
        rts

; ----------------------------------------------------------------------------
@leftOk:  tax
        lda     #$0080
        sec
        sbc     z:UIDP(wRatioB)
        bpl     @rightOk
        lda     #$0000
@rightOk:  sep     #$20
        .a8
        sta     f:wGfxBuffer1,x
        rep     #$20
        .a16
        lda     #$007F
        clc
        adc     z:UIDP(wRatioB)
        cmp     #$0100
        bcc     @widthOk
        lda     #$00FF
@widthOk:  sep     #$20
        .a8
        sta     f:wGfxBuffer1+$100,x
        rep     #$20
        .a16
        rts

; ----------------------------------------------------------------------------
; iris wipe: set window span for row $6F+$A4
IrisWipeSpanC:  lda     #$006F
        clc
        adc     z:UIDP(wRatioA)
        cmp     #$00E0
        bcc     @leftOk
        rts

; ----------------------------------------------------------------------------
@leftOk:  tax
        lda     #$0080
        sec
        sbc     z:UIDP(wRatioB)
        bpl     @rightOk
        lda     #$0000
@rightOk:  sep     #$20
        .a8
        sta     f:wGfxBuffer1,x
        rep     #$20
        .a16
        lda     #$007F
        clc
        adc     z:UIDP(wRatioB)
        cmp     #$0100
        bcc     @widthOk
        lda     #$00FF
@widthOk:  sep     #$20
        .a8
        sta     f:wGfxBuffer1+$100,x
        rep     #$20
        .a16
        rts

; ----------------------------------------------------------------------------
; iris wipe: set window span for row $6F+$A6
IrisWipeSpanD:  lda     #$006F
        clc
        adc     z:UIDP(wRatioB)
        cmp     #$00E0
        bcc     @leftOk
        rts

; ----------------------------------------------------------------------------
@leftOk:  tax
        lda     #$0080
        sec
        sbc     z:UIDP(wRatioA)
        bpl     @rightOk
        lda     #$0000
@rightOk:  sep     #$20
        .a8
        sta     f:wGfxBuffer1,x
        rep     #$20
        .a16
        lda     #$007F
        clc
        adc     z:UIDP(wRatioA)
        cmp     #$0100
        bcc     @widthOk
        lda     #$00FF
@widthOk:  sep     #$20
        .a8
        sta     f:wGfxBuffer1+$100,x
        rep     #$20
        .a16
        rts

; ----------------------------------------------------------------------------
