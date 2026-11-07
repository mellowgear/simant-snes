; engine/sim/compact.asm -- creature table compaction

; CompactSurface: packs the live surface slots (flags != 0) to the front of the five
; 5-byte-field arrays and lowers wSurfaceCount by the number of holes. Slot order is kept.
; Stack locals: $03,s = -(holes so far), $05,s = slot.
CompactSurface:
        pha
        pha
        pha
        ; holes = 0, slot = 0
        lda     #$0000
        sta     $03,s
        sta     $05,s
CompactSurface_Loop:  lda     $05,s
        cmp     a:ABS16(wSurfaceCount)
        bcs     CompactSurface_Done
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        ; empty slot: one more hole
        ora     #$0000
        beq     CompactSurface_EmptySlot
        ; live and holes behind it: copy all five fields to slot - holes
        lda     $03,s
        beq     CompactSurface_Next
        clc
        adc     $05,s
        tay
        lda     $05,s
        tax
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        pha
        lda     a:ABS16(wSurfaceX),x
        pha
        lda     a:ABS16(wSurfaceY),x
        pha
        lda     a:ABS16(wSurfaceState),x
        pha
        lda     a:ABS16(wSurfaceAux),x
        tyx
        sta     a:ABS16(wSurfaceAux),x
        pla
        sta     a:ABS16(wSurfaceState),x
        pla
        sta     a:ABS16(wSurfaceY),x
        pla
        sta     a:ABS16(wSurfaceX),x
        pla
        sta     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        bra     CompactSurface_Next
CompactSurface_EmptySlot:  lda     $03,s
        dec     a
        sta     $03,s
CompactSurface_Next:  lda     $05,s
        inc     a
        sta     $05,s
        bra     CompactSurface_Loop
; count += -holes
CompactSurface_Done:  lda     $03,s
        clc
        adc     a:ABS16(wSurfaceCount)
        sta     a:ABS16(wSurfaceCount)
        ply
        ply
        ply
        rtl
; CompactNestB: same compaction for the black nest table (wBlackNest*, wBlackNestCount).
; Run every 128 ticks by SimScheduler and by EnterNest when the table is full.
CompactNestB:
        pha
        pha
        pha
        lda     #$0000
        sta     $03,s
        sta     $05,s
CompactNestB_Loop:  lda     $05,s
        cmp     a:ABS16(wBlackNestCount)
        bcs     CompactNestB_Done
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        ora     #$0000
        beq     CompactNestB_EmptySlot
        lda     $03,s
        beq     CompactNestB_Next
        clc
        adc     $05,s
        tay
        lda     $05,s
        tax
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        pha
        lda     a:ABS16(wBlackNestX),x
        pha
        lda     a:ABS16(wBlackNestY),x
        pha
        lda     a:ABS16(wBlackNestState),x
        pha
        lda     a:ABS16(wBlackNestAux),x
        tyx
        sta     a:ABS16(wBlackNestAux),x
        pla
        sta     a:ABS16(wBlackNestState),x
        pla
        sta     a:ABS16(wBlackNestY),x
        pla
        sta     a:ABS16(wBlackNestX),x
        pla
        sta     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        bra     CompactNestB_Next
CompactNestB_EmptySlot:  lda     $03,s
        dec     a
        sta     $03,s
CompactNestB_Next:  lda     $05,s
        inc     a
        sta     $05,s
        bra     CompactNestB_Loop
CompactNestB_Done:  lda     $03,s
        clc
        adc     a:ABS16(wBlackNestCount)
        sta     a:ABS16(wBlackNestCount)
        ply
        ply
        ply
        rtl
; CompactNestC: same compaction for the red nest table (wRedNest*, wRedNestCount).
CompactNestC:
        pha
        pha
        pha
        lda     #$0000
        sta     $03,s
        sta     $05,s
CompactNestC_Loop:  lda     $05,s
        cmp     a:ABS16(wRedNestCount)
        bcs     CompactNestC_Done
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        ora     #$0000
        beq     CompactNestC_EmptySlot
        lda     $03,s
        beq     CompactNestC_Next
        clc
        adc     $05,s
        tay
        lda     $05,s
        tax
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        pha
        lda     a:ABS16(wRedNestX),x
        pha
        lda     a:ABS16(wRedNestY),x
        pha
        lda     a:ABS16(wRedNestState),x
        pha
        lda     a:ABS16(wRedNestAux),x
        tyx
        sta     a:ABS16(wRedNestAux),x
        pla
        sta     a:ABS16(wRedNestState),x
        pla
        sta     a:ABS16(wRedNestY),x
        pla
        sta     a:ABS16(wRedNestX),x
        pla
        sta     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        bra     CompactNestC_Next
CompactNestC_EmptySlot:  lda     $03,s
        dec     a
        sta     $03,s
CompactNestC_Next:  lda     $05,s
        inc     a
        sta     $05,s
        bra     CompactNestC_Loop
CompactNestC_Done:  lda     $03,s
        clc
        adc     a:ABS16(wRedNestCount)
        sta     a:ABS16(wRedNestCount)
        ply
        ply
        ply
        rtl
; Surface_Remove: A = surface slot: deletes that creature. Clears its SurfOcc cell
; ($7F0000, via DBR), decrements wSurfaceCount and shifts every later slot down by one
; (mvn over x, y, state, flags, aux). Slot order is kept, so later slot indices change.
Surface_Remove:
        pha
        pha
        pha
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        tay
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        tax
        jsl     MapIndex128
        sep     #$20
        .a8
        stz     a:$00,x
        rep     #$20
        .a16
        ; count--, then move slots slot+1..count down to slot
        lda     a:ABS16(wSurfaceCount)
        beq     Surface_Remove_Done
        dec     a:ABS16(wSurfaceCount)
Surface_Remove_Done:  lda     $05,s
        inc     a
        sta     $01,s
        lda     a:ABS16(wSurfaceCount)
        sec
        sbc     $05,s
        sta     $03,s
        lda     #$C000
        clc
        adc     $01,s
        tax
        lda     #$C000
        clc
        adc     $05,s
        tay
        lda     $03,s
        mvn     #$7F, #$7F
        lda     #$C3E8
        clc
        adc     $01,s
        tax
        lda     #$C3E8
        clc
        adc     $05,s
        tay
        lda     $03,s
        mvn     #$7F, #$7F
        lda     #$C7D0
        clc
        adc     $01,s
        tax
        lda     #$C7D0
        clc
        adc     $05,s
        tay
        lda     $03,s
        mvn     #$7F, #$7F
        lda     #$CBB8
        clc
        adc     $01,s
        tax
        lda     #$CBB8
        clc
        adc     $05,s
        tay
        lda     $03,s
        mvn     #$7F, #$7F
        lda     #$CFA0
        clc
        adc     $01,s
        tax
        lda     #$CFA0
        clc
        adc     $05,s
        tay
        lda     $03,s
        mvn     #$7F, #$7F
        ply
        ply
        ply
        rtl
