; Colour of one overview cell. Nest overview: NestCellColour. Surface: by wScentView
; (OverviewCellColourJumpTable). Output: A = colour index.
OverviewCellColour:
        lda     a:ABS16(wOverviewKind)
        beq     @surfaceView
        jmp     NestCellColour

; ----------------------------------------------------------------------------
@surfaceView:  xba
        lda     a:ABS16(wScentView)
        asl     a
        tax
        jmp     (OverviewCellColourJumpTable,x)
; per-wScentView colour handler table for surface overview
OverviewCellColourJumpTable:  .addr   SurfaceCellColour_Terrain
        .addr   SurfaceCellColour_BlackNestScent
        .addr   SurfaceCellColour_RedNestScent
        .addr   SurfaceCellColour_BlackTrail
        .addr   SurfaceCellColour_RedTrail
; ----------------------------------------------------------------------------
; Surface: occupant colour (SurfaceOccupantColours by occupancy>>3) or terrain colour
; (OverviewTerrainColours). In: wOverviewCell128 = cell index.
SurfaceCellColour_Terrain:  ldx     z:UIDP(wOverviewCell128)
        lda     wSurfaceOccupancy,x
        beq     @noOccupant
        lsr     a
        lsr     a
        lsr     a
        xba
        lda     #$00
        xba
        tax
        lda     SurfaceOccupantColours,x
        rts

; ----------------------------------------------------------------------------
@noOccupant:  xba
        lda     wSurfaceTerrain,x
        tax
        lda     OverviewTerrainColours,x
        rts

; ----------------------------------------------------------------------------
; Nest overview (wOverviewCellCount >= $10: black nest, else red). Black occupant colour 0, red
; $0D ($0A for ids >= $F8 (?)), else terrain>>2 into Black/RedNestTerrainColours.
NestCellColour:  ldx     z:UIDP(wOverviewCell64)
        lda     z:UIDP(wOverviewCellCount)
        cmp     #$10
        bcc     @redNest
        lda     wBlackNestOccupancy,x
        beq     @blackNoOccupant
        bmi     @blackNegOccupant
        lda     #$00
        rts

; ----------------------------------------------------------------------------
@blackNegOccupant:  cmp     #$F8
        bcs     @blackHighOccupant
        lda     #$0D
        rts

; ----------------------------------------------------------------------------
@blackHighOccupant:  lda     #$0A
        rts

; ----------------------------------------------------------------------------
@blackNoOccupant:  xba
        lda     wBlackNestTerrain,x
        lsr     a
        lsr     a
        tax
        lda     BlackNestTerrainColours,x
        rts

; ----------------------------------------------------------------------------
@redNest:  lda     f:wRedNestOccupancy,x
        beq     @redNoOccupant
        bmi     @redNegOccupant
        lda     #$00
        rts

; ----------------------------------------------------------------------------
@redNegOccupant:  cmp     #$F8
        bcs     @redHighOccupant
        lda     #$0D
        rts

; ----------------------------------------------------------------------------
@redHighOccupant:  lda     #$0A
        rts

; ----------------------------------------------------------------------------
@redNoOccupant:  xba
        lda     f:wRedNestTerrain,x
        lsr     a
        lsr     a
        tax
        lda     RedNestTerrainColours,x
        rts

; ----------------------------------------------------------------------------
; Black nest scent: 8 + scent/32, or 1 where there is none. In: wOverviewCellScent.
SurfaceCellColour_BlackNestScent:  ldx     z:UIDP(wOverviewCellScent)
        lda     wBlackNestScent,x
        beq     @noScent
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     #$08
        rts

; ----------------------------------------------------------------------------
@noScent:  lda     #$01
        rts

; ----------------------------------------------------------------------------
; Red nest scent: 8 + scent/32, or 1 where there is none.
SurfaceCellColour_RedNestScent:  ldx     z:UIDP(wOverviewCellScent)
        lda     wRedNestScent,x
        beq     @noScent
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     #$08
        rts

; ----------------------------------------------------------------------------
@noScent:  lda     #$01
        rts

; ----------------------------------------------------------------------------
; Black trail: occupants as on the terrain map, terrain $48-$4F (nest holes (?)) colour 5,
; else 8 + trail/32, or 1.
SurfaceCellColour_BlackTrail:  ldx     z:UIDP(wOverviewCell128)
        lda     wSurfaceOccupancy,x
        beq     @noOccupant
        lsr     a
        lsr     a
        lsr     a
        xba
        lda     #$00
        xba
        tax
        lda     SurfaceOccupantColours,x
        rts

; ----------------------------------------------------------------------------
@noOccupant:  lda     f:wSurfaceTerrain,x
        and     #$F8
        cmp     #$48
        bne     @notTerrain48
        lda     #$05
        rts

; ----------------------------------------------------------------------------
@notTerrain48:  ldx     z:UIDP(wOverviewCellScent)
        lda     wBlackTrailScent,x
        beq     @noScent
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     #$08
        rts

; ----------------------------------------------------------------------------
@noScent:  lda     #$01
        rts

; ----------------------------------------------------------------------------
; Red trail: as SurfaceCellColour_BlackTrail with wRedTrailScent.
SurfaceCellColour_RedTrail:  ldx     z:UIDP(wOverviewCell128)
        lda     wSurfaceOccupancy,x
        beq     @noOccupant
        lsr     a
        lsr     a
        lsr     a
        xba
        lda     #$00
        xba
        tax
        lda     SurfaceOccupantColours,x
        rts

; ----------------------------------------------------------------------------
@noOccupant:  lda     f:wSurfaceTerrain,x
        and     #$F8
        cmp     #$48
        bne     @notTerrain48
        lda     #$05
        rts

; ----------------------------------------------------------------------------
@notTerrain48:  ldx     z:UIDP(wOverviewCellScent)
        lda     wRedTrailScent,x
        beq     @noScent
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     #$08
        rts

; ----------------------------------------------------------------------------
@noScent:  lda     #$01
        rts

; ----------------------------------------------------------------------------
; X = wCellY*128 + wCellX (surface map, 128x64).
CellIndex128:
        lda     z:UIDP(wCellY)
        xba
        lda     z:UIDP(wCellX)
        asl     a
        rep     #$20
        .a16
        lsr     a
        sep     #$20
        .a8
        tax
        rtl
; X = wCellY*64 + wCellX (nest maps, 64x64).
CellIndex64:
        lda     z:UIDP(wCellY)
        xba
        lda     z:UIDP(wCellX)
        asl     a
        asl     a
        rep     #$20
        .a16
        lsr     a
        lsr     a
        sep     #$20
        .a8
        tax
        rtl
; X = (wCellY/2)*64 + wCellX/2 (scent maps are half resolution, 64x32).
CellIndexScent:
        lda     z:UIDP(wCellY)
        lsr     a
        xba
        lda     z:UIDP(wCellX)
        asl     a
        rep     #$20
        .a16
        lsr     a
        lsr     a
        sep     #$20
        .a8
        tax
        rtl
; Surface close-up base tilemap, then NMI VRAM job $09.
DrawCloseUpTilemapJob:  jsr     DrawCloseUpTilemap
        lda     #$09
        sta     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; Surface close-up object layer, then NMI VRAM job $0A.
DrawSurfaceObjectsJob:  jsr     BuildSurfaceObjectLayer
        lda     #$0A
        sta     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; Surface close-up base: 16x12 cells at the surface scroll into wCloseUpBgMap (rows of 32 words).
; Per wMapNumber, bank $04:FF00/FF10 point at the map's 128x64 tile-index map and $04:FF60/FF70 at
; its index -> tilemap-word table.
DrawCloseUpTilemap:
        lda     #$00
        xba
        lda     a:ABS16(wMapNumber)
        tax
        lda     f:SurfaceMapBanks,x
        sta     z:UIDP(wTextPtr+2)
        lda     f:MetatileTableBanks,x
        sta     z:UIDP(wSaveSlotPtr+2)
        txa
        asl     a
        tax
        rep     #$20
        .a16
        lda     f:SurfaceMapPtrs,x
        sta     z:UIDP(wTextPtr)
        lda     f:MetatileTablePtrs,x
        sta     z:UIDP(wSaveSlotPtr)
        sep     #$20
        .a8
        ldx     #$0000
        lda     z:UIDP(wSurfaceScrollX)
        sta     z:UIDP(wCellX)
        lda     z:UIDP(wSurfaceScrollY)
        sta     z:UIDP(wCellY)
        jsr     CameraToMapIndex
        stz     z:UIDP(wTileRow)
@rowLoop:  stz     z:UIDP(wTileCol)
@colLoop:  lda     #$00
        xba
        lda     [wTextPtr-$7E0100],y
        iny
        phy
        rep     #$20
        .a16
        asl     a
        tay
        lda     [wSaveSlotPtr-$7E0100],y
        sta     a:ABS16(wCloseUpBgMap),x
        inx
        inx
        sep     #$20
        .a8
        ply
        inc     z:UIDP(wTileCol)
        lda     z:UIDP(wTileCol)
        cmp     #$10
        bne     @colLoop
        rep     #$20
        .a16
        txa
        clc
        adc     #$0020
        tax
        tya
        clc
        adc     #$0070
        tay
        sep     #$20
        .a8
        inc     z:UIDP(wTileRow)
        lda     z:UIDP(wTileRow)
        cmp     #$0C
        bne     @rowLoop
        rts

; ----------------------------------------------------------------------------
; Surface close-up overlay: 16x12 tile words in wTileBuffer, occupant tiles where there are
; creatures, else terrain tiles (with the scent level shown on blank ground, PutSurfaceTerrainTile).
; Uses wTextPtr as the scent map pointer (ScentViewMapPtrs, bank $7F).
BuildSurfaceObjectLayer:  lda     #$00
        xba
        lda     a:ABS16(wScentView)
        rep     #$20
        .a16
        asl     a
        tax
        lda     ScentViewMapPtrs,x
        sta     z:UIDP(wTextPtr)
        sep     #$20
        .a8
        lda     #$7F
        sta     z:UIDP(wTextPtr+2)
        ldy     #$0000
        lda     z:UIDP(wSurfaceScrollX)
        sta     z:UIDP(wCellX)
        lda     z:UIDP(wSurfaceScrollY)
        sta     z:UIDP(wCellY)
        jsl     f:CellIndex128
        stz     z:UIDP(wTileRow)
@rowLoop:  stz     z:UIDP(wTileCol)
@colLoop:  lda     f:wSurfaceOccupancy,x
        beq     @drawTerrain
        jsr     PutOccupantTile
        bcs     @nextCell
@drawTerrain:  lda     f:wSurfaceTerrain,x
        jsr     PutSurfaceTerrainTile
@nextCell:  inx
        inc     z:UIDP(wTileCol)
        lda     z:UIDP(wTileCol)
        cmp     #$10
        bne     @colLoop
        rep     #$20
        .a16
        txa
        clc
        adc     #$0070
        tax
        tya
        clc
        adc     #$0020
        tay
        sep     #$20
        .a8
        inc     z:UIDP(wTileRow)
        lda     z:UIDP(wTileRow)
        cmp     #$0C
        bne     @rowLoop
        rts

; ----------------------------------------------------------------------------
; In: A = terrain, Y = wTileBuffer offset, X (pushed) = cell index. Store SurfaceTerrainTiles[A];
; on blank ground ($23E6) in a scent view use scent tile $2780 + 2*level (level = scent>>5).
; Tile $2F80 is also shown blank. Y += 2.
PutSurfaceTerrainTile:  phx
        xba
        lda     #$00
        xba
        rep     #$20
        .a16
        asl     a
        tax
        lda     SurfaceTerrainTiles,x
        cmp     #$23E6
        bne     @notBlankTile
        sep     #$20
        .a8
        lda     a:ABS16(wScentView)
        beq     @noScentView
        phy
        ; pushed X (cell index) -> scent map index, as CellIndexScent
        lda     $04,s
        xba
        lda     $03,s
        asl     a
        rep     #$20
        .a16
        lsr     a
        lsr     a
        tay
        sep     #$20
        .a8
        lda     #$27
        xba
        lda     [wTextPtr-$7E0100],y
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        and     #$0E
        beq     @noScentLevel
        clc
        adc     #$80
        bra     @popY
@noScentLevel:  rep     #$20
        .a16
        lda     #$23E6
@popY:  ply
        bra     @haveTile
@noScentView:  .a8
        rep     #$20
        .a16
        lda     #$23E6
@haveTile:  rep     #$20
        bra     @storeTile
@notBlankTile:  cmp     #$2F80
        bne     @storeTile
        lda     #$23E6
@storeTile:  sta     a:ABS16(wTileBuffer),y
        iny
        iny
        sep     #$20
        .a8
        plx
        rts

; ----------------------------------------------------------------------------
; per-wScentView scent map address in bank $7F (0 = none)
ScentViewMapPtrs:
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $40
        .byte   $00
        .byte   $48
        .byte   $00
        .byte   $50
        .byte   $00
        .byte   $58
; In: A = occupancy id, Y = wTileBuffer offset. Ids < $FE: OccupantTiles[id&$7F] with palette 2
; (black, $2800) or 3 (red, bit 7, $2C00), Y += 2, carry set. $FE/$FF: carry clear (draw terrain).
PutOccupantTile:  phy
        cmp     #$FE
        bcs     @notOccupant
        bit     #$80
        bne     @redOccupant
        ldy     #$2800
        sty     z:UIDP(wScratch65)
        bra     @havePalette
@redOccupant:  and     #$7F
        ldy     #$2C00
        sty     z:UIDP(wScratch65)
@havePalette:  xba
        lda     #$00
        xba
        rep     #$20
        .a16
        asl     a
        phx
        tax
        lda     OccupantTiles,x
        plx
        ora     z:UIDP(wScratch65)
        ply
        sta     a:ABS16(wTileBuffer),y
        iny
        iny
        sep     #$20
        .a8
        sec
        rts

; ----------------------------------------------------------------------------
@notOccupant:  ply
        clc
        rts

; ----------------------------------------------------------------------------
; Black nest close-up base tilemap and object layer, then NMI VRAM job $0B.
DrawBlackNestViewJob:  jsr     DrawBlackNestBaseTilemap
        jsr     BuildBlackNestObjectLayer
        lda     #$0B
        sta     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; Black nest shade layer, then NMI VRAM job $0C.
DrawBlackNestShadeJob:  jsr     BuildBlackNestShadeLayer
        lda     #$0C
        sta     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; Red nest close-up base tilemap and object layer, then NMI VRAM job $0B.
DrawRedNestViewJob:  jsr     DrawRedNestBaseTilemap
        jsr     BuildRedNestObjectLayer
        lda     #$0B
        sta     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; Red nest shade layer, then NMI VRAM job $0C.
DrawRedNestShadeJob:  jsr     BuildRedNestShadeLayer
        lda     #$0C
        sta     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; DrawNestBaseTilemap at the black nest scroll.
DrawBlackNestBaseTilemap:  lda     z:UIDP(wBlackNestScrollX)
        sta     z:UIDP(wCellX)
        lda     z:UIDP(wBlackNestScrollY)
        sta     z:UIDP(wCellY)
        jsr     DrawNestBaseTilemap
        rts

; ----------------------------------------------------------------------------
; DrawNestBaseTilemap at the red nest scroll.
DrawRedNestBaseTilemap:  lda     z:UIDP(wRedNestScrollX)
        sta     z:UIDP(wCellX)
        lda     z:UIDP(wRedNestScrollY)
        sta     z:UIDP(wCellY)
        jsr     DrawNestBaseTilemap
        rts

; ----------------------------------------------------------------------------
; In: wCellX/Y = scroll. Copy 16x12 cells of the fixed nest background ($00:EF00, 64 wide) through
; the tile table at $04:F200 into wCloseUpBgMap. Both nests share this background.
DrawNestBaseTilemap:  jsr     NestCameraToMapIndex
        ldx     #$0000
        lda     #^NestBackground
        sta     z:UIDP(wTextPtr+2)
        lda     #^MetatileTable9
        sta     z:UIDP(wSaveSlotPtr+2)
        rep     #$20
        .a16
        lda     #.loword(NestBackground)
        sta     z:UIDP(wTextPtr)
        lda     #.loword(MetatileTable9)
        sta     z:UIDP(wSaveSlotPtr)
        sep     #$20
        .a8
        stz     z:UIDP(wTileRow)
@rowLoop:  stz     z:UIDP(wTileCol)
@colLoop:  lda     #$00
        xba
        lda     [wTextPtr-$7E0100],y
        iny
        phy
        rep     #$20
        .a16
        asl     a
        tay
        lda     [wSaveSlotPtr-$7E0100],y
        sta     a:ABS16(wCloseUpBgMap),x
        inx
        inx
        sep     #$20
        .a8
        ply
        inc     z:UIDP(wTileCol)
        lda     z:UIDP(wTileCol)
        cmp     #$10
        bne     @colLoop
        rep     #$20
        .a16
        txa
        clc
        adc     #$0020
        tax
        tya
        clc
        adc     #$0030
        tay
        sep     #$20
        .a8
        inc     z:UIDP(wTileRow)
        lda     z:UIDP(wTileRow)
        cmp     #$0C
        bne     @rowLoop
        rts

; ----------------------------------------------------------------------------
; Black nest overlay in wTileBuffer: occupant tiles, else PutNestTerrainTile.
BuildBlackNestObjectLayer:  lda     z:UIDP(wBlackNestScrollX)
        sta     z:UIDP(wCellX)
        lda     z:UIDP(wBlackNestScrollY)
        sta     z:UIDP(wCellY)
        jsl     f:CellIndex64
        ldy     #$0000
        stz     z:UIDP(wTileRow)
@rowLoop:  stz     z:UIDP(wTileCol)
@colLoop:  lda     f:wBlackNestOccupancy,x
        beq     @drawTerrain
        jsr     PutOccupantTile
        bcs     @nextCell
@drawTerrain:  lda     f:wBlackNestTerrain,x
        jsr     PutNestTerrainTile
@nextCell:  inx
        inc     z:UIDP(wTileCol)
        lda     z:UIDP(wTileCol)
        cmp     #$10
        bne     @colLoop
        rep     #$20
        .a16
        txa
        clc
        adc     #$0030
        tax
        tya
        clc
        adc     #$0020
        tay
        sep     #$20
        .a8
        inc     z:UIDP(wTileRow)
        lda     z:UIDP(wTileRow)
        cmp     #$0C
        bne     @rowLoop
        rts

; ----------------------------------------------------------------------------
; Red nest overlay in wTileBuffer: occupant tiles, else PutNestTerrainTile.
BuildRedNestObjectLayer:  lda     z:UIDP(wRedNestScrollX)
        sta     z:UIDP(wCellX)
        lda     z:UIDP(wRedNestScrollY)
        sta     z:UIDP(wCellY)
        jsl     f:CellIndex64
        ldy     #$0000
        stz     z:UIDP(wTileRow)
@rowLoop:  stz     z:UIDP(wTileCol)
@colLoop:  lda     f:wRedNestOccupancy,x
        beq     @drawTerrain
        jsr     PutOccupantTile
        bcs     @nextCell
@drawTerrain:  lda     f:wRedNestTerrain,x
        jsr     PutNestTerrainTile
@nextCell:  inx
        inc     z:UIDP(wTileCol)
        lda     z:UIDP(wTileCol)
        cmp     #$10
        bne     @colLoop
        rep     #$20
        .a16
        txa
        clc
        adc     #$0030
        tax
        tya
        clc
        adc     #$0020
        tay
        sep     #$20
        .a8
        inc     z:UIDP(wTileRow)
        lda     z:UIDP(wTileRow)
        cmp     #$0C
        bne     @rowLoop
        rts

; ----------------------------------------------------------------------------
; In: A = nest terrain, Y = wTileBuffer offset, X (pushed) = cell index. NestTerrainTiles[A]; tile
; $2B82 is replaced by a per-map tile (OverviewBorderTiles + wMapTableIndex); terrain $2E and $5D
; get one of four NestSpecialTiles by cell index & 3. Y += 2.
PutNestTerrainTile:  phx
        xba
        lda     #$00
        xba
        cmp     #$2E
        beq     @specialTile
        cmp     #$5D
        beq     @specialTile
        rep     #$20
        .a16
        asl     a
        tax
        lda     NestTerrainTiles,x
        cmp     #$2B82
        bne     @storeTile
        txa
        sec
        sbc     #$0038
        clc
        adc     a:ABS16(wMapTableIndex)
        tax
        lda     OverviewBorderTiles,x
@storeTile:  sta     a:ABS16(wTileBuffer),y
        iny
        iny
        sep     #$20
        .a8
        plx
        rts

; ----------------------------------------------------------------------------
@specialTile:  rep     #$20
        .a16
        lda     $01,s
        and     #$0003
        asl     a
        tax
        lda     NestSpecialTiles,x
        sta     a:ABS16(wTileBuffer),y
        iny
        iny
        sep     #$20
        .a8
        plx
        rts

; ----------------------------------------------------------------------------
; 4 tile words for nest terrain $2E/$5D, picked by cell index & 3
NestSpecialTiles:
        .byte   $A0
        .byte   $37
        .byte   $CE
        .byte   $37
        .byte   $E2
        .byte   $37
        .byte   $E4
        .byte   $37
; Black nest shade map in wShadeBuffer: each cell is 2x2 tiles of $2410 where terrain >= $4E
; (dug), $2400 elsewhere. (Walks the same cells as the red one, counting down.)
BuildBlackNestShadeLayer:  lda     z:UIDP(wBlackNestScrollX)
        sta     z:UIDP(wCellX)
        lda     z:UIDP(wBlackNestScrollY)
        sta     z:UIDP(wCellY)
        jsl     f:CellIndex64
        ldy     #$0000
        lda     #$0B
        sta     z:UIDP(wTileRow)
@rowLoop:  lda     #$0F
        sta     z:UIDP(wTileCol)
@colLoop:  lda     #$24
        xba
        lda     wBlackNestTerrain,x
        cmp     #$4E
        bcc     @unshaded
        lda     #$10
        bra     @haveShade
@unshaded:  lda     #$00
@haveShade:  rep     #$20
        .a16
        sta     a:ABS16(wShadeBuffer),y
        sta     a:ABS16(wShadeBuffer+2),y
        sta     a:ABS16(wShadeBuffer+$40),y
        sta     a:ABS16(wShadeBuffer+$42),y
        iny
        iny
        iny
        iny
        sep     #$20
        .a8
        dec     z:UIDP(wTileCol)
        bpl     @colLoop
        rep     #$20
        .a16
        tya
        clc
        adc     #$0040
        tay
        txa
        clc
        adc     #$0030
        tax
        sep     #$20
        .a8
        dec     z:UIDP(wTileRow)
        bpl     @rowLoop
        rts

; ----------------------------------------------------------------------------
; Red nest shade map in wShadeBuffer, as BuildBlackNestShadeLayer.
BuildRedNestShadeLayer:  lda     z:UIDP(wRedNestScrollX)
        sta     z:UIDP(wCellX)
        lda     z:UIDP(wRedNestScrollY)
        sta     z:UIDP(wCellY)
        jsl     f:CellIndex64
        ldy     #$0000
        stz     z:UIDP(wTileRow)
@rowLoop:  stz     z:UIDP(wTileCol)
@colLoop:  lda     f:wRedNestTerrain,x
        cmp     #$4E
        bcc     @unshaded
        lda     #$10
        bra     @haveShade
@unshaded:  lda     #$00
@haveShade:  xba
        lda     #$24
        xba
        rep     #$20
        .a16
        sta     a:ABS16(wShadeBuffer),y
        sta     a:ABS16(wShadeBuffer+2),y
        sta     a:ABS16(wShadeBuffer+$40),y
        sta     a:ABS16(wShadeBuffer+$42),y
        iny
        iny
        iny
        iny
        sep     #$20
        .a8
        inc     z:UIDP(wTileCol)
        lda     z:UIDP(wTileCol)
        cmp     #$10
        bne     @colLoop
        rep     #$20
        .a16
        tya
        clc
        adc     #$0040
        tay
        txa
        clc
        adc     #$0030
        tax
        sep     #$20
        .a8
        inc     z:UIDP(wTileRow)
        lda     z:UIDP(wTileRow)
        cmp     #$0C
        bne     @rowLoop
        rts

; ----------------------------------------------------------------------------
; Build wSurfaceTerrain (128x64) for wMapNumber: each byte of the map's tile-index map ($04:FF00/FF10)
; through its terrain table ($04:FF30/FF40).
BuildSurfaceTerrain:
        lda     #$00
        xba
        lda     a:ABS16(wMapNumber)
        tax
        lda     f:SurfaceMapBanks,x
        sta     z:UIDP(wTextPtr+2)
        lda     f:TerrainTableBanks,x
        sta     z:UIDP(wSaveSlotPtr+2)
        txa
        asl     a
        tax
        rep     #$20
        .a16
        lda     f:SurfaceMapPtrs,x
        sta     z:UIDP(wTextPtr)
        lda     f:TerrainTablePtrs,x
        sta     z:UIDP(wSaveSlotPtr)
        sep     #$20
        .a8
        ldx     #$0000
        stz     z:UIDP(wTileRow)
@rowLoop:  stz     z:UIDP(wTileCol)
@colLoop:  lda     #$00
        xba
        lda     [wTextPtr-$7E0100]
        inc     z:UIDP(wTextPtr)
        bne     @noCarry
        inc     z:UIDP(wTextPtr+1)
@noCarry:  tay
        lda     [wSaveSlotPtr-$7E0100],y
        sta     wSurfaceTerrain,x
        inx
        inc     z:UIDP(wTileCol)
        lda     z:UIDP(wTileCol)
        cmp     #$80
        bne     @colLoop
        inc     z:UIDP(wTileRow)
        lda     z:UIDP(wTileRow)
        cmp     #$40
        bne     @rowLoop
        rts

; ----------------------------------------------------------------------------
; Y = wCellY*128 + wCellX.
CameraToMapIndex:
        lda     z:UIDP(wCellY)
        xba
        lda     z:UIDP(wCellX)
        asl     a
        rep     #$20
        .a16
        lsr     a
        sep     #$20
        .a8
        tay
        rts

; ----------------------------------------------------------------------------
; Y = wCellY*64 + (wCellX & $3F).
NestCameraToMapIndex:  lda     z:UIDP(wCellY)
        xba
        lda     z:UIDP(wCellX)
        and     #$3F
        asl     a
        asl     a
        rep     #$20
        .a16
        lsr     a
        lsr     a
        sep     #$20
        .a8
        tay
        rts

; ----------------------------------------------------------------------------
        ; Unreferenced: CellIndexScent returning Y
        lda     z:UIDP(wCellY)
        lsr     a
        xba
        lda     z:UIDP(wCellX)
        asl     a
        rep     #$20
        .a16
        lsr     a
        lsr     a
        sep     #$20
        .a8
        tay
        rts

; ----------------------------------------------------------------------------
