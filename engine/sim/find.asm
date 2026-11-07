; engine/sim/find.asm -- creature lookup by tile / row

; FindSurfCreatureAt: A = ignored, X = x, Y = y: returns A = the highest live surface slot
; standing on that tile, or $FFFF. Used by StartFight, antlions and the queen check.
FindSurfCreatureAt:
        phx
        phy
        pha
        lda     a:ABS16(wSurfaceCount)
        sta     $01,s
FindSurfCreatureAt_Loop:  lda     $01,s
        beq     FindSurfCreatureAt_NotFound
        dec     a
        sta     $01,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        cmp     $05,s
        bne     FindSurfCreatureAt_Next
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        cmp     $03,s
        bne     FindSurfCreatureAt_Next
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        beq     FindSurfCreatureAt_Next
        lda     $01,s
        bra     FindSurfCreatureAt_Done
FindSurfCreatureAt_Next:  bra     FindSurfCreatureAt_Loop
FindSurfCreatureAt_NotFound:  lda     #$FFFF
FindSurfCreatureAt_Done:  ply
        ply
        ply
        rtl
; NestB_FindCreatureAt: A = flags, X = x, Y = y: returns A = the highest black-nest slot at
; that cell whose flags equal A exactly, or $FFFF.
NestB_FindCreatureAt:
        sta     a:ABS16(wFindFlags)
        stx     a:ABS16(wFindX)
        sty     a:ABS16(wFindY)
        lda     a:ABS16(wBlackNestCount)
        sta     a:ABS16(wFindIndex)
NestB_FindCreatureAt_Loop:  lda     a:ABS16(wFindIndex)
        beq     NestB_FindCreatureAt_NotFound
        dec     a
        sta     a:ABS16(wFindIndex)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestX),x
        rep     #$20
        .a16
        cmp     a:ABS16(wFindX)
        bne     NestB_FindCreatureAt_Next
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestY),x
        rep     #$20
        .a16
        cmp     a:ABS16(wFindY)
        bne     NestB_FindCreatureAt_Next
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        cmp     a:ABS16(wFindFlags)
        bne     NestB_FindCreatureAt_Next
        lda     a:ABS16(wFindIndex)
        rtl
NestB_FindCreatureAt_Next:  bra     NestB_FindCreatureAt_Loop
NestB_FindCreatureAt_NotFound:  lda     #$FFFF
        rtl
; NestC_FindCreatureAt: red-nest twin of NestB_FindCreatureAt.
NestC_FindCreatureAt:
        sta     a:ABS16(wFindFlags)
        stx     a:ABS16(wFindX)
        sty     a:ABS16(wFindY)
        lda     a:ABS16(wRedNestCount)
        sta     a:ABS16(wFindIndex)
NestC_FindCreatureAt_Loop:  lda     a:ABS16(wFindIndex)
        beq     NestC_FindCreatureAt_NotFound
        dec     a
        sta     a:ABS16(wFindIndex)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestX),x
        rep     #$20
        .a16
        cmp     a:ABS16(wFindX)
        bne     NestC_FindCreatureAt_Next
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestY),x
        rep     #$20
        .a16
        cmp     a:ABS16(wFindY)
        bne     NestC_FindCreatureAt_Next
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        cmp     a:ABS16(wFindFlags)
        bne     NestC_FindCreatureAt_Next
        lda     a:ABS16(wFindIndex)
        rtl
NestC_FindCreatureAt_Next:  bra     NestC_FindCreatureAt_Loop
NestC_FindCreatureAt_NotFound:  lda     #$FFFF
        rtl
; NestB_DrownRow: A = row y: every black-nest creature on that row with kind 1-11 goes to
; NEST_ST_DROWNING (eggs, queen and fight clouds are spared). Called as rain floods a row (?).
NestB_DrownRow:
        pha
        pha
        pha
        lda     a:ABS16(wBlackNestCount)
        sta     $03,s
NestB_DrownRow_Loop:  lda     $03,s
        beq     NestB_DrownRow_Done
        dec     a
        sta     $03,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestY),x
        cmp     $05,s
        bne     NestB_DrownRow_Next
        lda     a:ABS16(wBlackNestFlags),x
        beq     NestB_DrownRow_Next
        ; kind = (flags & $7F) >> 3
        and     #$7F
        lsr     a
        lsr     a
        lsr     a
        beq     NestB_DrownRow_Next
        cmp     #$0C
        bcs     NestB_DrownRow_Next
        lda     #NEST_ST_DROWNING
        sta     a:ABS16(wBlackNestState),x
NestB_DrownRow_Next:  rep     #$20
        .a16
        bra     NestB_DrownRow_Loop
NestB_DrownRow_Done:  ply
        ply
        ply
        rtl
; NestC_DrownRow: red twin of NestB_DrownRow.
NestC_DrownRow:
        pha
        pha
        pha
        lda     a:ABS16(wRedNestCount)
        sta     $03,s
NestC_DrownRow_Loop:  lda     $03,s
        beq     NestC_DrownRow_Done
        dec     a
        sta     $03,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestY),x
        cmp     $05,s
        bne     NestC_DrownRow_Next
        lda     a:ABS16(wRedNestFlags),x
        beq     NestC_DrownRow_Next
        and     #$7F
        lsr     a
        lsr     a
        lsr     a
        beq     NestC_DrownRow_Next
        cmp     #$0C
        bcs     NestC_DrownRow_Next
        lda     #NEST_ST_DROWNING
        sta     a:ABS16(wRedNestState),x
NestC_DrownRow_Next:  rep     #$20
        .a16
        bra     NestC_DrownRow_Loop
NestC_DrownRow_Done:  ply
        ply
        ply
        rtl
; Surf_AddBeside: puts a creature leaving the nest on the surface. In: wSurfAddBesideX/Y
; (entrance), wSurfAddBesideFlags/State/Aux. Takes the first of the 8 neighbours (heading
; order N, NE, ...) in bounds with terrain < TERRAIN_ENTRANCE; occupancy is not checked and
; SurfOcc is not stamped. Returns A = 1 if placed, 0 if no free cell.
; aux: state 6 keeps its aux; states 3/7 get 0; others get 120 (nest scent to lay) when
; leaving their own colony's half of the map (black x < 64, red x > 64), else 0.
Surf_AddBeside:
        ; try headings 0-7
        stz     a:ABS16(wAddBesideDir)
Surf_AddBeside_Loop:  lda     a:ABS16(wAddBesideDir)
        cmp     #$0008
        beq     Surf_AddBeside_ScanDone
        asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wSurfAddBesideY)
        sta     a:ABS16(wAddBesideCellY)
        tay
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wSurfAddBesideX)
        sta     a:ABS16(wAddBesideCellX)
        tax
        jsl     ::Bank03::InMapBounds
        beq     Surf_AddBeside_NextHeading
        ldx     a:ABS16(wAddBesideCellX)
        ldy     a:ABS16(wAddBesideCellY)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        cmp     #TERRAIN_ENTRANCE
        bcc     Surf_AddBeside_ScanDone
Surf_AddBeside_NextHeading:  inc     a:ABS16(wAddBesideDir)
        bra     Surf_AddBeside_Loop
Surf_AddBeside_ScanDone:  lda     a:ABS16(wAddBesideDir)
        cmp     #$0008
        bne     Surf_AddBeside_FoundCell
        lda     #$0000
        rtl
; write the new slot at index wSurfaceCount
Surf_AddBeside_FoundCell:  ldx     a:ABS16(wSurfaceCount)
        sep     #$20
        .a8
        lda     a:ABS16(wAddBesideCellX)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wAddBesideCellY)
        sta     a:ABS16(wSurfaceY),x
        lda     a:ABS16(wSurfAddBesideFlags)
        sta     a:ABS16(wSurfaceFlags),x
        lda     a:ABS16(wSurfAddBesideState)
        sta     a:ABS16(wSurfaceState),x
        cmp     #$06
        bne     Surf_AddBeside_NotCommanded
        lda     a:ABS16(wSurfAddBesideAux)
        sta     a:ABS16(wSurfaceAux),x
        bra     Surf_AddBeside_Place
Surf_AddBeside_NotCommanded:  stz     a:ABS16(wSurfaceAux),x
        lda     a:ABS16(wSurfAddBesideState)
        cmp     #$03
        beq     Surf_AddBeside_Place
        cmp     #$07
        beq     Surf_AddBeside_Place
        lda     a:ABS16(wSurfAddBesideFlags)
        and     #$80
        beq     Surf_AddBeside_Black
        lda     a:ABS16(wSurfAddBesideX)
        cmp     #$40
        beq     Surf_AddBeside_Place
        bcc     Surf_AddBeside_Place
        lda     #$78
        sta     a:ABS16(wSurfaceAux),x
        bra     Surf_AddBeside_Place
Surf_AddBeside_Black:  lda     a:ABS16(wSurfAddBesideX)
        cmp     #$40
        bcs     Surf_AddBeside_Place
        lda     #$78
        sta     a:ABS16(wSurfaceAux),x
; count++ (compacting first if 999 are used); see bugs: no check before the write
Surf_AddBeside_Place:  rep     #$20
        .a16
        lda     a:ABS16(wSurfaceCount)
        cmp     #$03E7
        bcs     Surf_AddBeside_TableFull
        inc     a:ABS16(wSurfaceCount)
        bra     Surf_AddBeside_Done
Surf_AddBeside_TableFull:  jsl     CompactSurface
        lda     a:ABS16(wSurfaceCount)
        cmp     #$03E7
        bcs     Surf_AddBeside_Done
        inc     a:ABS16(wSurfaceCount)
Surf_AddBeside_Done:  lda     #$0001
        rtl
; Surface_Add: appends a surface creature from wNestAddX/Y/State/Flags/Aux and stamps its
; flags into SurfOcc. Does nothing when the table holds NUM_SURFACE_SLOTS.
Surface_Add:
        lda     a:ABS16(wSurfaceCount)
        cmp     #NUM_SURFACE_SLOTS
        bcs     Surface_Add_Full
        tax
        sep     #$20
        .a8
        lda     a:ABS16(wNestAddX)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wNestAddY)
        sta     a:ABS16(wSurfaceY),x
        lda     a:ABS16(wNestAddState)
        sta     a:ABS16(wSurfaceState),x
        lda     a:ABS16(wNestAddFlags)
        sta     a:ABS16(wSurfaceFlags),x
        lda     a:ABS16(wNestAddAux)
        sta     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestAddX)
        ldy     a:ABS16(wNestAddY)
        jsl     MapIndex128
        sep     #$20
        .a8
        lda     a:ABS16(wNestAddFlags)
        sta     a:ABS16(wSurfaceOccupancy),x
        rep     #$20
        .a16
        inc     a:ABS16(wSurfaceCount)
Surface_Add_Full:
        rtl
