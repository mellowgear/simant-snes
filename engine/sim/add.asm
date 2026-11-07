; engine/sim/add.asm -- adding creatures; edge placement

; Appends a creature to the black nest table at wBlackNestCount (x, y, state, flags, aux from
; wNestAddAux) and stamps its flags into wBlackNestOccupancy.
; Bug: reads the aux the red path stores; black ants inherit a stale aux (docs/bugs_and_glitches.md)
NestB_Add:
        lda     a:ABS16(wBlackNestCount)
        cmp     #NUM_NEST_SLOTS
        bcs     NestB_Add_Done
        tax
        sep     #$20
        .a8
        lda     a:ABS16(wNestAddX)
        sta     a:ABS16(wBlackNestX),x
        lda     a:ABS16(wNestAddY)
        sta     a:ABS16(wBlackNestY),x
        lda     a:ABS16(wNestAddState)
        sta     a:ABS16(wBlackNestState),x
        lda     a:ABS16(wNestAddFlags)
        sta     a:ABS16(wBlackNestFlags),x
        lda     a:ABS16(wNestAddAux)
        sta     a:ABS16(wBlackNestAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestAddX)
        ldy     a:ABS16(wNestAddY)
        jsl     MapIndex64
        sep     #$20
        .a8
        lda     a:ABS16(wNestAddFlags)
        sta     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        inc     a:ABS16(wBlackNestCount)
NestB_Add_Done:  rtl
; Appends a creature to the red nest table at wRedNestCount (aux from wNestAddAux) and stamps
; wRedNestOccupancy. The surface-spawn code (nest -> surface, aux = 120) follows.
NestC_Add:
        lda     a:ABS16(wRedNestCount)
        cmp     #NUM_NEST_SLOTS
        bcs     NestC_Add_Done
        tax
        sep     #$20
        .a8
        lda     a:ABS16(wNestAddX)
        sta     a:ABS16(wRedNestX),x
        lda     a:ABS16(wNestAddY)
        sta     a:ABS16(wRedNestY),x
        lda     a:ABS16(wNestAddState)
        sta     a:ABS16(wRedNestState),x
        lda     a:ABS16(wNestAddFlags)
        sta     a:ABS16(wRedNestFlags),x
        lda     a:ABS16(wNestAddAux)
        sta     a:ABS16(wRedNestAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestAddX)
        ldy     a:ABS16(wNestAddY)
        jsl     MapIndex64
        sep     #$20
        .a8
        lda     a:ABS16(wNestAddFlags)
        sta     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        inc     a:ABS16(wRedNestCount)
NestC_Add_Done:  rtl
; Surface_RebuildFromMap: rebuilds the surface table from the SurfOcc map (after a load (?)): each
; nonzero cell but the yellow ant becomes a creature with those flags, state 2 and aux 0. Stops
; counting at 997. Only flags survive, so states, aux and carried-food state are lost.
Surface_RebuildFromMap:
        pha
        pha
        pha
        stz     a:ABS16(wSurfaceCount)
        lda     #$0000
        sta     $05,s
Surface_RebuildFromMap_RowLoop:  lda     $05,s
        cmp     #$0080
        beq     Surface_RebuildFromMap_Done
        lda     #$0000
        sta     $03,s
Surface_RebuildFromMap_ColumnLoop:  lda     $03,s
        cmp     #$0040
        beq     Surface_RebuildFromMap_NextRow
        tay
        lda     $05,s
        tax
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        beq     Surface_RebuildFromMap_NextColumn
        sta     $01,s
        jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        bne     Surface_RebuildFromMap_NextColumn
        ldx     a:ABS16(wSurfaceCount)
        sep     #$20
        .a8
        lda     $05,s
        sta     a:ABS16(wSurfaceX),x
        lda     $03,s
        sta     a:ABS16(wSurfaceY),x
        lda     #CRSTATE_FOLLOW_TRAIL
        sta     a:ABS16(wSurfaceState),x
        lda     $01,s
        sta     a:ABS16(wSurfaceFlags),x
        stz     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        lda     a:ABS16(wSurfaceCount)
        cmp     #$03E5
        bcs     Surface_RebuildFromMap_NextColumn
        inc     a:ABS16(wSurfaceCount)
Surface_RebuildFromMap_NextColumn:  lda     $03,s
        inc     a
        sta     $03,s
        bra     Surface_RebuildFromMap_ColumnLoop
Surface_RebuildFromMap_NextRow:  lda     $05,s
        inc     a
        sta     $05,s
        bra     Surface_RebuildFromMap_RowLoop
Surface_RebuildFromMap_Done:  ply
        ply
        ply
        rtl
; Empties the black nest table (count only).
NestB_ClearList:
        stz     a:ABS16(wBlackNestCount)
        rtl
; Empties the red nest table (count only).
NestC_ClearList:
        stz     a:ABS16(wRedNestCount)
        rtl
; FoundBlackNest: X,Y = surface cell: if inside x 1-63, y 1-63 and Cell_IsOpenStrict, makes it a
; black entrance (Surf_MakeEntrance). Returns A = 1 if made, else 0.
FoundBlackNest:
        phx
        phy
        pha
        lda     #$0000
        sta     $01,s
        cpx     #$0001
        bcc     FoundBlackNest_Done
        cpx     #$0040
        bcs     FoundBlackNest_Done
        cpy     #$0001
        bcc     FoundBlackNest_Done
        cpy     #$003F
        beq     FoundBlackNest_InBounds
        bcs     FoundBlackNest_Done
FoundBlackNest_InBounds:  lda     #$0001
        jsl     ::Bank03::Cell_IsOpenStrict
        sta     $01,s
        lda     $01,s
        beq     FoundBlackNest_Done
        lda     $05,s
        tax
        lda     $03,s
        tay
        jsl     Surf_MakeEntrance
FoundBlackNest_Done:  pla
        ply
        ply
        rtl
; X,Y = surface cell (ignored unless 1..$7E x 1..$3E): makes it TERRAIN_ENTRANCE, records it in
; wBlack/RedEntranceXByRow by side (x < $40 black) and digs that nest's cell (row, 1).
Surf_MakeEntrance:
        phx
        phy
        cpx     #$0001
        bcc     Surf_MakeEntrance_OutOfBounds
        cpx     #$007F
        bcs     Surf_MakeEntrance_OutOfBounds
        cpy     #$0001
        bcc     Surf_MakeEntrance_OutOfBounds
        cpy     #$003F
        bcc     Surf_MakeEntrance_InBounds
Surf_MakeEntrance_OutOfBounds:
        bra     Surf_MakeEntrance_Done
Surf_MakeEntrance_InBounds:  jsl     MapIndex128
        sep     #$20
        .a8
        lda     #$50
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        lda     $03,s
        tax
        lda     $01,s
        tay
        jsl     Surf_DrawEntranceRim
        lda     $03,s
        cmp     #$0040
        bcs     Surf_MakeEntrance_RedSide
        lda     $01,s
        asl     a
        tax
        lda     $03,s
        sta     a:ABS16(wBlackEntranceXByRow),x
        lda     $01,s
        tax
        ldy     #$0001
        jsl     NestB_DigCell
        lda     $03,s
        sta     a:ABS16(wBlackNestEntranceX)
        lda     $01,s
        sta     a:ABS16(wBlackNestEntranceY)
        sta     a:ABS16(wNewEntranceY)
        stz     a:ABS16(wNewEntranceAux)
        bra     Surf_MakeEntrance_Done
Surf_MakeEntrance_RedSide:
        lda     $01,s
        asl     a
        tax
        lda     $03,s
        sta     a:ABS16(wRedEntranceXByRow),x
        lda     $01,s
        tax
        ldy     #$0001
        jsl     NestC_DigCell
        lda     $03,s
        sta     a:ABS16(wRedNestEntranceX)
        lda     $01,s
        sta     a:ABS16(wRedNestEntranceY)
        sta     a:ABS16(wRedNestExitX)
        stz     a:ABS16(wRedNestExitY)
Surf_MakeEntrance_Done:  ply
        plx
        rtl
Nest_DigCellAt:
        pha
        phx
        phy
        jsl     ::Bank03::Nest_IsSoilOrStrip
        cmp     #$0000
        bne     Nest_DigCellAt_Diggable
        jmp     Nest_DigCellAt_Done

Nest_DigCellAt_Diggable:  lda     $05,s
        cmp     #$0002
        bne     Nest_DigCellAt_RedNest
        lda     $01,s
        cmp     #$0001
        beq     Nest_DigCellAt_BlackLayer1
        bcs     Nest_DigCellAt_BlackLayer2
Nest_DigCellAt_BlackLayer1:  lda     $03,s
        tax
        ldy     #$0000
        jsl     MapIndex64
        sep     #$20
        .a8
        lda     #$18
        sta     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        lda     $03,s
        jsl     Surf_OpenBlackEntrance
        lda     $01,s
        cmp     #$0001
        bne     Nest_DigCellAt_BlackRowDone
        tay
        lda     $03,s
        tax
        jsl     NestB_DigCell
Nest_DigCellAt_BlackRowDone:  bra     Nest_DigCellAt_BlackDone
Nest_DigCellAt_BlackLayer2:  lda     $03,s
        tax
        lda     $01,s
        tay
        jsl     NestB_DigCell
Nest_DigCellAt_BlackDone:  bra     Nest_DigCellAt_Done
Nest_DigCellAt_RedNest:
        lda     $01,s
        cmp     #$0001
        beq     Nest_DigCellAt_Layer1
        bcs     Nest_DigCellAt_Layer2
Nest_DigCellAt_Layer1:
        lda     $03,s
        tax
        ldy     #$0000
        jsl     MapIndex64
        sep     #$20
        .a8
        lda     #$18
        sta     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        lda     $03,s
        jsl     Surf_OpenRedEntrance
        lda     $01,s
        cmp     #$0001
        bne     Nest_DigCellAt_RowDone
        tay
        lda     $03,s
        tax
        jsl     NestC_DigCell
Nest_DigCellAt_RowDone:
        bra     Nest_DigCellAt_Done
Nest_DigCellAt_Layer2:
        lda     $03,s
        tax
        lda     $01,s
        tay
        jsl     NestC_DigCell
Nest_DigCellAt_Done:  ply
        ply
        ply
        rtl
; A = surface row: puts a black entrance on an open cell of the row (columns 1-$3F from Rand(32)+1,
; Cell_IsOpenStrict first, then Cell_IsOpen), records it and digs nest cell (row, 1). If no cell is open
; it still records the last column scanned.
Surf_OpenBlackEntrance:
        sta     a:ABS16(wOpenEntranceRow)
        lda     #$0020
        jsl     Rand
        sta     a:ABS16(wOpenEntranceStartOffset)
        lda     #$0000
        sta     a:ABS16(wOpenEntranceTry)
Surf_OpenBlackEntrance_StrictLoop:  lda     a:ABS16(wOpenEntranceTry)
        cmp     #$0040
        beq     Surf_OpenBlackEntrance_StrictDone
        clc
        adc     a:ABS16(wOpenEntranceStartOffset)
        inc     a
        cmp     #$0040
        bcc     Surf_OpenBlackEntrance_HaveColumn
        sec
        sbc     #$003F
Surf_OpenBlackEntrance_HaveColumn:  sta     a:ABS16(wOpenEntranceColumn)
        tax
        ldy     a:ABS16(wOpenEntranceRow)
        lda     #$0001
        jsl     ::Bank03::Cell_IsOpenStrict
        cmp     #$0000
        beq     Surf_OpenBlackEntrance_StrictNext
        ldx     a:ABS16(wOpenEntranceColumn)
        ldy     a:ABS16(wOpenEntranceRow)
        jsl     MapIndex128
        sep     #$20
        .a8
        lda     #$50
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        lda     a:ABS16(wOpenEntranceColumn)
        sta     a:ABS16(wBlackNestEntranceX)
        lda     a:ABS16(wOpenEntranceRow)
        sta     a:ABS16(wBlackNestEntranceY)
        sta     a:ABS16(wNewEntranceY)
        stz     a:ABS16(wNewEntranceAux)
        ldx     a:ABS16(wOpenEntranceColumn)
        ldy     a:ABS16(wOpenEntranceRow)
        jsl     Surf_DrawEntranceRim
        bra     Surf_OpenBlackEntrance_StrictDone
Surf_OpenBlackEntrance_StrictNext:  inc     a:ABS16(wOpenEntranceTry)
        bra     Surf_OpenBlackEntrance_StrictLoop
Surf_OpenBlackEntrance_StrictDone:  lda     a:ABS16(wOpenEntranceTry)
        cmp     #$0040
        bne     Surf_OpenBlackEntrance_Dig
        lda     #$0020
        jsl     Rand
        sta     a:ABS16(wOpenEntranceStartOffset)
        lda     #$0000
        sta     a:ABS16(wOpenEntranceTry)
Surf_OpenBlackEntrance_OpenLoop:  lda     a:ABS16(wOpenEntranceTry)
        cmp     #$0040
        beq     Surf_OpenBlackEntrance_Dig
        clc
        adc     a:ABS16(wOpenEntranceStartOffset)
        inc     a
        cmp     #$0040
        bcc     Surf_OpenBlackEntrance_HaveColumn2
        sec
        sbc     #$003F
Surf_OpenBlackEntrance_HaveColumn2:  sta     a:ABS16(wOpenEntranceColumn)
        tax
        ldy     a:ABS16(wOpenEntranceRow)
        lda     #$0001
        jsl     ::Bank03::Cell_IsOpen
        cmp     #$0000
        beq     Surf_OpenBlackEntrance_OpenNext
        ldx     a:ABS16(wOpenEntranceColumn)
        ldy     a:ABS16(wOpenEntranceRow)
        jsl     MapIndex128
        sep     #$20
        .a8
        lda     #$50
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        lda     a:ABS16(wOpenEntranceColumn)
        sta     a:ABS16(wBlackNestEntranceX)
        lda     a:ABS16(wOpenEntranceRow)
        sta     a:ABS16(wBlackNestEntranceY)
        sta     a:ABS16(wNewEntranceY)
        stz     a:ABS16(wNewEntranceAux)
        ldx     a:ABS16(wOpenEntranceColumn)
        ldy     a:ABS16(wOpenEntranceRow)
        jsl     Surf_DrawEntranceRim
        bra     Surf_OpenBlackEntrance_Dig
Surf_OpenBlackEntrance_OpenNext:  inc     a:ABS16(wOpenEntranceTry)
        bra     Surf_OpenBlackEntrance_OpenLoop
Surf_OpenBlackEntrance_Dig:  lda     a:ABS16(wOpenEntranceRow)
        asl     a
        tax
        lda     a:ABS16(wOpenEntranceColumn)
        sta     a:ABS16(wBlackEntranceXByRow),x
        ldx     a:ABS16(wOpenEntranceRow)
        ldy     #$0001
        jsl     NestB_DigCell
        rtl
; Red twin of Surf_OpenBlackEntrance (columns $40-$7E, scanned downward).
Surf_OpenRedEntrance:
        sta     a:ABS16(wOpenEntranceRow)
        lda     #$001F
        jsl     Rand
        sec
        sbc     #$007E
        eor     #$FFFF
        inc     a
        sta     a:ABS16(wOpenEntranceStartOffset)
        lda     #$0000
        sta     a:ABS16(wOpenEntranceTry)
Surf_OpenRedEntrance_StrictLoop:  lda     a:ABS16(wOpenEntranceTry)
        cmp     #$0040
        beq     Surf_OpenRedEntrance_StrictDone
        lda     a:ABS16(wOpenEntranceStartOffset)
        sec
        sbc     a:ABS16(wOpenEntranceTry)
        cmp     #$0040
        bcs     Surf_OpenRedEntrance_HaveColumn
        clc
        adc     #$003F
Surf_OpenRedEntrance_HaveColumn:  sta     a:ABS16(wOpenEntranceColumn)
        tax
        ldy     a:ABS16(wOpenEntranceRow)
        lda     #$0001
        jsl     ::Bank03::Cell_IsOpenStrict
        cmp     #$0000
        beq     Surf_OpenRedEntrance_StrictNext
        ldx     a:ABS16(wOpenEntranceColumn)
        ldy     a:ABS16(wOpenEntranceRow)
        jsl     MapIndex128
        sep     #$20
        .a8
        lda     #$50
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        lda     a:ABS16(wOpenEntranceColumn)
        sta     a:ABS16(wRedNestEntranceX)
        lda     a:ABS16(wOpenEntranceRow)
        sta     a:ABS16(wRedNestEntranceY)
        sta     a:ABS16(wRedNestExitX)
        stz     a:ABS16(wRedNestExitY)
        ldx     a:ABS16(wOpenEntranceColumn)
        ldy     a:ABS16(wOpenEntranceRow)
        jsl     Surf_DrawEntranceRim
        bra     Surf_OpenRedEntrance_StrictDone
Surf_OpenRedEntrance_StrictNext:  inc     a:ABS16(wOpenEntranceTry)
        bra     Surf_OpenRedEntrance_StrictLoop
Surf_OpenRedEntrance_StrictDone:  lda     a:ABS16(wOpenEntranceTry)
        cmp     #$0040
        bne     Surf_OpenRedEntrance_Dig
        lda     #$001F
        jsl     Rand
        sec
        sbc     #$007E
        eor     #$FFFF
        inc     a
        sta     a:ABS16(wOpenEntranceStartOffset)
        lda     #$0000
        sta     a:ABS16(wOpenEntranceTry)
Surf_OpenRedEntrance_OpenLoop:  lda     a:ABS16(wOpenEntranceTry)
        cmp     #$0040
        beq     Surf_OpenRedEntrance_Dig
        lda     a:ABS16(wOpenEntranceStartOffset)
        sec
        sbc     a:ABS16(wOpenEntranceTry)
        cmp     #$0040
        bcs     Surf_OpenRedEntrance_HaveColumn2
        clc
        adc     #$003F
Surf_OpenRedEntrance_HaveColumn2:  sta     a:ABS16(wOpenEntranceColumn)
        tax
        ldy     a:ABS16(wOpenEntranceRow)
        lda     #$0001
        jsl     ::Bank03::Cell_IsOpen
        cmp     #$0000
        beq     Surf_OpenRedEntrance_OpenNext
        ldx     a:ABS16(wOpenEntranceColumn)
        ldy     a:ABS16(wOpenEntranceRow)
        jsl     MapIndex128
        sep     #$20
        .a8
        lda     #$50
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        lda     a:ABS16(wOpenEntranceColumn)
        sta     a:ABS16(wRedNestEntranceX)
        lda     a:ABS16(wOpenEntranceRow)
        sta     a:ABS16(wRedNestEntranceY)
        sta     a:ABS16(wRedNestExitX)
        stz     a:ABS16(wRedNestExitY)
        ldx     a:ABS16(wOpenEntranceColumn)
        ldy     a:ABS16(wOpenEntranceRow)
        jsl     Surf_DrawEntranceRim
        bra     Surf_OpenRedEntrance_Dig
Surf_OpenRedEntrance_OpenNext:  inc     a:ABS16(wOpenEntranceTry)
        bra     Surf_OpenRedEntrance_OpenLoop
Surf_OpenRedEntrance_Dig:  lda     a:ABS16(wOpenEntranceRow)
        asl     a
        tax
        lda     a:ABS16(wOpenEntranceColumn)
        sta     a:ABS16(wRedEntranceXByRow),x
        ldx     a:ABS16(wOpenEntranceRow)
        ldy     #$0001
        jsl     NestC_DigCell
        rtl
; Surface rim tiles placed around a new nest entrance, one per neighbour heading 0-7.
NestEntranceRimTiles:
        .byte   $19, $1A, $1C, $1F, $1E, $1D, $1B, $18
