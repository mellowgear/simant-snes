; engine/hazards/yard.asm -- rain, lawnmower, human (Full Game yard)


; resets the full-game hazards: mower at pixel (152,144) state 0, human at (200,150), counters, cut mask cell counts, yard tick counter = $FFFF
Yard_InitHazards:
        stz     a:ABS16(wMowerDriveTimer)
        stz     a:ABS16(wYardTickCount2)
        stz     a:ABS16(wYardInitEE5E)
        lda     #$0098
        sta     z:SIMDP(wMowerPixelX)
        lda     #$0090
        sta     z:SIMDP(wMowerPixelY)
        stz     z:SIMDP(wMowerSectionX)
        stz     z:SIMDP(wMowerSectionY)
        lda     #$000C
        sta     z:SIMDP(wMowerTurnTimer)
        lda     #$0002
        sta     z:SIMDP(wMowerDir)
        stz     z:SIMDP(wMowerFrame)
        lda     #$0014
        sta     a:ABS16(wYardInitE866)
        stz     a:ABS16(wMowerState)
        stz     a:ABS16(wMowerIdleTimer)
        stz     a:ABS16(wMowerScriptIndex)
        stz     a:ABS16(wMowerScripted)
        lda     #$00C8
        sta     z:SIMDP(wHumanPixelX)
        lda     #$0096
        sta     z:SIMDP(wHumanPixelY)
        stz     z:SIMDP(wHumanFrame)
        stz     z:SIMDP(wHumanDir)
        lda     #$0002
        sta     z:SIMDP(wHumanTurnTimer)
        stz     a:ABS16(wMowerLocalTimer)
        stz     a:ABS16(wMowerToggle)
        stz     a:ABS16(wMowerRectX)
        stz     a:ABS16(wMowerRectY)
        stz     a:ABS16(wMowerFrontX)
        stz     a:ABS16(wMowerFrontY)
        stz     a:ABS16(wMowerEngineOn)
        stz     a:ABS16(wBlackSpreadTimer)
        stz     a:ABS16(wRedSpreadTimer)
        lda     #$0001
        sta     a:ABS16(wYardSectionCellsLast)
        lda     #$0001
        sta     a:ABS16(wYardRedWipeCheck)
        lda     #$FFFF
        sta     a:ABS16(wYardTickCounter)
        stz     a:ABS16(wBlackCells)
        stz     a:ABS16(wRedCells)
        stz     z:SIMDP(wBlackArea)
        stz     z:SIMDP(wRedArea)
        rtl
; Full Game only (wGameMode 2): mower/human ticks (Mower_Tick, Human_Tick, Mower_FollowScript while
; scripted), yard section sim; then Rain_Tick in every mode.
Hazards_YardTick:
        lda     z:SIMDP(wGameMode)
        cmp     #GAMEMODE_FULL
        bne     @rain
        inc     a:ABS16(wYardTickCounter)
        lda     a:ABS16(wYardTickCounter)
        cmp     #$0400
        bcc     @counter_ok
        stz     a:ABS16(wYardTickCounter)
@counter_ok:  lda     a:ABS16(wMowerScripted)
        beq     @mower_moves
        jsl     Mower_FollowScript
        bra     @human
@mower_moves:  jsl     Mower_Tick
@human:  lda     a:ABS16(wFullGameFlagEB4E)
        bne     @section_sim
        jsl     Human_Tick
@section_sim:  jsl     Yard_SectionSim
@rain:  jsl     Rain_Tick
        inc     a:ABS16(wYardTickCount2)
        rtl
; Bare rtl; called with A=0/1/2/6 on rain and mower state changes (removed notification).
Hazard_NotifyStub:
        rtl
; Outdoor only: counts wRainTimer; starts/stops rain (wRainActive, wRainInterval), popup $4A at 30 ticks
; left. When rain stops it reopens every recorded entrance (wBlack/RedEntranceXByRow) and its
; NEST_EXIT cell, and turns nest tiles \$30 in rows 1-9 back to tunnel.
Rain_Tick:
        lda     z:SIMDP(wIndoorArea)
        beq     @outdoor
        jmp     @done

; ----------------------------------------------------------------------------
@outdoor:  lda     a:ABS16(wRainActive)
        beq     @not_raining
        jmp     @raining

; ----------------------------------------------------------------------------
@not_raining:  lda     a:ABS16(wRainTimer)
        cmp     #$FFFF
        bne     @count_down
        jmp     @done

; ----------------------------------------------------------------------------
@count_down:  dec     a:ABS16(wRainTimer)
        lda     a:ABS16(wRainTimer)
        beq     @start_rain
        jmp     @warn

; ----------------------------------------------------------------------------
@start_rain:  lda     #$0001
        sta     a:ABS16(wRainActive)
        lda     #$0096
        jsl     ::Bank02::Rand
        adc     #$0096
        sta     a:ABS16(wRainTimer)
        jsl     ::Bank02::Rain_Drop100
        lda     #$0000
        jsl     Hazard_NotifyStub
        lda     #$0000
        sta     a:ABS16(wRainTickTempRow)
@entrance_loop:  lda     a:ABS16(wRainTickTempRow)
        cmp     #$0040
        bne     @black_entrance
        jmp     @flood_nests

; ----------------------------------------------------------------------------
@black_entrance:  tay
        asl     a
        tax
        lda     a:ABS16(wBlackEntranceXByRow),x
        beq     @red_entrance
        tax
        stx     a:ABS16(wSnailSpawnTempTile)
        jsl     ::Bank02::MapIndex128
        lda     a:ABS16(wSurfaceTerrain),x
        and     #$00FF
        cmp     #$0050
        beq     @red_entrance
        sep     #$20
        .a8
        lda     #TERRAIN_ENTRANCE
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        ldy     a:ABS16(wRainTickTempRow)
        ldx     a:ABS16(wSnailSpawnTempTile)
        lda     #$0000
        jsl     ::Bank02::QueueTileRedraw
        ldx     a:ABS16(wRainTickTempRow)
        sep     #$20
        .a8
        lda     #NEST_EXIT
        sta     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        ldy     #$0000
        lda     #$0001
        jsl     ::Bank02::QueueTileRedraw
@red_entrance:  lda     a:ABS16(wRainTickTempRow)
        tay
        asl     a
        tax
        lda     a:ABS16(wRedEntranceXByRow),x
        beq     @next_row
        tax
        sta     a:ABS16(wSnailSpawnTempTile)
        jsl     ::Bank02::MapIndex128
        lda     a:ABS16(wSurfaceTerrain),x
        and     #$00FF
        cmp     #$0050
        beq     @next_row
        sep     #$20
        .a8
        lda     #TERRAIN_ENTRANCE
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        ldy     a:ABS16(wRainTickTempRow)
        ldx     a:ABS16(wSnailSpawnTempTile)
        lda     #$0000
        jsl     ::Bank02::QueueTileRedraw
        ldx     a:ABS16(wRainTickTempRow)
        sep     #$20
        .a8
        lda     #NEST_EXIT
        sta     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        ldy     #$0000
        lda     #$0002
        jsl     ::Bank02::QueueTileRedraw
@next_row:  inc     a:ABS16(wRainTickTempRow)
        jmp     @entrance_loop

; ----------------------------------------------------------------------------
@flood_nests:  sep     #$20
        .a8
        ldx     #$0040
@tile_loop:  cpx     #$0280
        beq     @flood_done
        lda     a:ABS16(wBlackNestTerrain),x
        cmp     #$30
        bne     @red_nest_tile
        phx
        lda     #NEST_TUNNEL
        sta     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        txa
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tay
        txa
        and     #$003F
        tax
        lda     #$0001
        jsl     ::Bank02::QueueTileRedraw
        sep     #$20
        .a8
        plx
@red_nest_tile:  lda     a:ABS16(wRedNestTerrain),x
        cmp     #$30
        bne     @next_tile
        phx
        lda     #NEST_TUNNEL
        sta     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        txa
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tay
        txa
        and     #$003F
        tax
        lda     #$0002
        jsl     ::Bank02::QueueTileRedraw
        sep     #$20
        .a8
        plx
@next_tile:  inx
        bra     @tile_loop
@flood_done:  rep     #$20
        .a16
        rtl
@warn:  lda     a:ABS16(wRainTimer)
        cmp     #$001E
        bne     @warn_done
        lda     #EVENT_RAIN
        jsl     ::Bank02::PostMessage
@warn_done:  rtl
@raining:  lda     a:ABS16(wRainTimer)
        beq     @check_end
        bmi     @check_end
        dec     a:ABS16(wRainTimer)
@check_end:  lda     a:ABS16(wRainTimer)
        bne     @done
        stz     a:ABS16(wRainActive)
        lda     a:ABS16(wRainInterval)
        jsl     ::Bank02::Rand
        sta     a:ABS16(wRainTimer)
@done:  rtl
; Mower states (1 drive, 2 to shed, 3 mow, 4 return, 5 parked), wMowerEngineOn sound; in the yellow
; ant's section -> Mower_EnterYASection then Hazard_SquashRect every 3 ticks; elsewhere quarters populations.
Mower_Tick:
        pha
        lda     a:ABS16(wMowerLocalTimer)
        beq     @engine_check
        dec     a:ABS16(wMowerLocalTimer)
        beq     @engine_check
        jmp     Mower_CheckColonyHit_Done

; ----------------------------------------------------------------------------
@engine_check:  lda     a:ABS16(wMowerEngineOn)
        beq     @random_turn
        lda     a:ABS16(wMowerTargetSectionX)
        cmp     z:SIMDP(wMowerSectionX)
        bne     @pick_dir
        lda     a:ABS16(wMowerTargetSectionY)
        cmp     z:SIMDP(wMowerSectionY)
        beq     @dir_set
@pick_dir:  ldx     z:SIMDP(wMowerSectionX)
        ldy     z:SIMDP(wMowerSectionY)
        jsl     Mower_PickDir
        sta     z:SIMDP(wMowerDir)
@dir_set:  bra     @state_check
@random_turn:  dec     z:SIMDP(wMowerTurnTimer)
        lda     z:SIMDP(wMowerTurnTimer)
        bpl     @state_check
        lda     #$0003
        jsl     ::Bank02::Rand
        adc     z:SIMDP(wMowerDir)
        dec     a
        and     #$0003
        sta     z:SIMDP(wMowerDir)
        lda     #$0004
        sta     z:SIMDP(wMowerTurnTimer)
@state_check:  lda     a:ABS16(wMowerState)
        cmp     #MOWER_DRIVE
        bne     @state2
        inc     a:ABS16(wMowerDriveTimer)
        lda     a:ABS16(wMowerDriveTimer)
        cmp     #$0384
        bne     @maybe_park
        stz     a:ABS16(wMowerDriveTimer)
        lda     #$0001
        jsl     Hazard_NotifyStub
        lda     #MOWER_TO_SHED
        sta     a:ABS16(wMowerState)
        jmp     @move

; ----------------------------------------------------------------------------
@maybe_park:  lda     #$0258
        jsl     ::Bank02::Rand
        beq     @park
        lda     z:SIMDP(wGameMode)
        cmp     #GAMEMODE_TUTORIAL
        bne     @rain_check
@park:  lda     #$0002
        jsl     Hazard_NotifyStub
        lda     #MOWER_PARKED
        sta     a:ABS16(wMowerState)
        jmp     @move

; ----------------------------------------------------------------------------
@rain_check:  lda     a:ABS16(wRainActive)
        beq     @to_move
        lda     #MOWER_PARKED
@u_E71E:  sta     a:ABS16(wMowerState)
@to_move:
        jmp     @move

; ----------------------------------------------------------------------------
@state2:  cmp     #$0002
        bne     @state3_check
        lda     z:SIMDP(wMowerSectionY)
        cmp     #$0006
        bcs     @south_of_shed
        lda     #$0002
        sta     z:SIMDP(wMowerDir)
        bra     @to_move4
@south_of_shed:
        beq     @at_row6
        lda     #$0000
@u_E73C:  sta     z:SIMDP(wMowerDir)
@u_E73E:  bra     @to_move4
@at_row6:  lda     z:SIMDP(wMowerSectionX)
        cmp     #$0002
        beq     @start_mowing
        bcc     @start_mowing
        lda     #$0003
@u_E74C:  sta     z:SIMDP(wMowerDir)
@u_E74E:  bra     @to_move4
@start_mowing:  lda     #MOWER_MOW
        sta     a:ABS16(wMowerState)
@u_E756:  lda     #$0002
        sta     a:ABS16(wMowerTargetSectionX)
@u_E75C:  lda     #$0007
        sta     a:ABS16(wMowerTargetSectionY)
@u_E762:
        stz     a:ABS16(wMowerLastSectionX)
        stz     a:ABS16(wMowerLastSectionY)
@u_E768:  lda     #$0001
        sta     a:ABS16(wMowerEngineOn)
@u_E76E:
        lda     f:$36
@u_E772:  and     #$00FF
        beq     @reset_mask
        lda     #$0042
@u_E77A:
        sta     f:$2142
@reset_mask:
        jsl     Mower_ResetCutMask
@u_E782:  lda     #$0002
        sta     z:SIMDP(wMowerDir)
        lda     #$0044
@u_E78A:  sta     z:SIMDP(wMowerPixelX)
@u_E78C:  lda     #$00A8
        sta     z:SIMDP(wMowerPixelY)
@to_move4:
        jmp     @move

; ----------------------------------------------------------------------------
@state3_check:  cmp     #$0003
        bne     @state4_check
        lda     #$00C8
@u_E79C:
        jsl     ::Bank02::Rand
@u_E7A0:  beq     @mow_target
        lda     z:SIMDP(wMowerSectionX)
@u_E7A4:  cmp     #$0006
        bne     @mow_target
        lda     z:SIMDP(wMowerSectionY)
        bne     @mow_target
        lda     #MOWER_RETURN
        sta     a:ABS16(wMowerState)
@mow_target:  lda     z:SIMDP(wMowerSectionX)
        sta     a:ABS16(wMowerTargetSectionX)
@u_E7B8:  lda     z:SIMDP(wMowerSectionY)
        sta     a:ABS16(wMowerTargetSectionY)
        lda     #$0001
        sta     a:ABS16(wMowerEngineOn)
        lda     f:$36
        and     #$00FF
        beq     @to_move5
        lda     #$0042
        sta     f:$2142
@to_move5:  bra     @move
@state4_check:  cmp     #$0004
        bne     @state_other
        lda     z:SIMDP(wMowerSectionY)
        cmp     #$0006
        bcs     @return_row
        lda     #$0002
        sta     z:SIMDP(wMowerDir)
        bra     @park_target
@return_row:  beq     @u_E7EE
        stz     z:SIMDP(wMowerDir)
        bra     @park_target
@u_E7EE:  lda     z:SIMDP(wMowerSectionX)
        cmp     #$0002
        beq     @park_now
        bcc     @park_now
        lda     #$0003
        sta     z:SIMDP(wMowerDir)
        bra     @park_target
@park_now:  lda     #MOWER_PARKED
        sta     a:ABS16(wMowerState)
        stz     a:ABS16(wMowerEngineOn)
        sep     #$20
        .a8
        lda     #$00
        sta     f:$2142
        rep     #$20
@park_target:  .a16
        lda     z:SIMDP(wMowerSectionX)
        sta     a:ABS16(wMowerTargetSectionX)
        lda     z:SIMDP(wMowerSectionY)
        sta     a:ABS16(wMowerTargetSectionY)
        bra     @move
@state_other:  lda     z:SIMDP(wMowerSectionY)
        cmp     #$0004
        bcs     @other_south
        lda     #$0002
        sta     z:SIMDP(wMowerDir)
        bra     @move
@other_south:  cmp     #$0004
        beq     @other_col
        bcc     @other_col
        stz     z:SIMDP(wMowerDir)
        bra     @move
@other_col:  lda     z:SIMDP(wMowerSectionX)
        cmp     #$0003
        bcc     @other_drive
        lda     #$0003
        sta     z:SIMDP(wMowerDir)
        bra     @move
@other_drive:  lda     #MOWER_DRIVE
        sta     a:ABS16(wMowerState)
@move:  lda     z:SIMDP(wMowerDir)
@u_E84C:  asl     a
        tax
@u_E84E:
        lda     f:MowerDirFrame,x
@u_E852:
        sta     a:ABS16(wHazardTempBaseFrame)
        lda     a:ABS16(wYardTickCounter)
@u_E858:  and     #$0003
        asl     a
@u_E85C:  tax
        lda     f:MowerAnimOffset,x
        clc
@u_E862:
        adc     a:ABS16(wHazardTempBaseFrame)
        sta     z:SIMDP(wMowerFrame)
        lda     z:SIMDP(wMowerDir)
        asl     a
@u_E86A:  tax
        lda     f:HumanDirAttr,x
        sta     $44
        lda     a:ABS16(wMowerEngineOn)
@u_E874:  beq     @engine_off
@engine_move:  lda     z:SIMDP(wMowerFrame)
@u_E878:  clc
        adc     #$0006
@u_E87C:  sta     z:SIMDP(wMowerFrame)
@u_E87E:  lda     z:SIMDP(wMowerDir)
@u_E880:  asl     a
        tax
@u_E882:  lda     f:MowerStepDX,x
        clc
        adc     z:SIMDP(wMowerPixelX)
        sta     z:SIMDP(wMowerPixelX)
        lda     f:MowerStepDY,x
        clc
        adc     z:SIMDP(wMowerPixelY)
        sta     z:SIMDP(wMowerPixelY)
        bra     @update_section
@engine_off:  lda     a:ABS16(wMowerIdleTimer)
        bne     @idle_wait
        lda     f:$0100
        lsr     a
        and     #$001F
        bne     @idle_move
        lda     #$0014
        sta     a:ABS16(wMowerIdleTimer)
@idle_move:  lda     z:SIMDP(wMowerDir)
        asl     a
        tax
        lda     f:MowerStepDX,x
        clc
        adc     z:SIMDP(wMowerPixelX)
        sta     z:SIMDP(wMowerPixelX)
        lda     f:MowerStepDY,x
        clc
        adc     z:SIMDP(wMowerPixelY)
        sta     z:SIMDP(wMowerPixelY)
        bra     @update_section
@idle_wait:
        dec     a:ABS16(wMowerIdleTimer)
@u_E8C6:  lda     z:SIMDP(wMowerDir)
@u_E8C8:  asl     a
        tax
@u_E8CA:
        lda     f:MowerDirFrame,x
@u_E8CE:  clc
        adc     #$0040
@u_E8D2:  sta     z:SIMDP(wMowerFrame)
@update_section:  lda     z:SIMDP(wMowerPixelY)
        sec
        sbc     #$0057
@u_E8DA:  jsl     ::Bank02::DivBy12
        sta     z:SIMDP(wMowerSectionY)
@u_E8E0:  lda     z:SIMDP(wMowerPixelY)
        sec
        sbc     #$00AB
@u_E8E6:  clc
        adc     z:SIMDP(wMowerPixelX)
        jsl     ::Bank02::DivBy24
        sta     z:SIMDP(wMowerSectionX)
        cmp     #$0000
        bpl     @sx_nonneg
        stz     z:SIMDP(wMowerSectionX)
@sx_nonneg:  cmp     #$0007
        beq     @sy_check
        bcc     @sy_check
        lda     #$0007
@u_E900:  sta     z:SIMDP(wMowerSectionX)
@sy_check:  lda     z:SIMDP(wMowerSectionY)
        cmp     #$0000
        bpl     @sy_nonneg
        stz     z:SIMDP(wMowerSectionY)
@sy_nonneg:  cmp     #$0006
        beq     @steer_check
        bcc     @steer_check
        lda     #$0006
        sta     z:SIMDP(wMowerSectionY)
@steer_check:  lda     a:ABS16(wMowerEngineOn)
        bne     @toggle
        lda     z:SIMDP(wMowerSectionY)
        cmp     #$0001
        bcs     @row_mid
        lda     #$0002
        sta     z:SIMDP(wMowerDir)
        bra     @col_check
@row_mid:  lda     z:SIMDP(wMowerSectionY)
        cmp     #$0005
        beq     @col_check
        bcc     @col_check
        stz     z:SIMDP(wMowerDir)
@col_check:  lda     z:SIMDP(wMowerSectionX)
        cmp     #$0006
@u_E93A:  beq     @u_E945
@u_E93C:  bcc     @u_E945
        lda     #$0003
        sta     z:SIMDP(wMowerDir)
        bra     @toggle
@u_E945:
        lda     z:SIMDP(wMowerSectionY)
        cmp     #$0004
        bcs     @lower_half
        lda     z:SIMDP(wMowerSectionX)
        cmp     #$0004
        bcs     @toggle
        lda     #$0001
        sta     z:SIMDP(wMowerDir)
        bra     @toggle
@lower_half:  lda     z:SIMDP(wMowerSectionX)
        cmp     #$0003
        bcs     @toggle
        stz     z:SIMDP(wMowerDir)
        lda     z:SIMDP(wMowerSectionY)
        cmp     #$0005
        bcs     @toggle
        lda     a:ABS16(wMowerState)
        cmp     #MOWER_MOW
        bne     @start_script
        lda     #$0001
        sta     z:SIMDP(wMowerDir)
        bra     @toggle
@start_script:  lda     #$0001
        sta     a:ABS16(wMowerScripted)
        stz     a:ABS16(wMowerScriptIndex)
@toggle:  stz     a:ABS16(wMowerLocalTimer)
        lda     a:ABS16(wMowerToggle)
        bne     @toggle_on
        lda     #$0001
        bra     @set_toggle
@toggle_on:  lda     #$0000
@set_toggle:  sta     a:ABS16(wMowerToggle)
        lda     a:ABS16(wCurSectionY)
        cmp     z:SIMDP(wMowerSectionY)
        beq     @sect_x_check
        jmp     Mower_CheckColonyHit

; ----------------------------------------------------------------------------
@sect_x_check:  lda     a:ABS16(wCurSectionX)
        cmp     z:SIMDP(wMowerSectionX)
        beq     @in_ya_section
        jmp     Mower_CheckColonyHit

; ----------------------------------------------------------------------------
@in_ya_section:  lda     #$0003
        sta     a:ABS16(wMowerLocalTimer)
        lda     z:SIMDP(wMowerPixelY)
        sec
        sbc     #$0057
        jsl     ::Bank02::ModBy12
        jsl     ::Bank02::MulBy6
        clc
        adc     #$0006
        and     #$003F
        sta     a:ABS16(wMowerRectY)
        lda     z:SIMDP(wMowerPixelY)
        sec
        sbc     #$00AB
        clc
        adc     z:SIMDP(wMowerPixelX)
        jsl     ::Bank02::ModBy24
        asl     a
        asl     a
        clc
        adc     #$0006
        and     #$007F
        sta     a:ABS16(wMowerRectX)
        lda     z:SIMDP(wMowerDir)
        and     #$0003
        asl     a
        tax
        lda     f:MowerRectOffsetX,x
        clc
        adc     a:ABS16(wMowerRectX)
        sta     a:ABS16(wMowerFrontX)
        lda     f:MowerRectOffsetY,x
        clc
        adc     a:ABS16(wMowerRectY)
        sta     a:ABS16(wMowerFrontY)
        lda     z:SIMDP(wMowerDir)
        and     #$0001
        beq     @rect_horizontal
        lda     a:ABS16(wMowerToggle)
        beq     @rect_up
        lda     a:ABS16(wMowerRectY)
        clc
        adc     #$0006
        sta     a:ABS16(wMowerRectY)
        bra     @rect_ready
@rect_up:  lda     a:ABS16(wMowerRectY)
        sec
        sbc     #$0006
        sta     a:ABS16(wMowerRectY)
        bra     @rect_ready
@rect_horizontal:  lda     a:ABS16(wMowerToggle)
        beq     @rect_left
        lda     a:ABS16(wMowerRectX)
        clc
        adc     #$0006
        sta     a:ABS16(wMowerRectX)
        bra     @rect_ready
@rect_left:  lda     a:ABS16(wMowerRectX)
        sec
        sbc     #$0006
        sta     a:ABS16(wMowerRectX)
@rect_ready:  lda     a:ABS16(wMowerRectX)
        sta     $E5
        lda     a:ABS16(wMowerRectY)
        sta     $E7
@u_EA46:  ldx     #$0010
        ldy     #$0008
        lda     z:SIMDP(wMowerDir)
        and     #$0001
        beq     @rect_set
        phx
        phy
        plx
        ply
@rect_set:  stx     $E9
        sty     $EB
        jsl     Hazard_SquashRect
        lda     #$0040
        jsl     JmpPlaySfx3Long
        lda     a:ABS16(wMowerEngineOn)
        bne     Mower_CheckSectionChange
        jmp     Mower_CheckColonyHit_Done

; ----------------------------------------------------------------------------
; continuation of Mower_Tick (jump/branch target, not an own entry): if the mower's section changed, remember it and call Mower_EnterYASection(X=wMowerFrontX, Y=wMowerFrontY)
Mower_CheckSectionChange:  lda     z:SIMDP(wMowerSectionX)
        cmp     a:ABS16(wMowerLastSectionX)
        bne     @section_changed
        lda     z:SIMDP(wMowerSectionY)
        cmp     a:ABS16(wMowerLastSectionY)
        beq     Mower_CheckColonyHit_Done
@section_changed:  lda     z:SIMDP(wMowerSectionX)
        sta     a:ABS16(wMowerLastSectionX)
        lda     z:SIMDP(wMowerSectionY)
        sta     a:ABS16(wMowerLastSectionY)
        ldx     a:ABS16(wMowerFrontX)
        ldy     a:ABS16(wMowerFrontY)
        jsl     Mower_EnterYASection
        bra     Mower_CheckColonyHit_Done

; continuation of Mower_Tick (entered by jmp): if the engine is on and the mower entered a new section, both colonies' strength in that section loses floor(s/4); counts a wiped section when it hits 0
Mower_CheckColonyHit:  lda     a:ABS16(wMowerEngineOn)
        beq     Mower_CheckColonyHit_Done
        lda     z:SIMDP(wMowerSectionX)
        cmp     a:ABS16(wMowerLastSectionX)
        bne     @new_section
        lda     z:SIMDP(wMowerSectionY)
        cmp     a:ABS16(wMowerLastSectionY)
        beq     Mower_CheckColonyHit_Done
@new_section:  lda     z:SIMDP(wMowerSectionX)
        sta     a:ABS16(wMowerLastSectionX)
        lda     z:SIMDP(wMowerSectionY)
        sta     a:ABS16(wMowerLastSectionY)
        ldx     z:SIMDP(wMowerSectionX)
        ldy     z:SIMDP(wMowerSectionY)
        jsl     ::Bank02::Index8x2
        lda     a:ABS16(wBlackStrengthGrid),x
        sta     $01,s
        beq     @red
        tay
        lsr     a
        lsr     a
        sta     $01,s
        tya
        sec
        sbc     $01,s
        sta     $01,s
        bne     @store_black
        inc     a:ABS16(wBlackSectionsWiped)
@store_black:  sta     a:ABS16(wBlackStrengthGrid),x
@red:  ldx     z:SIMDP(wMowerSectionX)
        ldy     z:SIMDP(wMowerSectionY)
        jsl     ::Bank02::Index8x2
        lda     a:ABS16(wRedStrengthGrid),x
        sta     $01,s
        beq     Mower_CheckColonyHit_Done
        tay
        lsr     a
        lsr     a
        sta     $01,s
        tya
        sec
        sbc     $01,s
        sta     $01,s
        bne     @store_red
        inc     a:ABS16(wRedSectionsWiped)
@store_red:  sta     a:ABS16(wRedStrengthGrid),x

; ply, rtl
Mower_CheckColonyHit_Done:  ply
        rtl

; mower pixel x step per wMowerDir 0-3 (Mower_Tick)
MowerStepDX:
        .word   $0002, $0004, $FFFE, $FFFC
; mower pixel y step per wMowerDir 0-3
MowerStepDY:
        .word   $FFFE, $0000, $0002, $0000
; mower frame offset by wYardTickCounter&3 (blade animation)
MowerAnimOffset:
        .word   $0000, $0040, $0080, $0040
; mower base frame per wMowerDir 0-3
MowerDirFrame:
        .word   $0104, $0100, $0102, $0100

; data (words, indexed by wHumanDir*2): stored in $0234, which the human actor proc ORs with $9C into
; ACTOR_BANK (sprite attribute); dir 1 adds $20
HumanDirAttr:
        .word   $0018, $0038, $0018, $0018, $0018, $0018

; x offset from wMowerRect to the mower hit point, per wMowerDir&3
MowerRectOffsetX:
        .word   $FFF6, $0019, $FFF6, $FFDF
; y offset from wMowerRect to the mower hit point, per wMowerDir&3
MowerRectOffsetY:
        .word   $FFDF, $FFF6, $0019, $FFF6
; X,Y = mower section: returns the first dir 3..0 whose neighbour is in the yard and still uncut
; (Mower_TestCutMask clears it); else x > 7 -> 0, y > 5 -> 1, y < 1 -> 2 and wMowerState = MOWER_RETURN,
; otherwise wYardTickCounter & 3.
Mower_PickDir:
        stx     a:ABS16(wMowerPickDirArgX)
        sty     a:ABS16(wMowerPickDirArgY)
        lda     #$0003
        sta     a:ABS16(wMowerPickDirTempDir)

; loop dir 3..0: X,Y = section + step
Mower_PickDir_TryDir:  lda     a:ABS16(wMowerPickDirTempDir)
        bmi     Mower_PickDir_TryDir_NoneFound
        asl     a
        tax
        lda     f:MowerDirDY,x
        clc
        adc     a:ABS16(wMowerPickDirArgY)
      
        sta     a:ABS16(wMowerPickDirTempY)
        tay
      
        lda     f:MowerDirDX,x
        clc
        adc     a:ABS16(wMowerPickDirArgX)
        sta     a:ABS16(wMowerPickDirTempX)
        tax
      
        jsl     Mower_InYard
        cmp     #$0000
        beq     @next_dir
        jsl     Mower_TestCutMask
        cmp     #$0000
        beq     @next_dir
        lda     a:ABS16(wMowerPickDirTempDir)
        bra     Mower_PickDir_TryDir_Done
@next_dir:  dec     a:ABS16(wMowerPickDirTempDir)
        bra     Mower_PickDir_TryDir

; no uncut neighbour: fall back
Mower_PickDir_TryDir_NoneFound:  lda     a:ABS16(wMowerPickDirArgX)
        cmp     #$0007
        beq     @x_ok
        bcc     @x_ok
        lda     #$0000
        bra     Mower_PickDir_TryDir_Done
@x_ok:  lda     a:ABS16(wMowerPickDirArgY)
        cmp     #$0005
        beq     @y_ok
        bcc     @y_ok
        lda     #$0001
        bra     Mower_PickDir_TryDir_Done
@y_ok:  cmp     #$0001
        bcs     @random
        lda     #$0006
        jsl     Hazard_NotifyStub
        lda     #MOWER_RETURN
        sta     a:ABS16(wMowerState)
        lda     #$0002
        bra     Mower_PickDir_TryDir_Done
@random:  lda     a:ABS16(wYardTickCounter)
        and     #$0003

; rtl
Mower_PickDir_TryDir_Done:  rtl

; data: 4 words dx = 0,+1,0,-1
MowerDirDX:
        .word   $0000, $0001, $0000, $FFFF

; data: 4 words dy = -1,0,+1,0
MowerDirDY:
        .word   $FFFF, $0000, $0001, $0000
; X = row, Y = bit: tests and clears bit Y of wMowerCutMask[X]; returns 1 if it was set.
Mower_TestCutMask:
        pha
        lda     #$0001
@shift:  cpy     #$0000
        beq     @test
        asl     a
        dey
        bra     @shift
@test:  sta     $01,s
        txa
        asl     a
        tax
        lda     a:ABS16(wMowerCutMask),x
        and     $01,s
        beq     @not_set
        lda     a:ABS16(wMowerCutMask),x
        sec
        sbc     $01,s
        sta     a:ABS16(wMowerCutMask),x
        lda     #$0001
        bra     @done
@not_set:  lda     #$0000
@done:  ply
        rtl
; Returns 1 if section (X,Y) is within 0..6 x 0..6.
Mower_InYard:
        lda     #$0000
        cpx     #$0000
        bmi     @done
        cpy     #$0000
        bmi     @done
        cpx     #$0006
        beq     @x_hi_ok
        bcs     @done
@x_hi_ok:  cpy     #$0006
        beq     @inside
        bcs     @done
@inside:  lda     #$0001
@done:  rtl
; Resets wMowerCutMask (rows 3-7 = $7F) and related mower words.
Mower_ResetCutMask:
        stz     a:ABS16(wMowerCutMask)
        stz     a:ABS16(wMowerCutMaskRow1)
        stz     a:ABS16(wMowerCutMaskRow2)
        stz     a:ABS16(wMowerCutMaskRow7)
        ldy     #$0003
Mower_ResetCutMask_Loop:  cpy     #$0008
        beq     Mower_ResetCutMask_Loop_Done
        tya
        asl     a
        tax
        lda     #$007F
        sta     a:ABS16(wMowerCutMask),x
        iny
        bra     Mower_ResetCutMask_Loop

; rtl
Mower_ResetCutMask_Loop_Done:  rtl
; Parked mower: the human walks MowerScriptPath (wMowerScriptIndex); end mark -> state 1.
Mower_FollowScript:
        lda     a:ABS16(wFullGameFlagEB4E)
        beq     @follow
        jmp     @done

; ----------------------------------------------------------------------------
@follow:  lda     a:ABS16(wMowerScriptIndex)
        asl     a
        asl     a
        asl     a
        tax
        lda     f:MowerScriptPath,x
        clc
        adc     #$0008
        sta     z:SIMDP(wMowerPixelX)
        lda     f:::Bank03::MowerScriptPath+2,x ; y
        clc
        adc     #$0020
        sta     z:SIMDP(wMowerPixelY)
        lda     f:::Bank03::MowerScriptPath+4,x ; frame
        sta     z:SIMDP(wMowerFrame)
        lda     f:::Bank03::MowerScriptPath+6,x ; attr, bit 15 = end
        sta     $44
        and     #$8000
        beq     @next_step
        lda     #MOWER_DRIVE
        sta     a:ABS16(wMowerState)
        stz     a:ABS16(wMowerScripted)
@next_step:  inc     a:ABS16(wMowerScriptIndex)
        lda     z:SIMDP(wMowerPixelY)
        sec
        sbc     #$0057
        jsl     ::Bank02::DivBy12
        sta     z:SIMDP(wMowerSectionY)
        lda     z:SIMDP(wMowerPixelY)
        sec
        sbc     #$00AB
        clc
        adc     z:SIMDP(wMowerPixelX)
        jsl     ::Bank02::DivBy24
        sta     z:SIMDP(wMowerSectionX)
@done:  rtl
; Moves the human in yard pixels; turns every 4 ticks (random +-1 while mowing, else Human_SteerToMower);
; occasional pause; sound $44. Kills nothing.
Human_Tick:
        dec     z:SIMDP(wHumanTurnTimer)
        lda     z:SIMDP(wHumanTurnTimer)
        bpl     Human_Tick_Move
      
        lda     a:ABS16(wMowerScripted)
        beq     @steer
        lda     #$0003
        jsl     ::Bank02::Rand
        clc
        adc     z:SIMDP(wHumanDir)
        dec     a
        and     #$0003
        bra     @set_dir
@steer:  jsl     Human_SteerToMower
@set_dir:  sta     z:SIMDP(wHumanDir)
        lda     #$0004
        sta     z:SIMDP(wHumanTurnTimer)

; dir 1 occasionally switches to pause dir 4/5
Human_Tick_Move:  lda     z:SIMDP(wHumanDir)
        cmp     #$0001
        bne     @frame
        lda     f:$0100
        lsr     a
        and     #$0007
        bne     @frame
        lda     #$0002
        jsl     ::Bank02::Rand
        clc
        adc     #$0004
        sta     z:SIMDP(wHumanDir)
        lda     #$0006
        sta     z:SIMDP(wHumanTurnTimer)
@frame:  lda     z:SIMDP(wHumanDir)
        asl     a
        tax
        lda     f:HumanDirFrame,x
        sta     a:ABS16(wHazardTempBaseFrame)
        lda     z:SIMDP(wHumanDir)
        cmp     #$0003
        beq     @walk_anim
        bcc     @walk_anim
        lda     a:ABS16(wYardTickCounter)
        and     #$0001
        beq     @add_base
        lda     #$0030
        bra     @add_base
@walk_anim:  lda     a:ABS16(wYardTickCounter)
        and     #$0003
        asl     a
        tax
        lda     f:HumanWalkFrame,x
@add_base:  clc
        adc     a:ABS16(wHazardTempBaseFrame)
        sta     z:SIMDP(wHumanFrame)
        lda     z:SIMDP(wHumanDir)
        asl     a
        tax
        lda     f:HumanDirAttr,x
        sta     $34
        lda     z:SIMDP(wHumanDir)
        asl     a
        tax
        lda     f:HumanStepDX,x
        clc
        adc     z:SIMDP(wHumanPixelX)
        sta     z:SIMDP(wHumanPixelX)
        lda     f:HumanStepDY,x
        clc
        adc     z:SIMDP(wHumanPixelY)
        sta     z:SIMDP(wHumanPixelY)
        sec
        sbc     #$005F
        jsl     ::Bank02::DivBy12
        sta     z:SIMDP(wHumanSectionY)
        lda     z:SIMDP(wHumanPixelY)
        sec
        sbc     #$00AF
        clc
        adc     z:SIMDP(wHumanPixelX)
        jsl     ::Bank02::DivBy24
        sta     z:SIMDP(wHumanSectionX)
        cmp     #$0000
        bpl     @x_hi
        stz     z:SIMDP(wHumanSectionX)
@x_hi:  cmp     #$0006
        beq     @clamp_y
        bcc     @clamp_y
        lda     #$0006
        sta     z:SIMDP(wHumanSectionX)
@clamp_y:  lda     z:SIMDP(wHumanSectionY)
        cmp     #$0000
        bpl     @y_hi
        stz     z:SIMDP(wHumanSectionY)
@y_hi:  cmp     #$0006
        beq     @y_edge
        bcc     @y_edge
        lda     #$0006
        sta     z:SIMDP(wHumanSectionY)
@y_edge:  cmp     #$0001
        bcs     @y_far
        lda     #$0002
        sta     z:SIMDP(wHumanDir)
        bra     @x_check
@y_far:  cmp     #$0005
        beq     @x_check
        bcc     @x_check
        stz     z:SIMDP(wHumanDir)
@x_check:  lda     z:SIMDP(wHumanSectionX)
        cmp     #$0005
        beq     @x_near
        bcc     @x_near
        lda     #$0003
        sta     z:SIMDP(wHumanDir)
        bra     @sound
@x_near:  cmp     #$0004
        bcs     @sound
        lda     #$0001
        sta     z:SIMDP(wHumanDir)
@sound:  lda     z:SIMDP(wHumanDir)
        cmp     #$0004
        bcc     @done
        lda     #$0006
        jsl     ::Bank02::Rand
        bne     @done
        lda     #$0044
        jsl     JmpPlaySfx3Long
@done:  rtl
; Picks the human's heading toward the mower's section.
Human_SteerToMower:
        lda     z:SIMDP(wHumanSectionX)
        sec
        sbc     z:SIMDP(wMowerSectionX)
        sta     a:ABS16(wHumanSteerTempDX)
        lda     z:SIMDP(wHumanSectionY)
        sec
        sbc     z:SIMDP(wMowerSectionY)
        sta     a:ABS16(wHumanSteerTempDY)
        lda     a:ABS16(wHumanSteerTempDX)
        bmi     @abs_x_done
        eor     #$FFFF
        inc     a
@abs_x_done:  sta     a:ABS16(wHumanSteerTempAbsDX)
        lda     a:ABS16(wHumanSteerTempDY)
        bmi     @abs_y_done
        eor     #$FFFF
        inc     a
@abs_y_done:  sta     a:ABS16(wHumanSteerTempAbsDY)
        cmp     #$0001
        bcs     @check_near
        lda     a:ABS16(wHumanSteerTempAbsDX)
        cmp     #$0001
        bcs     @check_near
        lda     a:ABS16(wMowerEngineOn)
        beq     @check_near
        lda     #$0044
        jsl     JmpPlaySfx3Long
@check_near:  lda     a:ABS16(wHumanSteerTempAbsDX)
        cmp     #$0002
        bcs     @by_y
        lda     a:ABS16(wHumanSteerTempAbsDY)
        cmp     #$0002
        bcs     @by_y
        lda     a:ABS16(wYardTickCounter)
        and     #$0003
        bra     Human_SteerToMower_Done
@by_y:  lda     a:ABS16(wHumanSteerTempDY)
        bpl     @y_pos
        lda     #$0002
        bra     Human_SteerToMower_Done
@y_pos:  cmp     #$0001
        beq     @by_x
        bcc     @by_x
        lda     #$0000
        bra     Human_SteerToMower_Done
@by_x:  lda     a:ABS16(wHumanSteerTempDX)
        bpl     @x_pos
        lda     #$0001
        bra     Human_SteerToMower_Done
@x_pos:  cmp     #$0001
        beq     Human_SteerToMower_RandomDir
        bcc     Human_SteerToMower_RandomDir
        lda     #$0003
        bra     Human_SteerToMower_Done

; A = wYardTickCounter & 3
Human_SteerToMower_RandomDir:
        lda     a:ABS16(wYardTickCounter)
        and     #$0003

; rtl
Human_SteerToMower_Done:  rtl

; 42 bytes of leftover code (unreferenced): a direction picker on DP \$2A/\$2C (-> 1 / 3 / 0, else
; wYardTickCounter & 3), shaped like Mower_PickDir's fallback
Data_03EE3C:  .byte   $A5
        .byte   $2A
        .byte   $C9
        .byte   $05
        .byte   $00
        .byte   $B0
        .byte   $05
        .byte   $A9
        .byte   $01
        .byte   $00
        .byte   $80
        .byte   $1D
        .byte   $C9
        .byte   $07
        .byte   $00
        .byte   $F0
        .byte   $07
        .byte   $90
        .byte   $05
        .byte   $A9
        .byte   $03
        .byte   $00
        .byte   $80
        .byte   $11
        .byte   $A5
        .byte   $2C
        .byte   $F0
        .byte   $07
        .byte   $30
        .byte   $05
        .byte   $A9
        .byte   $00
        .byte   $00
        .byte   $80
        .byte   $06
        .byte   $AD
        .byte   $78
        .byte   $E8
        .byte   $29
        .byte   $03
        .byte   $00
        .byte   $6B
; Deletes every surface creature in the mower rectangle with a corpse; spider -> Spider_Kill; yellow ant
; -> YA_Die(5). Bug: leaves ghost occupancy bytes (docs/bugs_and_glitches.md)
Hazard_SquashRect:
        lda     $E5
        clc
        adc     $EB
        sta     a:ABS16(wSquashRectRight)
        lda     $E7
        clc
        adc     $E9
        sta     a:ABS16(wSquashRectBottom)
      
        stz     a:ABS16(wSquashRectSlot)

; for each surface slot
Hazard_SquashRect_Loop:
        ldx     a:ABS16(wSquashRectSlot)
      
        cpx     a:ABS16(wSurfaceCount)
        beq     Hazard_SquashRect_Spider
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        beq     Hazard_SquashRect_Next
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        cmp     $E7
        bcc     Hazard_SquashRect_Next
        cmp     a:ABS16(wSquashRectBottom)
        beq     @y_ok
        bcs     Hazard_SquashRect_Next
@y_ok:  sta     a:ABS16(wSquashRectTempY)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        cmp     $E5
        bcc     Hazard_SquashRect_Next
        cmp     a:ABS16(wSquashRectRight)
        beq     Hazard_SquashRect_XOk
        bcs     Hazard_SquashRect_Next

; clear slot, put corpse (PlaceCorpse)
Hazard_SquashRect_XOk:
        sta     a:ABS16(wSquashRectTempX)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        stz     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        and     #$0080
        ldx     a:ABS16(wSquashRectTempX)
        ldy     a:ABS16(wSquashRectTempY)
        jsl     ::Bank02::PlaceCorpse
Hazard_SquashRect_Next:  inc     a:ABS16(wSquashRectSlot)
        bra     Hazard_SquashRect_Loop

; spider inside the rect? -> Spider_Kill
Hazard_SquashRect_Spider:  lda     z:SIMDP(wSpiderPixelX)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     $E5
        bcc     @yellow
        cmp     a:ABS16(wSquashRectRight)
        bcs     @yellow
        lda     z:SIMDP(wSpiderPixelY)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     $E7
        bcc     @yellow
        cmp     a:ABS16(wSquashRectBottom)
        bcs     @yellow
        jsl     Spider_Kill
@yellow:  lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_SURFACE
        bne     @done
        lda     z:SIMDP(wYellowX)
        cmp     $E5
        bcc     @done
        cmp     a:ABS16(wSquashRectRight)
        beq     @yellow_y
        bcs     @done
@yellow_y:  lda     z:SIMDP(wYellowY)
        cmp     $E7
        bcc     @done
        cmp     a:ABS16(wSquashRectBottom)
        beq     @yellow_hit
        bcs     @done
@yellow_hit:  lda     #DEATH_STEPPED
        jsl     YA_Die
@done:  rtl
; Mower enters the yellow ant's section: each surface creature dies with p=1/4 (cell cleared), spider
; p=3/4, yellow ant p=1/2 -> YA_Die(6).
Mower_EnterYASection:
        phx
        phy
        pha
        lda     z:SIMDP(wGameMode)
        cmp     #GAMEMODE_TUTORIAL
        beq     Mower_EnterYASection_Done
        lda     a:ABS16(wSurfaceCount)
        sta     $01,s
@loop:  lda     $01,s
        beq     @spider
        dec     a
        sta     $01,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        beq     @next
        lda     #$0004
        jsl     ::Bank02::Rand
        bne     @next
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        tay
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        tax
        jsl     ::Bank02::MapIndex128
        lda     $01,s
        tay
        sep     #$20
        .a8
        stz     a:$00,x
        tyx
        stz     a:ABS16(wSurfaceFlags),x
        rep     #$20
@next:  .a16
        bra     @loop
@spider:  lda     z:SIMDP(wSpiderActive)
        beq     @yellow
        lda     #$0004
        jsl     ::Bank02::Rand
        beq     @yellow
        jsl     Spider_Kill
@yellow:  lda     z:SIMDP(wYellowPossessMode)
        cmp     #$0001
        beq     @yellow_layer
        bcs     Mower_EnterYASection_Done
@yellow_layer:  lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_SURFACE
        bne     Mower_EnterYASection_Done
        lda     #$0002
        jsl     ::Bank02::Rand
        beq     Mower_EnterYASection_Done
        lda     #DEATH_MOWER
        jsl     YA_Die
Mower_EnterYASection_Done:  ply
        ply
        ply
        rtl
