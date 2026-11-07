; engine/yellow_ant/carry.asm -- yellow ant: occupancy, pick up and drop (food, pebbles, eggs), energy


; wYAClearOccLayer = layer, EFEB/EFED = x,y, EFEF = kind, EFF1 = heading: removes the yellow ant's markers ($FF at the cell; a queen ($60) also $FE one cell behind)
YA_ClearOccupancy:
        lda     a:ABS16(wYAClearOccX)
        sta     a:ABS16(wCellClearX)
        lda     a:ABS16(wYAClearOccY)
        sta     a:ABS16(wCellClearY)
        lda     a:ABS16(wYAClearOccLayer)
        sta     a:ABS16(wCellClearLayer)
        lda     #$00FF
        sta     a:ABS16(wCellClearMarker)
        jsl     Cell_ClearOccupantIfMatch
        lda     a:ABS16(wYAClearOccKind)
        cmp     #$0060
        bne     @done
        lda     a:ABS16(wYAClearOccHeading)
        eor     #$0004
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wYAClearOccX)
        sta     a:ABS16(wCellClearX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wYAClearOccY)
        sta     a:ABS16(wCellClearY)
        lda     a:ABS16(wYAClearOccLayer)
        sta     a:ABS16(wCellClearLayer)
        lda     #$00FE
        sta     a:ABS16(wCellClearMarker)
        jsl     Cell_ClearOccupantIfMatch
@done:  rtl

; wYASetTailLayer = layer, F029/F02B = x,y, F02D = heading, F02F = marker ($FF becomes $FE): writes the marker one cell behind (heading^4) of the queen
YA_SetTailOccupancy:
        lda     a:ABS16(wYASetTailMarker)
        cmp     #$00FF
        bne     @marker_fe
        lda     #$00FE
        bra     @store_marker
@marker_fe:  lda     a:ABS16(wYASetTailMarker)
@store_marker:  sta     a:ABS16(wCellSetMarker)
        lda     a:ABS16(wYASetTailHeading)
        eor     #$0004
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wYASetTailX)
        sta     a:ABS16(wCellSetX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wYASetTailY)
        sta     a:ABS16(wCellSetY)
        lda     a:ABS16(wYASetTailLayer)
        sta     a:ABS16(wCellSetLayer)
        jsl     Cell_SetOccupancy
        rtl

; wYASetOccLayer = layer, F01D = x, F01F (Yard_SectionSim alias) = y, F021 = kind, F023 = heading, F025 = marker: writes the marker into the occupancy map (queen also the tail marker); if marker != 0 stores layer/x/y/kind/heading into the yellow ant; A = result of Cell_SetOccupancy
YA_SetOccupancyAndPos:
        lda     a:ABS16(wYASetOccLayer)
        ldx     a:ABS16(wYASetOccX)
        ldy     a:ABS16(wYASetOccY)
        jsl     Layer_InBounds
        cmp     #$0000
        beq     @done
        lda     a:ABS16(wYASetOccLayer)
        sta     a:ABS16(wCellSetLayer)
        lda     a:ABS16(wYASetOccX)
        sta     a:ABS16(wCellSetX)
        lda     a:ABS16(wYASetOccY)
        sta     a:ABS16(wCellSetY)
        lda     a:ABS16(wYASetOccMarker)
        sta     a:ABS16(wCellSetMarker)
        jsl     Cell_SetOccupancy
        sta     a:ABS16(wSnailSpawnTempMapIdx)
        lda     a:ABS16(wYASetOccKind)
        cmp     #$0060
        bne     @update_yellow
        lda     a:ABS16(wYASetOccLayer)
        sta     a:ABS16(wYASetTailLayer)
        lda     a:ABS16(wYASetOccX)
        sta     a:ABS16(wYASetTailX)
        lda     a:ABS16(wYASetOccY)
        sta     a:ABS16(wYASetTailY)
        lda     a:ABS16(wYASetOccHeading)
        sta     a:ABS16(wYASetTailHeading)
        lda     a:ABS16(wYASetOccMarker)
        sta     a:ABS16(wYASetTailMarker)
        jsl     YA_SetTailOccupancy
@update_yellow:  lda     a:ABS16(wYASetOccMarker)
        beq     @done
        lda     a:ABS16(wYASetOccX)
        sta     z:SIMDP(wYellowX)
        lda     a:ABS16(wYASetOccY)
        sta     z:SIMDP(wYellowY)
        lda     a:ABS16(wYASetOccHeading)
        sta     z:SIMDP(wYellowHeading)
        lda     a:ABS16(wYASetOccKind)
        sta     z:SIMDP(wYellowKind)
        lda     a:ABS16(wYASetOccLayer)
        sta     z:SIMDP(wYellowLayer)
@done:  lda     a:ABS16(wSnailSpawnTempMapIdx)
        rtl

; wYAMoveToLayer = layer (0 means 1), F003/F005 = x,y, F007 = kind, F009 = heading: clears the yellow ant's old cell markers then places it at the new position (YA_SetOccupancyAndPos); A = that result
YA_MoveTo:
        lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYAClearOccLayer)
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wYAClearOccX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wYAClearOccY)
        lda     z:SIMDP(wYellowKind)
        sta     a:ABS16(wYAClearOccKind)
        lda     z:SIMDP(wYellowHeading)
        sta     a:ABS16(wYAClearOccHeading)
        jsl     YA_ClearOccupancy
        lda     a:ABS16(wYAMoveToLayer)
        bne     @layer_ok
        lda     #$0001
@layer_ok:  sta     a:ABS16(wYASetOccLayer)
        lda     a:ABS16(wYAMoveToX)
        sta     a:ABS16(wYASetOccX)
        lda     a:ABS16(wYAMoveToY)
        sta     a:ABS16(wYASetOccY)
        lda     a:ABS16(wYAMoveToKind)
        sta     a:ABS16(wYASetOccKind)
        lda     a:ABS16(wYAMoveToHeading)
        sta     a:ABS16(wYASetOccHeading)
        lda     #$00FF
        sta     a:ABS16(wYASetOccMarker)
        jsl     YA_SetOccupancyAndPos
        rtl

; Drops carried food (kind $18/$38) near the yellow ant toward the target wYACarryTargetX/F3C9 (layer wYACarryLayer, ant pos F3C3/F3C5): tries the 8 neighbours in turn order, then its own cell; adds to a food pile (tile & 3 < 3 -> +1) or starts a new $10 pile; kind &= $F7; A = 1 dropped / 0
YA_DropFood:
        lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_WORKER_FOOD
        beq     @carrying_food
        cmp     #YA_KIND_SOLDIER_FOOD
        beq     @carrying_food
        lda     #$0000
        jmp     @done

; ----------------------------------------------------------------------------
@carrying_food:  lda     #$0000
        sta     a:ABS16(wYACarryFound)
        lda     a:ABS16(wYACarryX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wYACarryY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wYACarryTargetX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wYACarryTargetY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DirToTarget
        sta     a:ABS16(wYACarryBaseDir)
        cmp     #$0000
        beq     @use_heading
        bmi     @use_heading
        dec     a:ABS16(wYACarryBaseDir)
        bra     @start_scan
@use_heading:  lda     z:SIMDP(wYellowHeading)
        sta     a:ABS16(wYACarryBaseDir)
@start_scan:  lda     #$0000
        sta     a:ABS16(wYACarryTryIndex)
@scan_loop:  lda     a:ABS16(wYACarryTryIndex)
        cmp     #$0008
        bne     @check_found
        jmp     @try_own_cell

; ----------------------------------------------------------------------------
@check_found:  lda     a:ABS16(wYACarryFound)
        beq     @try_dir
        jmp     @try_own_cell

; ----------------------------------------------------------------------------
@try_dir:  lda     a:ABS16(wYACarryTryIndex)
        asl     a
        tax
        lda     f:::Bank02::HeadingTryOffsets,x
        clc
        adc     a:ABS16(wYACarryBaseDir)
        and     #$0007
        sta     a:ABS16(wYACarryProbeDir)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wYACarryX)
        sta     a:ABS16(wYACarryProbeX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wYACarryY)
        sta     a:ABS16(wYACarryProbeY)
        lda     a:ABS16(wYACarryLayer)
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        jsl     Layer_InBounds
        cmp     #$0000
        beq     @next_dir
        lda     a:ABS16(wYACarryLayer)
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        jsl     Cell_GetOccupant
        bpl     @next_dir               ; occupied ($FFFF = empty)
; top up a pile that holds < 3 extra units, else start a pile on an open cell (or on terrain $38, ?)
        lda     a:ABS16(wYACarryLayer)
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        jsl     Cell_GetTerrain
        sta     a:ABS16(wYADropTerrain)
        tax
        lda     a:ABS16(wYACarryLayer)
        jsl     Tile_IsFood
        cmp     #$0000
        beq     @not_food_tile
        lda     a:ABS16(wYADropTerrain)
        and     #$0003
        cmp     #$0003
        bcs     @not_food_tile
        inc     a:ABS16(wYADropTerrain)
        lda     #$0001
        sta     a:ABS16(wYACarryFound)
        bra     @next_dir
@not_food_tile:  lda     a:ABS16(wYACarryLayer)
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        jsl     Cell_IsOpen
        cmp     #$0000
        bne     @new_pile
        lda     a:ABS16(wYADropTerrain)
        cmp     #$0038
        bne     @next_dir
@new_pile:  lda     #$0010
        sta     a:ABS16(wYADropTerrain)
        lda     #$0001
        sta     a:ABS16(wYACarryFound)
@next_dir:  inc     a:ABS16(wYACarryTryIndex)
        jmp     @scan_loop

; ----------------------------------------------------------------------------
@try_own_cell:  lda     a:ABS16(wYACarryFound)
        bne     @after_try
        lda     a:ABS16(wYACarryBaseDir)
        sta     a:ABS16(wYACarryProbeDir)
        lda     a:ABS16(wYACarryX)
        sta     a:ABS16(wYACarryProbeX)
        tax
        lda     a:ABS16(wYACarryY)
        sta     a:ABS16(wYACarryProbeY)
        tay
        lda     a:ABS16(wYACarryLayer)
        jsl     Layer_InBounds
        cmp     #$0000
        beq     @after_try
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        lda     a:ABS16(wYACarryLayer)
        jsl     Cell_GetTerrain
        sta     a:ABS16(wYADropTerrain)
        tax
        lda     a:ABS16(wYACarryLayer)
        jsl     Tile_IsFood
        cmp     #$0000
        beq     @own_not_food_tile
        lda     a:ABS16(wYADropTerrain)
        and     #$0003
        cmp     #$0003
        bcs     @own_not_food_tile
        inc     a:ABS16(wYADropTerrain)
        lda     #$0001
        sta     a:ABS16(wYACarryFound)
        bra     @after_try
@own_not_food_tile:  ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        lda     a:ABS16(wYACarryLayer)
        jsl     Cell_IsOpen
        cmp     #$0000
        bne     @own_new_pile
        lda     a:ABS16(wYADropTerrain)
        cmp     #$0038
        bne     @after_try
@own_new_pile:  lda     #$0010
        sta     a:ABS16(wYADropTerrain)
        lda     #$0001
        sta     a:ABS16(wYACarryFound)
@after_try:  lda     a:ABS16(wYACarryFound)
        beq     @return_found
        lda     a:ABS16(wYACarryProbeDir)
        sta     z:SIMDP(wYellowHeading)
        lda     a:ABS16(wYACarryLayer)
        cmp     #$0001
        beq     @surface_drop
        bcs     @nest_drop
@surface_drop:  ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        jsl     ::Bank02::Surface_DropFood
        bra     @clear_carry
@nest_drop:  lda     a:ABS16(wYACarryLayer)
        sta     a:ABS16(wCellTerrainLayer)
        lda     a:ABS16(wYACarryProbeX)
        sta     a:ABS16(wCellTerrainX)
        lda     a:ABS16(wYACarryProbeY)
        sta     a:ABS16(wCellTerrainY)
        lda     a:ABS16(wYADropTerrain)
        sta     a:ABS16(wCellTerrainTile)
        jsl     Cell_SetTerrain
        lda     a:ABS16(wYACarryLayer)
        cmp     #$0002
        bne     @red_food_count
        inc     a:ABS16(wBlackNestFood)
        bra     @clear_carry
@red_food_count:  inc     a:ABS16(wRedNestFood)
@clear_carry:  lda     z:SIMDP(wYellowKind)
        and     #$00F7
        sta     z:SIMDP(wYellowKind)
@return_found:  lda     a:ABS16(wYACarryFound)
@done:  rtl

; A = layer, X,Y: puts a pebble: surface -> tile $51 (a nest entrance column also plugs the nest cell with $31); nest -> tile $30, or $31 + surface tile $51 at the entrance if the cell is the nest exit
Cell_PlacePebble:
        sta     a:ABS16(wCellPlacePebbleArgLayer)
        stx     a:ABS16(wCellPlacePebbleArgX)
        sty     a:ABS16(wCellPlacePebbleArgY)
        cmp     #$0001
        beq     @surface
        bcs     @nest
@surface:  jsl     Cell_IsNestExit
        cmp     #$0000
        beq     @set_surface_pebble
        lda     a:ABS16(wCellPlacePebbleArgX)
        cmp     #$0040
        bcs     @check_red_entrance
        lda     a:ABS16(wCellPlacePebbleArgY)
        asl     a
        tax
        lda     a:ABS16(wBlackEntranceXByRow),x
        cmp     a:ABS16(wCellPlacePebbleArgX)
        bne     @check_red_entrance
        ldx     a:ABS16(wCellPlacePebbleArgY)
        ldy     #$0000
        jsl     ::Bank02::MapIndex64
        sep     #$20
        .a8
        lda     #$31
        sta     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        bra     @set_surface_pebble
@check_red_entrance:  lda     a:ABS16(wCellPlacePebbleArgY)
        asl     a
        tax
        lda     a:ABS16(wRedEntranceXByRow),x
        cmp     a:ABS16(wCellPlacePebbleArgX)
        bne     @set_surface_pebble
        ldx     a:ABS16(wCellPlacePebbleArgY)
        ldy     #$0000
        jsl     ::Bank02::MapIndex64
        sep     #$20
        .a8
        lda     #$31
        sta     a:ABS16(wRedNestTerrain),x
        rep     #$20
@set_surface_pebble:  .a16
        lda     #$0051
        sta     a:ABS16(wCellPlacePebbleTile)
        bra     @store_tile
@nest:  jsl     Cell_IsNestExit
        cmp     #$0000
        beq     @loose_pebble
        lda     a:ABS16(wCellPlacePebbleArgX)
        asl     a
        tax
        lda     a:ABS16(wCellPlacePebbleArgLayer)
        cmp     #$0002
        bne     @red_entrance_x
        lda     a:ABS16(wBlackEntranceXByRow),x
        bra     @got_entrance_x
@red_entrance_x:  lda     a:ABS16(wRedEntranceXByRow),x
@got_entrance_x:  sta     a:ABS16(wCellPlacePebbleEntranceX)
        tax
        ldy     a:ABS16(wCellPlacePebbleArgX)
        jsl     ::Bank02::MapIndex128
        sep     #$20
        .a8
        lda     #TERRAIN_PEBBLE
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        lda     #$0031
        sta     a:ABS16(wCellPlacePebbleTile)
        bra     @store_tile
@loose_pebble:  lda     #$0030
        sta     a:ABS16(wCellPlacePebbleTile)
@store_tile:  lda     a:ABS16(wCellPlacePebbleArgLayer)
        sta     a:ABS16(wCellTerrainLayer)
        lda     a:ABS16(wCellPlacePebbleArgX)
        sta     a:ABS16(wCellTerrainX)
        lda     a:ABS16(wCellPlacePebbleArgY)
        sta     a:ABS16(wCellTerrainY)
        lda     a:ABS16(wCellPlacePebbleTile)
        sta     a:ABS16(wCellTerrainTile)
        jsl     Cell_SetTerrain
        rtl

; Drops a carried pebble (kind $28/$48) on a free neighbour cell (or the nest entrance) toward the target; calls Cell_PlacePebble, kind -= $18; A = 1 dropped / 0
YA_DropPebble:
        lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_WORKER_PEBBLE
        beq     @carrying_pebble
        cmp     #YA_KIND_SOLDIER_PEBBLE
        beq     @carrying_pebble
        lda     #$0000
        jmp     @done

; ----------------------------------------------------------------------------
@carrying_pebble:  lda     #$0000
        sta     a:ABS16(wYACarryFound)
        lda     a:ABS16(wYACarryX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wYACarryY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wYACarryTargetX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wYACarryTargetY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DirToTarget
        sta     a:ABS16(wYACarryBaseDir)
        cmp     #$0000
        beq     @use_heading
        bmi     @use_heading
        dec     a:ABS16(wYACarryBaseDir)
        bra     @start_scan
@use_heading:  lda     z:SIMDP(wYellowHeading)
@start_scan:  lda     #$0000
        sta     a:ABS16(wYACarryTryIndex)
@scan_loop:  lda     a:ABS16(wYACarryTryIndex)
        cmp     #$0008
        bne     @check_found
        jmp     @try_own_cell

; ----------------------------------------------------------------------------
@check_found:  lda     a:ABS16(wYACarryFound)
        beq     @try_dir
        jmp     @try_own_cell

; ----------------------------------------------------------------------------
@try_dir:  lda     a:ABS16(wYACarryTryIndex)
        asl     a
        tax
        lda     f:::Bank02::HeadingTryOffsets,x
        clc
        adc     a:ABS16(wYACarryBaseDir)
        and     #$0007
        sta     a:ABS16(wYACarryProbeDir)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wYACarryX)
        sta     a:ABS16(wYACarryProbeX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wYACarryY)
        sta     a:ABS16(wYACarryProbeY)
        lda     a:ABS16(wYACarryLayer)
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        jsl     Layer_InBounds
        cmp     #$0000
        beq     @next_dir
        lda     a:ABS16(wYACarryLayer)
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        jsl     Cell_GetOccupant
        bpl     @next_dir
        lda     a:ABS16(wYACarryLayer)
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        jsl     Cell_IsOpen
        cmp     #$0000
        beq     @not_open
        lda     #$0001
        sta     a:ABS16(wYACarryFound)
        bra     @next_dir
@not_open:  lda     a:ABS16(wYACarryLayer)
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        jsl     Cell_GetTerrain
        sta     a:ABS16(wYADropTerrain)
        tax
        lda     a:ABS16(wYACarryLayer)
        jsl     Tile_IsFood
        cmp     #$0000
        bne     @next_dir
        lda     a:ABS16(wYACarryLayer)
        ldx     a:ABS16(wYADropTerrain)
        jsl     Tile_IsPebble
        cmp     #$0000
        bne     @next_dir
        lda     a:ABS16(wYACarryLayer)
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        jsl     Cell_IsNestExit
        cmp     #$0000
        bne     @found
        lda     a:ABS16(wYADropTerrain)
        cmp     #$0038
        bne     @next_dir
@found:  lda     #$0001
        sta     a:ABS16(wYACarryFound)
@next_dir:  inc     a:ABS16(wYACarryTryIndex)
        jmp     @scan_loop

; ----------------------------------------------------------------------------
@try_own_cell:  lda     a:ABS16(wYACarryFound)
        beq     @own_check
        jmp     @finish

; ----------------------------------------------------------------------------
@own_check:  lda     a:ABS16(wYACarryBaseDir)
        sta     a:ABS16(wYACarryProbeDir)
        lda     a:ABS16(wYACarryX)
        sta     a:ABS16(wYACarryProbeX)
        tax
        lda     a:ABS16(wYACarryY)
        sta     a:ABS16(wYACarryProbeY)
        tay
        lda     a:ABS16(wYACarryLayer)
        jsl     Layer_InBounds
        cmp     #$0000
        beq     @finish
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        lda     a:ABS16(wYACarryLayer)
        jsl     Cell_IsOpen
        cmp     #$0000
        beq     @own_not_open
        lda     #$0001
        bra     @finish
@own_not_open:  ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        lda     a:ABS16(wYACarryLayer)
        jsl     Cell_GetTerrain
        sta     a:ABS16(wYADropTerrain)
        tax
        lda     a:ABS16(wYACarryLayer)
        jsl     Tile_IsFood
        cmp     #$0000
        bne     @finish
        ldx     a:ABS16(wYADropTerrain)
        lda     a:ABS16(wYACarryLayer)
        jsl     Tile_IsPebble
        cmp     #$0000
        bne     @finish
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        lda     a:ABS16(wYACarryLayer)
        jsl     Cell_IsNestExit
        cmp     #$0000
        bne     @own_found
        lda     a:ABS16(wYADropTerrain)
        cmp     #$0038
        bne     @finish
@own_found:  lda     #$0001
        sta     a:ABS16(wYACarryFound)
@finish:  lda     a:ABS16(wYACarryFound)
        beq     @return_found
        lda     a:ABS16(wYACarryProbeDir)
        sta     z:SIMDP(wYellowHeading)
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        lda     a:ABS16(wYACarryLayer)
        jsl     Cell_PlacePebble
        lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_WORKER_PEBBLE
        beq     @sub_kind
        cmp     #YA_KIND_SOLDIER_PEBBLE
        bne     @return_found
@sub_kind:  lda     z:SIMDP(wYellowKind)
        sec
        sbc     #$0018
        sta     z:SIMDP(wYellowKind)
@return_found:  lda     a:ABS16(wYACarryFound)
@done:  rtl

; Drops a carried egg/larva (kind $08): finds a free neighbour cell, spawns the creature with wYellowCarriedFlags (colour bit set for the nest's colony) as state 8 via Creature_Spawn; kind = $10, carried flags = $FD; A = 1 dropped / 0
YA_DropEgg:
        lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_EGG_CARRY
        beq     @carrying_egg
        lda     #$0000
        jmp     @done

; ----------------------------------------------------------------------------
@carrying_egg:  lda     #$0000
        sta     a:ABS16(wYACarryFound)
        lda     a:ABS16(wYACarryX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wYACarryY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wYACarryTargetX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wYACarryTargetY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DirToTarget
        sta     a:ABS16(wYACarryBaseDir)
        cmp     #$0000
        beq     @use_heading
        bmi     @use_heading
        dec     a
        bra     @store_dir
@use_heading:  lda     z:SIMDP(wYellowHeading)
@store_dir:  sta     a:ABS16(wYACarryBaseDir)
        lda     #$0000
        sta     a:ABS16(wYACarryTryIndex)
@scan_loop:  lda     a:ABS16(wYACarryTryIndex)
        cmp     #$0008
        bne     @check_found
        jmp     @try_own_cell

; ----------------------------------------------------------------------------
@check_found:  lda     a:ABS16(wYACarryFound)
        bne     @try_own_cell
        lda     a:ABS16(wYACarryTryIndex)
        asl     a
        tax
        lda     f:::Bank02::HeadingTryOffsets,x
        clc
        adc     a:ABS16(wYACarryBaseDir)
        and     #$0007
        sta     a:ABS16(wYACarryProbeDir)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wYACarryX)
        sta     a:ABS16(wYACarryProbeX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wYACarryY)
        sta     a:ABS16(wYACarryProbeY)
        lda     a:ABS16(wYACarryLayer)
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        jsl     Layer_InBounds
        cmp     #$0000
        beq     @next_dir
        lda     a:ABS16(wYACarryLayer)
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        jsl     Cell_GetOccupant
        bpl     @next_dir
        lda     a:ABS16(wYACarryLayer)
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        jsl     Cell_IsOpen
        cmp     #$0000
        bne     @found
        lda     a:ABS16(wYACarryLayer)
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        jsl     Cell_GetTerrain
        cmp     #$0038
        bne     @next_dir
@found:  lda     #$0001
        sta     a:ABS16(wYACarryFound)
@next_dir:  inc     a:ABS16(wYACarryTryIndex)
        jmp     @scan_loop

; ----------------------------------------------------------------------------
@try_own_cell:  lda     a:ABS16(wYACarryFound)
        bne     @check_spawn
        lda     a:ABS16(wYACarryBaseDir)
        sta     a:ABS16(wYACarryProbeDir)
        lda     a:ABS16(wYACarryX)
        sta     a:ABS16(wYACarryProbeX)
        tax
        lda     a:ABS16(wYACarryY)
        sta     a:ABS16(wYACarryProbeY)
        tay
        lda     a:ABS16(wYACarryLayer)
        jsl     Layer_InBounds
        cmp     #$0000
        beq     @check_spawn
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        lda     a:ABS16(wYACarryLayer)
        jsl     Cell_IsOpen
        cmp     #$0000
        bne     @own_found
        ldx     a:ABS16(wYACarryProbeX)
        ldy     a:ABS16(wYACarryProbeY)
        lda     a:ABS16(wYACarryLayer)
        jsl     Cell_GetTerrain
        cmp     #$0038
        bne     @check_spawn
@own_found:  lda     #$0001
        sta     a:ABS16(wYACarryFound)
@check_spawn:  lda     a:ABS16(wYACarryFound)
        beq     @check_placed
        lda     a:ABS16(wYACarryLayer)
        sta     a:ABS16(wSpawnLayer)
        lda     a:ABS16(wYACarryProbeX)
        sta     a:ABS16(wSpawnX)
        lda     a:ABS16(wYACarryProbeY)
        sta     a:ABS16(wSpawnY)
        lda     z:SIMDP(wYellowCarriedFlags)
        sta     a:ABS16(wSpawnFlags)
        lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_BLACK_NEST
        bne     @check_red
        lda     a:ABS16(wSpawnFlags)
        and     #$007F
        sta     a:ABS16(wSpawnFlags)
        bra     @spawn
@check_red:  cmp     #$0003
        bne     @spawn
        lda     a:ABS16(wSpawnFlags)
        ora     #$0080
        sta     a:ABS16(wSpawnFlags)
@spawn:  lda     #$0008
        sta     a:ABS16(wSpawnState)
        stz     a:ABS16(wSpawnAux)
        jsl     Creature_Spawn
@check_placed:  lda     a:ABS16(wYACarryFound)
        beq     @return_found
        lda     a:ABS16(wYACarryProbeDir)
        sta     z:SIMDP(wYellowHeading)
        lda     #YA_KIND_WORKER
        sta     z:SIMDP(wYellowKind)
        lda     #$00FD
        sta     z:SIMDP(wYellowCarriedFlags)
        lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYASetOccLayer)
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wYASetOccX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wYASetOccY)
        lda     z:SIMDP(wYellowKind)
        sta     a:ABS16(wYASetOccKind)
        lda     z:SIMDP(wYellowHeading)
        sta     a:ABS16(wYASetOccHeading)
        lda     #$00FF
        sta     a:ABS16(wYASetOccMarker)
        jsl     YA_SetOccupancyAndPos
@return_found:  lda     a:ABS16(wYACarryFound)
@done:  rtl
; Yellow ant lifts a pebble (A547 tile): kind += $18; lifting from an entrance column re-opens the nest
; cell ($18 in wBlackNestTerrain / wRedNestTerrain).
YA_TryPickPebble:
        sta     a:ABS16(wYATryPickArgLayer)
        stx     a:ABS16(wYATryPickArgX)
        sty     a:ABS16(wYATryPickArgY)
        lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_WORKER
        beq     @unladen
        cmp     #YA_KIND_SOLDIER
        beq     @unladen
        lda     #$0000
        jmp     @done

; ----------------------------------------------------------------------------
@unladen:  stz     a:ABS16(wYATryPickPebbleResult)
        lda     a:ABS16(wYATryPickArgLayer)
        jsl     Cell_GetTerrain
        sta     a:ABS16(wYATryPickTerrain)
        lda     a:ABS16(wYATryPickArgLayer)
        cmp     #$0001
        beq     @surface
        bcc     @surface
        jmp     @nest

; ----------------------------------------------------------------------------
@surface:  ldx     a:ABS16(wYATryPickTerrain)
        lda     a:ABS16(wYATryPickArgLayer)
        jsl     Tile_IsPebble
        cmp     #$0000
        bne     @is_pebble
        jmp     @finish

; ----------------------------------------------------------------------------
@is_pebble:  lda     a:ABS16(wYATryPickArgX)
        beq     @replace_surface
        cmp     #$0040
        bcs     @check_red_entrance
        lda     a:ABS16(wYATryPickArgY)
        asl     a
        tax
        lda     a:ABS16(wBlackEntranceXByRow),x
        cmp     a:ABS16(wYATryPickArgX)
        bne     @check_red_entrance
        ldx     a:ABS16(wYATryPickArgY)
        ldy     #$0000
        jsl     ::Bank02::MapIndex64
        sep     #$20
        .a8
        lda     #NEST_EXIT
        sta     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        lda     #$0001
        sta     a:ABS16(wYATryPickPebbleResult)
        bra     @replace_surface
@check_red_entrance:  lda     a:ABS16(wYATryPickArgY)
        asl     a
        tax
        lda     a:ABS16(wRedEntranceXByRow),x
        cmp     a:ABS16(wYATryPickArgX)
        bne     @replace_surface
        ldx     a:ABS16(wYATryPickArgY)
        ldy     #$0000
        jsl     ::Bank02::MapIndex64
        sep     #$20
        .a8
        lda     #NEST_EXIT
        sta     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        lda     #$0001
        sta     a:ABS16(wYATryPickPebbleResult)
@replace_surface:  ldx     a:ABS16(wYATryPickArgX)
        ldy     a:ABS16(wYATryPickArgY)
        jsl     ::Bank02::MapIndex128
        lda     a:ABS16(wYATryPickPebbleResult)
        beq     @random_ground
        lda     #$0050
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        bra     @picked_surface
@random_ground:  phx
        txy
        jsl     ::Bank02::RevertToGround
        plx
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        tax
        lda     #$0001
        sta     a:ABS16(wYATryPickPebbleResult)
@picked_surface:  jmp     @finish

; ----------------------------------------------------------------------------
@nest:  lda     a:ABS16(wYATryPickTerrain)
        cmp     #$0030
        bne     @plugged_entrance
        lda     a:ABS16(wYATryPickArgLayer)
        sta     a:ABS16(wCellTerrainLayer)
        lda     a:ABS16(wYATryPickArgX)
        sta     a:ABS16(wCellTerrainX)
        lda     a:ABS16(wYATryPickArgY)
        sta     a:ABS16(wCellTerrainY)
        lda     #$0008
        jsl     ::Bank02::Rand
        sta     a:ABS16(wCellTerrainTile)
        jsl     Cell_SetTerrain
        lda     #$0001
        sta     a:ABS16(wYATryPickPebbleResult)
        bra     @finish
@plugged_entrance:  lda     a:ABS16(wYATryPickTerrain)
        cmp     #$0031
        bne     @finish
        ldx     a:ABS16(wYATryPickArgX)
        ldy     a:ABS16(wYATryPickArgY)
        jsl     ::Bank02::MapIndex64
        lda     a:ABS16(wYATryPickArgLayer)
        cmp     #$0002
        bne     @red_plug
        sep     #$20
        .a8
        lda     #NEST_EXIT
        sta     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        lda     a:ABS16(wYATryPickArgX)
        asl     a
        tax
        lda     a:ABS16(wBlackEntranceXByRow),x
        tax
        ldy     a:ABS16(wYATryPickArgX)
        jsl     ::Bank02::MapIndex128
        sep     #$20
        .a8
        lda     #TERRAIN_ENTRANCE
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        bra     @plug_done
@red_plug:  sep     #$20
        .a8
        lda     #NEST_EXIT
        sta     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        lda     a:ABS16(wYATryPickArgX)
        asl     a
        tax
        lda     a:ABS16(wRedEntranceXByRow),x
        tax
        ldy     a:ABS16(wYATryPickArgX)
        jsl     ::Bank02::MapIndex128
        sep     #$20
        .a8
        lda     #TERRAIN_ENTRANCE
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
@plug_done:  .a16
        lda     #$0001
        sta     a:ABS16(wYATryPickPebbleResult)
@finish:  lda     a:ABS16(wYATryPickPebbleResult)
        beq     @return_flag
@set_kind:  lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_WORKER
        bne     @kind_48
        lda     #$0028
        bra     @store_kind
@kind_48:  lda     #YA_KIND_SOLDIER_PEBBLE
@store_kind:  sta     z:SIMDP(wYellowKind)
@return_flag:  lda     a:ABS16(wYATryPickPebbleResult)
@done:  rtl
; Cell (layer wYAFindArgLayer, x,y F3F7/F3F9): finds an egg there (flags & $7F in 1-7) or else the exact occupant,
; loads its record into $F3FD.. and stores the slot at [wYAFindArgOutPtr] (-1 if none).
YA_FindEggAt:
        ldx     a:ABS16(wYAFindArgX)
        ldy     a:ABS16(wYAFindArgY)
        lda     a:ABS16(wYAFindArgLayer)
        jsl     Cell_GetOccupant
        sta     a:ABS16(wYAFindOccupant)
        jsl     Flags_IsEgg
        cmp     #$0000
        beq     @search_egg_range
        lda     a:ABS16(wYAFindOccupant)
        jsl     IsYellowAntCell
        cmp     #$0000
        beq     @search_exact
@search_egg_range:  lda     a:ABS16(wYAFindArgLayer)
        sta     a:ABS16(wFindByFlagsLayer)
        lda     a:ABS16(wYAFindArgX)
        sta     a:ABS16(wFindByFlagsX)
        lda     a:ABS16(wYAFindArgY)
        sta     a:ABS16(wFindByFlagsY)
        lda     #$0001
        sta     a:ABS16(wFindByFlagsMin)
        lda     #$0007
        sta     a:ABS16(wFindByFlagsMax)
        lda     #$007F
        sta     a:ABS16(wFindByFlagsMask)
        jsl     Creature_FindByFlagsAt
        sta     a:ABS16(wYAFindSlot)
        cmp     #$0000
        bmi     @none
        lda     a:ABS16(wYAFindArgLayer)
        sta     a:ABS16(wCreatureRecLayer)
        lda     a:ABS16(wYAFindSlot)
        sta     a:ABS16(wCreatureRecSlot)
        lda     #$F3FD
        sta     a:ABS16(wCreatureRecX)
        lda     #$F3FF
        sta     a:ABS16(wCreatureRecY)
        lda     #$F401
        sta     a:ABS16(wCreatureRecFlags)
        lda     #$F403
        sta     a:ABS16(wCreatureRecState)
        lda     #$F405
        sta     a:ABS16(wCreatureRecAux)
        jsl     Creature_LoadRecord
        ldx     a:ABS16(wYAFindArgOutPtr)
        lda     a:ABS16(wYAFindSlot)
        sta     a:$00,x
        lda     a:ABS16(wYAFindOccupant)
        bra     @done
@none:  ldx     a:ABS16(wYAFindArgOutPtr)
        lda     #$FFFF
        sta     a:$00,x
        lda     #$FFFF
        bra     @done
@search_exact:  lda     a:ABS16(wYAFindArgLayer)
        sta     a:ABS16(wFindExactLayer)
        lda     a:ABS16(wYAFindArgX)
        sta     a:ABS16(wFindExactX)
        lda     a:ABS16(wYAFindArgY)
        sta     a:ABS16(wFindExactY)
        lda     a:ABS16(wYAFindOccupant)
        sta     a:ABS16(wFindExactFlags)
        jsl     Creature_FindExact
        ldx     a:ABS16(wYAFindArgOutPtr)
        sta     a:$00,x
        lda     a:ABS16(wYAFindOccupant)
@done:  rtl

; (no label in the source, bytes at $B0DA) copy of YA_FindEggAt that accepts any creature (flags $01-$7F) in the range search
YA_FindCreatureAt:
        ldx     a:ABS16(wYAFindArgX)
        ldy     a:ABS16(wYAFindArgY)
        lda     a:ABS16(wYAFindArgLayer)
        jsl     Cell_GetOccupant
        sta     a:ABS16(wYAFindOccupant)
        bmi     @searchFlags
        lda     a:ABS16(wYAFindOccupant)
        jsl     IsYellowAntCell
        cmp     #$0000
        beq     @exactMatch
@searchFlags:
        lda     a:ABS16(wYAFindArgLayer)
        sta     a:ABS16(wFindByFlagsLayer)
        lda     a:ABS16(wYAFindArgX)
        sta     a:ABS16(wFindByFlagsX)
        lda     a:ABS16(wYAFindArgY)
        sta     a:ABS16(wFindByFlagsY)
        lda     #$0001
        sta     a:ABS16(wFindByFlagsMin)
        lda     #$007F
        sta     a:ABS16(wFindByFlagsMax)
        lda     #$007F
        sta     a:ABS16(wFindByFlagsMask)
        jsl     Creature_FindByFlagsAt
        sta     a:ABS16(wYAFindSlot)
        cmp     #$0000
        bmi     @notFound
        lda     a:ABS16(wYAFindArgLayer)
        sta     a:ABS16(wCreatureRecLayer)
        lda     a:ABS16(wYAFindSlot)
        sta     a:ABS16(wCreatureRecSlot)
        lda     #$F3FD
        sta     a:ABS16(wCreatureRecX)
        lda     #$F3FF
        sta     a:ABS16(wCreatureRecY)
        lda     #$F401
        sta     a:ABS16(wCreatureRecFlags)
        lda     #$F403
        sta     a:ABS16(wCreatureRecState)
        lda     #$F405
        sta     a:ABS16(wCreatureRecAux)
        jsl     Creature_LoadRecord
        ldx     a:ABS16(wYAFindArgOutPtr)
        lda     a:ABS16(wYAFindSlot)
        sta     a:$0000,x
        lda     a:ABS16(wYAFindOccupant)
        bra     @done
@notFound:
        ldx     a:ABS16(wYAFindArgOutPtr)
        lda     #$FFFF
        sta     a:$0000,x
        lda     #$FFFF
        bra     @done
@exactMatch:
        lda     a:ABS16(wYAFindArgLayer)
        sta     a:ABS16(wFindExactLayer)
        lda     a:ABS16(wYAFindArgX)
        sta     a:ABS16(wFindExactX)
        lda     a:ABS16(wYAFindArgY)
        sta     a:ABS16(wFindExactY)
        lda     a:ABS16(wYAFindOccupant)
        sta     a:ABS16(wFindExactFlags)
        jsl     Creature_FindExact
        ldx     a:ABS16(wYAFindArgOutPtr)
        sta     a:$0000,x
        lda     a:ABS16(wYAFindOccupant)
@done:
        rtl
; Clamps wYellowEnergy to 0..100; wYellowHungry = energy <= 30; at 0 eats carried food or bumps
; wYellowStarveCounter (100 -> starved).
YA_SetEnergy:
        cmp     #$0000
        bpl     @store
        lda     #$0000
@store:  sta     a:ABS16(wYellowEnergy)
        lda     a:ABS16(wYellowEnergy)
        beq     @clamp_high
        stz     a:ABS16(wYellowStarveCounter)
@clamp_high:  cmp     #$0064
        beq     @set_hungry
        bcc     @set_hungry
        lda     #$0064
        sta     a:ABS16(wYellowEnergy)
@set_hungry:  lda     a:ABS16(wYellowEnergy)
        cmp     #$001E
        beq     @hungry
        bcc     @hungry
        cmp     #$000A
        bcc     @hungry
        lda     #$0000
        bra     @store_hungry
@hungry:  lda     #$0001
@store_hungry:  sta     a:ABS16(wYellowHungry)
        rtl
; A = mode. 2: spends 10 energy (if > 10) and runs TutorialSimTick. Else refills the yellow ant to 100;
; for mode >= 3 with energy left and black pop > 1 it first adds (energy << 16) / (pop - 1) to
; wBlackColonyEnergy, capped at 100.
YA_AddEnergy:
        pha
        cmp     #$0000
        bne     @mode_not_0
        bra     @check_spend
@mode_not_0:  cmp     #$0001
        bne     @mode_not_1
        bra     @check_spend
@mode_not_1:  cmp     #$0002
        bne     @check_spend
        bra     @check_spend
@check_spend:  lda     $01,s
        cmp     #$0002
        beq     @spend
        lda     a:ABS16(wYellowEnergy)
        clc
        adc     #$0064
        cmp     #$0064
        beq     @refill
        bcc     @refill
        lda     $01,s
        cmp     #$0001
        beq     @refill
        bcc     @refill
        lda     a:ABS16(wBlackPopulation)
        dec     a
        bmi     @refill
        beq     @refill
        sta     a:ABS16(wMathB)
        stz     a:ABS16(wMathA)
        lda     a:ABS16(wYellowEnergy)
        sta     a:ABS16(wMathAHi)
        jsl     ::Bank02::Div32by16
        lda     a:ABS16(wBlackColonyEnergy)
        clc
        adc     a:ABS16(wMathProduct)
        sta     a:ABS16(wBlackColonyEnergy)
        cmp     #$0064
        beq     @refill
        bcc     @refill
        lda     #$0064
        sta     a:ABS16(wBlackColonyEnergy)
@refill:  jsl     ::Bank02::YA_RefillEnergy
        lda     #$0064
        jsl     YA_SetEnergy
        bra     @done
@spend:  lda     a:ABS16(wYellowEnergy)
        cmp     #$000A
        beq     @done
        bcc     @done
        sec
        sbc     #$000A
        jsl     YA_SetEnergy
        jsl     ::Bank04::TutorialSimTick
@done:  ply
        rtl
; Worker yellow ant ($10) only: removes the egg/larva in front, keeps its flags in wYellowCarriedFlags,
; wYellowKind = $08.
YA_TryPickEgg:
        sta     a:ABS16(wYATryPickArgLayer)
        stx     a:ABS16(wYATryPickArgX)
        sty     a:ABS16(wYATryPickArgY)
        lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_WORKER
        beq     @is_worker
        lda     #$0000
        jmp     @done

; ----------------------------------------------------------------------------
@is_worker:  lda     #$00FD
        sta     z:SIMDP(wYellowCarriedFlags)
        lda     #$F3ED
        sta     a:ABS16(wYAFindArgOutPtr)
        lda     a:ABS16(wYATryPickArgLayer)
        sta     a:ABS16(wYAFindArgLayer)
        lda     a:ABS16(wYATryPickArgX)
        sta     a:ABS16(wYAFindArgX)
        lda     a:ABS16(wYATryPickArgY)
        sta     a:ABS16(wYAFindArgY)
        jsl     YA_FindEggAt
        sta     a:ABS16(wYATryPickEggFlags)
        cmp     #$0000
        bmi     @fail
        lda     a:ABS16(wYATryPickArgLayer)
        sta     a:ABS16(wCreatureRecLayer)
        lda     a:ABS16(wYATryPickEggSlot)
        sta     a:ABS16(wCreatureRecSlot)
        stz     a:ABS16(wCreatureRecX)
        stz     a:ABS16(wCreatureRecY)
        stz     a:ABS16(wCreatureRecFlags)
        stz     a:ABS16(wCreatureRecState)
        stz     a:ABS16(wCreatureRecAux)
        jsl     Creature_SetSlot
        lda     a:ABS16(wYATryPickArgX)
        cmp     z:SIMDP(wYellowX)
        bne     @clear_cell
        lda     a:ABS16(wYATryPickArgY)
        cmp     z:SIMDP(wYellowY)
        beq     @picked
@clear_cell:  lda     a:ABS16(wYATryPickArgLayer)
        sta     a:ABS16(wCellSetLayer)
        lda     a:ABS16(wYATryPickArgX)
        sta     a:ABS16(wCellSetX)
        lda     a:ABS16(wYATryPickArgY)
        sta     a:ABS16(wCellSetY)
        stz     a:ABS16(wCellSetMarker)
        jsl     Cell_SetOccupancy
@picked:  lda     a:ABS16(wYATryPickEggFlags)
        sta     z:SIMDP(wYellowCarriedFlags)
        lda     #YA_KIND_EGG_CARRY
        sta     z:SIMDP(wYellowKind)
        lda     #$0001
        bra     @done
@fail:  lda     #$0000
@done:  rtl
; Food in front: hungry -> eats at once; else unladen worker/soldier takes 1 unit (TakeFood / nest tile,
; wBlackNestFood), becomes k3/k7, sets wYellowTrailStrength=200 and deposits black trail.
YA_TryTakeFood:
        sta     a:ABS16(wYATryPickArgLayer)
        stx     a:ABS16(wYATryPickArgX)
        sty     a:ABS16(wYATryPickArgY)
        jsl     Cell_IsFood
        cmp     #$0000
        bne     @is_food
        lda     #$0000
        jmp     @done

; ----------------------------------------------------------------------------
@is_food:  lda     a:ABS16(wYellowHungry)
        beq     @not_hungry
        lda     #$0001
        sta     a:ABS16(wYATryTakeFoodEatNow)
        bra     @take
@not_hungry:  lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_WORKER
        beq     @unladen_ok
        cmp     #YA_KIND_SOLDIER
        beq     @unladen_ok
        lda     #$0000
        jmp     @done

; ----------------------------------------------------------------------------
@unladen_ok:  lda     #$0000
        sta     a:ABS16(wYATryTakeFoodEatNow)
@take:  lda     a:ABS16(wYATryPickArgLayer)
        cmp     #$0001
        beq     @surface
        bcs     @nest
@surface:  ldx     a:ABS16(wYATryPickArgX)
        ldy     a:ABS16(wYATryPickArgY)
        jsl     ::Bank02::TakeFood
        lda     a:ABS16(wYATryTakeFoodEatNow)
        beq     @lay_trail
        jmp     @after_take

; ----------------------------------------------------------------------------
@lay_trail:  lda     #$00C8
        sta     z:SIMDP(wYellowTrailStrength)
        lda     a:ABS16(wYATryPickArgX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wYATryPickArgY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wBlackNestEntranceX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wBlackNestEntranceY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DistSq
        sta     $76
        inc     a
        sta     $78
        ldx     a:ABS16(wYATryPickArgX)
        ldy     a:ABS16(wYATryPickArgY)
        lda     z:SIMDP(wYellowTrailStrength)
        jsl     DepositFoodTrailB
        bra     @after_take
@nest:  ldx     a:ABS16(wYATryPickArgX)
        ldy     a:ABS16(wYATryPickArgY)
        lda     a:ABS16(wYATryPickArgLayer)
        jsl     Cell_GetTerrain
        sta     a:ABS16(wYATryPickTerrain)
        cmp     #$0010
        bne     @dec_tile
        lda     #$0008
        jsl     ::Bank02::Rand
        bra     @set_tile
@dec_tile:  dec     a
@set_tile:  sta     a:ABS16(wYATryPickTerrain)
        sta     a:ABS16(wCellTerrainTile)
        lda     a:ABS16(wYATryPickArgLayer)
        sta     a:ABS16(wCellTerrainLayer)
        lda     a:ABS16(wYATryPickArgX)
        sta     a:ABS16(wCellTerrainX)
        lda     a:ABS16(wYATryPickArgY)
        sta     a:ABS16(wCellTerrainY)
        jsl     Cell_SetTerrain
        lda     a:ABS16(wYATryPickArgLayer)
        cmp     #$0002
        bne     @red_food_count
        lda     a:ABS16(wBlackNestFood)
        beq     @after_take
        dec     a:ABS16(wBlackNestFood)
        bra     @after_take
@red_food_count:  lda     a:ABS16(wRedNestFood)
        beq     @after_take
        dec     a:ABS16(wRedNestFood)
@after_take:  lda     a:ABS16(wYATryTakeFoodEatNow)
        beq     @add_carry_kind
        stz     $5A
        jsl     ::Bank02::YA_RefillEnergy
        lda     #MSG_REGAINED_STRENGTH
        jsl     ::Bank02::PostMessage
        bra     @success
@add_carry_kind:  lda     z:SIMDP(wYellowKind)
        clc
        adc     #$0008
        sta     z:SIMDP(wYellowKind)
@success:  lda     #$0001
@done:  rtl
; Drops what the yellow ant carries by wYellowKind: $08 egg, $18/$38 food, $28/$48 pebble.
YA_DropCarried:
        lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_EGG_CARRY
        bne     @not_egg
        jsl     YA_DropEgg
        bra     @done
@not_egg:  cmp     #$0018
        beq     @drop_food
        cmp     #$0038
        bne     @not_food
@drop_food:  jsl     YA_DropFood
        bra     @done
@not_food:  cmp     #$0028
        beq     @drop_pebble
        cmp     #$0048
        bne     @none
@drop_pebble:  jsl     YA_DropPebble
        bra     @done
@none:  lda     #$0000
@done:  rtl
; Pick-up command: when not carrying (kind bit 3 clear) tries egg, pebble, then food.
YA_TryPickUp:
        pha
        phx
        phy
        lda     z:SIMDP(wYellowKind)
        and     #$0008
        beq     @try_egg
        lda     #$0000
        bra     @done
@try_egg:  lda     $05,s
        jsl     YA_TryPickEgg
        cmp     #$0000
        bne     @done
        lda     $03,s
        tax
        lda     $01,s
        tay
        lda     $05,s
        jsl     YA_TryPickPebble
        cmp     #$0000
        bne     @done
        lda     $03,s
        tax
        lda     $01,s
        tay
        lda     $05,s
        jsl     YA_TryTakeFood
@done:  ply
        ply
        ply
        rtl
