; engine/yellow_ant/cell_tests.asm -- yellow ant: passability tests and actions at a cell


; wNavCanEnterArgLayer = layer, F409/F40B = x,y of the cell, F40D = target layer, F40F/F411 = target x,y, F413 = digger flag (0 = walker): A = wNavCanEnterResult = 1 if an ant may step into the cell (surface tile <= $53; nest tile <= $18, or dirt $1C-$1F/$20-$2E when digging), with rules for rows 0-1 when the target is on the same layer: row 0 only the target cell; row 1 only in the
; target column or toward a row-0 target; a digger may dig only in the target column, and on row 0 not above dirt.
; Suspected bug: the below-cell test picks the nest with `lda wNavCanEnterArgLayer / bne` (layer is 2 or 3), so it always reads
; wRedNestTerrain, even in the black nest.
Nav_CanEnterCell:
        lda     a:ABS16(wNavCanEnterArgLayer)
        cmp     #$0001
        beq     @surface
        bcs     @nest
@surface:  lda     a:ABS16(wNavCanEnterArgX)
        bmi     @out_of_bounds
        cmp     #$007F
        beq     @x_ok
        bcs     @out_of_bounds
@x_ok:  lda     a:ABS16(wNavCanEnterArgY)
        bmi     @out_of_bounds
        cmp     #$003F
        beq     @in_bounds
        bcc     @in_bounds
@out_of_bounds:  lda     #$0000
        sta     a:ABS16(wNavCanEnterResult)
        bra     @store_result
@in_bounds:  ldx     a:ABS16(wNavCanEnterArgX)
        ldy     a:ABS16(wNavCanEnterArgY)
        jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        sta     a:ABS16(wNavCanEnterTile)
        lda     a:ABS16(wNavCanEnterTile)
        cmp     #$0053
        beq     @surface_ok
        bcs     @surface_blocked
@surface_ok:  lda     #$0001
        bra     @store_result
@surface_blocked:  lda     #$0000
@store_result:  sta     a:ABS16(wNavCanEnterResult)
        jmp     @done

; ----------------------------------------------------------------------------
@nest:  lda     a:ABS16(wNavCanEnterArgX)
        bmi     @nest_out_of_bounds
        cmp     #$003F
        beq     @nest_x_ok
        bcs     @nest_out_of_bounds
@nest_x_ok:  lda     a:ABS16(wNavCanEnterArgY)
        bmi     @nest_out_of_bounds
        cmp     #$003F
        beq     @nest_in_bounds
        bcc     @nest_in_bounds
@nest_out_of_bounds:  lda     #$0000
        sta     a:ABS16(wNavCanEnterResult)
        jmp     @done

; ----------------------------------------------------------------------------
@nest_in_bounds:  ldx     a:ABS16(wNavCanEnterArgX)
        ldy     a:ABS16(wNavCanEnterArgY)
        jsl     ::Bank02::MapIndex64
        lda     a:ABS16(wNavCanEnterArgLayer)
        cmp     #$0002
        bne     @red_nest
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        bra     @got_tile
@red_nest:  lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
@got_tile:  .a16
        sta     a:ABS16(wNavCanEnterTile)
        cmp     #$0018
        beq     @open_tile
        bcc     @open_tile
        bra     @solid_tile
@open_tile:  lda     #$0001
        sta     a:ABS16(wNavCanEnterResult)
        lda     #$0000
        sta     a:ABS16(wNavCanEnterNeedsDig)
        bra     @check_ok
@solid_tile:  lda     a:ABS16(wNavCanEnterArgCanDig)
        beq     @blocked
        lda     a:ABS16(wNavCanEnterTile)
        cmp     #$0020
        bcc     @check_strip
        cmp     #$002E
        beq     @dirt_ok
        bcs     @check_strip
@dirt_ok:  bra     @diggable
@check_strip:  cmp     #$001C
        bcc     @blocked
        cmp     #$001F
        beq     @diggable
        bcs     @blocked
@diggable:  lda     #$0001
        sta     a:ABS16(wNavCanEnterResult)
        lda     #$0001
        sta     a:ABS16(wNavCanEnterNeedsDig)
        bra     @check_ok
@blocked:  lda     #$0000
        sta     a:ABS16(wNavCanEnterResult)
@check_ok:  lda     a:ABS16(wNavCanEnterResult)
        bne     @check_row
        jmp     @done

; ----------------------------------------------------------------------------
@check_row:  lda     a:ABS16(wNavCanEnterArgY)
        cmp     #$0001
        beq     @check_layer
        bcc     @check_layer
        jmp     @done

; ----------------------------------------------------------------------------
@check_layer:  lda     a:ABS16(wNavCanEnterArgLayer)
        cmp     a:ABS16(wNavCanEnterArgTargetLayer)
        beq     @walker_rules
        jmp     @done

; ----------------------------------------------------------------------------
@walker_rules:  lda     a:ABS16(wNavCanEnterArgCanDig)
        bne     @digger_rules
        lda     a:ABS16(wNavCanEnterArgY)
        bne     @row1_rules
        lda     a:ABS16(wNavCanEnterArgX)
        cmp     a:ABS16(wNavCanEnterArgTargetX)
        bne     @not_target
        lda     a:ABS16(wNavCanEnterArgY)
        cmp     a:ABS16(wNavCanEnterArgTargetY)
        bne     @not_target
        jmp     @done

; ----------------------------------------------------------------------------
@not_target:  lda     #$0000
        sta     a:ABS16(wNavCanEnterResult)
        jmp     @done

; ----------------------------------------------------------------------------
@row1_rules:  lda     a:ABS16(wNavCanEnterArgX)
        cmp     a:ABS16(wNavCanEnterArgTargetX)
        beq     @done
        lda     a:ABS16(wNavCanEnterArgTargetY)
        beq     @done
        lda     #$0000
        sta     a:ABS16(wNavCanEnterResult)
        bra     @done
@digger_rules:  lda     a:ABS16(wNavCanEnterNeedsDig)
        beq     @digger_flat
        lda     a:ABS16(wNavCanEnterArgX)
        cmp     a:ABS16(wNavCanEnterArgTargetX)
        beq     @check_below
        lda     #$0000
        sta     a:ABS16(wNavCanEnterResult)
        bra     @done
@check_below:  lda     a:ABS16(wNavCanEnterArgY)
        bne     @done
        ldx     a:ABS16(wNavCanEnterArgX)
        ldy     a:ABS16(wNavCanEnterArgY)
        iny
        jsl     ::Bank02::MapIndex64
        lda     a:ABS16(wNavCanEnterArgLayer)
        bne     @red_below
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        bra     @below_tile
@red_below:  lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
@below_tile:  .a16
        sta     a:ABS16(wNavCanEnterTile)
        cmp     #$0020
        bcs     @below_high
        jmp     @done

; ----------------------------------------------------------------------------
@below_high:  cmp     #$002E
        beq     @below_blocked
        bcs     @done
@below_blocked:  lda     #$0000
        sta     a:ABS16(wNavCanEnterResult)
        bra     @done
@digger_flat:  lda     a:ABS16(wNavCanEnterArgY)
        bne     @done
        cmp     a:ABS16(wNavCanEnterArgTargetY)
        bne     @reject
        lda     a:ABS16(wNavCanEnterArgX)
        cmp     a:ABS16(wNavCanEnterArgTargetX)
        beq     @done
@reject:  lda     #$0000
        sta     a:ABS16(wNavCanEnterResult)
@done:  lda     a:ABS16(wNavCanEnterResult)
        rtl

; (no label in the source, bytes at $B624) A = tile: 1 if tile <= $50, else 0
Tile_IsLowUnref:
        pha
        lda     $01,s
        cmp     #$0050
        beq     @passable
        bcs     @blocked
@passable:
        lda     #$0001
        bra     @done
@blocked:
        lda     #$0000
@done:
        ply
        rtl

; A = layer, X,Y: 1 if the cell is passable (surface tile <= $53; nest tile <= $18 or a pebble tile), 0 otherwise or out of bounds
Cell_IsPassable:
        sta     a:ABS16(wCellIsPassableArgLayer)
        stx     a:ABS16(wCellIsPassableArgX)
        sty     a:ABS16(wCellIsPassableArgY)
        jsl     Cell_GetTerrain
        sta     a:ABS16(wCellIsPassableTile)
        cmp     #$0000
        bpl     @valid
        lda     #$0000
        sta     a:ABS16(wCellIsPassableResult)
        bra     @done
@valid:  lda     a:ABS16(wCellIsPassableArgLayer)
        cmp     #$0001
        beq     @surface
        bcs     @nest_check
@surface:  lda     a:ABS16(wCellIsPassableTile)
        cmp     #$0053
        beq     @yes
        bcs     @surface_solid
@yes:  lda     #$0001
        bra     @done
@surface_solid:  lda     #$0000
@nest_check:  lda     a:ABS16(wCellIsPassableTile)
        cmp     #$0018
        beq     @passable
        bcc     @passable
        ldx     a:ABS16(wCellIsPassableTile)
        lda     a:ABS16(wCellIsPassableArgLayer)
        jsl     Tile_IsPebble
        cmp     #$0000
        beq     @blocked
@passable:  lda     #$0001
        sta     a:ABS16(wCellIsPassableResult)
        bra     @done
@blocked:  lda     #$0000
        sta     a:ABS16(wCellIsPassableResult)
@done:  lda     a:ABS16(wCellIsPassableResult)
        rtl

; A = layer, X,Y: 1 if the cell is in a nest (layer >= 2, 64x64 bounds) and its terrain is soil (IsSoilTile) or a $1C-$1F strip tile, else 0
Nest_IsSoilOrStrip:
        sta     a:ABS16(wNestIsSoilOrStripArgLayer)
        stx     a:ABS16(wNestIsSoilOrStripArgX)
        sty     a:ABS16(wNestIsSoilOrStripArgY)
        cmp     #$0002
        bcc     @reject
        jsl     Nest_InBounds
        cmp     #$0000
        bne     @in_bounds
@reject:  lda     #$0000
        bra     @done
@in_bounds:  ldx     a:ABS16(wNestIsSoilOrStripArgX)
        ldy     a:ABS16(wNestIsSoilOrStripArgY)
        lda     a:ABS16(wNestIsSoilOrStripArgLayer)
        jsl     Cell_GetTerrain
        sta     a:ABS16(wNestIsSoilOrStripTile)
        jsl     ::Bank02::IsSoilTile
        cmp     #$0000
        beq     @check_strip
        lda     #$0001
        bra     @done
@check_strip:  ldx     a:ABS16(wNestIsSoilOrStripTile)
        lda     a:ABS16(wNestIsSoilOrStripArgLayer)
        jsl     Tile_IsNestStrip
        cmp     #$0000
        beq     @not_diggable
        lda     #$0001
        bra     @done
@not_diggable:  lda     #$0000
@done:  rtl

; (no label in the source, bytes at $B6EE; only the dead possess mode, wYellowPossessMode == 1, is affected) A = layer, X,Y = cell: 1 if the yellow ant is there
; (IsYellowAntCell), or in possess mode 1 if the surface cell centre is within DistSq $200 of the spider. Returns 0
; when A equals wYellowLayer (the Layer_IsNotYellows test looks inverted). No callers.
YA_PossessCellTest:
        pha
        phx
        phy
        jsl     Layer_IsNotYellows
        cmp     #$0000
        bne     @sameLayer
        lda     #$0000
        jmp     @done
@sameLayer:
        lda     z:SIMDP(wYellowPossessMode)
        cmp     #$0001
        bne     @cellCheck
        lda     $05,s
        cmp     #$0001
        beq     @surface
        bcs     @notNear
@surface:
        lda     $03,s
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0008
        sta     a:ABS16(wDirFromX)
        lda     $01,s
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0008
        sta     a:ABS16(wDirFromY)
        lda     z:SIMDP(wSpiderPixelX)
        sta     a:ABS16(wDirToX)
        lda     z:SIMDP(wSpiderPixelY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DistSq
        cmp     #$0200
        bcs     @notNear
        lda     #$0001
        bra     @done
@notNear:
        lda     #$0000
        bra     @done
@cellCheck:
        lda     $03,s
        tax
        lda     $01,s
        tay
        lda     $05,s
        cmp     #$0001
        beq     @surfaceCell
        bcs     @notSurface
@surfaceCell:
        jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceOccupancy),x
        rep     #$20
        .a16
        bra     @testOccupant
@notSurface:
        cmp     #$0002
        bne     @redNest
        jsl     ::Bank02::MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        bra     @testOccupant
@redNest:
        jsl     ::Bank02::MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
@testOccupant:
        jsl     IsYellowAntCell
        bra     @done
@done:
        ply
        ply
        ply
        rtl

; (no label in the source) A = layer (0 -> 1): 1 if it differs from wYellowLayer, else 0
Layer_IsNotYellows:
        cmp     #$0000
        bne     @haveLayer
        lda     #$0001
@haveLayer:
        cmp     z:SIMDP(wYellowLayer)
        beq     @sameLayer
        lda     #$0001
        rtl
@sameLayer:
        lda     #$0000
        rtl

; A = layer, X,Y = target cell: if carrying -> YA_DropCarried; else YA_TryPickUp; if nothing picked and the yellow ant is a winged female ($40) on the surface at that cell, tries to found a nest (FoundBlackNest, YA_EnterNest); after a pick faces the target and later YA_AddEnergy; A = 1 acted, 0 nothing, $FFFF failed
YA_ActAtCell:
        sta     a:ABS16(wYAActAtCellArgLayer)
        stx     a:ABS16(wYAActAtCellArgX)
        sty     a:ABS16(wYAActAtCellArgY)
        lda     z:SIMDP(wYellowKind)
        and     #$0008
        beq     @try_pickup
        lda     a:ABS16(wYAActAtCellArgLayer)
        sta     a:ABS16(wYACarryLayer)
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wYACarryX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wYACarryY)
        lda     a:ABS16(wYAActAtCellArgX)
        sta     a:ABS16(wYACarryTargetX)
        lda     a:ABS16(wYAActAtCellArgY)
        sta     a:ABS16(wYACarryTargetY)
        jsl     YA_DropCarried
        sta     a:ABS16(wYAActAtCellTemp)
        cmp     #$0000
        beq     @drop_failed
        lda     #$0001
        sta     a:ABS16(wYAActAtCellResult)
        jmp     @done

; ----------------------------------------------------------------------------
@drop_failed:  lda     #$FFFF
        sta     a:ABS16(wYAActAtCellResult)
        jmp     @done

; ----------------------------------------------------------------------------
@try_pickup:  ldx     a:ABS16(wYAActAtCellArgX)
        ldy     a:ABS16(wYAActAtCellArgY)
        lda     a:ABS16(wYAActAtCellArgLayer)
        jsl     YA_TryPickUp
        sta     a:ABS16(wYAActAtCellTemp)
        cmp     #$0000
        bne     @picked
        lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_FEMALE
        bne     @no_action
        lda     a:ABS16(wYellowFoundedNest)
        bne     @no_action
        lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_SURFACE
        bne     @no_action
        lda     z:SIMDP(wYellowX)
        cmp     a:ABS16(wYAActAtCellArgX)
        bne     @no_action
        lda     z:SIMDP(wYellowY)
        cmp     a:ABS16(wYAActAtCellArgY)
        bne     @no_action
        ldx     a:ABS16(wYAActAtCellArgX)
        ldy     a:ABS16(wYAActAtCellArgY)
        jsl     ::Bank02::FoundBlackNest
        sta     a:ABS16(wYAActAtCellTemp)
        cmp     #$0000
        beq     @new_nest_failed
        jsl     YA_EnterNest
        lda     #$0001
        sta     f:LOWRAM(wFollowYellowPending)
        lda     #$0001
        sta     a:ABS16(wYAActAtCellResult)
        bra     @done
@new_nest_failed:  lda     #$FFFF
        sta     a:ABS16(wYAActAtCellResult)
        bra     @done
@no_action:  lda     #$0000
        sta     a:ABS16(wYAActAtCellResult)
        bra     @done
@picked:  lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wDirFromX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wYAActAtCellArgX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wYAActAtCellArgY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DirToTarget
        sta     a:ABS16(wYAActAtCellDir)
        cmp     #$0000
        beq     @energy
        bcc     @energy
        lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYAMoveToLayer)
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wYAMoveToX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wYAMoveToY)
        lda     z:SIMDP(wYellowKind)
        sta     a:ABS16(wYAMoveToKind)
        lda     a:ABS16(wYAActAtCellDir)
        dec     a
        sta     a:ABS16(wYAMoveToHeading)
        jsl     YA_MoveTo
@energy:  lda     $5A
        bmi     @acted
        jsl     YA_AddEnergy
        lda     #$FFFF
        sta     $5A
@acted:  lda     #$0001
        sta     a:ABS16(wYAActAtCellResult)
@done:  lda     a:ABS16(wYAActAtCellResult)
        rtl

; A = layer, X,Y: surface -> IsNestEntrance(x,y); nest -> 1 if y == 0 and the terrain is $18; else 0
Cell_IsNestExit:
        pha
        phx
        phy
        cmp     #$0001
        beq     @surface
        bcs     @nest
@surface:  jsl     ::Bank02::IsNestEntrance
        bra     @done
@nest:  cpy     #$0000
        beq     @top_row
        bmi     @top_row
        lda     #$0000
        bra     @done
@top_row:  lda     $05,s
        jsl     Cell_GetTerrain
        cmp     #$0018
        bne     @no
        lda     #$0001
        bra     @done
@no:  lda     #$0000
@done:  ply
        ply
        ply
        rtl
; X,Y: returns 1 if 0 <= x < 128 and 0 <= y < 64. A 64x64 nest-bounds variant follows.
InMapBounds:
        cpx     #$0000
        bmi     @out
        cpx     #$0080
        bcs     @out
        cpy     #$0000
        bmi     @out
        cpy     #$0040
        bcs     @out
        lda     #$0001
        rtl
@out:  lda     #$0000
        rtl

; X,Y: 1 if 0 <= x < 64 and 0 <= y < 64 (nest bounds), else 0
Nest_InBounds:  cpx     #$0000
        bmi     @out
        cpx     #$0040
        bcs     @out
        cpy     #$0000
        bmi     @out
        cpy     #$0040
        bcs     @out
        lda     #$0001
        rtl
@out:  lda     #$0000
        rtl
