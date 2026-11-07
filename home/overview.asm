; Overview map drawing, cell index helpers, close-up tilemap and surface terrain build.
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
; surface cell colour: occupant colour or terrain colour (X=$B4)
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
; nest overview cell colour; $BA>=$10 black nest else red nest (X=$B8)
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
; colour from wBlackNestScent intensity (X=$B6), $01 if none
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
; colour from wRedNestScent intensity (X=$B6), $01 if none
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
; occupant/terrain $48 colour else wBlackTrailScent intensity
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
; occupant/terrain $48 colour else wRedTrailScent intensity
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
; draw surface close-up base tilemap and queue NMI VRAM job 9
DrawCloseUpTilemapJob:  jsr     DrawCloseUpTilemap
        lda     #$09
        sta     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; build surface occupant/terrain overlay and queue NMI VRAM job z:UIDP(wNmitimenShadow)
DrawSurfaceObjectsJob:  jsr     BuildSurfaceObjectLayer
        lda     #$0A
        sta     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
DrawCloseUpTilemap:
        lda     #$00
        xba
        lda     a:ABS16(wMapNumber)
        tax
        lda     $4FF00,x
        sta     z:UIDP(wTextPtr+2)
        lda     $4FF60,x
        sta     z:UIDP(wSaveSlotPtr+2)
        txa
        asl     a
        tax
        rep     #$20
        .a16
        lda     $4FF10,x
        sta     z:UIDP(wTextPtr)
        lda     $4FF70,x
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
; build 16x12 surface overlay in $1400 from occupancy/terrain (with scent tiles) at camera $0C/$0D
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
; write terrain tile for A to $1400,y, substituting scent tiles when wScentView active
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
; per-wScentView pointers to scent maps in bank $7F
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
; A=occupant; write ant tile (black/red palette by bit7) to $1400,y; carry set if drawn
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
; draw black nest close-up base+overlay and queue NMI VRAM job z:UIDP(wMainMode)
DrawBlackNestViewJob:  jsr     DrawBlackNestBaseTilemap
        jsr     BuildBlackNestObjectLayer
        lda     #$0B
        sta     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; build black nest shade layer and queue NMI VRAM job $0C
DrawBlackNestShadeJob:  jsr     BuildBlackNestShadeLayer
        lda     #$0C
        sta     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; draw red nest close-up base+overlay and queue NMI VRAM job z:UIDP(wMainMode)
DrawRedNestViewJob:  jsr     DrawRedNestBaseTilemap
        jsr     BuildRedNestObjectLayer
        lda     #$0B
        sta     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; build red nest shade layer and queue NMI VRAM job $0C
DrawRedNestShadeJob:  jsr     BuildRedNestShadeLayer
        lda     #$0C
        sta     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; draw nest base tilemap at black nest camera $0E/$0F
DrawBlackNestBaseTilemap:  lda     z:UIDP(wBlackNestScrollX)
        sta     z:UIDP(wCellX)
        lda     z:UIDP(wBlackNestScrollY)
        sta     z:UIDP(wCellY)
        jsr     DrawNestBaseTilemap
        rts

; ----------------------------------------------------------------------------
; draw nest base tilemap at red nest camera $10/$11
DrawRedNestBaseTilemap:  lda     z:UIDP(wRedNestScrollX)
        sta     z:UIDP(wCellX)
        lda     z:UIDP(wRedNestScrollY)
        sta     z:UIDP(wCellY)
        jsr     DrawNestBaseTilemap
        rts

; ----------------------------------------------------------------------------
; copy 16x12 nest tiles from $04:EF00 via $04:F200 into wCloseUpBgMap at $93/$94
DrawNestBaseTilemap:  jsr     NestCameraToMapIndex
        ldx     #$0000
        lda     #$00
        sta     z:UIDP(wTextPtr+2)
        lda     #$04
        sta     z:UIDP(wSaveSlotPtr+2)
        rep     #$20
        .a16
        lda     #$EF00
        sta     z:UIDP(wTextPtr)
        lda     #$F200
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
; build 16x12 black nest overlay in $1400 from occupancy/terrain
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
; build 16x12 red nest overlay in $1400 from occupancy/terrain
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
; write nest terrain tile for A to $1400,y (animated/special tiles for $2E/$5D)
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
; 4 tile words for nest terrain $2E/$5D chosen by X&3
NestSpecialTiles:
        .byte   $A0
        .byte   $37
        .byte   $CE
        .byte   $37
        .byte   $E2
        .byte   $37
        .byte   $E4
        .byte   $37
; build 2x2-per-cell shade map in $1800 from black nest terrain (>=$4E dug)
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
; build 2x2-per-cell shade map in $1800 from red nest terrain (>=$4E dug)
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
BuildSurfaceTerrain:
        lda     #$00
        xba
        lda     a:ABS16(wMapNumber)
        tax
        lda     $4FF00,x
        sta     z:UIDP(wTextPtr+2)
        lda     $4FF30,x
        sta     z:UIDP(wSaveSlotPtr+2)
        txa
        asl     a
        tax
        rep     #$20
        .a16
        lda     $4FF10,x
        sta     z:UIDP(wTextPtr)
        lda     $4FF40,x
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
; Y = 64-wide nest map index from $93/$94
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
