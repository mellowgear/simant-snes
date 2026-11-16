; engine/yellow_ant/tick.asm -- yellow ant: per-step order handler, YA_Tick, animations


; (no label in the source, code at $BC2E) one step of the yellow ant's current order ($68 mode copied from $6A, 0 walk / 1 go to cell / 3 attack ant / 4 beg nestmate for food): finds the target, steps toward it, drops trail, drains energy, enters/leaves nests, then dispatches the fight / feed result and places the ant (YA_SetPos); finally surface outlet tile $20 -> YA_Die(DEATH_OUTLET)
; in:  $C1 order active, $6A mode, $70/$72/$74 goal x/y/layer; modes 3/4: target creature $60 layer, $5C slot,
;      $5E flags (kind nibble must still match)
; out: wYACmdStepResult 0 still going, $FFFF done, $FFFE target lost/blocked; $7A step counter ++; $02B5 = 1
;      when the order ends or the ant changes layer (?). Note wYACmdNextX/DY are reused as the next cell.
YA_CommandStep:
        lda     z:SIMDP(wClickCommand)
        sta     z:SIMDP(wYACmdMode)
        lda     z:SIMDP(wToolPending)
        bne     @has_command
        jmp     @check_outlet

; ----------------------------------------------------------------------------
@has_command:  stz     a:ABS16(wYACmdStepResult)
        lda     z:SIMDP(wYACmdMode)
        cmp     #$0003
        bcs     @load_target
        jmp     @goto_phase

; ----------------------------------------------------------------------------
@load_target:  lda     z:SIMDP(wFindObjectLayer)
        sta     a:ABS16(wCreatureRecLayer)
        lda     z:SIMDP(wFoundObjectIndex)
        sta     a:ABS16(wCreatureRecSlot)
        lda     #$F459
        sta     a:ABS16(wCreatureRecX)
        lda     #$F45B
        sta     a:ABS16(wCreatureRecY)
        lda     #$F45D
        sta     a:ABS16(wCreatureRecFlags)
        lda     #$F45F
        sta     a:ABS16(wCreatureRecState)
        lda     #$F461
        sta     a:ABS16(wCreatureRecAux)
        jsl     Creature_LoadRecord
        sta     a:ABS16(wYACmdTargetFound)
        cmp     #$0000
        bne     @target_exists
        jmp     @target_gone

; ----------------------------------------------------------------------------
@target_exists:  lda     a:ABS16(wYACmdTargetFlags)
        and     #$00F0
        sta     a:ABS16(wYACmdTargetKind)
        lda     z:SIMDP(wFindObjectId)
        and     #$00F0
        cmp     a:ABS16(wYACmdTargetKind)
        beq     @same_kind
        jmp     @target_gone

; ----------------------------------------------------------------------------
@same_kind:  lda     z:SIMDP(wYellowLayer)
        cmp     z:SIMDP(wFindObjectLayer)
        bne     @approach
        lda     z:SIMDP(wYellowX)
        sec
        sbc     a:ABS16(wYACmdTargetX)
        cmp     #$0000
        bpl     @abs_dx
        eor     #$FFFF
        inc     a
; same layer and within 1 cell (Chebyshev): face it and finish
@abs_dx:  sta     a:ABS16(wYACmdNextX)
        lda     z:SIMDP(wYellowY)
        sec
        sbc     a:ABS16(wYACmdTargetY)
        cmp     #$0000
        bpl     @abs_dy
        eor     #$FFFF
        inc     a
@abs_dy:  sta     a:ABS16(wYACmdNextY)
        cmp     #$0001
        beq     @dy_adjacent
        bcs     @approach
@dy_adjacent:  lda     a:ABS16(wYACmdNextX)
        cmp     #$0001
        beq     @adjacent
        bcs     @approach
@adjacent:  lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wDirFromX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wYACmdTargetX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wYACmdTargetY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DirToTarget
        dec     a
        sta     a:ABS16(wYACmdTargetDir)
        bmi     @face_done
        sta     z:SIMDP(wYellowHeading)
@face_done:  lda     #$FFFF
        sta     a:ABS16(wYACmdStepResult)
        jmp     @check_arrived

; ----------------------------------------------------------------------------
; target moved: chase its current cell
@approach:  lda     a:ABS16(wYACmdTargetX)
        sta     $62
        sta     z:SIMDP(wToolTargetX)
        lda     a:ABS16(wYACmdTargetY)
        sta     $64
        sta     z:SIMDP(wToolTargetY)
        bra     @goto_phase
@target_gone:  lda     #$FFFE
        jmp     @check_arrived

; ----------------------------------------------------------------------------
@goto_phase:  lda     z:SIMDP(wYACmdMode)
        cmp     #$0001
        beq     @same_layer
        jmp     @pathfind

; ----------------------------------------------------------------------------
@same_layer:  lda     z:SIMDP(wYellowLayer)
        cmp     z:SIMDP(wToolKind)
        beq     @step_direct
        jmp     @pathfind

; ----------------------------------------------------------------------------
; mode 1 on the goal's layer: if the next straight step is the goal cell, act on it (dig, pick up...)
; instead of moving; next cell clamped to the 128x64 surface (keeps old coord when off map)
@step_direct:  lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wDirFromX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wDirFromY)
        lda     z:SIMDP(wToolTargetX)
        sta     a:ABS16(wDirToX)
        lda     z:SIMDP(wToolTargetY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DirToTarget
        sta     a:ABS16(wYACmdTargetDir)
        asl     a
        tax
        lda     f:::Bank02::DirDX,x
        clc
        adc     z:SIMDP(wYellowX)
        sta     a:ABS16(wYACmdNextX)
        lda     f:::Bank02::DirDY,x
        clc
        adc     z:SIMDP(wYellowY)
        sta     a:ABS16(wYACmdNextY)
        bmi     @clamp_y
        cmp     #$003F
        beq     @clamp_x_check
        bcc     @clamp_x_check
@clamp_y:  lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wYACmdNextY)
@clamp_x_check:  lda     a:ABS16(wYACmdNextX)
        bmi     @clamp_x
        cmp     #$007F
        beq     @check_arrive
        bcc     @check_arrive
@clamp_x:  lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wYACmdNextX)
@check_arrive:  lda     a:ABS16(wYACmdNextX)
        cmp     z:SIMDP(wToolTargetX)
        bne     @pathfind
        lda     a:ABS16(wYACmdNextY)
        cmp     z:SIMDP(wToolTargetY)
        bne     @pathfind
        ldx     a:ABS16(wYACmdNextX)
        ldy     a:ABS16(wYACmdNextY)
        lda     z:SIMDP(wYellowLayer)
        jsl     YA_ActAtCell
        sta     a:ABS16(wYACmdStepResult)
        cmp     #$0001
        bne     @act_failed
        lda     #$FFFF
        bra     @store_result
@act_failed:  lda     #$FFFE
@store_result:  jmp     @check_arrived

; ----------------------------------------------------------------------------
@pathfind:  lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wNavDirToTargetArgFromLayer)
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wNavDirToTargetArgFromX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wNavDirToTargetArgFromY)
        lda     z:SIMDP(wToolKind)
        sta     a:ABS16(wNavDirToTargetArgToLayer)
        lda     z:SIMDP(wToolTargetX)
        sta     a:ABS16(wNavDirToTargetArgToX)
        lda     z:SIMDP(wToolTargetY)
        sta     a:ABS16(wNavDirToTargetArgToY)
        jsl     Nav_DirToTarget
        sta     a:ABS16(wYACmdTargetDir)
        bpl     @move_cell
        sta     a:ABS16(wYACmdStepResult)
        jmp     @check_arrived

; ----------------------------------------------------------------------------
@move_cell:  asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     z:SIMDP(wYellowX)
        sta     a:ABS16(wYACmdNextX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     z:SIMDP(wYellowY)
        sta     a:ABS16(wYACmdNextY)
        lda     z:SIMDP(wYellowX)
        sta     $6C
        lda     z:SIMDP(wYellowY)
        sta     $6E
        lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYAMoveToLayer)
        lda     a:ABS16(wYACmdNextX)
        sta     a:ABS16(wYAMoveToX)
        lda     a:ABS16(wYACmdNextY)
        sta     a:ABS16(wYAMoveToY)
        lda     z:SIMDP(wYellowKind)
        sta     a:ABS16(wYAMoveToKind)
        lda     a:ABS16(wYACmdTargetDir)
        sta     a:ABS16(wYAMoveToHeading)
        jsl     YA_MoveTo
        cmp     #$0000
        bne     @sfx_blocked
        lda     #$001A
        jsl     JmpPlaySfx3IfIdle
        bra     @after_move
@sfx_blocked:  lda     #$001C
        jsl     JmpPlaySfx3IfIdle
; walking with food on the surface lays the colony's food trail; strength decays by 1 per step down to 10
@after_move:  inc     z:SIMDP(wYAStepCount)
        lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_SURFACE
        bne     @nest_gradient
        lda     z:SIMDP(wYellowTrailStrength)
        beq     @trail_done
        bmi     @trail_done
        lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_WORKER_FOOD
        beq     @carrying_food
        cmp     #YA_KIND_SOLDIER_FOOD
        bne     @trail_done
@carrying_food:  ldx     z:SIMDP(wYellowX)
        ldy     z:SIMDP(wYellowY)
        lda     z:SIMDP(wYellowColony)
        bne     @red_trail
        lda     z:SIMDP(wYellowTrailStrength)
        jsl     DepositFoodTrailB
        bra     @trail_decay
@red_trail:  lda     z:SIMDP(wYellowTrailStrength)
        jsl     DepositFoodTrailR
@trail_decay:  lda     z:SIMDP(wYellowTrailStrength)
        cmp     #$000A
        beq     @trail_done
        bcc     @trail_done
        dec     z:SIMDP(wYellowTrailStrength)
; vestigial: loads X/Y/A=$32 for a call that is no longer there (possession leftover)
@trail_done:  lda     a:ABS16(wYellowPossessActive)
        beq     @energy_tick
        ldx     z:SIMDP(wYellowX)
        ldy     z:SIMDP(wYellowY)
        lda     #$0032
        bra     @energy_tick
@nest_gradient:  ldx     z:SIMDP(wYellowX)
        ldy     z:SIMDP(wYellowY)
        lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_BLACK_NEST
        bne     @red_gradient
        jsl     ::Bank02::Nest_MarkExit
        bra     @energy_tick
@red_gradient:  jsl     ::Bank02::NestC_MarkExit
; every 2nd step: -1 energy; a female that has not founded a nest also drains the black colony
@energy_tick:  lda     z:SIMDP(wYAStepCount)
        and     #$0001
        bne     @arrival_checks
        lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_FEMALE
        bne     @drain_yellow
        lda     a:ABS16(wYellowFoundedNest)
        bne     @drain_yellow
        lda     a:ABS16(wBlackColonyEnergy)
        beq     @drain_yellow
        bmi     @drain_yellow
        lda     a:ABS16(wBlackEnergyDrainOff)
        bne     @drain_yellow
        dec     a:ABS16(wBlackColonyEnergy)
@drain_yellow:  lda     a:ABS16(wYellowEnergy)
        dec     a
        jsl     YA_SetEnergy
@arrival_checks:  lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_SURFACE
        beq     @surface_arrival
        jmp     @nest_arrival

; ----------------------------------------------------------------------------
@surface_arrival:  ldx     z:SIMDP(wYellowX)
        ldy     z:SIMDP(wYellowY)
        jsl     ::Bank02::IsNestEntrance
        cmp     #$0000
        bne     @on_entrance
        jmp     @check_arrived

; ----------------------------------------------------------------------------
; on a nest hole: go down if the goal is in a nest, or if this hole is the goal itself
@on_entrance:  lda     z:SIMDP(wToolKind)
        cmp     #$0001
        beq     @target_surface
        bcs     @enter_nest
@target_surface:  lda     z:SIMDP(wYellowLayer)
        cmp     z:SIMDP(wToolKind)
        beq     @at_x
        jmp     @check_arrived

; ----------------------------------------------------------------------------
@at_x:  lda     z:SIMDP(wYellowX)
        cmp     z:SIMDP(wToolTargetX)
        beq     @at_y
        jmp     @check_arrived

; ----------------------------------------------------------------------------
@at_y:  lda     z:SIMDP(wYellowY)
        cmp     z:SIMDP(wToolTargetY)
        beq     @enter_nest
        jmp     @check_arrived

; ----------------------------------------------------------------------------
@enter_nest:  lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYACmdPrevLayer)
        jsl     YA_EnterNest
        lda     a:ABS16(wYACmdPrevLayer)
        cmp     z:SIMDP(wToolKind)
        beq     @entered_x
        jmp     @check_arrived

; ----------------------------------------------------------------------------
@entered_x:  lda     a:ABS16(wYACmdNextX)
        cmp     z:SIMDP(wToolTargetX)
        beq     @entered_y
        jmp     @check_arrived

; ----------------------------------------------------------------------------
@entered_y:  lda     a:ABS16(wYACmdNextY)
        cmp     z:SIMDP(wToolTargetY)
        beq     @entered
        jmp     @check_arrived

; ----------------------------------------------------------------------------
@entered:  lda     #$0001
        sta     f:LOWRAM(wFollowYellowPending)
        lda     #$FFFF
        sta     a:ABS16(wYACmdStepResult)
        jmp     @check_arrived

; ----------------------------------------------------------------------------
@nest_arrival:  lda     z:SIMDP(wYellowY)
        bne     @nest_tile_check
        lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYACmdPrevLayer)
        jsl     YA_LeaveNest
        lda     a:ABS16(wYACmdPrevLayer)
        cmp     z:SIMDP(wToolKind)
        beq     @exit_x
        jmp     @check_arrived

; ----------------------------------------------------------------------------
@exit_x:  lda     a:ABS16(wYACmdNextX)
        cmp     z:SIMDP(wToolTargetX)
        beq     @exit_y
        jmp     @check_arrived

; ----------------------------------------------------------------------------
@exit_y:  lda     a:ABS16(wYACmdNextY)
        cmp     z:SIMDP(wToolTargetY)
        beq     @exited
        jmp     @check_arrived

; ----------------------------------------------------------------------------
@exited:  lda     #$0001
        sta     f:LOWRAM(wFollowYellowPending)
        lda     #$FFFF
        sta     a:ABS16(wYACmdStepResult)
        jmp     @check_arrived

; ----------------------------------------------------------------------------
; standing on a goal NEST_CROSSING cell: non-queens hop to the other nest layer at the same x,y
@nest_tile_check:  ldx     z:SIMDP(wToolTargetX)
        ldy     z:SIMDP(wToolTargetY)
        lda     z:SIMDP(wYellowLayer)
        jsl     Cell_GetTerrain
        cmp     #NEST_CROSSING
        beq     @swap_nest
        jmp     @check_arrived

; ----------------------------------------------------------------------------
@swap_nest:  lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_QUEEN
        beq     @check_arrived
        lda     z:SIMDP(wToolTargetX)
        cmp     z:SIMDP(wYellowX)
        bne     @check_arrived
        lda     z:SIMDP(wToolTargetY)
        cmp     z:SIMDP(wYellowY)
        bne     @check_arrived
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
        lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_BLACK_NEST
        bne     @swap_to_red
        lda     #$0003
        bra     @store_layer
@swap_to_red:  lda     #LAYER_BLACK_NEST
@store_layer:  sta     z:SIMDP(wYellowLayer)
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
        lda     #$0001
        sta     f:LOWRAM(wFollowYellowPending)
        lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_RED_NEST
        bne     @swapped                ; no-op compare, both paths land here
@swapped:  lda     #$FFFF
        sta     a:ABS16(wYACmdStepResult)
; mode 0 (walk) ends on reaching the goal cell; modes 3/4 then fight or get fed
@check_arrived:  lda     a:ABS16(wYACmdStepResult)
        bne     @check_result
        lda     z:SIMDP(wYellowLayer)
        cmp     z:SIMDP(wToolKind)
        bne     @check_result
        lda     z:SIMDP(wYellowX)
        cmp     z:SIMDP(wToolTargetX)
        bne     @check_result
        lda     z:SIMDP(wYellowY)
        cmp     z:SIMDP(wToolTargetY)
        bne     @check_result
        lda     z:SIMDP(wYACmdMode)
        cmp     #$0000
        bne     @check_result
        lda     #$FFFF
        sta     a:ABS16(wYACmdStepResult)
@check_result:  lda     a:ABS16(wYACmdStepResult)
        bne     @aborted
        jmp     @check_outlet

; ----------------------------------------------------------------------------
@aborted:  cmp     #$FFFE
        bne     @not_aborted
        lda     #$0001
        sta     f:LOWRAM(wFollowYellowPending)
        jmp     @place_ant

; ----------------------------------------------------------------------------
@not_aborted:  lda     z:SIMDP(wYACmdMode)
        cmp     #$0003
        bne     @check_feed_mode
        lda     #$0001
        sta     a:ABS16(wYellowFighting)
        ldx     z:SIMDP(wFoundObjectIndex)
        lda     z:SIMDP(wFindObjectLayer)
        jsl     FightYellowAnt
        lda     #$0000
        sta     a:ABS16(wYellowFighting)
        jmp     @place_ant

; ----------------------------------------------------------------------------
@check_feed_mode:  cmp     #$0004
        beq     @feed_nestmate
        jmp     @place_ant

; ----------------------------------------------------------------------------
; turn the nestmate to face the yellow (unless kind nibble $60), then +1 energy and the "fed" message
@feed_nestmate:  lda     a:ABS16(wYACmdTargetX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wYACmdTargetY)
        sta     a:ABS16(wDirFromY)
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wDirToX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DirToTarget
        dec     a
        sta     a:ABS16(wYACmdTargetDir)
        bmi     @fed
        lda     a:ABS16(wYACmdTargetFlags)
        and     #$0070
        cmp     #$0060
        beq     @fed
        lda     a:ABS16(wYACmdTargetFlags)
        and     #$00F8
        ora     a:ABS16(wYACmdTargetDir)
        sta     a:ABS16(wYACmdTargetFlags)
        lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wCreatureRecLayer)
        lda     z:SIMDP(wFoundObjectIndex)
        sta     a:ABS16(wCreatureRecSlot)
        lda     a:ABS16(wYACmdTargetX)
        sta     a:ABS16(wCreatureRecX)
        lda     a:ABS16(wYACmdTargetY)
        sta     a:ABS16(wCreatureRecY)
        lda     a:ABS16(wYACmdTargetFlags)
        sta     a:ABS16(wCreatureRecFlags)
        lda     a:ABS16(wYACmdTargetField4)
        sta     a:ABS16(wCreatureRecState)
        lda     a:ABS16(wYACmdTargetField5)
        sta     a:ABS16(wCreatureRecAux)
        jsl     Creature_SetSlot
        lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wCellSetLayer)
        lda     a:ABS16(wYACmdTargetX)
        sta     a:ABS16(wCellSetX)
        lda     a:ABS16(wYACmdTargetY)
        sta     a:ABS16(wCellSetY)
        lda     a:ABS16(wYACmdTargetFlags)
        sta     a:ABS16(wCellSetMarker)
        jsl     Cell_SetOccupancy
@fed:  lda     #$0001
        jsl     YA_AddEnergy
        lda     #MSG_FED_BY_NESTMATE
        jsl     ::Bank02::PostMessage
@place_ant:  ldx     z:SIMDP(wYellowX)
        ldy     z:SIMDP(wYellowY)
        lda     z:SIMDP(wYellowLayer)
        jsl     YA_SetPos
@check_outlet:  lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_SURFACE
        bne     @command_done
        ldx     z:SIMDP(wYellowX)
        ldy     z:SIMDP(wYellowY)
        jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        cmp     #TERRAIN_OUTLET
        bne     @command_done
        lda     #DEATH_OUTLET
        jsl     YA_Die
@command_done:  rtl
; Per-tick yellow ant entry: wYellowPossessMode != 0 takes the (dead) spider-possession path.
YA_Tick:pha
        pha
        pha
        lda     z:SIMDP(wYellowPossessMode)
        beq     YA_Tick_Normal
        jmp     YA_Tick_OutOfEnergy_Done

; ----------------------------------------------------------------------------
; Draws the yellow ant, drains wYellowEnergy every wYellowDrainPeriod ticks (wYellowDrainCounter), extra
; -1 in nest water; queen ($60) in a nest lays an egg every 16 ticks if Rand(128) <= energy.
YA_Tick_Normal:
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
; fires when the counter's low 6 bits reach 0, so a period > 63 still drains every 64 ticks
        dec     a:ABS16(wYellowDrainCounter)
        lda     a:ABS16(wYellowDrainCounter)
        and     #$003F
        bne     @check_water
        lda     a:ABS16(wYellowEnergy)
        dec     a
        jsl     YA_SetEnergy
        lda     a:ABS16(wYellowDrainPeriod)
        sta     a:ABS16(wYellowDrainCounter)
@check_water:  lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_BLACK_NEST
        bcc     @check_queen
        ldx     z:SIMDP(wYellowX)
        ldy     z:SIMDP(wYellowY)
        jsl     Cell_GetTerrain
        sta     $01,s
        cmp     #$004E
        bcc     @check_queen
        lda     a:ABS16(wYellowEnergy)
        dec     a
        jsl     YA_SetEnergy
@check_queen:  lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_QUEEN
        bne     @energy_check
        lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_SURFACE
        beq     @energy_check
        bcc     @energy_check
        lda     a:ABS16(wSimTick)
        and     #$000F
        bne     @energy_check
; egg goes 2 cells behind her (heading ^ 4 = opposite)
        lda     z:SIMDP(wYellowHeading)
        eor     #$0004
        asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        asl     a
        adc     z:SIMDP(wYellowY)
        sta     $03,s
        tay
        lda     f:::Bank02::HeadingDX,x
        asl     a
        adc     z:SIMDP(wYellowX)
        sta     $05,s
        tax
        jsl     ::Bank02::InNestBounds
        cmp     #$0000
        beq     @energy_check
        lda     #$0080
        jsl     ::Bank02::Rand
        cmp     a:ABS16(wYellowEnergy)
        beq     @lay_egg
        bcs     @energy_check
@lay_egg:  lda     $05,s
        tax
        lda     $03,s
        tay
        lda     z:SIMDP(wYellowColony)
        bne     @red_egg
        lda     #$0001
        jsl     ::Bank02::Queen_LayEgg
        jsl     ::Bank02::NestB_EnergyDrain
        bra     @egg_energy
@red_egg:  lda     #$0001
        jsl     ::Bank02::Queen_LayEggRed
        jsl     ::Bank02::NestC_EnergyDrain
@egg_energy:  lda     a:ABS16(wYellowEnergy)
        dec     a
        jsl     YA_SetEnergy
@energy_check:  lda     a:ABS16(wYellowEnergy)
        beq     YA_Tick_OutOfEnergy
        bpl     YA_Tick_OutOfEnergy_Done
; Energy 0: eats carried food (energy 100, msg $27) or wYellowStarveCounter++ and at 100 YA_Die
; (8 starved; 7 drowned when in a nest on a flooded tile >= $4E).
YA_Tick_OutOfEnergy:
        lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_WORKER_FOOD
        beq     @eat_carried
        cmp     #YA_KIND_SOLDIER_FOOD
        bne     @starving
@eat_carried:  lda     z:SIMDP(wYellowKind)
        and     #$00F7                  ; drop the carrying-food bit
        sta     z:SIMDP(wYellowKind)
        jsl     ::Bank02::YA_RefillEnergy
        lda     #$0064
        jsl     YA_SetEnergy
        lda     #MSG_REGAINED_STRENGTH
        jsl     ::Bank02::PostMessage
        bra     YA_Tick_OutOfEnergy_Done
@starving:  inc     a:ABS16(wYellowStarveCounter)
        lda     a:ABS16(wYellowStarveCounter)
        cmp     #$0064
        bcc     YA_Tick_OutOfEnergy_Done
        lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_BLACK_NEST
        bcc     @starved
        lda     $01,s
        cmp     #$004E
        bcc     @starved
        lda     #DEATH_DROWNED
        bra     @die
@starved:  lda     #DEATH_STARVED
@die:  jsl     YA_Die
YA_Tick_OutOfEnergy_Done:  ply
        ply
        ply
        rtl

; wYADeathAnimArgLayer = layer, F467/F469 = x,y, F46B = heading, F46D = sprite kind ($70), F46F = cause (0 battle, 2 antlion, 10 outlet): animates the yellow ant as sprite kind F46D for 6 / 20 / 32 frames (random headings, antlion pit tiles $3B-$3D, outlet tile change), then restores the ant
YA_PlayDeathAnim:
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
        lda     a:ABS16(wYADeathAnimArgLayer)
        sta     a:ABS16(wYADeathAnimSavedLayer)
        lda     a:ABS16(wYADeathAnimArgX)
        sta     a:ABS16(wYADeathAnimSavedX)
        lda     a:ABS16(wYADeathAnimArgY)
        sta     a:ABS16(wYADeathAnimSavedY)
        lda     z:SIMDP(wYellowKind)
        sta     a:ABS16(wYADeathAnimSavedKind)
        lda     a:ABS16(wYADeathAnimArgHeading)
        sta     a:ABS16(wYADeathAnimSavedHeading)
        lda     a:ABS16(wYADeathAnimArgCause)
        bne     @frames_20
        lda     #$0006
        sta     a:ABS16(wYADeathAnimFrameCount)
        bra     @frames_set
@frames_20:  lda     #$0014
        bra     @store_frames
        lda     #$0020
@store_frames:  sta     a:ABS16(wYADeathAnimFrameCount)
        bra     @frames_set
        lda     #$0008
        sta     a:ABS16(wYADeathAnimFrameCount)
@frames_set:  lda     a:ABS16(wYADeathAnimArgCause)
        cmp     #$000A
        bne     @cause2_init
        ldx     a:ABS16(wYADeathAnimArgX)
        ldy     a:ABS16(wYADeathAnimArgY)
        jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        sta     a:ABS16(wYADeathAnimOutletTile)
        lda     #$0020
        sta     a:ABS16(wYADeathAnimFrameCount)
@cause2_init:  lda     a:ABS16(wYADeathAnimArgCause)
        cmp     #$0002
        bne     @init_wait
        lda     #$0003
        sta     a:ABS16(wYADeathAnimPitStage)
@init_wait:  lda     $B9
        sta     a:ABS16(wYADeathAnimWaitTick)
        lda     #$0000
        sta     a:ABS16(wYADeathAnimFrame)
@frame_loop:  lda     a:ABS16(wYADeathAnimFrame)
        cmp     a:ABS16(wYADeathAnimFrameCount)
        bne     @wait_start
        jmp     @anim_done

; ----------------------------------------------------------------------------
@wait_start:  sep     #$20
        .a8
        lda     a:ABS16(wYADeathAnimWaitTick)
@wait_frame:  cmp     $B9
        bne     @wait_frame
        adc     #$0A
        sta     a:ABS16(wYADeathAnimWaitTick)
        rep     #$20
        .a16
        lda     a:ABS16(wYADeathAnimArgCause)
        bne     @cause10_check
        lda     #$0002
        jsl     ::Bank02::Rand
        beq     @cause10_check
@cause10_check:  lda     a:ABS16(wYADeathAnimArgCause)
        cmp     #$000A
        bne     @cause2_check
        ldx     a:ABS16(wYADeathAnimArgX)
        ldy     a:ABS16(wYADeathAnimArgY)
        jsl     ::Bank02::MapIndex128
        lda     #$0002
        jsl     ::Bank02::Rand
        beq     @keep_tile
        lda     a:ABS16(wYADeathAnimOutletTile)
        sec
        sbc     #$0003
        bra     @store_tile
@keep_tile:  lda     a:ABS16(wYADeathAnimOutletTile)
@store_tile:  sep     #$20
        .a8
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
@cause2_check:  .a16
        lda     a:ABS16(wYADeathAnimArgCause)
        cmp     #$0002
        bne     @draw_frame
        lda     a:ABS16(wYADeathAnimArgLayer)
        sta     a:ABS16(wCellTerrainLayer)
        lda     a:ABS16(wYADeathAnimArgX)
        sta     a:ABS16(wCellTerrainX)
        lda     a:ABS16(wYADeathAnimArgY)
        sta     a:ABS16(wCellTerrainY)
        lda     a:ABS16(wYADeathAnimPitStage)
        clc
        adc     #$0038
        sta     a:ABS16(wCellTerrainTile)
        jsl     Cell_SetTerrain
        lda     a:ABS16(wYADeathAnimPitStage)
        cmp     #$0005
        bcs     @pit_shrink
        inc     a:ABS16(wYADeathAnimPitStage)
        bra     @draw_frame
@pit_shrink:  cmp     #$0003
        beq     @draw_frame
        bcc     @draw_frame
        dec     a:ABS16(wYADeathAnimPitStage)
@draw_frame:  lda     a:ABS16(wYADeathAnimArgLayer)
        sta     a:ABS16(wYAMoveToLayer)
        lda     a:ABS16(wYADeathAnimArgX)
        sta     a:ABS16(wYAMoveToX)
        lda     a:ABS16(wYADeathAnimArgY)
        sta     a:ABS16(wYAMoveToY)
        lda     a:ABS16(wYADeathAnimArgSprite)
        sta     a:ABS16(wYAMoveToKind)
        lda     #$0008
        jsl     ::Bank02::Rand
        sta     a:ABS16(wYAMoveToHeading)
        jsl     YA_MoveTo
        inc     a:ABS16(wYADeathAnimFrame)
        jmp     @frame_loop

; ----------------------------------------------------------------------------
@anim_done:  lda     a:ABS16(wYADeathAnimArgCause)
        cmp     #$000A
        bne     @restore
        ldx     a:ABS16(wYADeathAnimArgX)
        ldy     a:ABS16(wYADeathAnimArgY)
        jsl     ::Bank02::MapIndex128
        lda     a:ABS16(wYADeathAnimOutletTile)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
@restore:  .a16
        lda     a:ABS16(wYADeathAnimArgLayer)
        sta     a:ABS16(wYAClearOccLayer)
        lda     a:ABS16(wYADeathAnimArgX)
        sta     a:ABS16(wYAClearOccX)
        lda     a:ABS16(wYADeathAnimArgY)
        sta     a:ABS16(wYAClearOccY)
        lda     a:ABS16(wYADeathAnimArgSprite)
        sta     a:ABS16(wYAClearOccKind)
        lda     z:SIMDP(wYellowHeading)
        sta     a:ABS16(wYAClearOccHeading)
        jsl     YA_ClearOccupancy
        lda     a:ABS16(wYADeathAnimSavedLayer)
        sta     z:SIMDP(wYellowLayer)
        lda     a:ABS16(wYADeathAnimSavedX)
        sta     z:SIMDP(wYellowX)
        lda     a:ABS16(wYADeathAnimSavedY)
        sta     z:SIMDP(wYellowY)
        lda     a:ABS16(wYADeathAnimSavedKind)
        sta     z:SIMDP(wYellowKind)
        lda     a:ABS16(wYADeathAnimSavedHeading)
        sta     z:SIMDP(wYellowHeading)
        rtl

; wYAWanderAnimArgLayer = layer, F489/F48B = x,y, F48D = heading, F48F = kind: 32-frame jitter animation of the yellow ant around its start cell (steering with Nest_StepToward), then restores it; used for causes 7-9 (drowned / starved)
YA_PlayWanderAnim:
        lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYASetOccLayer)
@save_pos:  lda     z:SIMDP(wYellowX)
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
        lda     a:ABS16(wYAWanderAnimArgLayer)
        sta     a:ABS16(wYAWanderAnimSavedLayer)
        lda     a:ABS16(wYAWanderAnimArgX)
        sta     a:ABS16(wYAWanderAnimSavedX)
        lda     a:ABS16(wYAWanderAnimArgY)
        sta     a:ABS16(wYAWanderAnimSavedY)
        lda     z:SIMDP(wYellowKind)
        sta     a:ABS16(wYAWanderAnimSavedKind)
        lda     a:ABS16(wYAWanderAnimArgHeading)
        sta     a:ABS16(wYAWanderAnimSavedHeading)
        lda     #$0020
        bra     @frames_set
        lda     #$0008
@frames_set:  sta     a:ABS16(wYAWanderAnimFrameCount)
        lda     $B9
        sta     a:ABS16(wYAWanderAnimWaitTick)
        lda     #$0000
        sta     a:ABS16(wYAWanderAnimFrame)
@frame_loop:  lda     a:ABS16(wYAWanderAnimFrame)
        cmp     a:ABS16(wYAWanderAnimFrameCount)
        bne     @wait_start
        jmp     @restore

; ----------------------------------------------------------------------------
@wait_start:  sep     #$20
        .a8
        lda     a:ABS16(wYAWanderAnimWaitTick)
@wait_frame:  cmp     $B9
        bne     @wait_frame
        clc
        adc     #$05
        sta     a:ABS16(wYAWanderAnimWaitTick)
        rep     #$20
        .a16
        lda     a:ABS16(wYAWanderAnimArgX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wYAWanderAnimArgY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wYAWanderAnimSavedX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wYAWanderAnimSavedY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DistSq
        sta     a:ABS16(wYAWanderAnimDistSq)
        cmp     #$0000
        bne     @aim_home
        lda     a:ABS16(wYAWanderAnimFrameCount)
        dec     a
        cmp     a:ABS16(wYAWanderAnimFrame)
        beq     @aim_home
        lda     #$0007
        jsl     ::Bank02::Rand
        sec
        sbc     #$0003
        clc
        adc     a:ABS16(wYAWanderAnimArgX)
        sta     a:ABS16(wNestStepTowardArgTargetX)
        lda     #$0007
        jsl     ::Bank02::Rand
        sec
        sbc     #$0003
        clc
        adc     a:ABS16(wYAWanderAnimArgY)
        sta     a:ABS16(wNestStepTowardArgTargetY)
        bra     @steer
@aim_home:  lda     a:ABS16(wYAWanderAnimSavedX)
        sta     a:ABS16(wNestStepTowardArgTargetX)
        lda     a:ABS16(wYAWanderAnimSavedY)
        sta     a:ABS16(wNestStepTowardArgTargetY)
@steer:  lda     a:ABS16(wYAWanderAnimArgX)
        sta     a:ABS16(wNestStepTowardArgX)
        lda     a:ABS16(wYAWanderAnimArgY)
        sta     a:ABS16(wNestStepTowardArgY)
        lda     a:ABS16(wYAWanderAnimArgLayer)
        sta     a:ABS16(wNestStepTowardArgLayer)
        jsl     ::Bank02::Nest_StepToward
        sta     a:ABS16(wYAWanderAnimStepDir)
        cmp     #$0000
        bmi     @random_dir
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wYAWanderAnimArgX)
        sta     a:ABS16(wYAWanderAnimArgX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wYAWanderAnimArgY)
        sta     a:ABS16(wYAWanderAnimArgY)
        bra     @draw
@random_dir:  lda     #$0008
        jsl     ::Bank02::Rand
        sta     a:ABS16(wYAWanderAnimStepDir)
@draw:  lda     a:ABS16(wYAWanderAnimArgLayer)
        sta     a:ABS16(wYAMoveToLayer)
        lda     a:ABS16(wYAWanderAnimArgX)
        sta     a:ABS16(wYAMoveToX)
        lda     a:ABS16(wYAWanderAnimArgY)
        sta     a:ABS16(wYAMoveToY)
        lda     a:ABS16(wYAWanderAnimArgSprite)
        sta     a:ABS16(wYAMoveToKind)
        lda     a:ABS16(wYAWanderAnimStepDir)
        sta     a:ABS16(wYAMoveToHeading)
        jsl     YA_MoveTo
        inc     a:ABS16(wYAWanderAnimFrame)
        jmp     @frame_loop

; ----------------------------------------------------------------------------
@restore:  lda     a:ABS16(wYAWanderAnimArgLayer)
        sta     a:ABS16(wYAClearOccLayer)
        lda     a:ABS16(wYAWanderAnimArgX)
        sta     a:ABS16(wYAClearOccX)
        lda     a:ABS16(wYAWanderAnimArgY)
        sta     a:ABS16(wYAClearOccY)
        lda     a:ABS16(wYAWanderAnimArgSprite)
        sta     a:ABS16(wYAClearOccKind)
        lda     z:SIMDP(wYellowHeading)
        sta     a:ABS16(wYAClearOccHeading)
        jsl     YA_ClearOccupancy
        lda     a:ABS16(wYAWanderAnimSavedLayer)
        sta     z:SIMDP(wYellowLayer)
        lda     a:ABS16(wYAWanderAnimSavedX)
        sta     z:SIMDP(wYellowX)
        lda     a:ABS16(wYAWanderAnimSavedY)
        sta     z:SIMDP(wYellowY)
        lda     a:ABS16(wYAWanderAnimSavedKind)
        sta     z:SIMDP(wYellowKind)
        lda     a:ABS16(wYAWanderAnimSavedHeading)
        sta     z:SIMDP(wYellowHeading)
        rtl
