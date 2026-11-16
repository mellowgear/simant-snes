; engine/sim/nest_dig.asm -- nest digging and exit gradient

; X,Y = entrance cell: sets each of the 8 surface neighbours with terrain < \$50 to NestEntranceRimTiles[dir].
Surf_DrawEntranceRim:
        stx     a:ABS16(wNestScanNeighborsArgX)
        sty     a:ABS16(wNestScanNeighborsArgY)
        lda     #$0000
        sta     a:ABS16(wNestScanNeighborsTemp0)
Surf_DrawEntranceRim_Loop:  lda     a:ABS16(wNestScanNeighborsTemp0)
        cmp     #$0008
        beq     Surf_DrawEntranceRim_Done
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestScanNeighborsArgX)
        sta     a:ABS16(wNestScanNeighborsTemp1)
        bmi     Surf_DrawEntranceRim_NextHeading
        cmp     #$007F
        beq     Surf_DrawEntranceRim_XOk
        bcs     Surf_DrawEntranceRim_NextHeading
Surf_DrawEntranceRim_XOk:  lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestScanNeighborsArgY)
        sta     a:ABS16(wNestScanNeighborsTemp2)
        bmi     Surf_DrawEntranceRim_NextHeading
        cmp     #$003F
        beq     Surf_DrawEntranceRim_YOk
        bcs     Surf_DrawEntranceRim_NextHeading
Surf_DrawEntranceRim_YOk:  ldx     a:ABS16(wNestScanNeighborsTemp1)
        ldy     a:ABS16(wNestScanNeighborsTemp2)
        jsl     MapIndex128
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        cmp     #$50
        bcs     Surf_DrawEntranceRim_NotOpen
        txy
        ldx     a:ABS16(wNestScanNeighborsTemp0)
        lda     f:NestEntranceRimTiles,x
        tyx
        sta     a:ABS16(wSurfaceTerrain),x
Surf_DrawEntranceRim_NotOpen:  rep     #$20
Surf_DrawEntranceRim_NextHeading:  .a16
        inc     a:ABS16(wNestScanNeighborsTemp0)
        bra     Surf_DrawEntranceRim_Loop
Surf_DrawEntranceRim_Done:  rtl
; Digs the black-nest cell at X/Y when it is soil (IsSoilTile), updating the neighbours.
NestB_DigCell:
        phx
        phy
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        jsl     IsSoilTile
        cmp     #$0000
        bne     NestB_DigCell_Soil
        jmp     NestB_DigCell_UpdateTiles

        ; soil -> open tunnel $00; add it to the dug count and sums, recompute the centroid
NestB_DigCell_Soil:  sep     #$20
        .a8
        lda     #$00
        sta     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        inc     a:ABS16(wBlackDugCells)
        lda     a:ABS16(wBlackDugSumX)
        clc
        adc     $03,s
        sta     a:ABS16(wBlackDugSumX)
        sta     a:ABS16(wMathA)
        bcc     NestB_DigCell_SumXDone
        inc     a:ABS16(wBlackDugSumXHi)
NestB_DigCell_SumXDone:  lda     a:ABS16(wBlackDugSumXHi)
        sta     a:ABS16(wMathAHi)
        lda     a:ABS16(wBlackDugSumY)
        clc
        adc     $01,s
        sta     a:ABS16(wBlackDugSumY)
        bcc     NestB_DigCell_SumYDone
        inc     a:ABS16(wBlackDugSumYHi)
NestB_DigCell_SumYDone:  lda     a:ABS16(wBlackDugCells)
        sta     a:ABS16(wMathB)
        jsl     Div32by16
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wBlackDugCentroidX)
        lda     a:ABS16(wBlackDugSumY)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wBlackDugSumYHi)
        sta     a:ABS16(wMathAHi)
        lda     a:ABS16(wBlackDugCells)
        sta     a:ABS16(wMathB)
        jsl     Div32by16
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wBlackDugCentroidY)
        ; breakthrough: red nest > 100 cells, deep (y > $35), 1 in 64 -> both nests get
        lda     a:ABS16(wRedDugCells)
        cmp     #$0064
        beq     NestB_DigCell_UpdateTiles
        bcc     NestB_DigCell_UpdateTiles
        ; tile $14 here (a shared tunnel; red diggers on it cross into the black nest)
        lda     #$0040
        jsl     Rand
        bne     NestB_DigCell_UpdateTiles
        lda     $01,s
        cmp     #$0035
        beq     NestB_DigCell_UpdateTiles
        bcc     NestB_DigCell_UpdateTiles
        lda     $03,s
        tax
        lda     $01,s
        tay
        jsl     MapIndex64
        sep     #$20
        .a8
        lda     #NEST_CROSSING
        sta     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        lda     $03,s
        tax
        lda     $01,s
        tay
        phx
        phy
        jsl     NestC_DigCell
        ply
        plx
        jsl     MapIndex64
        sep     #$20
        .a8
        lda     #NEST_CROSSING
        sta     a:ABS16(wRedNestTerrain),x
        rep     #$20
        ; re-tile the 4 neighbours and refresh the exit gradient
NestB_DigCell_UpdateTiles:  .a16
        lda     $03,s
        tax
        lda     $01,s
        tay
        phx
        phy
        dey
        jsl     NestB_UpdateCell
        ply
        plx
        phx
        phy
        inx
        jsl     NestB_UpdateCell
        ply
        plx
        phx
        phy
        iny
        jsl     NestB_UpdateCell
        ply
        plx
        phx
        phy
        dex
        jsl     NestB_UpdateCell
        ply
        plx
        jsl     Nest_MarkExit
        ply
        ply
        rtl
; Red-nest twin of NestB_DigCell.
NestC_DigCell:
        phx
        phy
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        jsl     IsSoilTile
        cmp     #$0000
        beq     NestC_DigCell_UpdateTiles
        sep     #$20
        .a8
        lda     #$00
        sta     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        inc     a:ABS16(wRedDugCells)
        lda     a:ABS16(wRedDugSumX)
        clc
        adc     $03,s
        sta     a:ABS16(wRedDugSumX)
        sta     a:ABS16(wMathA)
        bcc     NestC_DigCell_SumXDone
        inc     a:ABS16(wRedDugSumXHi)
NestC_DigCell_SumXDone:  lda     a:ABS16(wRedDugSumXHi)
        sta     a:ABS16(wMathAHi)
        lda     a:ABS16(wRedDugSumY)
        clc
        adc     $01,s
        sta     a:ABS16(wRedDugSumY)
        bcc     NestC_DigCell_SumYDone
        inc     a:ABS16(wRedDugSumYHi)
NestC_DigCell_SumYDone:  lda     a:ABS16(wRedDugCells)
        sta     a:ABS16(wMathB)
        jsl     Div32by16
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wRedDugCentroidX)
        lda     a:ABS16(wRedDugSumY)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wRedDugSumYHi)
        sta     a:ABS16(wMathAHi)
        lda     a:ABS16(wRedDugCells)
        sta     a:ABS16(wMathB)
        jsl     Div32by16
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wRedDugCentroidY)
NestC_DigCell_UpdateTiles:  lda     $03,s
        tax
        lda     $01,s
        tay
        phx
        phy
        dey
        jsl     NestC_UpdateCell
        ply
        plx
        phx
        phy
        inx
        jsl     NestC_UpdateCell
        ply
        plx
        phx
        phy
        iny
        jsl     NestC_UpdateCell
        ply
        plx
        phx
        phy
        dex
        jsl     NestC_UpdateCell
        ply
        plx
        jsl     NestC_MarkExit
        ply
        ply
        rtl
; X,Y = black-nest cell: digs it only if the cells above and below are soil (rows <= 2 skip the
; above test) and 1 <= x <= 62, so tunnels stay one tile tall. Updates the dug sums/centroid,
; neighbours and exit gradient. A = 1 if dug, else 0.
Nest_CanDig:
        phx
        phy
        cpy     #$003F
        bcs     Nest_CanDig_BelowIsSoil
        iny
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        jsl     IsSoilTile
        cmp     #$0000
        bne     Nest_CanDig_BelowIsSoil
        lda     #$0000
        jmp     Nest_CanDig_Done

Nest_CanDig_BelowIsSoil:  lda     $01,s
        cmp     #$0002
        beq     Nest_CanDig_AboveIsSoil
        bcc     Nest_CanDig_AboveIsSoil
        dec     a
        tay
        lda     $03,s
        tax
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        jsl     IsSoilTile
        cmp     #$0000
        bne     Nest_CanDig_AboveIsSoil
        lda     #$0000
        jmp     Nest_CanDig_Done

Nest_CanDig_AboveIsSoil:  lda     $03,s
        beq     Nest_CanDig_AtSideEdge
        cmp     #$003E
        beq     Nest_CanDig_XInRange
        bcc     Nest_CanDig_XInRange
Nest_CanDig_AtSideEdge:  lda     #$0000
        jmp     Nest_CanDig_Done

        ; dig: row 0 opens a surface entrance ($18), deeper rows a random tunnel tile 0-7
Nest_CanDig_XInRange:  lda     $03,s
        tax
        lda     $01,s
        tay
        jsl     MapIndex64
        lda     $01,s
        bne     Nest_CanDig_NotEntranceRow
        sep     #$20
        .a8
        lda     #$18
        sta     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        lda     $03,s
        jsl     Surf_OpenBlackEntrance
        bra     Nest_CanDig_Dug
Nest_CanDig_NotEntranceRow:  lda     #$0008
        jsl     Rand
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestTerrain),x
        rep     #$20
Nest_CanDig_Dug:  .a16
        inc     a:ABS16(wBlackDugCells)
        lda     a:ABS16(wBlackDugSumX)
        clc
        adc     $03,s
        sta     a:ABS16(wBlackDugSumX)
        bcc     Nest_CanDig_SumXDone
        inc     a:ABS16(wBlackDugSumXHi)
Nest_CanDig_SumXDone:  lda     a:ABS16(wBlackDugSumY)
        clc
        adc     $01,s
        sta     a:ABS16(wBlackDugSumY)
        bcc     Nest_CanDig_SumYDone
        inc     a:ABS16(wBlackDugSumYHi)
Nest_CanDig_SumYDone:  lda     a:ABS16(wBlackDugCells)
        beq     Nest_CanDig_UpdateTiles
        lda     a:ABS16(wBlackDugSumX)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wBlackDugSumXHi)
        sta     a:ABS16(wMathAHi)
        lda     a:ABS16(wBlackDugCells)
        sta     a:ABS16(wMathB)
        jsl     Div32by16
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wBlackDugCentroidX)
        lda     a:ABS16(wBlackDugSumY)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wBlackDugSumYHi)
        sta     a:ABS16(wMathAHi)
        lda     a:ABS16(wBlackDugCells)
        sta     a:ABS16(wMathB)
        jsl     Div32by16
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wBlackDugCentroidY)
Nest_CanDig_UpdateTiles:  lda     $03,s
        tax
        lda     $01,s
        tay
        dey
        jsl     NestB_UpdateCell
        lda     $03,s
        tax
        lda     $01,s
        tay
        inx
        jsl     NestB_UpdateCell
        lda     $03,s
        tax
        lda     $01,s
        tay
        iny
        jsl     NestB_UpdateCell
        lda     $03,s
        tax
        lda     $01,s
        tay
        dex
        jsl     NestB_UpdateCell
        lda     $03,s
        tax
        lda     $01,s
        tay
        jsl     Nest_MarkExit
        lda     #$0001
Nest_CanDig_Done:  ply
        ply
        rtl
; Red-nest twin of Nest_CanDig.
NestC_CanDig:
        phx
        phy
        cpy     #$003F
        bcs     NestC_CanDig_BelowIsSoil
        iny
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        jsl     IsSoilTile
        cmp     #$0000
        bne     NestC_CanDig_BelowIsSoil
        lda     #$0000
        jmp     NestC_CanDig_Done

NestC_CanDig_BelowIsSoil:  lda     $01,s
        cmp     #$0002
        beq     NestC_CanDig_AboveIsSoil
        bcc     NestC_CanDig_AboveIsSoil
        dec     a
        tay
        lda     $03,s
        tax
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        jsl     IsSoilTile
        cmp     #$0000
        bne     NestC_CanDig_AboveIsSoil
        lda     #$0000
        jmp     NestC_CanDig_Done

NestC_CanDig_AboveIsSoil:  lda     $03,s
        bne     NestC_CanDig_NotLeftEdge
        lda     #$0000
        jmp     NestC_CanDig_Done

NestC_CanDig_NotLeftEdge:  cmp     #$003E
        beq     NestC_CanDig_XInRange
        bcc     NestC_CanDig_XInRange
        lda     #$0000
        jmp     NestC_CanDig_Done

NestC_CanDig_XInRange:  lda     $03,s
        tax
        lda     $01,s
        tay
        jsl     MapIndex64
        lda     $01,s
        bne     NestC_CanDig_NotEntranceRow
        sep     #$20
        .a8
        lda     #$18
        sta     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        lda     $03,s
        jsl     Surf_OpenRedEntrance
        bra     NestC_CanDig_Dug
NestC_CanDig_NotEntranceRow:  lda     #$0008
        jsl     Rand
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestTerrain),x
        rep     #$20
NestC_CanDig_Dug:  .a16
        inc     a:ABS16(wRedDugCells)
        lda     a:ABS16(wRedDugSumX)
        clc
        adc     $03,s
        sta     a:ABS16(wRedDugSumX)
        bcc     NestC_CanDig_SumXDone
        inc     a:ABS16(wRedDugSumXHi)
NestC_CanDig_SumXDone:  lda     a:ABS16(wRedDugSumY)
        clc
        adc     $01,s
        sta     a:ABS16(wRedDugSumY)
        bcc     NestC_CanDig_SumYDone
        inc     a:ABS16(wRedDugSumYHi)
NestC_CanDig_SumYDone:  lda     a:ABS16(wRedDugCells)
        beq     NestC_CanDig_UpdateTiles
        lda     a:ABS16(wRedDugSumX)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wRedDugSumXHi)
        sta     a:ABS16(wMathAHi)
        lda     a:ABS16(wRedDugCells)
        sta     a:ABS16(wMathB)
        jsl     Div32by16
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wRedDugCentroidX)
        lda     a:ABS16(wRedDugSumY)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wRedDugSumYHi)
        sta     a:ABS16(wMathAHi)
        lda     a:ABS16(wRedDugCells)
        sta     a:ABS16(wMathB)
        jsl     Div32by16
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wRedDugCentroidY)
NestC_CanDig_UpdateTiles:  lda     $03,s
        tax
        lda     $01,s
        tay
        dey
        jsl     NestC_UpdateCell
        lda     $03,s
        tax
        lda     $01,s
        tay
        inx
        jsl     NestC_UpdateCell
        lda     $03,s
        tax
        lda     $01,s
        tay
        iny
        jsl     NestC_UpdateCell
        lda     $03,s
        tax
        lda     $01,s
        tay
        dex
        jsl     NestC_UpdateCell
        lda     $03,s
        tax
        lda     $01,s
        tay
        jsl     NestC_MarkExit
        lda     #$0001
NestC_CanDig_Done:  ply
        ply
        rtl
; X,Y = black-nest cell: re-tiles it. Row 0 tunnel (< \$30) -> \$18 exit; a wall (\$20-\$2F, or >= \$4F flooded)
; becomes \$20 (or \$4F if > \$4D) + 4-neighbour wall mask (1 up, 2 right, 4 down, 8 left; IsNestWallTile).
NestB_UpdateCell:
        sty     a:ABS16(wNestBUpdateCellArgY)
        stx     a:ABS16(wNestBUpdateCellArgX)
        jsl     MapIndex64
        stx     a:ABS16(wNestBUpdateCellIndex)
        lda     a:ABS16(wNestBUpdateCellArgX)
        cmp     #$0000
        bpl     NestB_UpdateCell_XNonNeg
        jmp     NestB_UpdateCell_Done

NestB_UpdateCell_XNonNeg:  cmp     #$003F
        beq     NestB_UpdateCell_XInRange
        bcc     NestB_UpdateCell_XInRange
        jmp     NestB_UpdateCell_Done

NestB_UpdateCell_XInRange:  lda     a:ABS16(wNestBUpdateCellArgY)
        cmp     #$003F
        beq     NestB_UpdateCell_YInRange
        bcc     NestB_UpdateCell_YInRange
        jmp     NestB_UpdateCell_Done

NestB_UpdateCell_YInRange:  cmp     #$0000
        bne     NestB_UpdateCell_NotTopRow
        ldx     a:ABS16(wNestBUpdateCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        cmp     #$30
        bcs     NestB_UpdateCell_TopRowDone
        lda     #$18
        sta     a:ABS16(wBlackNestTerrain),x
NestB_UpdateCell_TopRowDone:  rep     #$20
        .a16
        jmp     NestB_UpdateCell_Done

NestB_UpdateCell_NotTopRow:  ldx     a:ABS16(wNestBUpdateCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestBUpdateCellTileBase)
        cmp     #$0020
        bcs     NestB_UpdateCell_WallOrSoil
        jmp     NestB_UpdateCell_Done

NestB_UpdateCell_WallOrSoil:  cmp     #$002F
        beq     NestB_UpdateCell_Autotile
        bcc     NestB_UpdateCell_Autotile
        cmp     #$004F
        bcs     NestB_UpdateCell_Autotile
        jmp     NestB_UpdateCell_Done

NestB_UpdateCell_Autotile:  tax
        lda     #$0000
        sta     a:ABS16(wNestBUpdateCellTileBase)
        cpx     #$004D
        beq     NestB_UpdateCell_NotPebble
        bcc     NestB_UpdateCell_NotPebble
        lda     #$002F
        bra     NestB_UpdateCell_StartMask
NestB_UpdateCell_NotPebble:  lda     #$0000
NestB_UpdateCell_StartMask:  sta     a:ABS16(wNestBUpdateCellTileBase)
        stz     a:ABS16(wNestBUpdateCellWallMask)
        lda     a:ABS16(wNestBUpdateCellArgY)
        cmp     #$0002
        bcc     NestB_UpdateCell_WallUp
        ldx     a:ABS16(wNestBUpdateCellArgX)
        ldy     a:ABS16(wNestBUpdateCellArgY)
        dey
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        jsl     IsNestWallTile
        cmp     #$0000
        beq     NestB_UpdateCell_CheckRight
NestB_UpdateCell_WallUp:  lda     a:ABS16(wNestBUpdateCellWallMask)
        ora     #$0001
        sta     a:ABS16(wNestBUpdateCellWallMask)
NestB_UpdateCell_CheckRight:  lda     a:ABS16(wNestBUpdateCellArgX)
        cmp     #$003E
        beq     NestB_UpdateCell_TestRight
        bcs     NestB_UpdateCell_WallRight
NestB_UpdateCell_TestRight:  ldx     a:ABS16(wNestBUpdateCellArgX)
        ldy     a:ABS16(wNestBUpdateCellArgY)
        inx
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        jsl     IsNestWallTile
        cmp     #$0000
        beq     NestB_UpdateCell_CheckDown
NestB_UpdateCell_WallRight:  lda     a:ABS16(wNestBUpdateCellWallMask)
        ora     #$0002
        sta     a:ABS16(wNestBUpdateCellWallMask)
NestB_UpdateCell_CheckDown:  lda     a:ABS16(wNestBUpdateCellArgY)
        cmp     #$003E
        beq     NestB_UpdateCell_TestDown
        bcs     NestB_UpdateCell_WallDown
NestB_UpdateCell_TestDown:  ldx     a:ABS16(wNestBUpdateCellArgX)
        ldy     a:ABS16(wNestBUpdateCellArgY)
        iny
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        jsl     IsNestWallTile
        cmp     #$0000
        beq     NestB_UpdateCell_CheckLeft
NestB_UpdateCell_WallDown:  lda     a:ABS16(wNestBUpdateCellWallMask)
        ora     #$0004
        sta     a:ABS16(wNestBUpdateCellWallMask)
NestB_UpdateCell_CheckLeft:  lda     a:ABS16(wNestBUpdateCellArgX)
        cmp     #$0001
        bcc     NestB_UpdateCell_WallLeft
        ldx     a:ABS16(wNestBUpdateCellArgX)
        ldy     a:ABS16(wNestBUpdateCellArgY)
        dex
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        jsl     IsNestWallTile
        cmp     #$0000
        beq     NestB_UpdateCell_PickTile
NestB_UpdateCell_WallLeft:  lda     a:ABS16(wNestBUpdateCellWallMask)
        ora     #$0008
        sta     a:ABS16(wNestBUpdateCellWallMask)
NestB_UpdateCell_PickTile:  lda     a:ABS16(wNestBUpdateCellWallMask)
        beq     NestB_UpdateCell_NoWalls
        lda     a:ABS16(wNestBUpdateCellWallMask)
        clc
        adc     #$001F
        clc
        adc     a:ABS16(wNestBUpdateCellTileBase)
        bra     NestB_UpdateCell_Store
NestB_UpdateCell_NoWalls:  lda     a:ABS16(wNestBUpdateCellTileBase)
        bne     NestB_UpdateCell_Pebble
        lda     #$0008
        jsl     Rand
        bra     NestB_UpdateCell_Store
NestB_UpdateCell_Pebble:  lda     #$004E
NestB_UpdateCell_Store:  ldx     a:ABS16(wNestBUpdateCellIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestTerrain),x
        rep     #$20
NestB_UpdateCell_Done:  .a16
        rtl
; A = nest tile: 1 if wall (\$20-\$2F dirt, >= \$4F flooded dirt), else 0 (tunnels, \$30-\$4E).
IsNestWallTile:
        cmp     #$0020
        bcs     IsNestWallTile_NotLow
        lda     #$0000
        rtl
IsNestWallTile_NotLow:  cmp     #$002F
        beq     IsNestWallTile_Wall
        bcc     IsNestWallTile_Wall
        cmp     #$004F
        bcs     IsNestWallTile_Wall
        lda     #$0000
        rtl
IsNestWallTile_Wall:  lda     #$0001
        rtl
; Red twin of NestB_UpdateCell.
NestC_UpdateCell:
        sty     a:ABS16(wNestBUpdateCellArgY)
        stx     a:ABS16(wNestBUpdateCellArgX)
        jsl     MapIndex64
        stx     a:ABS16(wNestBUpdateCellIndex)
        lda     a:ABS16(wNestBUpdateCellArgX)
        cmp     #$0000
        bpl     NestC_UpdateCell_XNonNeg
        jmp     NestC_UpdateCell_Done

NestC_UpdateCell_XNonNeg:  cmp     #$003F
        beq     NestC_UpdateCell_XInRange
        bcc     NestC_UpdateCell_XInRange
        jmp     NestC_UpdateCell_Done

NestC_UpdateCell_XInRange:  lda     a:ABS16(wNestBUpdateCellArgY)
        tay
        cmp     #$003F
        beq     NestC_UpdateCell_YInRange
        bcc     NestC_UpdateCell_YInRange
        jmp     NestC_UpdateCell_Done

NestC_UpdateCell_YInRange:  cmp     #$0000
        bne     NestC_UpdateCell_NotTopRow
        ldx     a:ABS16(wNestBUpdateCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        cmp     #$30
        bcs     NestC_UpdateCell_TopRowDone
        lda     #$18
        sta     a:ABS16(wRedNestTerrain),x
NestC_UpdateCell_TopRowDone:  rep     #$20
        .a16
        jmp     NestC_UpdateCell_Done

NestC_UpdateCell_NotTopRow:  lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestBUpdateCellTileBase)
        cmp     #$0020
        bcs     NestC_UpdateCell_WallOrSoil
        jmp     NestC_UpdateCell_Done

NestC_UpdateCell_WallOrSoil:  cmp     #$002F
        beq     NestC_UpdateCell_Autotile
        bcc     NestC_UpdateCell_Autotile
        cmp     #$004F
        bcs     NestC_UpdateCell_Autotile
        jmp     NestC_UpdateCell_Done

NestC_UpdateCell_Autotile:  tax
        lda     #$0000
        sta     a:ABS16(wNestBUpdateCellTileBase)
        cpx     #$004D
        beq     NestC_UpdateCell_NotPebble
        bcc     NestC_UpdateCell_NotPebble
        lda     #$002F
        bra     NestC_UpdateCell_StartMask
NestC_UpdateCell_NotPebble:  lda     #$0000
NestC_UpdateCell_StartMask:  sta     a:ABS16(wNestBUpdateCellTileBase)
        stz     a:ABS16(wNestBUpdateCellWallMask)
        lda     a:ABS16(wNestBUpdateCellArgY)
        cmp     #$0002
        bcc     NestC_UpdateCell_WallUp
        ldx     a:ABS16(wNestBUpdateCellArgX)
        ldy     a:ABS16(wNestBUpdateCellArgY)
        dey
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        jsl     IsNestWallTile
        cmp     #$0000
        beq     NestC_UpdateCell_CheckRight
NestC_UpdateCell_WallUp:  lda     a:ABS16(wNestBUpdateCellWallMask)
        ora     #$0001
        sta     a:ABS16(wNestBUpdateCellWallMask)
NestC_UpdateCell_CheckRight:  lda     a:ABS16(wNestBUpdateCellArgX)
        cmp     #$003E
        beq     NestC_UpdateCell_TestRight
        bcs     NestC_UpdateCell_WallRight
NestC_UpdateCell_TestRight:  ldx     a:ABS16(wNestBUpdateCellArgX)
        ldy     a:ABS16(wNestBUpdateCellArgY)
        inx
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        jsl     IsNestWallTile
        cmp     #$0000
        beq     NestC_UpdateCell_CheckDown
NestC_UpdateCell_WallRight:  lda     a:ABS16(wNestBUpdateCellWallMask)
        ora     #$0002
        sta     a:ABS16(wNestBUpdateCellWallMask)
NestC_UpdateCell_CheckDown:  lda     a:ABS16(wNestBUpdateCellArgY)
        cmp     #$003E
        beq     NestC_UpdateCell_TestDown
        bcs     NestC_UpdateCell_WallDown
NestC_UpdateCell_TestDown:  ldx     a:ABS16(wNestBUpdateCellArgX)
        ldy     a:ABS16(wNestBUpdateCellArgY)
        iny
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        jsl     IsNestWallTile
        cmp     #$0000
        beq     NestC_UpdateCell_CheckLeft
NestC_UpdateCell_WallDown:  lda     a:ABS16(wNestBUpdateCellWallMask)
        ora     #$0004
        sta     a:ABS16(wNestBUpdateCellWallMask)
NestC_UpdateCell_CheckLeft:  lda     a:ABS16(wNestBUpdateCellArgX)
        cmp     #$0001
        bcc     NestC_UpdateCell_WallLeft
        ldx     a:ABS16(wNestBUpdateCellArgX)
        ldy     a:ABS16(wNestBUpdateCellArgY)
        dex
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        jsl     IsNestWallTile
        cmp     #$0000
        beq     NestC_UpdateCell_PickTile
NestC_UpdateCell_WallLeft:  lda     a:ABS16(wNestBUpdateCellWallMask)
        ora     #$0008
        sta     a:ABS16(wNestBUpdateCellWallMask)
NestC_UpdateCell_PickTile:  lda     a:ABS16(wNestBUpdateCellWallMask)
        beq     NestC_UpdateCell_NoWalls
        lda     a:ABS16(wNestBUpdateCellWallMask)
        clc
        adc     #$001F
        clc
        adc     a:ABS16(wNestBUpdateCellTileBase)
        bra     NestC_UpdateCell_Store
NestC_UpdateCell_NoWalls:  lda     a:ABS16(wNestBUpdateCellTileBase)
        bne     NestC_UpdateCell_Pebble
        lda     #$0008
        jsl     Rand
        bra     NestC_UpdateCell_Store
NestC_UpdateCell_Pebble:  lda     #$004E
NestC_UpdateCell_Store:  ldx     a:ABS16(wNestBUpdateCellIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestTerrain),x
        rep     #$20
NestC_UpdateCell_Done:  .a16
        rtl
; Updates one cell of the nest exit gradient after digging (wBlackNestExitGradient): rows < 2 get $FF
; if the tile is $18 (exit), else $FE; other cells max(8 neighbours)-1. Kind counting code follows.
Nest_MarkExit:
        stx     a:ABS16(wNestMarkExitArgX)
        sty     a:ABS16(wNestMarkExitArgY)
        cpy     #$0002
        bcs     Nest_MarkExit_Deep
        jsl     MapIndex64
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        cmp     #$18
        bne     Nest_MarkExit_NotEntranceRow
        lda     #$FF
        bra     Nest_MarkExit_SetTop
Nest_MarkExit_NotEntranceRow:  lda     #$FE
Nest_MarkExit_SetTop:  sta     a:ABS16(wBlackNestExitGradient),x
        rep     #$20
        .a16
        rtl
Nest_MarkExit_Deep:  lda     #$0000
        sta     a:ABS16(wNestMarkExitBest)
        sta     a:ABS16(wNestMarkExitHeading)
Nest_MarkExit_Loop:  lda     a:ABS16(wNestMarkExitHeading)
        cmp     #$0008
        beq     Nest_MarkExit_ScanDone
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestMarkExitArgX)
        sta     a:ABS16(wNestMarkExitProbeX)
        cmp     #$0000
        bmi     Nest_MarkExit_NextHeading
        cmp     #$003F
        beq     Nest_MarkExit_XOk
        bcs     Nest_MarkExit_NextHeading
Nest_MarkExit_XOk:  lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestMarkExitArgY)
        sta     a:ABS16(wNestMarkExitProbeY)
        cmp     #$0000
        bmi     Nest_MarkExit_NextHeading
        cmp     #$003F
        beq     Nest_MarkExit_YOk
        bcs     Nest_MarkExit_NextHeading
Nest_MarkExit_YOk:  ldx     a:ABS16(wNestMarkExitProbeX)
        ldy     a:ABS16(wNestMarkExitProbeY)
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestExitGradient),x
        rep     #$20
        .a16
        cmp     a:ABS16(wNestMarkExitBest)
        beq     Nest_MarkExit_NextHeading
        bcc     Nest_MarkExit_NextHeading
        sta     a:ABS16(wNestMarkExitBest)
Nest_MarkExit_NextHeading:  inc     a:ABS16(wNestMarkExitHeading)
        bra     Nest_MarkExit_Loop
Nest_MarkExit_ScanDone:  ldx     a:ABS16(wNestMarkExitArgX)
        ldy     a:ABS16(wNestMarkExitArgY)
        jsl     MapIndex64
        lda     a:ABS16(wNestMarkExitBest)
        beq     Nest_MarkExit_NoGradient
        dec     a
        bra     Nest_MarkExit_Store
Nest_MarkExit_NoGradient:  lda     #$0000
Nest_MarkExit_Store:  sep     #$20
        .a8
        sta     a:ABS16(wBlackNestExitGradient),x
        rep     #$20
        .a16
        rtl
; Red-nest twin of Nest_MarkExit.
NestC_MarkExit:
        stx     a:ABS16(wNestMarkExitArgX)
        sty     a:ABS16(wNestMarkExitArgY)
        cpy     #$0002
        bcs     NestC_MarkExit_Deep
        jsl     MapIndex64
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        cmp     #$18
        bne     NestC_MarkExit_NotEntranceRow
        lda     #$FF
        bra     NestC_MarkExit_SetTop
NestC_MarkExit_NotEntranceRow:  lda     #$FE
NestC_MarkExit_SetTop:  sta     a:ABS16(wRedNestExitGradient),x
        rep     #$20
        .a16
        rtl
NestC_MarkExit_Deep:  lda     #$0000
        sta     a:ABS16(wNestMarkExitBest)
        sta     a:ABS16(wNestMarkExitHeading)
NestC_MarkExit_Loop:  lda     a:ABS16(wNestMarkExitHeading)
        cmp     #$0008
        beq     NestC_MarkExit_ScanDone
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestMarkExitArgX)
        sta     a:ABS16(wNestMarkExitProbeX)
        cmp     #$0000
        bmi     NestC_MarkExit_NextHeading
        cmp     #$003F
        beq     NestC_MarkExit_XOk
        bcs     NestC_MarkExit_NextHeading
NestC_MarkExit_XOk:  lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestMarkExitArgY)
        sta     a:ABS16(wNestMarkExitProbeY)
        cmp     #$0000
        bmi     NestC_MarkExit_NextHeading
        cmp     #$003F
        beq     NestC_MarkExit_YOk
        bcs     NestC_MarkExit_NextHeading
NestC_MarkExit_YOk:  ldx     a:ABS16(wNestMarkExitProbeX)
        ldy     a:ABS16(wNestMarkExitProbeY)
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestExitGradient),x
        rep     #$20
        .a16
        cmp     a:ABS16(wNestMarkExitBest)
        beq     NestC_MarkExit_NextHeading
        bcc     NestC_MarkExit_NextHeading
        sta     a:ABS16(wNestMarkExitBest)
NestC_MarkExit_NextHeading:  inc     a:ABS16(wNestMarkExitHeading)
        bra     NestC_MarkExit_Loop
NestC_MarkExit_ScanDone:  ldx     a:ABS16(wNestMarkExitArgX)
        ldy     a:ABS16(wNestMarkExitArgY)
        jsl     MapIndex64
        lda     a:ABS16(wNestMarkExitBest)
        beq     NestC_MarkExit_NoGradient
        dec     a
        bra     NestC_MarkExit_Store
NestC_MarkExit_NoGradient:  lda     #$0000
NestC_MarkExit_Store:  sep     #$20
        .a8
        sta     a:ABS16(wRedNestExitGradient),x
        rep     #$20
        .a16
        rtl
