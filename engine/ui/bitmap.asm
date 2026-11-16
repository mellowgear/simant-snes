; Bitmap drawing library on the buffer at $7E:2000, laid out as SNES tiles by wBitmapMode:
;   0 2bpp, 1 4bpp, 2 8bpp: 32 tiles per 8-px row ($200/$400/$800 bytes), 16/32/64 bytes a tile.
;   3 linear: Mode 7 characters, one pixel per odd byte (VRAM word high byte), $80 bytes a tile.
; Pen = wPenAddr (byte of the pixel's row in plane 0/1), wPenMask (word: 0 bit at the pixel's column),
; wPenRowBit (pixel row in the tile, as a bit). Pixels are merged as old ^ ((old ^ planes) & mask).
; DrawLine/FillRect/DrawHLine have no linear (mode 3) version.

; Set the pen colour: wPenColor = A, and wPenPlanes+0..7 = $FF for each set bit of A (plane fill bytes).
; SetBitmaskBytes_SkipStore keeps wPenColor.
SetBitmaskBytes:  sta     z:UIDP(wPenColor)
SetBitmaskBytes_SkipStore:
        stz     z:UIDP(wPenPlanes)
        stz     z:UIDP(wPenPlanes+1)
        stz     z:UIDP(wPenPlanes+2)
        stz     z:UIDP(wPenPlanes+3)
        stz     z:UIDP(wPenPlanes+4)
        stz     z:UIDP(wPenPlanes+5)
        stz     z:UIDP(wPenPlanes+6)
        stz     z:UIDP(wPenPlanes+7)
        lsr     a
        bcc     @Skip
        dec     z:UIDP(wPenPlanes)
@Skip:  lsr     a
        bcc     @Skip2
        dec     z:UIDP(wPenPlanes+1)
@Skip2:  lsr     a
        bcc     @Skip3
        dec     z:UIDP(wPenPlanes+2)
@Skip3:  lsr     a
        bcc     @Skip4
        dec     z:UIDP(wPenPlanes+3)
@Skip4:  lsr     a
        bcc     @Skip5
        dec     z:UIDP(wPenPlanes+4)
@Skip5:  lsr     a
        bcc     @Skip6
        dec     z:UIDP(wPenPlanes+5)
@Skip6:  lsr     a
        bcc     @Skip7
        dec     z:UIDP(wPenPlanes+6)
@Skip7:  lsr     a
        bcc     @Return
        dec     z:UIDP(wPenPlanes+7)
@Return:  rtl
; Zero the bitmap buffer from $7E:2000 (DB = $7E): $2000/$4000/$7000 words for modes 0/1/2; mode 3
; clears $4000 words. DB must be $7E.
ClearBitmapBuffer:
        stx     z:UIDP(wBitmapSavedX)
        lda     #$00
        xba
        lda     z:UIDP(wBitmapMode)
        asl     a
        tax
        jmp     (ClearBitmapBufferSizeTable,x)
; indexed by wBitmapMode
ClearBitmapBufferSizeTable:  .addr   ClearBitmapBuffer_2000Words
        .addr   ClearBitmapBuffer_4000Words
        .addr   ClearBitmapBuffer_7000Words
        .addr   ClearBitmapBuffer_4000Words
; ----------------------------------------------------------------------------
ClearBitmapBuffer_2000Words:  ldy     #$2000
        bra     ClearBitmapBuffer_YWords
ClearBitmapBuffer_4000Words:  ldy     #$4000
        bra     ClearBitmapBuffer_YWords
ClearBitmapBuffer_7000Words:  ldy     #$7000
ClearBitmapBuffer_YWords:  ldx     #$2000
        rep     #$20
        .a16
        lda     #$0000
@Loop:  sta     a:$00,x ; offset from the pixel address in X
        inx
        inx
        dey
        bne     @Loop
        sep     #$20
        .a8
        rtl
; Point the pen at pixel (X, Y) for wBitmapMode: sets wLineX/Y, wPenAddr and, for modes 0-2, wPenMask and
; wPenRowBit. The _XY entries take X directly (no wBitmapSavedX).
BitmapPixelAddr:
        stx     z:UIDP(wBitmapSavedX)
        lda     #$00
        xba
        lda     z:UIDP(wBitmapMode)
        asl     a
        tax
        jmp     (BitmapPixelAddrTable,x)
; indexed by wBitmapMode
BitmapPixelAddrTable:  .addr   BitmapPixelAddr_2bpp
        .addr   BitmapPixelAddr_4bpp
        .addr   BitmapPixelAddr_8bpp
        .addr   BitmapPixelAddr_Linear
; ----------------------------------------------------------------------------
BitmapPixelAddr_2bpp:  ldx     z:UIDP(wBitmapSavedX)
BitmapPixelAddr_2bppXY:  stx     z:UIDP(wLineX)
        sty     z:UIDP(wLineY)
        lda     z:UIDP(wLineY)
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     #$10
        sta     z:UIDP(wPenAddr+1)
        lda     z:UIDP(wLineX)
        asl     a
        rol     z:UIDP(wPenAddr+1)
        and     #$F0
        sta     z:UIDP(wPenAddr)
        jmp     BitmapPixelAddr_Common

; ----------------------------------------------------------------------------
BitmapPixelAddr_4bpp:  ldx     z:UIDP(wBitmapSavedX)
BitmapPixelAddr_4bppXY:  stx     z:UIDP(wLineX)
        sty     z:UIDP(wLineY)
        lda     z:UIDP(wLineY)
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     #$08
        sta     z:UIDP(wPenAddr+1)
        lda     z:UIDP(wLineX)
        asl     a
        rol     z:UIDP(wPenAddr+1)
        asl     a
        rol     z:UIDP(wPenAddr+1)
        and     #$E0
        sta     z:UIDP(wPenAddr)
        jmp     BitmapPixelAddr_Common

; ----------------------------------------------------------------------------
BitmapPixelAddr_8bpp:  ldx     z:UIDP(wBitmapSavedX)
BitmapPixelAddr_8bppXY:  stx     z:UIDP(wLineX)
        sty     z:UIDP(wLineY)
        lda     z:UIDP(wLineY)
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     #$04
        sta     z:UIDP(wPenAddr+1)
        lda     z:UIDP(wLineX)
        asl     a
        rol     z:UIDP(wPenAddr+1)
        asl     a
        rol     z:UIDP(wPenAddr+1)
        asl     a
        rol     z:UIDP(wPenAddr+1)
        and     #$C0
        sta     z:UIDP(wPenAddr)
BitmapPixelAddr_Common:  lda     z:UIDP(wLineY)
        asl     a
        and     #$0E
        ora     z:UIDP(wPenAddr)
        sta     z:UIDP(wPenAddr)
        lda     #$00
        xba
        lda     z:UIDP(wLineX)
        and     #$07
        tax
        lda     f:PixelMaskTable,x
        sta     z:UIDP(wPenMask)
        sta     z:UIDP(wPenMask+1)
        lda     z:UIDP(wLineY)
        and     #$07
        tax
        lda     f:PixelBitTable,x
        sta     z:UIDP(wPenRowBit)
        rtl
; PixelMaskTable (by x & 7): keeps every bit but the pixel's. PixelBitTable (by y & 7): the row bit.
; Left/RightFillMaskTable (by x & 7): bits to keep in the first/last byte of a span (DrawHLine_*).
PixelMaskTable:
        .byte   $7F, $BF, $DF, $EF, $F7, $FB, $FD, $FE
PixelBitTable:
        .byte   $80, $40, $20, $10, $08, $04, $02, $01
LeftFillMaskTable:
        .byte   $00, $80, $C0, $E0, $F0, $F8, $FC, $FE
RightFillMaskTable:
        .byte   $7F, $3F, $1F, $0F, $07, $03, $01, $00
; Mode 7 char data: $2000 + (y>>3)*$800 + (x>>3)*$80 + (y&7)*$10 + (x&7)*2 + 1.
BitmapPixelAddr_Linear:  ldx     z:UIDP(wBitmapSavedX)
BitmapPixelAddr_LinearXY:  stx     z:UIDP(wLineX)
        sty     z:UIDP(wLineY)
        lda     #$FF
        sta     z:UIDP(wPenAddr)
        lda     z:UIDP(wLineX)
        lsr     a
        ror     z:UIDP(wPenAddr)
        lsr     a
        ror     z:UIDP(wPenAddr)
        lsr     a
        ror     z:UIDP(wPenAddr)
        xba
        lda     z:UIDP(wLineY)
        lsr     a
        ror     z:UIDP(wPenAddr)
        lsr     a
        ror     z:UIDP(wPenAddr)
        lsr     a
        ror     z:UIDP(wPenAddr)
        xba
        lsr     a
        ror     z:UIDP(wPenAddr)
        sta     z:UIDP(wPenAddr+1)
        xba
        asl     a
        asl     a
        asl     a
        ora     z:UIDP(wPenAddr+1)
        clc
        adc     #$20
        sta     z:UIDP(wPenAddr+1)
        rtl
; Plot pixel (X, Y) in the pen colour (wPenPlanes; mode 3 writes wPenColor). Moves the pen there.
; _XY: X given directly; _AtPen/_Merge: plot at the current pen (Merge expects 16-bit A already).
PlotPixel:  stx     z:UIDP(wBitmapSavedX)
        lda     #$00
        xba
        lda     z:UIDP(wBitmapMode)
        asl     a
        tax
        jmp     (PlotPixelTable,x)
; indexed by wBitmapMode
PlotPixelTable:  .addr   PlotPixel_2bpp
        .addr   PlotPixel_4bpp
        .addr   PlotPixel_8bpp
        .addr   PlotPixel_Linear
; ----------------------------------------------------------------------------
PlotPixel_2bpp:  ldx     z:UIDP(wBitmapSavedX)
PlotPixel_2bppXY:  jsl     BitmapPixelAddr_2bppXY
PlotPixel_2bppAtPen:  rep     #$20
PlotPixel_2bppMerge:  .a16
PlotPixel_2bppMask:
        ldx     z:UIDP(wPenAddr)
        lda     a:$00,x ; offset from the pixel address in X
        eor     z:UIDP(wPenPlanes)
        and     z:UIDP(wPenMask)
        eor     z:UIDP(wPenPlanes)
        sta     a:$00,x ; offset from the pixel address in X
        sep     #$20
        .a8
        rtl
PlotPixel_4bpp:  ldx     z:UIDP(wBitmapSavedX)
PlotPixel_4bppXY:  jsl     BitmapPixelAddr_4bppXY
PlotPixel_4bppAtPen:  rep     #$20
PlotPixel_4bppMerge:  .a16
        ldx     z:UIDP(wPenAddr)
        lda     a:$00,x ; offset from the pixel address in X
        eor     z:UIDP(wPenPlanes)
        and     z:UIDP(wPenMask)
        eor     z:UIDP(wPenPlanes)
        sta     a:$00,x ; offset from the pixel address in X
        lda     a:$10,x ; offset from the pixel address in X
        eor     z:UIDP(wPenPlanes+2)
        and     z:UIDP(wPenMask)
        eor     z:UIDP(wPenPlanes+2)
        sta     a:$10,x ; offset from the pixel address in X
        sep     #$20
        .a8
        rtl
PlotPixel_8bpp:  ldx     z:UIDP(wBitmapSavedX)
PlotPixel_8bppXY:  jsl     BitmapPixelAddr_8bppXY
PlotPixel_8bppAtPen:  rep     #$20
PlotPixel_8bppMerge:  .a16
        ldx     z:UIDP(wPenAddr)
        lda     a:$00,x ; offset from the pixel address in X
        eor     z:UIDP(wPenPlanes)
        and     z:UIDP(wPenMask)
        eor     z:UIDP(wPenPlanes)
        sta     a:$00,x ; offset from the pixel address in X
        lda     a:$10,x ; offset from the pixel address in X
        eor     z:UIDP(wPenPlanes+2)
        and     z:UIDP(wPenMask)
        eor     z:UIDP(wPenPlanes+2)
        sta     a:$10,x ; offset from the pixel address in X
        lda     a:$20,x ; offset from the pixel address in X
        eor     z:UIDP(wPenPlanes+4)
        and     z:UIDP(wPenMask)
        eor     z:UIDP(wPenPlanes+4)
        sta     a:$20,x ; offset from the pixel address in X
        lda     a:$30,x ; offset from the pixel address in X
        eor     z:UIDP(wPenPlanes+6)
        and     z:UIDP(wPenMask)
        eor     z:UIDP(wPenPlanes+6)
        sta     a:$30,x ; offset from the pixel address in X
        sep     #$20
        .a8
        rtl
PlotPixel_Linear:  ldx     z:UIDP(wBitmapSavedX)
        jsl     BitmapPixelAddr_LinearXY
        ldx     z:UIDP(wPenAddr)
        lda     z:UIDP(wPenColor)
        sta     a:$00,x ; offset from the pixel address in X
        rtl
; Pen steps: move the pen one pixel right/left/down/up within the tile layout of each mode
; (crossing into the next tile column, or the next 8-px tile row, as needed). No bounds checks.
PenRight_2bpp:  sec
        ror     z:UIDP(wPenMask)
        ror     z:UIDP(wPenMask+1)
        bcc     @Skip
        rtl
@Skip:  asl     z:UIDP(wPenMask)
        lsr     z:UIDP(wPenMask)
        clc
        lda     z:UIDP(wPenAddr)
        adc     #$10
        sta     z:UIDP(wPenAddr)
        bcs     @Skip2
        rtl
@Skip2:  inc     z:UIDP(wPenAddr+1)
        rtl
PenRight_4bpp:  sec
        ror     z:UIDP(wPenMask)
        ror     z:UIDP(wPenMask+1)
        bcc     @Skip
        rtl
@Skip:  asl     z:UIDP(wPenMask)
        lsr     z:UIDP(wPenMask)
        clc
        lda     z:UIDP(wPenAddr)
        adc     #$20
        sta     z:UIDP(wPenAddr)
        bcs     @Skip2
        rtl
@Skip2:  inc     z:UIDP(wPenAddr+1)
        rtl
PenRight_8bpp:  sec
        ror     z:UIDP(wPenMask)
        ror     z:UIDP(wPenMask+1)
        bcc     @Skip
        rtl
@Skip:  asl     z:UIDP(wPenMask)
        lsr     z:UIDP(wPenMask)
        clc
        lda     z:UIDP(wPenAddr)
        adc     #$40
        sta     z:UIDP(wPenAddr)
        bcs     @Skip2
        rtl
@Skip2:  inc     z:UIDP(wPenAddr+1)
        rtl
PenLeft_2bpp:  sec
        rol     z:UIDP(wPenMask)
        rol     z:UIDP(wPenMask+1)
        bcc     @Skip
        rtl
@Skip:  dec     z:UIDP(wPenMask+1)
        sec
        lda     z:UIDP(wPenAddr)
        sbc     #$10
        sta     z:UIDP(wPenAddr)
        bcc     @Skip2
        rtl
@Skip2:  dec     z:UIDP(wPenAddr+1)
        rtl
PenLeft_4bpp:  sec
        rol     z:UIDP(wPenMask)
        rol     z:UIDP(wPenMask+1)
        bcc     @Skip
        rtl
@Skip:  dec     z:UIDP(wPenMask+1)
        sec
        lda     z:UIDP(wPenAddr)
        sbc     #$20
        sta     z:UIDP(wPenAddr)
        bcc     @Skip2
        rtl
@Skip2:  dec     z:UIDP(wPenAddr+1)
        rtl
PenLeft_8bpp:  sec
        rol     z:UIDP(wPenMask)
        rol     z:UIDP(wPenMask+1)
        bcc     @Skip
        rtl
@Skip:  dec     z:UIDP(wPenMask+1)
        sec
        lda     z:UIDP(wPenAddr)
        sbc     #$40
        sta     z:UIDP(wPenAddr)
        bcc     @Skip2
        rtl
@Skip2:  dec     z:UIDP(wPenAddr+1)
        rtl
PenDown_2bpp:  lsr     z:UIDP(wPenRowBit)
        bcc     @Skip
        ror     z:UIDP(wPenRowBit)
        rep     #$20
        .a16
        lda     z:UIDP(wPenAddr)
        adc     #$01F2
        sta     z:UIDP(wPenAddr)
        sep     #$20
        .a8
        rtl
@Skip:  inc     z:UIDP(wPenAddr)
        inc     z:UIDP(wPenAddr)
        rtl
PenDown_4bpp:  lsr     z:UIDP(wPenRowBit)
        bcc     @Skip
        ror     z:UIDP(wPenRowBit)
        rep     #$20
        .a16
        lda     z:UIDP(wPenAddr)
        adc     #$03F2
        sta     z:UIDP(wPenAddr)
        sep     #$20
        .a8
        rtl
@Skip:  inc     z:UIDP(wPenAddr)
        inc     z:UIDP(wPenAddr)
        rtl
PenDown_8bpp:  lsr     z:UIDP(wPenRowBit)
        bcc     @Skip
        ror     z:UIDP(wPenRowBit)
        rep     #$20
        .a16
        lda     z:UIDP(wPenAddr)
        adc     #$07F2
        sta     z:UIDP(wPenAddr)
        sep     #$20
        .a8
        rtl
@Skip:  inc     z:UIDP(wPenAddr)
        inc     z:UIDP(wPenAddr)
        rtl
PenUp_2bpp:  asl     z:UIDP(wPenRowBit)
        bcc     @Skip
        rol     z:UIDP(wPenRowBit)
        rep     #$20
        .a16
        sec
        lda     z:UIDP(wPenAddr)
        sbc     #$01F2
        sta     z:UIDP(wPenAddr)
        sep     #$20
        .a8
        rtl
@Skip:  dec     z:UIDP(wPenAddr)
        dec     z:UIDP(wPenAddr)
        rtl
PenUp_4bpp:  asl     z:UIDP(wPenRowBit)
        bcc     @Skip
        rol     z:UIDP(wPenRowBit)
        rep     #$20
        .a16
        sec
        lda     z:UIDP(wPenAddr)
        sbc     #$03F2
        sta     z:UIDP(wPenAddr)
        sep     #$20
        .a8
        rtl
@Skip:  dec     z:UIDP(wPenAddr)
        dec     z:UIDP(wPenAddr)
        rtl
PenUp_8bpp:  asl     z:UIDP(wPenRowBit)
        bcc     @Skip
        rol     z:UIDP(wPenRowBit)
        rep     #$20
        .a16
        sec
        lda     z:UIDP(wPenAddr)
        sbc     #$07F2
        sta     z:UIDP(wPenAddr)
        sep     #$20
        .a8
        rtl
@Skip:  dec     z:UIDP(wPenAddr)
        dec     z:UIDP(wPenAddr)
        rtl
; Bresenham line from the pen (wLineX, wLineY; set by BitmapPixelAddr) to (X, Y) in the pen colour; the
; start pixel itself is not plotted. Out: wLineX/Y = end point. Modes 0-2 only (no mode 3 entry).
DrawLine:
        stx     z:UIDP(wBitmapSavedX)
        lda     #$00
        xba
        lda     z:UIDP(wBitmapMode)
        asl     a
        tax
        jmp     (DrawLineTable,x)
; indexed by wBitmapMode (no mode 3 entry: mode 3 would jump into DrawLine_2bpp's code bytes)
DrawLineTable:  .addr   DrawLine_2bpp
        .addr   DrawLine_4bpp
        .addr   DrawLine_8bpp
; ----------------------------------------------------------------------------
DrawLine_2bpp:  ldx     z:UIDP(wBitmapSavedX)
        stx     z:UIDP(wLineEndX)
        sty     z:UIDP(wLineEndY)
        lda     #$01
        sta     z:UIDP(wLineStepX)
        sta     z:UIDP(wLineStepY)
        lda     z:UIDP(wLineEndX)
        sec
        sbc     z:UIDP(wLineX)
        bcs     @Skip
        dec     z:UIDP(wLineStepX)
        dec     z:UIDP(wLineStepX)
        eor     #$FF
        inc     a
@Skip:  sta     z:UIDP(wLineDX)
        lda     z:UIDP(wLineEndY)
        sec
        sbc     z:UIDP(wLineY)
        bcs     @Skip2
        dec     z:UIDP(wLineStepY)
        dec     z:UIDP(wLineStepY)
        eor     #$FF
        inc     a
@Skip2:  sta     z:UIDP(wLineDY)
        cmp     z:UIDP(wLineDX)
        bcc     @Skip7          ; mostly vertical: step y each pixel, x on error underflow
        lda     z:UIDP(wLineDY)
        lsr     a
        sta     z:UIDP(wLineError)
@Loop:  lda     z:UIDP(wLineStepY)
        bpl     @Skip3
        jsl     PenUp_2bpp
        dec     z:UIDP(wLineY)
        bra     @Skip4
@Skip3:  jsl     PenDown_2bpp
        inc     z:UIDP(wLineY)
@Skip4:  lda     z:UIDP(wLineError)
        sec
        sbc     z:UIDP(wLineDX)
        sta     z:UIDP(wLineError)
        bcs     @Skip6
        adc     z:UIDP(wLineDY)
        sta     z:UIDP(wLineError)
        lda     z:UIDP(wLineStepX)
        bpl     @Skip5
        jsl     PenLeft_2bpp
        bra     @Skip6
@Skip5:  jsl     PenRight_2bpp
@Skip6:  jsl     PlotPixel_2bppAtPen
        lda     z:UIDP(wLineY)
        cmp     z:UIDP(wLineEndY)
        bne     @Loop
        lda     z:UIDP(wLineEndX)
        sta     z:UIDP(wLineX)
        rtl
@Skip7:  lda     z:UIDP(wLineDX)
        lsr     a
        sta     z:UIDP(wLineError)
@Loop2:  lda     z:UIDP(wLineStepX)
        bpl     @Skip8
        jsl     PenLeft_2bpp
        dec     z:UIDP(wLineX)
        bra     @Skip9
@Skip8:  jsl     PenRight_2bpp
        inc     z:UIDP(wLineX)
@Skip9:  lda     z:UIDP(wLineError)
        sec
        sbc     z:UIDP(wLineDY)
        sta     z:UIDP(wLineError)
        bcs     @Skip11
        adc     z:UIDP(wLineDX)
        sta     z:UIDP(wLineError)
        lda     z:UIDP(wLineStepY)
        bpl     @Skip10
        jsl     PenUp_2bpp
        bra     @Skip11
@Skip10:  jsl     PenDown_2bpp
@Skip11:  jsl     PlotPixel_2bppAtPen
        lda     z:UIDP(wLineX)
        cmp     z:UIDP(wLineEndX)
        bne     @Loop2
        lda     z:UIDP(wLineEndY)
        sta     z:UIDP(wLineY)
        rtl
DrawLine_4bpp:  ldx     z:UIDP(wBitmapSavedX)
        stx     z:UIDP(wLineEndX)
        sty     z:UIDP(wLineEndY)
        lda     #$01
        sta     z:UIDP(wLineStepX)
        sta     z:UIDP(wLineStepY)
        lda     z:UIDP(wLineEndX)
        sec
        sbc     z:UIDP(wLineX)
        bcs     @Skip
        dec     z:UIDP(wLineStepX)
        dec     z:UIDP(wLineStepX)
        eor     #$FF
        inc     a
@Skip:  sta     z:UIDP(wLineDX)
        lda     z:UIDP(wLineEndY)
        sec
        sbc     z:UIDP(wLineY)
        bcs     @Skip2
        dec     z:UIDP(wLineStepY)
        dec     z:UIDP(wLineStepY)
        eor     #$FF
        inc     a
@Skip2:  sta     z:UIDP(wLineDY)
        cmp     z:UIDP(wLineDX)
        bcc     @Skip7
        lda     z:UIDP(wLineDY)
        lsr     a
        sta     z:UIDP(wLineError)
@Loop:  lda     z:UIDP(wLineStepY)
        bpl     @Skip3
        jsl     PenUp_4bpp
        dec     z:UIDP(wLineY)
        bra     @Skip4
@Skip3:  jsl     PenDown_4bpp
        inc     z:UIDP(wLineY)
@Skip4:  lda     z:UIDP(wLineError)
        sec
        sbc     z:UIDP(wLineDX)
        sta     z:UIDP(wLineError)
        bcs     @Skip6
        adc     z:UIDP(wLineDY)
        sta     z:UIDP(wLineError)
        lda     z:UIDP(wLineStepX)
        bpl     @Skip5
        jsl     PenLeft_4bpp
        bra     @Skip6
@Skip5:  jsl     PenRight_4bpp
@Skip6:  jsl     PlotPixel_4bppAtPen
        lda     z:UIDP(wLineY)
        cmp     z:UIDP(wLineEndY)
        bne     @Loop
        lda     z:UIDP(wLineEndX)
        sta     z:UIDP(wLineX)
        rtl
@Skip7:  lda     z:UIDP(wLineDX)
        lsr     a
        sta     z:UIDP(wLineError)
@Loop2:  lda     z:UIDP(wLineStepX)
        bpl     @Skip8
        jsl     PenLeft_4bpp
        dec     z:UIDP(wLineX)
        bra     @Skip9
@Skip8:  jsl     PenRight_4bpp
        inc     z:UIDP(wLineX)
@Skip9:  lda     z:UIDP(wLineError)
        sec
        sbc     z:UIDP(wLineDY)
        sta     z:UIDP(wLineError)
        bcs     @Skip11
        adc     z:UIDP(wLineDX)
        sta     z:UIDP(wLineError)
        lda     z:UIDP(wLineStepY)
        bpl     @Skip10
        jsl     PenUp_4bpp
        bra     @Skip11
@Skip10:  jsl     PenDown_4bpp
@Skip11:  jsl     PlotPixel_4bppAtPen
        lda     z:UIDP(wLineX)
        cmp     z:UIDP(wLineEndX)
        bne     @Loop2
        lda     z:UIDP(wLineEndY)
        sta     z:UIDP(wLineY)
        rtl
DrawLine_8bpp:  ldx     z:UIDP(wBitmapSavedX)
        stx     z:UIDP(wLineEndX)
        sty     z:UIDP(wLineEndY)
        lda     #$01
        sta     z:UIDP(wLineStepX)
        sta     z:UIDP(wLineStepY)
        lda     z:UIDP(wLineEndX)
        sec
        sbc     z:UIDP(wLineX)
        bcs     @Skip
        dec     z:UIDP(wLineStepX)
        dec     z:UIDP(wLineStepX)
        eor     #$FF
        inc     a
@Skip:  sta     z:UIDP(wLineDX)
        lda     z:UIDP(wLineEndY)
        sec
        sbc     z:UIDP(wLineY)
        bcs     @Skip2
        dec     z:UIDP(wLineStepY)
        dec     z:UIDP(wLineStepY)
        eor     #$FF
        inc     a
@Skip2:  sta     z:UIDP(wLineDY)
        cmp     z:UIDP(wLineDX)
        bcc     @Skip7
        lda     z:UIDP(wLineDY)
        lsr     a
        sta     z:UIDP(wLineError)
@Loop:  lda     z:UIDP(wLineStepY)
        bpl     @Skip3
        jsl     PenUp_8bpp
        dec     z:UIDP(wLineY)
        bra     @Skip4
@Skip3:  jsl     PenDown_8bpp
        inc     z:UIDP(wLineY)
@Skip4:  lda     z:UIDP(wLineError)
        sec
        sbc     z:UIDP(wLineDX)
        sta     z:UIDP(wLineError)
        bcs     @Skip6
        adc     z:UIDP(wLineDY)
        sta     z:UIDP(wLineError)
        lda     z:UIDP(wLineStepX)
        bpl     @Skip5
        jsl     PenLeft_8bpp
        bra     @Skip6
@Skip5:  jsl     PenRight_8bpp
@Skip6:  jsl     PlotPixel_8bppAtPen
        lda     z:UIDP(wLineY)
        cmp     z:UIDP(wLineEndY)
        bne     @Loop
        lda     z:UIDP(wLineEndX)
        sta     z:UIDP(wLineX)
        rtl
@Skip7:  lda     z:UIDP(wLineDX)
        lsr     a
        sta     z:UIDP(wLineError)
@Loop2:  lda     z:UIDP(wLineStepX)
        bpl     @Skip8
        jsl     PenLeft_8bpp
        dec     z:UIDP(wLineX)
        bra     @Skip9
@Skip8:  jsl     PenRight_8bpp
        inc     z:UIDP(wLineX)
@Skip9:  lda     z:UIDP(wLineError)
        sec
        sbc     z:UIDP(wLineDY)
        sta     z:UIDP(wLineError)
        bcs     @Skip11
        adc     z:UIDP(wLineDX)
        sta     z:UIDP(wLineError)
        lda     z:UIDP(wLineStepY)
        bpl     @Skip10
        jsl     PenUp_8bpp
        bra     @Skip11
@Skip10:  jsl     PenDown_8bpp
@Skip11:  jsl     PlotPixel_8bppAtPen
        lda     z:UIDP(wLineX)
        cmp     z:UIDP(wLineEndX)
        bne     @Loop2
        lda     z:UIDP(wLineEndY)
        sta     z:UIDP(wLineY)
        rtl
; Horizontal span from x = A to x = X (either order, inclusive) on row Y in the pen colour; whole middle
; bytes are stored directly. Moves the pen. Same for _4bpp and _8bpp.
DrawHLine_2bpp:  sta     z:UIDP(wLineStepX)
        stx     z:UIDP(wLineDX)
        cmp     z:UIDP(wLineDX)
        bne     @Skip
        jmp     PlotPixel_2bppXY

; ----------------------------------------------------------------------------
@Skip:  bcs     @Skip2
        sta     z:UIDP(wLineDX)
        stx     z:UIDP(wLineStepX)
@Skip2:  ldx     z:UIDP(wLineDX)
        jsl     BitmapPixelAddr_2bppXY
        lda     #$00
        xba
        lda     z:UIDP(wLineDX)
        lsr     a
        lsr     a
        lsr     a
        sta     z:UIDP(wHLineFirstByte)
        lda     z:UIDP(wLineDX)
        and     #$07
        sta     z:UIDP(wHLineLeftBit)
        tax
        lda     f:LeftFillMaskTable,x
        sta     z:UIDP(wHLineLeftMask)
        sta     z:UIDP(wHLineLeftMask+1)
        lda     z:UIDP(wLineStepX)
        lsr     a
        lsr     a
        lsr     a
        sta     z:UIDP(wHLineLastByte)
        lda     z:UIDP(wLineStepX)
        and     #$07
        sta     z:UIDP(wHLineRightBit)
        tax
        lda     f:RightFillMaskTable,x
        sta     z:UIDP(wHLineRightMask)
        sta     z:UIDP(wHLineRightMask+1)
        lda     z:UIDP(wHLineFirstByte)
        cmp     z:UIDP(wHLineLastByte)
        rep     #$20
        .a16
        bne     @Skip3
        lda     z:UIDP(wHLineLeftMask)
        ora     z:UIDP(wHLineRightMask)
        sta     z:UIDP(wPenMask)
        jmp     PlotPixel_2bppMerge

; ----------------------------------------------------------------------------
@Skip3:  lda     z:UIDP(wHLineLeftMask)
        sta     z:UIDP(wPenMask)
        jsl     PlotPixel_2bppMerge
        .a8
        rep     #$20
        .a16
        ldx     z:UIDP(wPenAddr)
        bra     @Skip4
@Loop:  lda     z:UIDP(wPenPlanes)
        sta     a:$00,x ; offset from the pixel address in X
@Skip4:  txa
        clc
        adc     #$0010
        tax
        sep     #$20
        .a8
        lda     z:UIDP(wHLineFirstByte)
        inc     a
        sta     z:UIDP(wHLineFirstByte)
        cmp     z:UIDP(wHLineLastByte)
        rep     #$20
        .a16
        bne     @Loop
        stx     z:UIDP(wPenAddr)
        lda     z:UIDP(wHLineRightMask)
        sta     z:UIDP(wPenMask)
        jmp     PlotPixel_2bppMerge

; ----------------------------------------------------------------------------
DrawHLine_4bpp:  .a8
        sta     z:UIDP(wLineStepX)
        stx     z:UIDP(wLineDX)
        cmp     z:UIDP(wLineDX)
        bne     @Skip
        jmp     PlotPixel_4bppXY

; ----------------------------------------------------------------------------
@Skip:  bcs     @Skip2
        sta     z:UIDP(wLineDX)
        stx     z:UIDP(wLineStepX)
@Skip2:  ldx     z:UIDP(wLineDX)
        jsl     BitmapPixelAddr_4bppXY
        lda     #$00
        xba
        lda     z:UIDP(wLineDX)
        lsr     a
        lsr     a
        lsr     a
        sta     z:UIDP(wHLineFirstByte)
        lda     z:UIDP(wLineDX)
        and     #$07
        sta     z:UIDP(wHLineLeftBit)
        tax
        lda     f:LeftFillMaskTable,x
        sta     z:UIDP(wHLineLeftMask)
        sta     z:UIDP(wHLineLeftMask+1)
        lda     z:UIDP(wLineStepX)
        lsr     a
        lsr     a
        lsr     a
        sta     z:UIDP(wHLineLastByte)
        lda     z:UIDP(wLineStepX)
        and     #$07
        sta     z:UIDP(wHLineRightBit)
        tax
        lda     f:RightFillMaskTable,x
        sta     z:UIDP(wHLineRightMask)
        sta     z:UIDP(wHLineRightMask+1)
        lda     z:UIDP(wHLineFirstByte)
        cmp     z:UIDP(wHLineLastByte)
        rep     #$20
        .a16
        bne     @Skip3
        lda     z:UIDP(wHLineLeftMask)
        ora     z:UIDP(wHLineRightMask)
        sta     z:UIDP(wPenMask)
        jmp     PlotPixel_4bppMerge

; ----------------------------------------------------------------------------
@Skip3:  lda     z:UIDP(wHLineLeftMask)
        sta     z:UIDP(wPenMask)
        jsl     PlotPixel_4bppMerge
        rep     #$20
        ldx     z:UIDP(wPenAddr)
        bra     @Skip4
@Loop:  lda     z:UIDP(wPenPlanes)
        sta     a:$00,x ; offset from the pixel address in X
        lda     z:UIDP(wPenPlanes+2)
        sta     a:$10,x ; offset from the pixel address in X
@Skip4:  txa
        clc
        adc     #$0020
        tax
        sep     #$20
        .a8
        lda     z:UIDP(wHLineFirstByte)
        inc     a
        sta     z:UIDP(wHLineFirstByte)
        cmp     z:UIDP(wHLineLastByte)
        rep     #$20
        .a16
        bne     @Loop
        stx     z:UIDP(wPenAddr)
        lda     z:UIDP(wHLineRightMask)
        sta     z:UIDP(wPenMask)
        jmp     PlotPixel_4bppMerge

; ----------------------------------------------------------------------------
DrawHLine_8bpp:  .a8
        sta     z:UIDP(wLineStepX)
        stx     z:UIDP(wLineDX)
        cmp     z:UIDP(wLineDX)
        bne     @Skip
        jmp     PlotPixel_8bppXY

; ----------------------------------------------------------------------------
@Skip:  bcs     @Skip2
        sta     z:UIDP(wLineDX)
        stx     z:UIDP(wLineStepX)
@Skip2:  ldx     z:UIDP(wLineDX)
        jsl     BitmapPixelAddr_8bppXY
        lda     #$00
        xba
        lda     z:UIDP(wLineDX)
        lsr     a
        lsr     a
        lsr     a
        sta     z:UIDP(wHLineFirstByte)
        lda     z:UIDP(wLineDX)
        and     #$07
        sta     z:UIDP(wHLineLeftBit)
        tax
        lda     f:LeftFillMaskTable,x
        sta     z:UIDP(wHLineLeftMask)
        sta     z:UIDP(wHLineLeftMask+1)
        lda     z:UIDP(wLineStepX)
        lsr     a
        lsr     a
        lsr     a
        sta     z:UIDP(wHLineLastByte)
        lda     z:UIDP(wLineStepX)
        and     #$07
        sta     z:UIDP(wHLineRightBit)
        tax
        lda     f:RightFillMaskTable,x
        sta     z:UIDP(wHLineRightMask)
        sta     z:UIDP(wHLineRightMask+1)
        lda     z:UIDP(wHLineFirstByte)
        cmp     z:UIDP(wHLineLastByte)
        rep     #$20
        .a16
        bne     @Skip3
        lda     z:UIDP(wHLineLeftMask)
        ora     z:UIDP(wHLineRightMask)
        sta     z:UIDP(wPenMask)
        jmp     PlotPixel_8bppMerge

; ----------------------------------------------------------------------------
@Skip3:  lda     z:UIDP(wHLineLeftMask)
        sta     z:UIDP(wPenMask)
        jsl     PlotPixel_8bppMerge
        rep     #$20
        ldx     z:UIDP(wPenAddr)
        bra     @Skip4
@Loop:  lda     z:UIDP(wPenPlanes)
        sta     a:$00,x ; offset from the pixel address in X
        lda     z:UIDP(wPenPlanes+2)
        sta     a:$10,x ; offset from the pixel address in X
        lda     z:UIDP(wPenPlanes+4)
        sta     a:$20,x ; offset from the pixel address in X
        lda     z:UIDP(wPenPlanes+6)
        sta     a:$30,x ; offset from the pixel address in X
@Skip4:  txa
        clc
        adc     #$0040
        tax
        sep     #$20
        .a8
        lda     z:UIDP(wHLineFirstByte)
        inc     a
        sta     z:UIDP(wHLineFirstByte)
        cmp     z:UIDP(wHLineLastByte)
        rep     #$20
        .a16
        bne     @Loop
        stx     z:UIDP(wPenAddr)
        lda     z:UIDP(wHLineRightMask)
        sta     z:UIDP(wPenMask)
        jmp     PlotPixel_8bppMerge

; ----------------------------------------------------------------------------
; Unreferenced code ($04:97BD-$04:98E7), kept as bytes: vertical line per mode (A = y0, Y = y1, X = x)
; at $97BD/$97EB/$9819, a mode dispatcher at $9847, and a rectangle outline per mode at $9859/$988A/
; $98BB (two DrawHLine_* and two of the vertical lines, from wLineX/Y to X/Y).
        .byte   $85
        .byte   $F3
        .byte   $84
        .byte   $F1
        .byte   $C5
        .byte   $F1
        .byte   $D0
        .byte   $03
        .byte   $4C
        .byte   $4B
        .byte   $92
        .byte   $B0
        .byte   $04
        .byte   $85
        .byte   $F1
        .byte   $84
        .byte   $F3
        .byte   $A4
        .byte   $F1
        .byte   $22
        .byte   $65
        .byte   $91
        .byte   $04
        .byte   $38
        .byte   $A5
        .byte   $F3
        .byte   $E5
        .byte   $F1
        .byte   $1A
        .byte   $85
        .byte   $F1
        .byte   $80
        .byte   $04
        .byte   $22
        .byte   $62
        .byte   $93
        .byte   $04
        .byte   $22
        .byte   $4F
        .byte   $92
        .byte   $04
        .byte   $C6
        .byte   $F1
        .byte   $D0
        .byte   $F4
        .byte   $6B
        .byte   $85
        .byte   $F3
        .byte   $84
        .byte   $F1
        .byte   $C5
        .byte   $F1
        .byte   $D0
        .byte   $03
        .byte   $4C
        .byte   $64
        .byte   $92
        .byte   $B0
        .byte   $04
        .byte   $85
        .byte   $F1
        .byte   $84
        .byte   $F3
        .byte   $A4
        .byte   $F1
        .byte   $22
        .byte   $81
        .byte   $91
        .byte   $04
        .byte   $38
        .byte   $A5
        .byte   $F3
        .byte   $E5
        .byte   $F1
        .byte   $1A
        .byte   $85
        .byte   $F1
        .byte   $80
        .byte   $04
        .byte   $22
        .byte   $79
        .byte   $93
        .byte   $04
        .byte   $22
        .byte   $68
        .byte   $92
        .byte   $04
        .byte   $C6
        .byte   $F1
        .byte   $D0
        .byte   $F4
        .byte   $6B
        .byte   $85
        .byte   $F3
        .byte   $84
        .byte   $F1
        .byte   $C5
        .byte   $F1
        .byte   $D0
        .byte   $03
        .byte   $4C
        .byte   $35
        .byte   $92
        .byte   $B0
        .byte   $04
        .byte   $85
        .byte   $F1
        .byte   $84
        .byte   $F3
        .byte   $A4
        .byte   $F1
        .byte   $22
        .byte   $A0
        .byte   $91
        .byte   $04
        .byte   $38
        .byte   $A5
        .byte   $F3
        .byte   $E5
        .byte   $F1
        .byte   $1A
        .byte   $85
        .byte   $F1
        .byte   $80
        .byte   $04
        .byte   $22
        .byte   $90
        .byte   $93
        .byte   $04
        .byte   $22
        .byte   $8D
        .byte   $92
        .byte   $04
        .byte   $C6
        .byte   $F1
        .byte   $D0
        .byte   $F4
        .byte   $6B
        .byte   $86
        .byte   $FD
        .byte   $A9
        .byte   $00
        .byte   $EB
        .byte   $A5
        .byte   $98
        .byte   $0A
        .byte   $AA
        .byte   $7C
        .byte   $53
        .byte   $98
        .byte   $59
        .byte   $98
        .byte   $8A
        .byte   $98
        .byte   $BB
        .byte   $98
        .byte   $A6
        .byte   $FD
        .byte   $86
        .byte   $E0
        .byte   $84
        .byte   $E2
        .byte   $A6
        .byte   $D8
        .byte   $A4
        .byte   $DA
        .byte   $A5
        .byte   $E0
        .byte   $86
        .byte   $DC
        .byte   $84
        .byte   $DE
        .byte   $22
        .byte   $17
        .byte   $96
        .byte   $04
        .byte   $A6
        .byte   $DC
        .byte   $A4
        .byte   $E2
        .byte   $A5
        .byte   $E0
        .byte   $22
        .byte   $17
        .byte   $96
        .byte   $04
        .byte   $A6
        .byte   $DC
        .byte   $A4
        .byte   $DE
        .byte   $A5
        .byte   $E2
        .byte   $22
        .byte   $BD
        .byte   $97
        .byte   $04
        .byte   $A6
        .byte   $E0
        .byte   $A4
        .byte   $DE
        .byte   $A5
        .byte   $E2
        .byte   $4C
        .byte   $BD
        .byte   $97
        .byte   $A6
        .byte   $FD
        .byte   $86
        .byte   $E0
        .byte   $84
        .byte   $E2
        .byte   $A6
        .byte   $D8
        .byte   $A4
        .byte   $DA
        .byte   $A5
        .byte   $E0
        .byte   $86
        .byte   $DC
        .byte   $84
        .byte   $DE
        .byte   $22
        .byte   $9D
        .byte   $96
        .byte   $04
        .byte   $A6
        .byte   $DC
        .byte   $A4
        .byte   $E2
        .byte   $A5
        .byte   $E0
        .byte   $22
        .byte   $9D
        .byte   $96
        .byte   $04
        .byte   $A6
        .byte   $DC
        .byte   $A4
        .byte   $DE
        .byte   $A5
        .byte   $E2
        .byte   $22
        .byte   $EB
        .byte   $97
        .byte   $04
        .byte   $A6
        .byte   $E0
        .byte   $A4
        .byte   $DE
        .byte   $A5
        .byte   $E2
        .byte   $4C
        .byte   $EB
        .byte   $97
        .byte   $A6
        .byte   $FD
        .byte   $A6
        .byte   $D8
        .byte   $A4
        .byte   $DA
        .byte   $A5
        .byte   $E0
        .byte   $86
        .byte   $DC
        .byte   $84
        .byte   $DE
        .byte   $22
        .byte   $28
        .byte   $97
        .byte   $04
        .byte   $A6
        .byte   $DC
        .byte   $A4
        .byte   $E2
        .byte   $A5
        .byte   $E0
        .byte   $22
        .byte   $28
        .byte   $97
        .byte   $04
        .byte   $A6
        .byte   $DC
        .byte   $A4
        .byte   $DE
        .byte   $A5
        .byte   $E2
        .byte   $22
        .byte   $19
        .byte   $98
        .byte   $04
        .byte   $A6
        .byte   $E0
        .byte   $A4
        .byte   $DE
        .byte   $A5
        .byte   $E2
        .byte   $4C
        .byte   $19
        .byte   $98
        .a8
; Fill the rectangle from the pen (wLineX, wLineY; set by BitmapPixelAddr) to (X, Y), rows inclusive,
; with DrawHLine_* in the pen colour. Y must be >= wLineY (the row loop only counts up). Modes 0-2 only.
FillRect:
        stx     z:UIDP(wBitmapSavedX)
        lda     #$00
        xba
        lda     z:UIDP(wBitmapMode)
        asl     a
        tax
        jmp     (FillRectTable,x)
; indexed by wBitmapMode (modes 0-2)
FillRectTable:  .addr   FillRect_2bpp
        .addr   FillRect_4bpp
        .addr   FillRect_8bpp
; ----------------------------------------------------------------------------
FillRect_2bpp:  ldx     z:UIDP(wBitmapSavedX)
        stx     z:UIDP(wLineEndX)
        sty     z:UIDP(wLineEndY)
        stz     z:UIDP(wLineY+1)
        stz     z:UIDP(wLineEndY+1)
        ldx     z:UIDP(wLineX)
        lda     z:UIDP(wLineEndX)
        ldy     z:UIDP(wLineY)
        bra     @Skip
@Loop:  iny
        sty     z:UIDP(wLineY)
@Skip:  pha
        phx
        jsl     DrawHLine_2bpp
        plx
        pla
        ldy     z:UIDP(wLineY)
        cpy     z:UIDP(wLineEndY)
        bne     @Loop
        rtl
FillRect_4bpp:  ldx     z:UIDP(wBitmapSavedX)
        stx     z:UIDP(wLineEndX)
        sty     z:UIDP(wLineEndY)
        stz     z:UIDP(wLineY+1)
        stz     z:UIDP(wLineEndY+1)
        ldx     z:UIDP(wLineX)
        lda     z:UIDP(wLineEndX)
        ldy     z:UIDP(wLineY)
        bra     @Skip
@Loop:  iny
        sty     z:UIDP(wLineY)
@Skip:  pha
        phx
        jsl     DrawHLine_4bpp
        plx
        pla
        ldy     z:UIDP(wLineY)
        cpy     z:UIDP(wLineEndY)
        bne     @Loop
        rtl
FillRect_8bpp:  ldx     z:UIDP(wBitmapSavedX)
        stx     z:UIDP(wLineEndX)
        sty     z:UIDP(wLineEndY)
        stz     z:UIDP(wLineY+1)
        stz     z:UIDP(wLineEndY+1)
        ldx     z:UIDP(wLineX)
        lda     z:UIDP(wLineEndX)
        ldy     z:UIDP(wLineY)
        bra     @Skip
@Loop:  iny
        sty     z:UIDP(wLineY)
@Skip:  pha
        phx
        jsl     DrawHLine_8bpp
        plx
        pla
        ldy     z:UIDP(wLineY)
        cpy     z:UIDP(wLineEndY)
        bne     @Loop
        rtl
