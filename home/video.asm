; Fades, frame waits, joypad reading, DMA helpers and the LZ decompressor (Decompress).

; ----------------------------------------------------------------------------
; Brightness 0 -> 15 (INIDISP), 2 frames a step (32 frames). Uses wLoopCounter.
FadeIn: stz     z:UIDP(wLoopCounter)
@Loop:  lda     z:UIDP(wLoopCounter)
        sta     INIDISP
        lda     #$02
        jsr     WaitFrames
        inc     z:UIDP(wLoopCounter)
        lda     z:UIDP(wLoopCounter)
        cmp     #$10
        bne     @Loop
        rts

; ----------------------------------------------------------------------------
; APU command $C4 (stop music), then FadeOut.
StopMusicAndFadeOut:  lda     #$C4
        sta     APUIO0
; Brightness 15 -> 0, 2 frames a step; ends with INIDISP 0 (not forced blank).
FadeOut:lda     #$0F
        sta     z:UIDP(wLoopCounter)
@Loop:  lda     z:UIDP(wLoopCounter)
        sta     INIDISP
        lda     #$02
        jsr     WaitFrames
        dec     z:UIDP(wLoopCounter)
        bpl     @Loop
        rts

; ----------------------------------------------------------------------------
; Brightness 0 -> 15 while the mosaic block size on all four BGs shrinks 15 -> 0.
FadeInMosaic:  lda     #$0F
        sta     z:UIDP(wLoopCounter)
@Loop:  lda     #$0F
        sec
        sbc     z:UIDP(wLoopCounter)
        sta     INIDISP
        jsr     SetMosaicFromFadeStep
        lda     #$02
        jsr     WaitFrames
        dec     z:UIDP(wLoopCounter)
        bpl     @Loop
        rts

; ----------------------------------------------------------------------------
; APU command $C4 (stop music), then FadeOutMosaic.
StopMusicAndFadeOutMosaic:  lda     #$C4
        sta     APUIO0
; Brightness 15 -> 0 while the mosaic size grows 0 -> 15.
FadeOutMosaic:  stz     z:UIDP(wLoopCounter)
@Loop:  lda     #$0F
        sec
        sbc     z:UIDP(wLoopCounter)
        sta     INIDISP
        jsr     SetMosaicFromFadeStep
        lda     #$02
        jsr     WaitFrames
        inc     z:UIDP(wLoopCounter)
        lda     z:UIDP(wLoopCounter)
        cmp     #$10
        bne     @Loop
        rts

; ----------------------------------------------------------------------------
; MOSAIC = wLoopCounter<<4 | $0F (size from the fade step, BG1-4 on).
SetMosaicFromFadeStep:  lda     z:UIDP(wLoopCounter)
        asl     a
        asl     a
        asl     a
        asl     a
        ora     #$0F
        sta     MOSAIC
        rts

; ----------------------------------------------------------------------------
; In: A (16-bit) = first tilemap word, X = VRAM word address. Writes A, A+1, ... until A reaches a
; $400 boundary (a 32x32 map whose tiles count up). Needs VMAIN = increment after high byte.
FillTilemapIncrementing:  rep     #$20
        .a16
        stx     VMADDL
@Loop:  sta     VMDATAL
        inc     a
        bit     #$03FF
        bne     @Loop
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; In: A (8-bit) = tile, X = VRAM address. Zero-extends A, then FillTilemapWord.
FillTilemapByte:  xba
        lda     #$00
        xba
; In: A (16-bit) = tilemap word, X = VRAM word address. Fills $400 words (one 32x32 map).
FillTilemapWord:  ldy     #$0400
        stx     VMADDL
        rep     #$20
@Loop:  .a16
        sta     VMDATAL
        dey
        bne     @Loop
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; Zero the $1000-byte wCloseUpBgMap buffer (64x32 words).
ClearCloseUpBgMap:  rep     #$20
        .a16
        ldx     #$0000
        lda     #$0000
@Loop:  sta     a:ABS16(wCloseUpBgMap),x
        inx
        inx
        cpx     #$1000
        bcc     @Loop
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; Zero the BG1-3 H/V scroll shadows and wSpriteScrollX/Y.
ResetScrollShadows:  ldy     #$0000
        sty     z:UIDP(wBG1HOfsShadow)
        sty     z:UIDP(wBG1VOfsShadow)
        sty     z:UIDP(wBG2HOfsShadow)
        sty     z:UIDP(wBG2VOfsShadow)
        sty     z:UIDP(wBG3HOfsShadow)
        sty     z:UIDP(wBG3VOfsShadow)
        sty     z:UIDP(wSpriteScrollX)
        sty     z:UIDP(wSpriteScrollY)
        rts

; ----------------------------------------------------------------------------
; wSpriteScrollX/Y = surface scroll (cells) * 16: the close-up uses 16x16 tiles, one per cell.
SetScrollFromSurfaceTiles:  lda     #$00
        xba
        lda     z:UIDP(wSurfaceScrollX)
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        sta     z:UIDP(wSpriteScrollX)
        sep     #$20
        .a8
        lda     #$00
        xba
        lda     z:UIDP(wSurfaceScrollY)
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        sta     z:UIDP(wSpriteScrollY)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; wSpriteScrollX/Y = black nest scroll (cells) * 16.
SetScrollFromBlackNestTiles:  lda     #$00
        xba
        lda     z:UIDP(wBlackNestScrollX)
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        sta     z:UIDP(wSpriteScrollX)
        sep     #$20
        .a8
        lda     #$00
        xba
        lda     z:UIDP(wBlackNestScrollY)
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        sta     z:UIDP(wSpriteScrollY)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; wSpriteScrollX/Y = red nest scroll (cells) * 16.
SetScrollFromRedNestTiles:  lda     #$00
        xba
        lda     z:UIDP(wRedNestScrollX)
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        sta     z:UIDP(wSpriteScrollX)
        sep     #$20
        .a8
        lda     #$00
        xba
        lda     z:UIDP(wRedNestScrollY)
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        sta     z:UIDP(wSpriteScrollY)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; Clamp wSurfaceScrollX to 0..$70 and wSurfaceScrollY to 0..$34 (128x64 map, 16x12 window).
; Negative (bit 7) counts as below 0.
ClampSurfaceTileScroll:  lda     z:UIDP(wSurfaceScrollX)
        bpl     @xNotNegative
        stz     z:UIDP(wSurfaceScrollX)
        bra     @clampY
@xNotNegative:  lda     #$70
        cmp     z:UIDP(wSurfaceScrollX)
        bcs     @clampY
        sta     z:UIDP(wSurfaceScrollX)
@clampY:  lda     z:UIDP(wSurfaceScrollY)
        bpl     @yNotNegative
        stz     z:UIDP(wSurfaceScrollY)
        rts

; ----------------------------------------------------------------------------
@yNotNegative:  lda     #$34
        cmp     z:UIDP(wSurfaceScrollY)
        bcc     @clampYMax
        rts

; ----------------------------------------------------------------------------
@clampYMax:  sta     z:UIDP(wSurfaceScrollY)
        rts

; ----------------------------------------------------------------------------
; Clamp wBlackNestScrollX to 0..$30 and Y to 0..$34 (64x64 nest).
ClampBlackNestTileScroll:  lda     z:UIDP(wBlackNestScrollX)
        bpl     @xNotNegative
        stz     z:UIDP(wBlackNestScrollX)
        bra     @clampY
@xNotNegative:  lda     #$30
        cmp     z:UIDP(wBlackNestScrollX)
        bcs     @clampY
        sta     z:UIDP(wBlackNestScrollX)
@clampY:  lda     z:UIDP(wBlackNestScrollY)
        bpl     @yNotNegative
        stz     z:UIDP(wBlackNestScrollY)
        rts

; ----------------------------------------------------------------------------
@yNotNegative:  lda     #$34
        cmp     z:UIDP(wBlackNestScrollY)
        bcc     @clampYMax
        rts

; ----------------------------------------------------------------------------
@clampYMax:  sta     z:UIDP(wBlackNestScrollY)
        rts

; ----------------------------------------------------------------------------
; Clamp wRedNestScrollX to 0..$30 and Y to 0..$34 (64x64 nest).
ClampRedNestTileScroll:  lda     z:UIDP(wRedNestScrollX)
        bpl     @xNotNegative
        stz     z:UIDP(wRedNestScrollX)
        bra     @clampY
@xNotNegative:  lda     #$30
        cmp     z:UIDP(wRedNestScrollX)
        bcs     @clampY
        sta     z:UIDP(wRedNestScrollX)
@clampY:  lda     z:UIDP(wRedNestScrollY)
        bpl     @yNotNegative
        stz     z:UIDP(wRedNestScrollY)
        rts

; ----------------------------------------------------------------------------
@yNotNegative:  lda     #$34
        cmp     z:UIDP(wRedNestScrollY)
        bcc     @clampYMax
        rts

; ----------------------------------------------------------------------------
@clampYMax:  sta     z:UIDP(wRedNestScrollY)
        rts

; ----------------------------------------------------------------------------
; Wait for the NMI (wFrameCounter changes), then read the pads, the mouse and the dpad-as-mouse
; keys. Preserves X and Y.
WaitFrame:
        lda     z:UIDP(wFrameCounter)
@Loop:  cmp     z:UIDP(wFrameCounter)
        beq     @Loop
        phx
        phy
        jsr     ReadJoypads
        jsr     ReadMousePorts
        jsr     ReadJoypadMenuKeys
        ply
        plx
        rts

; ----------------------------------------------------------------------------
; Wait until A or B is newly pressed on either pad (bit 7 of wJoyPressed / +1), or any mouse
; button when a mouse is connected.
WaitAOrB:  jsr     WaitFrame
        lda     a:ABS16(wMouseConnected)
        bne     @mouse
        lda     z:UIDP(wJoyPressed)
        ora     z:UIDP(wJoyPressed+1)
        and     #$80
        beq     WaitAOrB
        bra     @done
@mouse:  lda     a:ABS16(wMouseButtonsPressed)
        beq     WaitAOrB
@done:  rts

; ----------------------------------------------------------------------------
; Wait until the NMI has finished the queued VRAM job (wNmiVramJob = 0).
WaitNmiVramJobDone:  jsr     WaitFrame
        lda     z:UIDP(wNmiVramJob)
        bne     WaitNmiVramJobDone
        rts

; ----------------------------------------------------------------------------
; Wait until the actor list is empty (wActorsEnd back at its base $0600). Used by the credits.
WaitActorsGone:  jsr     WaitFrame
        ldy     z:UIDP(wActorsEnd)
        cpy     #$0600
        bne     WaitActorsGone
        rts

; ----------------------------------------------------------------------------
; Wait until no pad button (B/Y/A/X... bit 7 of either JOY1 byte (?)) or mouse button is held,
; then clear wMenuSelection and +1 to $FF.
WaitButtonsReleased:  jsr     WaitFrame
        lda     a:ABS16(wMouseConnected)
        bne     @mouseHeld
        lda     JOY1L
        ora     JOY1H
        ; only bit 7 of JOY1L|JOY1H is tested (B or A)
        bmi     WaitButtonsReleased
        bra     @resetSelection
@mouseHeld:  lda     a:ABS16(wMouseButtonsHeld)
        bne     WaitButtonsReleased
@resetSelection:  lda     #$FF
        sta     z:UIDP(wMenuSelection)
        sta     z:UIDP(wMenuSelection+1)
        rts

; ----------------------------------------------------------------------------
; Pad only: turn the dpad into mouse deltas, wMouseDeltaX/Y = sign bit | wDpadCursorSpeed
; (DpadScrollXTable/YTable give the direction), so the cursor code handles both alike.
ReadJoypadMenuKeys:
        lda     a:ABS16(wMouseConnected)
        beq     @noMouse
        rts

; ----------------------------------------------------------------------------
@noMouse:  lda     #$00
        xba
        lda     JOY1H
        and     #$0F
        tax
        lda     DpadScrollXTable,x
        beq     @setScrollX
        and     #$80
        ora     z:UIDP(wDpadCursorSpeed)
@setScrollX:  sta     a:ABS16(wMouseDeltaX)
        lda     DpadScrollYTable,x
        beq     @setScrollY
        and     #$80
        ora     z:UIDP(wDpadCursorSpeed)
@setScrollY:  sta     a:ABS16(wMouseDeltaY)
        rts

; ----------------------------------------------------------------------------
; Wait up to 10 s (wClockSeconds) or until A/B (pad) or a mouse button is pressed.
; Output: carry set if a button ended it. Clears wMenuSelection(+1) to $FF; it is used as the
; deadline meanwhile. Resets wClockFrames.
WaitTenSecondsOrButton:  stz     z:UIDP(wClockFrames)
        lda     z:UIDP(wClockSeconds)
        clc
        adc     #$0A
        cmp     #$3C
        bcc     @noWrap
        sec
        sbc     #$3C
@noWrap:  sta     z:UIDP(wMenuSelection)
@Loop:  jsr     WaitFrame
        lda     a:ABS16(wMouseConnected)
        bne     @checkMouse
        lda     z:UIDP(wJoyPressed)
        ora     z:UIDP(wJoyPressed+1)
        bmi     @pressed
        bra     @checkTimeout
@checkMouse:  lda     a:ABS16(wMouseButtonsPressed)
        and     #$03
        bne     @pressed
@checkTimeout:  lda     z:UIDP(wClockSeconds)
        cmp     z:UIDP(wMenuSelection)
        bne     @Loop
        lda     #$FF
        sta     z:UIDP(wMenuSelection)
        sta     z:UIDP(wMenuSelection+1)
        clc
        rts

; ----------------------------------------------------------------------------
@pressed:  lda     #$FF
        sta     z:UIDP(wMenuSelection)
        sta     z:UIDP(wMenuSelection+1)
        sec
        rts

; ----------------------------------------------------------------------------
; In: A = frame count. WaitFrame A times.
WaitFrames:
        pha
        jsr     WaitFrame
        pla
        dec     a
        bne     WaitFrames
        rts

; ----------------------------------------------------------------------------
; NMI: copy the BG1-3 H/V scroll shadows to the PPU (each register written low then high).
NmiWriteScroll:
        lda     z:UIDP(wBG1HOfsShadow)
        sta     BG1HOFS
        lda     z:UIDP(wBG1HOfsShadow+1)
        sta     BG1HOFS
        lda     z:UIDP(wBG1VOfsShadow)
        sta     BG1VOFS
        lda     z:UIDP(wBG1VOfsShadow+1)
        sta     BG1VOFS
        lda     z:UIDP(wBG2HOfsShadow)
        sta     BG2HOFS
        lda     z:UIDP(wBG2HOfsShadow+1)
        sta     BG2HOFS
        lda     z:UIDP(wBG2VOfsShadow)
        sta     BG2VOFS
        lda     z:UIDP(wBG2VOfsShadow+1)
        sta     BG2VOFS
        lda     z:UIDP(wBG3HOfsShadow)
        sta     BG3HOFS
        lda     z:UIDP(wBG3HOfsShadow+1)
        sta     BG3HOFS
        lda     z:UIDP(wBG3VOfsShadow)
        sta     BG3VOFS
        lda     z:UIDP(wBG3VOfsShadow+1)
        sta     BG3VOFS
        rts

; ----------------------------------------------------------------------------
; wJoyPressed = newly pressed buttons (held now, not last frame) for pads 1 and 2;
; wJoyHeldPrev = held now. Needs auto-joypad read on.
ReadJoypads:
        rep     #$20
        .a16
        ldx     #$0000
@Loop:  lda     z:UIDP(wJoyHeldPrev),x
        eor     #$FFFF
        and     JOY1L,x
        sta     z:UIDP(wJoyPressed),x
        lda     JOY1L,x
        sta     z:UIDP(wJoyHeldPrev),x
        inx
        inx
        cpx     #$0004
        bne     @Loop
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; Put all 128 OAM entries at Y=$E0 (off screen) and set every high-table pair to $55 (X bit 8 set,
; small size). wOamCursor=$10 and wOamShadowCursor=$110 (the first 4 sprites stay reserved (?)).
HideAllSprites:  rep     #$20
        .a16
        ldx     #$0000
        lda     #$E080
@Loop:  sta     a:ABS16(wOamBuffer),x
        inx
        inx
        inx
        inx
        cpx     #$0200
        bne     @Loop
        lda     #$5555
@highTableLoop:  sta     a:ABS16(wOamBuffer),x
        inx
        inx
        cpx     #$0220
        bne     @highTableLoop
        lda     #$0010
        sta     z:UIDP(wOamCursor)
        lda     #$0110
        sta     z:UIDP(wOamShadowCursor)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
        ; Unreferenced: tail of a single-colour queue push (CGADD in A, RGB in wScratch6F/70/71 -> BGR555).
        ldx     z:UIDP(wPaletteQueueLen)
        sta     a:ABS16(wPaletteQueue),x
        inx
        lsr     z:UIDP(wScratch6F)
        lsr     z:UIDP(wScratch6F)
        lsr     z:UIDP(wScratch6F)
        lda     z:UIDP(wScratch71)
        lsr     a
        lsr     a
        lsr     a
        sta     z:UIDP(wScratch65)
        lda     z:UIDP(wScratch70)
        and     #$F8
        asl     a
        rol     z:UIDP(wScratch65)
        asl     a
        rol     z:UIDP(wScratch65)
        ora     z:UIDP(wScratch6F)
        sta     a:ABS16(wPaletteQueue),x
        inx
        lda     z:UIDP(wScratch65)
        sta     a:ABS16(wPaletteQueue),x
        inx
        stx     z:UIDP(wPaletteQueueLen)
        rtl
; In: A:X = 24-bit source of 16 colours, Y = palette row 0-15. Queue (CGADD, lo, hi) triples in
; wPaletteQueue for FlushPaletteQueue. Changes wPaletteRowSrc, wPaletteQueueLen, wScratch6F/70.
QueuePaletteRow:
        stx     z:UIDP(wPaletteRowSrc)
        sta     z:UIDP(wPaletteRowSrc+2)
        ldx     z:UIDP(wPaletteQueueLen)
        tya
        asl     a
        asl     a
        asl     a
        asl     a
        sta     z:UIDP(wScratch70)
        lda     #$0F
        sta     z:UIDP(wScratch6F)
@Loop:  lda     z:UIDP(wScratch70)
        inc     z:UIDP(wScratch70)
        sta     a:ABS16(wPaletteQueue),x
        inx
        lda     [wPaletteRowSrc-$7E0100]
        inc     z:UIDP(wPaletteRowSrc)
        bne     @ptrNoCarry1
        inc     z:UIDP(wPaletteRowSrc+1)
@ptrNoCarry1:  sta     a:ABS16(wPaletteQueue),x
        inx
        lda     [wPaletteRowSrc-$7E0100]
        inc     z:UIDP(wPaletteRowSrc)
        bne     @ptrNoCarry2
        inc     z:UIDP(wPaletteRowSrc+1)
@ptrNoCarry2:  sta     a:ABS16(wPaletteQueue),x
        inx
        dec     z:UIDP(wScratch6F)
        bpl     @Loop
        stx     z:UIDP(wPaletteQueueLen)
        rtl
; NMI: write the queued (CGADD, lo, hi) triples in wPaletteQueue to CGRAM; empty the queue.
FlushPaletteQueue:  ldx     #$0000
@Loop:  cpx     z:UIDP(wPaletteQueueLen)
        bne     @writeEntry
        ldy     #$0000
        sty     z:UIDP(wPaletteQueueLen)
        rts

; ----------------------------------------------------------------------------
@writeEntry:  lda     a:ABS16(wPaletteQueue),x
        inx
        sta     CGADD
        lda     a:ABS16(wPaletteQueue),x
        inx
        sta     CGDATA
        lda     a:ABS16(wPaletteQueue),x
        inx
        sta     CGDATA
        bra     @Loop
; VMAIN = $80 (increment by 1 after the high byte).
SetVramIncAfterHigh:  lda     #$80
        sta     VMAIN
        rts

; ----------------------------------------------------------------------------
        ; Unreferenced: VMAIN = $81 (increment by 32)
        lda     #$81
        sta     VMAIN
        rts

; ----------------------------------------------------------------------------
; Busy-wait while HVBJOY bit 7 is clear, i.e. until vblank starts.
WaitVBlankFlag:
        lda     HVBJOY
        bpl     WaitVBlankFlag
        rts

; ----------------------------------------------------------------------------
; At the start of vblank, NMITIMEN = wNmitimenShadow (NMI and joypad auto-read back on).
EnableNmi:
        jsr     WaitVBlankFlag
        lda     z:UIDP(wNmitimenShadow)
        sta     NMITIMEN
        rts

; ----------------------------------------------------------------------------
; Wait a frame, then NMITIMEN = 0 (no NMI, no auto-read). Use around large VRAM uploads.
DisableNmi:
        jsr     WaitFrame
        stz     NMITIMEN
        rts

; ----------------------------------------------------------------------------
; Mode 7 rotation and scale. In: wPointX/Y = centre (M7X/M7Y), wMode7Angle = angle (256 steps),
; wPointBackupX/Y = X/Y scale. Sets M7A = cos*sx, M7B = sin*sx, M7C = -sin*sy, M7D = cos*sy.
Mode7_SetMatrix:  lda     z:UIDP(wPointX)
        sta     M7X
        lda     z:UIDP(wPointX+1)
        sta     M7X
        lda     z:UIDP(wPointY)
        sta     M7Y
        lda     z:UIDP(wPointY+1)
        sta     M7Y
        lda     z:UIDP(wMode7Angle)
        ldy     z:UIDP(wPointBackupX)
        jsl     f:Mode7_ScaledCos
        sta     M7A
        xba
        sta     M7A
        lda     z:UIDP(wMode7Angle)
        ldy     z:UIDP(wPointBackupX)
        jsl     f:Mode7_ScaledSin
        sta     M7B
        xba
        sta     M7B
        lda     z:UIDP(wMode7Angle)
        ldy     z:UIDP(wPointBackupY)
        jsl     f:Mode7_ScaledSin
        rep     #$20
        .a16
        eor     #$FFFF
        inc     a
        sep     #$20
        .a8
        sta     M7C
        xba
        sta     M7C
        lda     z:UIDP(wMode7Angle)
        ldy     z:UIDP(wPointBackupY)
        jsl     f:Mode7_ScaledCos
        sta     M7D
        xba
        sta     M7D
        rtl
; Mode 7 scale only: M7X/M7Y = wPointX/Y, M7A = wPointBackupX, M7D = wPointBackupY, M7B=M7C=0.
Mode7_SetScaleMatrix:
        lda     z:UIDP(wPointX)
        sta     M7X
        lda     z:UIDP(wPointX+1)
        sta     M7X
        lda     z:UIDP(wPointY)
        sta     M7Y
        lda     z:UIDP(wPointY+1)
        sta     M7Y
        lda     z:UIDP(wPointBackupX)
        sta     M7A
        lda     z:UIDP(wPointBackupX+1)
        sta     M7A
        stz     M7B
        stz     M7B
        stz     M7C
        stz     M7C
        lda     z:UIDP(wPointBackupY)
        sta     M7D
        lda     z:UIDP(wPointBackupY+1)
        sta     M7D
        rtl
; In: A = angle (256 steps), Y = scale. Output: A (16-bit) = cos(angle)*scale >> 16 (8.8 style).
Mode7_ScaledCos:  clc
        adc     #$40
; In: A = angle, Y = scale. Output: A (16-bit) = sin(angle)*scale >> 16, from QuarterSineTable.
; Changes wMulDiv*.
Mode7_ScaledSin:  phx
        sty     z:UIDP(wMulDivB)
        stz     z:UIDP(wMulDivRemainder+1)
        ; angle*2: carry = second half (negative); bit 7 = odd quadrant, so mirror the index
        asl     a
        bcc     @positive
        dec     z:UIDP(wMulDivRemainder+1)
@positive:  cmp     #$00
        bpl     @absDone
        eor     #$FF
        inc     a
@absDone:  xba
        lda     #$00
        xba
        tax
        rep     #$20
        .a16
        lda     QuarterSineTable,x
        sta     z:UIDP(wMulDivA)
        sep     #$20
        .a8
        jsr     Mul16x16To32
        lda     z:UIDP(wMulDivResult+3)
        xba
        lda     z:UIDP(wMulDivResult+2)
        ldy     z:UIDP(wMulDivRemainder)
        bpl     @resultPositive
        rep     #$20
        .a16
        eor     #$FFFF
        inc     a
        sep     #$20
@resultPositive:  .a8
        plx
        rtl
        ; Unreferenced: 8x8 multiply (A * B), result in A (16-bit)
        sta     z:UIDP(wMulDivA+1)
        xba
        sta     z:UIDP(wMulDivA+2)
        stz     z:UIDP(wMulDivA)
        ldy     #$0008
@Loop:  asl     z:UIDP(wMulDivA)
        rol     z:UIDP(wMulDivA+1)
        bcc     @noAdd
        lda     z:UIDP(wMulDivA+2)
        clc
        adc     z:UIDP(wMulDivA)
        sta     z:UIDP(wMulDivA)
        lda     z:UIDP(wMulDivA+1)
        adc     #$00
        sta     z:UIDP(wMulDivA+1)
@noAdd:  dey
        bne     @Loop
        lda     z:UIDP(wMulDivA+1)
        xba
        lda     z:UIDP(wMulDivA)
        rts

; ----------------------------------------------------------------------------
; In: A = byte. Output: A (16-bit) = its value in BCD; also in wMulDivResult. Clobbers wMulDivA,
; wMulDivRemainder. Adds the binary place values in decimal mode.
ByteToBcd:  sta     z:UIDP(wMulDivA)
        stz     z:UIDP(wMulDivResult)
        stz     z:UIDP(wMulDivResult+1)
        lda     #$01
        sta     z:UIDP(wMulDivRemainder)
        sed
@Loop:  lda     z:UIDP(wMulDivA)
        beq     @done
        lsr     z:UIDP(wMulDivA)
        bcc     @bitClear
        lda     z:UIDP(wMulDivRemainder)
        clc
        adc     z:UIDP(wMulDivResult)
        sta     z:UIDP(wMulDivResult)
        lda     z:UIDP(wMulDivResult+1)
        adc     #$00
        sta     z:UIDP(wMulDivResult+1)
@bitClear:  lda     z:UIDP(wMulDivRemainder)
        clc
        adc     z:UIDP(wMulDivRemainder)
        sta     z:UIDP(wMulDivRemainder)
        bra     @Loop
@done:  lda     z:UIDP(wMulDivResult+1)
        xba
        lda     z:UIDP(wMulDivResult)
        cld
        rts

; ----------------------------------------------------------------------------
; In: wMulDivA = word. Output: wMulDivResult..+3 = BCD (up to 5 digits).
WordToBcd:  rep     #$20
        .a16
        lda     #$0000
        sta     z:UIDP(wMulDivResult)
        sta     z:UIDP(wMulDivResult+2)
        lda     #$0001
        sta     z:UIDP(wMulDivRemainder)
        sed
@Loop:  lda     z:UIDP(wMulDivA)
        beq     @done
        lsr     z:UIDP(wMulDivA)
        bcc     @bitClear
        lda     z:UIDP(wMulDivRemainder)
        clc
        adc     z:UIDP(wMulDivResult)
        sta     z:UIDP(wMulDivResult)
        lda     z:UIDP(wMulDivResult+2)
        adc     #$0000
        sta     z:UIDP(wMulDivResult+2)
@bitClear:  lda     z:UIDP(wMulDivRemainder)
        clc
        adc     z:UIDP(wMulDivRemainder)
        sta     z:UIDP(wMulDivRemainder)
        bra     @Loop
@done:  cld
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; DMA 0: X bytes from $7E:2000 (wGfxBuffer1, where Decompress writes) to VRAM word address Y.
DmaToVram:
        stx     DASL0
        sty     VMADDL
        lda     #$01
        sta     DMAP0
        lda     #$18
        sta     BBAD0
        ldy     #$2000
        sty     A1TL0
        lda     #$7E
        sta     A1B0
        lda     #$01
        sta     MDMAEN
        rts

; ----------------------------------------------------------------------------
; Upload a full 512-byte palette: CGADD=0, then DmaPalette with X=$200.
DmaPalette512:
        stz     CGADD
        ldx     #$0200
; In: A = source bank, Y = source address, X = byte count. DMA 0 to CGDATA at the current CGADD.
DmaPalette:
        sta     A1B0
        sty     A1TL0
        lda     #$00
        sta     DMAP0
        lda     #$22
        sta     BBAD0
        stx     DASL0
        lda     #$01
        sta     MDMAEN
        rts

; ----------------------------------------------------------------------------
; Zero $7E:2000-$9FFF, then write a 16x16 tile-index grid (0-255, 32 words a row) at its start:
; a blank text canvas plus the tilemap that shows it. Used by the credits text pages.
ClearBuffer7E2000:
        phb
        lda     #$7E
        pha
        plb
        ldx     #$7FFF
        lda     #$00
@Loop:  sta     a:ABS16(wGfxBuffer1),x
        dex
        sta     a:ABS16(wGfxBuffer1),x
        dex
        bpl     @Loop
        inx
@rowLoop:  ldy     #$0010
@tileLoop:  sta     a:ABS16(wGfxBuffer1),x
        inx
        inx
        inc     a
        dey
        bne     @tileLoop
        cmp     #$00
        beq     @done
        pha
        rep     #$20
        .a16
        txa
        clc
        adc     #$00E0
        tax
        sep     #$20
        .a8
        pla
        bra     @rowLoop
@done:  plb
        rts

; ----------------------------------------------------------------------------
; Turn 16 KB of Mode 7 pixel data at $7E:2000 into interleaved VRAM words (pixel in the high byte),
; and fill the low bytes with a 128x128 tilemap that repeats a 16x16-tile picture 8x8 times.
ExpandMode7Buffer:  phb
        lda     #$7E
        pha
        plb
        ldy     #$3FFF
        ldx     #$7FFF
@Loop:  lda     a:ABS16(wGfxBuffer1),y
        dey
        sta     a:ABS16(wGfxBuffer1),x
        dex
        stz     a:ABS16(wGfxBuffer1),x
        dex
        bpl     @Loop
        ldx     #$0000
        stz     z:UIDP(wLoopCounter)
@outerLoop:  stz     z:UIDP(wScratch6D)
@highNibbleLoop:  lda     z:UIDP(wScratch6D)
        asl     a
        asl     a
        asl     a
        asl     a
        sta     z:UIDP(wScratch65)
        stz     z:UIDP(wScratch6E)
@repeatLoop:  stz     z:UIDP(wScratch6F)
@lowNibbleLoop:  lda     z:UIDP(wScratch6F)
        ora     z:UIDP(wScratch65)
        sta     a:ABS16(wGfxBuffer1),x
        inx
        inx
        inc     z:UIDP(wScratch6F)
        lda     z:UIDP(wScratch6F)
        cmp     #$10
        bne     @lowNibbleLoop
        inc     z:UIDP(wScratch6E)
        lda     z:UIDP(wScratch6E)
        cmp     #$08
        bne     @repeatLoop
        inc     z:UIDP(wScratch6D)
        lda     z:UIDP(wScratch6D)
        cmp     #$10
        bne     @highNibbleLoop
        inc     z:UIDP(wLoopCounter)
        lda     z:UIDP(wLoopCounter)
        cmp     #$08
        bne     @outerLoop
        plb
        rts

; ----------------------------------------------------------------------------
; Mode 7 camera: Mode7_SetScrollX, Mode7_SetScrollY and Mode7_SetZoom.
Mode7_UpdateView:  jsl     f:Mode7_SetScrollX
        jsl     f:Mode7_SetScrollY
        jsl     f:Mode7_SetZoom
        rtl
; BG1HOFS shadow = wRatioA*8 / (wRatioC.hi + 8) - $40: a perspective X from camera X and depth.
; Uses wRatioBackupC as the sign flag.
Mode7_SetScrollX:  rep     #$20
        .a16
        stz     z:UIDP(wRatioBackupC)
        lda     z:UIDP(wRatioA)
        bpl     @positive
        inc     z:UIDP(wRatioBackupC)
        eor     #$FFFF
        inc     a
@positive:  sta     z:UIDP(wMulDivA)
        lda     #$0008
        sta     z:UIDP(wMulDivB)
        sep     #$20
        .a8
        jsr     Mul16x16To32
        ldy     z:UIDP(wMulDivResult)
        sty     z:UIDP(wMulDivA)
        ldy     z:UIDP(wMulDivResult+2)
        sty     z:UIDP(wMulDivA+2)
        lda     #$00
        xba
        lda     z:UIDP(wRatioC+1)
        clc
        adc     #$08
        rep     #$20
        .a16
        sta     z:UIDP(wMulDivB)
        stz     z:UIDP(wMulDivB+2)
        sep     #$20
        .a8
        jsr     Div32
        rep     #$20
        .a16
        lda     z:UIDP(wRatioBackupC)
        beq     @applyOffset
        lda     z:UIDP(wMulDivResult)
        eor     #$FFFF
        inc     a
        sta     z:UIDP(wMulDivResult)
@applyOffset:  lda     z:UIDP(wMulDivResult)
        clc
        adc     #$FFC0
        sta     z:UIDP(wBG1HOfsShadow)
        sep     #$20
        .a8
        rtl
; BG1VOFS shadow = wRatioB*8 / (wRatioC.hi + 8) - $30.
Mode7_SetScrollY:  rep     #$20
        .a16
        stz     z:UIDP(wRatioBackupC)
        lda     z:UIDP(wRatioB)
        bpl     @positive
        inc     z:UIDP(wRatioBackupC)
        eor     #$FFFF
        inc     a
@positive:  sta     z:UIDP(wMulDivA)
        lda     #$0008
        sta     z:UIDP(wMulDivB)
        sep     #$20
        .a8
        jsr     Mul16x16To32
        ldy     z:UIDP(wMulDivResult)
        sty     z:UIDP(wMulDivA)
        ldy     z:UIDP(wMulDivResult+2)
        sty     z:UIDP(wMulDivA+2)
        lda     #$00
        xba
        lda     z:UIDP(wRatioC+1)
        clc
        adc     #$08
        rep     #$20
        .a16
        sta     z:UIDP(wMulDivB)
        stz     z:UIDP(wMulDivB+2)
        sep     #$20
        .a8
        jsr     Div32
        rep     #$20
        .a16
        lda     z:UIDP(wRatioBackupC)
        beq     @applyOffset
        lda     z:UIDP(wMulDivResult)
        eor     #$FFFF
        inc     a
        sta     z:UIDP(wMulDivResult)
@applyOffset:  lda     z:UIDP(wMulDivResult)
        clc
        adc     #$FFD0
        sta     z:UIDP(wBG1VOfsShadow)
        sep     #$20
        .a8
        rtl
; wPointBackupX/Y (Mode 7 scale) = (wRatioC + $800) / 16.
Mode7_SetZoom:  rep     #$20
        .a16
        lda     z:UIDP(wRatioC)
        clc
        adc     #$0800
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     z:UIDP(wPointBackupX)
        sta     z:UIDP(wPointBackupY)
        sep     #$20
        .a8
        rtl
; X scale = (wRatioC + $800) / 16; Y scale = (wRatioC + $800) / |sin(wRatioBackupC)*16|, $FFFF when the
; sine is 0. A negative sine sets M7SEL bit 1 (flip vertically). Used by the credits actors.
Mode7_SetZoomTilted:
        rep     #$20
        .a16
        lda     z:UIDP(wRatioC)
        clc
        adc     #$0800
        pha
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     z:UIDP(wPointBackupX)
        sep     #$20
        .a8
        ldy     #$0010
        lda     z:UIDP(wRatioBackupC)
        jsl     f:Mode7_ScaledSin
        tay
        bmi     @negative
        stz     M7SEL
        bra     @divide
@negative:  rep     #$20
        .a16
        eor     #$FFFF
        inc     a
        tay
        sep     #$20
        .a8
        lda     #$02
        sta     M7SEL
@divide:  rep     #$20
        .a16
        pla
        sta     z:UIDP(wMulDivA)
        sep     #$20
        .a8
        cpy     #$0000
        beq     @zeroDivisor
        sty     z:UIDP(wMulDivB)
        jsr     Div16
        ldy     z:UIDP(wMulDivResult)
        sty     z:UIDP(wPointBackupY)
        bra     @done
@zeroDivisor:  ldy     #$FFFF
        sty     z:UIDP(wPointBackupY)
@done:  rtl
; wPointBackupY = $10000 / wPointBackupX (Y scale = inverse of X scale).
Mode7_SetScaleY:
        rep     #$20
        .a16
        stz     z:UIDP(wMulDivA)
        lda     #$0001
        sta     z:UIDP(wMulDivA+2)
        lda     z:UIDP(wPointBackupX)
        sta     z:UIDP(wMulDivB)
        stz     z:UIDP(wMulDivB+2)
        sep     #$20
        .a8
        jsr     Div32
        rep     #$20
        .a16
        lda     z:UIDP(wMulDivResult)
        sta     z:UIDP(wPointBackupY)
        sep     #$20
        .a8
        rtl
; wMulDivResult = wMulDivA / wMulDivB (16-bit), remainder in wMulDivRemainder. Divide by 0 gives 0.
; wMulDivA is shifted away.
Div16:  rep     #$20
        .a16
        stz     z:UIDP(wMulDivResult)
        stz     z:UIDP(wMulDivRemainder)
        lda     z:UIDP(wMulDivB)
        beq     @done
        ldy     #$0010
@Loop:  asl     z:UIDP(wMulDivA)
        rol     z:UIDP(wMulDivRemainder)
        lda     z:UIDP(wMulDivRemainder)
        sec
        sbc     z:UIDP(wMulDivB)
        bcc     @noSubtract
        sta     z:UIDP(wMulDivRemainder)
@noSubtract:  rol     z:UIDP(wMulDivResult)
        dey
        bne     @Loop
@done:  sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; wMulDivResult (32-bit) = wMulDivA * wMulDivB. wMulDivA is shifted away.
Mul16x16To32:  rep     #$20
        .a16
        stz     z:UIDP(wMulDivResult)
        stz     z:UIDP(wMulDivResult+2)
        ldy     #$0010
@Loop:  asl     z:UIDP(wMulDivResult)
        rol     z:UIDP(wMulDivResult+2)
        rol     z:UIDP(wMulDivA)
        bcc     @noAdd
        lda     z:UIDP(wMulDivB)
        clc
        adc     z:UIDP(wMulDivResult)
        sta     z:UIDP(wMulDivResult)
        lda     z:UIDP(wMulDivResult+2)
        adc     #$0000
        sta     z:UIDP(wMulDivResult+2)
@noAdd:  dey
        bne     @Loop
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; wMulDivResult (64-bit) = wMulDivA (32) * wMulDivB (32).
Mul32x32:  rep     #$20
        .a16
        stz     z:UIDP(wMulDivResult)
        stz     z:UIDP(wMulDivResult+2)
        stz     z:UIDP(wMulDivResult+4)
        stz     z:UIDP(wMulDivResult+6)
        ldy     #$0020
@Loop:  asl     z:UIDP(wMulDivResult)
        rol     z:UIDP(wMulDivResult+2)
        rol     z:UIDP(wMulDivResult+4)
        rol     z:UIDP(wMulDivResult+6)
        rol     z:UIDP(wMulDivA)
        rol     z:UIDP(wMulDivA+2)
        bcc     @noAdd
        lda     z:UIDP(wMulDivB)
        clc
        adc     z:UIDP(wMulDivResult)
        sta     z:UIDP(wMulDivResult)
        lda     z:UIDP(wMulDivB+2)
        adc     z:UIDP(wMulDivResult+2)
        sta     z:UIDP(wMulDivResult+2)
        lda     z:UIDP(wMulDivResult+4)
        adc     #$0000
        sta     z:UIDP(wMulDivResult+4)
        lda     z:UIDP(wMulDivResult+6)
        adc     #$0000
        sta     z:UIDP(wMulDivResult+6)
@noAdd:  dey
        bne     @Loop
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; wMulDivResult = wMulDivA / wMulDivB (32-bit), remainder in wMulDivRemainder. Divide by 0 gives 0.
Div32:  rep     #$20
        .a16
        stz     z:UIDP(wMulDivResult)
        stz     z:UIDP(wMulDivResult+2)
        stz     z:UIDP(wMulDivRemainder)
        stz     z:UIDP(wMulDivRemainder+2)
        lda     z:UIDP(wMulDivB)
        ora     z:UIDP(wMulDivB+2)
        beq     @done
        ldy     #$0020
@Loop:  asl     z:UIDP(wMulDivA)
        rol     z:UIDP(wMulDivA+2)
        rol     z:UIDP(wMulDivRemainder)
        rol     z:UIDP(wMulDivRemainder+2)
        lda     z:UIDP(wMulDivRemainder)
        sec
        sbc     z:UIDP(wMulDivB)
        lda     z:UIDP(wMulDivRemainder+2)
        sbc     z:UIDP(wMulDivB+2)
        bcc     @noSubtract
        lda     z:UIDP(wMulDivRemainder)
        sec
        sbc     z:UIDP(wMulDivB)
        sta     z:UIDP(wMulDivRemainder)
        lda     z:UIDP(wMulDivRemainder+2)
        sbc     z:UIDP(wMulDivB+2)
        sta     z:UIDP(wMulDivRemainder+2)
@noSubtract:  rol     z:UIDP(wMulDivResult)
        rol     z:UIDP(wMulDivResult+2)
        dey
        bne     @Loop
@done:  sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; In: A:Y = compressed data. LZSS-decompress it to $7E:2000 (Far_LzssDecompressUnchecked).
Decompress:
        sta     a:ABS16(wDecompSource+2)
        sty     a:ABS16(wDecompSource)
        ldy     #$2000
        sty     a:ABS16(wDecompDest)
        lda     #$7E
        sta     a:ABS16(wDecompDest+2)
        jsl     Far_LzssDecompressUnchecked
        rts

; ----------------------------------------------------------------------------
; Cursor box x 0..$F0, y 0..$D0 (whole screen).
SetCursorLimitsFullScreen:  lda     #$00
        sta     z:UIDP(wCursorMinX)
        lda     #$F0
        sta     z:UIDP(wCursorMaxX)
        lda     #$00
        sta     z:UIDP(wCursorMinY)
        lda     #$D0
        sta     z:UIDP(wCursorMaxY)
        rts

; ----------------------------------------------------------------------------
; Cursor box x 0..$F0, y 0..$B0 (above the status bar).
SetCursorLimitsPlayView:  lda     #$00
        sta     z:UIDP(wCursorMinX)
        lda     #$F0
        sta     z:UIDP(wCursorMaxX)
        lda     #$00
        sta     z:UIDP(wCursorMinY)
        lda     #$B0
        sta     z:UIDP(wCursorMaxY)
        rts

; ----------------------------------------------------------------------------
; In: A = layer (1 surface, 2 black nest, 3 red nest), X/Y = cell. Post a tool action for the sim:
; wToolKind=A, wToolPending=1, wToolTarget7C=$FFFE, wToolTargetX/Y = cell. In a nest's top two rows
; X is kept off the side walls (1..$3E).
SetDigTarget:  xba
        lda     #$00
        xba
        rep     #$20
        .a16
        sta     a:ABS16(wToolKind)
        lda     #$0001
        sta     a:ABS16(wToolPending)
        lda     #$FFFE
        sta     a:ABS16(wToolTarget7C)
        lda     a:ABS16(wToolKind)
        cmp     #$0002
        bcc     @store
        cpy     #$0002
        bcs     @store
        cpx     #$0000
        bne     @notLeftEdge
        ldx     #$0001
        bra     @store
@notLeftEdge:  cpx     #$003F
        bne     @store
        ldx     #$003E
@store:  txa
        sta     a:ABS16(wToolTargetX)
        tya
        sta     a:ABS16(wToolTargetY)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; Find the surface creature at (wFindObjectX, wFindObjectY) whose flags byte = wFindObjectId,
; searching from the last one. Output: wFoundObjectIndex = index, or $FFFF if none.
FindSurfaceObjectAt:  rep     #$20
        .a16
        lda     wSurfaceCount
        tax
        sep     #$20
        .a8
        dex
@Loop:  lda     f:wSurfaceX,x
        cmp     a:ABS16(wFindObjectX)
        bne     @next
        lda     wSurfaceY,x
        cmp     a:ABS16(wFindObjectY)
        bne     @next
        lda     wSurfaceFlags,x
        cmp     a:ABS16(wFindObjectId)
        beq     @found
@next:  dex
        bpl     @Loop
@found:  rep     #$20
        .a16
        txa
        sta     a:ABS16(wFoundObjectIndex)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; As FindSurfaceObjectAt, in the black nest arrays.
FindBlackNestObjectAt:  rep     #$20
        .a16
        lda     wBlackNestCount
        tax
        sep     #$20
        .a8
        dex
@Loop:  lda     f:wBlackNestX,x
        cmp     a:ABS16(wFindObjectX)
        bne     @next
        lda     f:wBlackNestY,x
        cmp     a:ABS16(wFindObjectY)
        bne     @next
        lda     f:wBlackNestFlags,x
        cmp     a:ABS16(wFindObjectId)
        beq     @found
@next:  dex
        bpl     @Loop
@found:  rep     #$20
        .a16
        txa
        sta     a:ABS16(wFoundObjectIndex)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; As FindSurfaceObjectAt, in the red nest arrays.
FindRedNestObjectAt:  rep     #$20
        .a16
        lda     wRedNestCount
        tax
        sep     #$20
        .a8
        dex
@Loop:  lda     f:wRedNestX,x
        cmp     a:ABS16(wFindObjectX)
        bne     @next
        lda     f:wRedNestY,x
        cmp     a:ABS16(wFindObjectY)
        bne     @next
        lda     f:wRedNestFlags,x
        cmp     a:ABS16(wFindObjectId)
        beq     @found
@next:  dex
        bpl     @Loop
@found:  rep     #$20
        .a16
        txa
        sta     a:ABS16(wFoundObjectIndex)
        sep     #$20
        .a8
        rts

