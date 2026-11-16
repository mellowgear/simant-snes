; engine/yellow_ant/pathfind.asm -- yellow ant: nest enter/leave and path finding (Nav_*)


; moves the yellow ant from the surface into its nest: saves the old position (wYAClearOccLayer..), removes it from the surface table (YA_ClearOccupancy), layer 2/3 by x>$40 (x = $40 goes black, unlike Surf_MakeEntrance), nest x = old row, nest y = 1 (2 for queen), heading 4, redraws (YA_SetOccupancyAndPos)
YA_EnterNest:
        lda     a:ABS16(wYellowPossessActive)
        beq     @place
        lda     #$0000
        ldx     #$0001
@place:  lda     z:SIMDP(wYellowLayer)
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
        lda     z:SIMDP(wYellowX)
        cmp     #$0040
        beq     @black_layer
        bcc     @black_layer
        lda     #$0003
        bra     @set_layer
@black_layer:  lda     #LAYER_BLACK_NEST
@set_layer:  sta     z:SIMDP(wYellowLayer)
        lda     z:SIMDP(wYellowY)
        sta     z:SIMDP(wYellowX)
        lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_QUEEN
        bne     @worker_depth
        lda     #$0002
        bra     @set_depth
@worker_depth:  lda     #$0001
@set_depth:  sta     z:SIMDP(wYellowY)
        lda     #$0004
        sta     z:SIMDP(wYellowHeading)
        ldx     z:SIMDP(wYellowX)
        ldy     z:SIMDP(wYellowY)
        lda     z:SIMDP(wYellowLayer)
        jsl     ::Bank02::Nest_DigCellAt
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
        rtl

; moves the yellow ant from its nest out to the surface: finds the entrance column of this row (wBlackEntranceXByRow/wRedEntranceXByRow; Surf_Open*Entrance makes one if missing), picks a heading toward the target ($70/$72/$74), takes one step on the surface layer
YA_LeaveNest:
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
        stz     a:ABS16(wYASetOccMarker)
        jsl     YA_SetOccupancyAndPos
        lda     z:SIMDP(wYellowX)
        and     #$003F
        sta     z:SIMDP(wYellowY)
        lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_BLACK_NEST
        bne     @red_nest
        lda     z:SIMDP(wYellowY)
        asl     a
        tax
        lda     a:ABS16(wBlackEntranceXByRow),x
        bne     @black_row_ok
        lda     z:SIMDP(wYellowX)
        jsl     ::Bank02::Surf_OpenBlackEntrance
@black_row_ok:  lda     z:SIMDP(wYellowY)
        asl     a
        tax
        lda     a:ABS16(wBlackEntranceXByRow),x
        sta     z:SIMDP(wYellowX)
        bra     @entrance_known
@red_nest:  lda     z:SIMDP(wYellowY)
        asl     a
        tax
        lda     a:ABS16(wRedEntranceXByRow),x
        bne     @red_row_ok
        lda     z:SIMDP(wYellowX)
        jsl     ::Bank02::Surf_OpenRedEntrance
@red_row_ok:  lda     z:SIMDP(wYellowY)
        asl     a
        tax
        lda     a:ABS16(wRedEntranceXByRow),x
        sta     z:SIMDP(wYellowX)
@entrance_known:  lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_QUEEN
        bne     @step_one
        lda     #$0002
        bra     @have_step
@step_one:  lda     #$0001
@have_step:  sta     a:ABS16(wYALeaveNestStep)
        lda     z:SIMDP(wToolKind)
        cmp     #$0001
        bne     @target_not_surface
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wDirFromX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wDirFromY)
        lda     z:SIMDP(wToolTargetX)
        sta     a:ABS16(wDirToX)
        lda     z:SIMDP(wToolTargetY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DirToTarget
        sta     a:ABS16(wYALeaveNestBaseDir)
        cmp     #$0000
        beq     @try_dirs
        bmi     @try_dirs
        dec     a:ABS16(wYALeaveNestBaseDir)
        bra     @try_dirs
@target_not_surface:  lda     z:SIMDP(wYellowLayer)
        cmp     z:SIMDP(wToolKind)
        bne     @target_other_nest
        lda     z:SIMDP(wYellowX)
        cmp     #$0040
        bcs     @head_west
        lda     #$0002
        bra     @set_heading
@head_west:  lda     #$0006
@set_heading:  sta     a:ABS16(wYALeaveNestBaseDir)
        bra     @try_dirs
@target_other_nest:  lda     #$0001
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
        sta     a:ABS16(wYALeaveNestBaseDir)
        cmp     #$0000
        bpl     @try_dirs
        lda     #$0008
        jsl     ::Bank02::Rand
        sta     a:ABS16(wYALeaveNestBaseDir)
@try_dirs:  lda     #$0000
        sta     a:ABS16(wYALeaveNestTryIndex)
@try_loop:  lda     a:ABS16(wYALeaveNestTryIndex)
        cmp     #$0008
        beq     @after_try
        asl     a
        lda     f:::Bank02::HeadingTryOffsets,x
        clc
        adc     a:ABS16(wYALeaveNestBaseDir)
        and     #$0007
        sta     a:ABS16(wYALeaveNestTryDir)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wYALeaveNestStep)
        sta     a:ABS16(wMathB)
        jsl     ::Bank02::Mul16x16Signed
        lda     a:ABS16(wMathProduct)
        clc
        adc     z:SIMDP(wYellowX)
        sta     a:ABS16(wYALeaveNestNewX)
        lda     a:ABS16(wYALeaveNestTryDir)
        asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wYALeaveNestStep)
        sta     a:ABS16(wMathB)
        jsl     ::Bank02::Mul16x16Signed
        lda     a:ABS16(wMathProduct)
        clc
        adc     z:SIMDP(wYellowY)
        sta     a:ABS16(wYALeaveNestNewY)
        tay
        ldx     a:ABS16(wYALeaveNestNewX)
        lda     #$0001
        jsl     Cell_IsPassable
        cmp     #$0000
        beq     @try_next
        lda     a:ABS16(wYALeaveNestNewX)
        sta     z:SIMDP(wYellowX)
        lda     a:ABS16(wYALeaveNestNewY)
        sta     z:SIMDP(wYellowY)
        lda     a:ABS16(wYALeaveNestTryDir)
        sta     z:SIMDP(wYellowHeading)
        bra     @after_try
@try_next:  inc     a:ABS16(wYALeaveNestTryIndex)
        bra     @try_loop
@after_try:  lda     a:ABS16(wYALeaveNestTryIndex)
        cmp     #$0008
        bne     @settle
        lda     a:ABS16(wYALeaveNestBaseDir)
        sta     z:SIMDP(wYellowHeading)
        lda     z:SIMDP(wYellowX)
        clc
        adc     a:ABS16(wYALeaveNestStep)
        and     #$007F
        sta     z:SIMDP(wYellowX)
@settle:  lda     #LAYER_SURFACE
        sta     z:SIMDP(wYellowLayer)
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
        rtl

; F4CD=layer, F4CF/D1=from x,y, F4D3/D5=target x,y: tries the 8 neighbours and returns the direction (0-7) that gets closest by DistSq, $FFFF if already there, $FFFE if no neighbour is closer
Nav_StepCloser:
        lda     #$FFFF
        sta     a:ABS16(wNestStepTowardArgA)
        lda     a:ABS16(wNestStepTowardArgX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wNestStepTowardArgY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wNestStepTowardArgTargetX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wNestStepTowardArgTargetY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DistSq
        sta     a:ABS16(wNestStepTowardBestDist)
        cmp     #$0000
        bne     @check_negative
        jmp     @done

; ----------------------------------------------------------------------------
@check_negative:  bpl     @search
        jmp     @done

; ----------------------------------------------------------------------------
@search:  lda     #$FFFE
        sta     a:ABS16(wNestStepTowardFallback)
        lda     z:SIMDP(wYACmdMode)
        cmp     #$0002
        bne     @flag_zero
        lda     #$0001
        bra     @store_flag
@flag_zero:  lda     #$0000
@store_flag:  sta     a:ABS16(wNavStepCloserTempIsRed)
        lda     #$0000
        sta     a:ABS16(wNestStepTowardHeading)
@dir_loop:  lda     a:ABS16(wNestStepTowardHeading)
        cmp     #$0008
        bne     @dir_body
        jmp     @pick_result

; ----------------------------------------------------------------------------
@dir_body:  asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestStepTowardArgX)
        sta     a:ABS16(wNestStepTowardNextX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestStepTowardArgY)
        sta     a:ABS16(wNestStepTowardNextY)
        lda     a:ABS16(wNestStepTowardArgLayer)
        sta     a:ABS16(wNavCanEnterArgLayer)
        lda     a:ABS16(wNestStepTowardNextX)
        sta     a:ABS16(wNavCanEnterArgX)
        lda     a:ABS16(wNestStepTowardNextY)
        sta     a:ABS16(wNavCanEnterArgY)
        lda     z:SIMDP(wToolKind)
        sta     a:ABS16(wNavCanEnterArgTargetLayer)
        lda     z:SIMDP(wToolTargetX)
        sta     a:ABS16(wNavCanEnterArgTargetX)
        lda     z:SIMDP(wToolTargetY)
        sta     a:ABS16(wNavCanEnterArgTargetY)
        lda     a:ABS16(wNavStepCloserTempIsRed)
        sta     a:ABS16(wNavCanEnterArgCanDig)
        jsl     Nav_CanEnterCell
        cmp     #$0000
        beq     @next_dir
        lda     a:ABS16(wNestStepTowardNextX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wNestStepTowardNextY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wNestStepTowardArgTargetX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wNestStepTowardArgTargetY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DistSq
        sta     a:ABS16(wNestStepTowardDist)
        cmp     a:ABS16(wNestStepTowardBestDist)
        bcs     @next_dir
        ldx     a:ABS16(wNestStepTowardNextX)
        ldy     a:ABS16(wNestStepTowardNextY)
        lda     a:ABS16(wNestStepTowardArgLayer)
        jsl     Cell_GetOccupant
        cmp     #$0000
        beq     @check_free
        bpl     @fallback_dir
@check_free:  ldx     a:ABS16(wNestStepTowardNextX)
        ldy     a:ABS16(wNestStepTowardNextY)
        lda     a:ABS16(wNestStepTowardArgLayer)
        jsl     Cell_IsOpen
        cmp     #$0000
        beq     @fallback_dir
        lda     a:ABS16(wNestStepTowardHeading)
        sta     a:ABS16(wNestStepTowardArgA)
        bra     @update_best
@fallback_dir:  lda     a:ABS16(wNestStepTowardHeading)
        sta     a:ABS16(wNestStepTowardFallback)
@update_best:  lda     a:ABS16(wNestStepTowardDist)
        sta     a:ABS16(wNestStepTowardBestDist)
@next_dir:  inc     a:ABS16(wNestStepTowardHeading)
        jmp     @dir_loop

; ----------------------------------------------------------------------------
@pick_result:  lda     a:ABS16(wNestStepTowardArgA)
        bpl     @done
        lda     a:ABS16(wNestStepTowardFallback)
        sta     a:ABS16(wNestStepTowardArgA)
@done:  lda     a:ABS16(wNestStepTowardArgA)
        rtl

; bug-style obstacle walk: F4E9/F4EB point at the hand state (EE82 = 0/+1/-1) and saved heading (EE84), F4ED=layer, F4EF/F1 from, F4F3/F5 target; returns direction or $FFFE
Nav_WallFollowStep:
        lda     #$FFFF
        sta     a:ABS16(wNavWallFollowStepResult)
        lda     a:ABS16(wNavWallFollowStepArgX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wNavWallFollowStepArgX)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wNavWallFollowStepArgY)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wNavWallFollowStepArgTargetX)
        sta     a:ABS16(wDirToY)
        lda     a:ABS16(wNavWallFollowStepArgTargetY)
        sta     a:ABS16(wDirToX)
        jsl     ::Bank02::DistSq
        sta     a:ABS16(wNavWallFollowStepStartDist)
        cmp     #$0000
        bne     @check_negative
        jmp     @return

; ----------------------------------------------------------------------------
@check_negative:  bpl     @begin
        jmp     @return

; ----------------------------------------------------------------------------
@begin:  lda     #$FFFE
        sta     a:ABS16(wNavWallFollowStepResult)
        lda     z:SIMDP(wYACmdMode)
        cmp     #$0002
        bne     @no_red
        lda     #$0001
        bra     @init_probe
@no_red:  lda     #$0000
@init_probe:  sta     a:ABS16(wNavWallFollowStepTempIsRed)
        lda     #$0000
        sta     a:ABS16(wNavWallFollowStepHeadingCW)
@probe_loop:  lda     a:ABS16(wNavWallFollowStepHeadingCW)
        cmp     #$0008
        beq     @probed
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNavWallFollowStepArgX)
        sta     a:ABS16(wNavWallFollowStepTry)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNavWallFollowStepArgY)
        sta     a:ABS16(wNavWallFollowStepTempY)
        cmp     $6E
        bne     @probe_cell
        lda     a:ABS16(wNavWallFollowStepTry)
        cmp     $6C
        beq     @blocked
@probe_cell:  lda     a:ABS16(wNavWallFollowStepArgLayer)
        sta     a:ABS16(wNavCanEnterArgLayer)
        lda     a:ABS16(wNavWallFollowStepTry)
        sta     a:ABS16(wNavCanEnterArgX)
        lda     a:ABS16(wNavWallFollowStepTempY)
        sta     a:ABS16(wNavCanEnterArgY)
        lda     z:SIMDP(wToolKind)
        sta     a:ABS16(wNavCanEnterArgTargetLayer)
        lda     z:SIMDP(wToolTargetX)
        sta     a:ABS16(wNavCanEnterArgTargetX)
        lda     z:SIMDP(wToolTargetY)
        sta     a:ABS16(wNavCanEnterArgTargetY)
        lda     a:ABS16(wNavWallFollowStepTempIsRed)
        sta     a:ABS16(wNavCanEnterArgCanDig)
        jsl     Nav_CanEnterCell
        cmp     #$0000
        beq     @blocked
        lda     a:ABS16(wNavWallFollowStepHeadingCW)
        sta     a:ABS16(wNavWallFollowStepResult)
        ldy     #$0001
        bra     @store_passable
@blocked:  ldy     #$0000
@store_passable:  lda     a:ABS16(wNavWallFollowStepHeadingCW)
        asl     a
        tax
        tya
        sta     a:ABS16(wNavWallFollowStepPassable),x
        inc     a:ABS16(wNavWallFollowStepHeadingCW)
        bra     @probe_loop
@probed:  lda     a:ABS16(wNavWallFollowStepResult)
        bpl     @have_passable
        jmp     @return

; ----------------------------------------------------------------------------
; Passable[0..7] filled. Both scans start at the saved heading; CW and CCW fan out one step per try.
; (wNavWallFollowStepTry is the try counter here and the next x on exit.)
@have_passable:  lda     #$FFFF
        sta     a:ABS16(wNavWallFollowStepResult)
        ldx     a:ABS16(wNavWallFollowStepArgHeadingPtr)
        lda     a:$00,x
        sta     a:ABS16(wNavWallFollowStepHeadingCW)
        sta     a:ABS16(wNavWallFollowStepHeadingCCW)
        ldx     a:ABS16(wNavWallFollowStepArgHandPtr)
        lda     a:$00,x
        beq     @no_hand
        jmp     @with_hand

; ----------------------------------------------------------------------------
; no wall yet: take the first open side and remember the hand (CW = +1, CCW = -1)
@no_hand:  lda     #$0000
        sta     a:ABS16(wNavWallFollowStepTry)
@scan_loop:  lda     a:ABS16(wNavWallFollowStepTry)
        cmp     #$0008
        bcc     @scan_body
        jmp     @return_early

; ----------------------------------------------------------------------------
@scan_body:  lda     a:ABS16(wNavWallFollowStepHeadingCW)
        asl     a
        tax
        lda     a:ABS16(wNavWallFollowStepPassable),x
        beq     @try_other_hand
        lda     a:ABS16(wNavWallFollowStepHeadingCW)
        sta     a:ABS16(wNavWallFollowStepResult)
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNavWallFollowStepArgX)
        sta     a:ABS16(wNavWallFollowStepTry)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNavWallFollowStepArgY)
        sta     a:ABS16(wNavWallFollowStepTempY)
        lda     a:ABS16(wNavWallFollowStepArgX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wNavWallFollowStepArgY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wNavWallFollowStepArgTargetX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wNavWallFollowStepArgTargetY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DirToTarget
        dec     a
        ldx     a:ABS16(wNavWallFollowStepArgHeadingPtr)
        sta     a:$00,x
        ldx     a:ABS16(wNavWallFollowStepArgHandPtr)
        lda     #$0001
        sta     a:$00,x
        bra     @return_early
@try_other_hand:  lda     a:ABS16(wNavWallFollowStepHeadingCCW)
        asl     a
        tax
        lda     a:ABS16(wNavWallFollowStepPassable),x
        beq     @rotate
        lda     a:ABS16(wNavWallFollowStepHeadingCCW)
        sta     a:ABS16(wNavWallFollowStepResult)
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNavWallFollowStepArgX)
        sta     a:ABS16(wNavWallFollowStepTry)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNavWallFollowStepArgY)
        sta     a:ABS16(wNavWallFollowStepTempY)
        lda     a:ABS16(wNavWallFollowStepArgX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wNavWallFollowStepArgY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wNavWallFollowStepArgTargetX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wNavWallFollowStepArgTargetY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DirToTarget
        dec     a
        ldx     a:ABS16(wNavWallFollowStepArgHeadingPtr)
        sta     a:$00,x
        ldx     a:ABS16(wNavWallFollowStepArgHandPtr)
        lda     #$FFFF
        sta     a:$00,x
        bra     @return_early
@rotate:  lda     a:ABS16(wNavWallFollowStepHeadingCW)
        inc     a
        and     #$0007
        sta     a:ABS16(wNavWallFollowStepHeadingCW)
        lda     a:ABS16(wNavWallFollowStepHeadingCCW)
        dec     a
        and     #$0007
        sta     a:ABS16(wNavWallFollowStepHeadingCCW)
        inc     a:ABS16(wNavWallFollowStepTry)
        jmp     @scan_loop

; ----------------------------------------------------------------------------
@return_early:  jmp     @return

; ----------------------------------------------------------------------------
; following a wall: keep turning the remembered way to the first open cell; once that cell is no farther
; than where the walk started (StartDist), drop the hand and aim straight at the target again
@with_hand:  lda     #$0000
        sta     a:ABS16(wNavWallFollowStepTry)
@hand_loop:  lda     a:ABS16(wNavWallFollowStepTry)
        cmp     #$0008
        bcc     @hand_body
        jmp     @return

; ----------------------------------------------------------------------------
@hand_body:  ldx     a:ABS16(wNavWallFollowStepArgHandPtr)
        lda     a:$00,x
        beq     @other_hand
        bmi     @other_hand
        lda     a:ABS16(wNavWallFollowStepHeadingCW)
        asl     a
        tax
        lda     a:ABS16(wNavWallFollowStepPassable),x
        bne     @hand_probe
        jmp     @hand_rotate

; ----------------------------------------------------------------------------
@hand_probe:  lda     a:ABS16(wNavWallFollowStepHeadingCW)
        sta     a:ABS16(wNavWallFollowStepResult)
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNavWallFollowStepArgX)
        sta     a:ABS16(wNavWallFollowStepTry)
        sta     a:ABS16(wDirFromX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNavWallFollowStepArgY)
        sta     a:ABS16(wNavWallFollowStepTempY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wNavWallFollowStepArgTargetX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wNavWallFollowStepArgTargetY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DistSq
        cmp     a:ABS16(wNavWallFollowStepStartDist)
        beq     @leave_wall
        bcs     @hand_done
@leave_wall:  lda     a:ABS16(wNavWallFollowStepArgX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wNavWallFollowStepArgY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wNavWallFollowStepArgTargetX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wNavWallFollowStepArgTargetY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DirToTarget
        dec     a
        ldx     a:ABS16(wNavWallFollowStepArgHeadingPtr)
        sta     a:$00,x
        lda     #$0000
        ldx     a:ABS16(wNavWallFollowStepArgHandPtr)
        sta     a:$00,x
@hand_done:  jmp     @return

; ----------------------------------------------------------------------------
@other_hand:  lda     a:ABS16(wNavWallFollowStepHeadingCCW)
        asl     a
        tax
        lda     a:ABS16(wNavWallFollowStepPassable),x
        beq     @hand_rotate
        lda     a:ABS16(wNavWallFollowStepHeadingCCW)
        sta     a:ABS16(wNavWallFollowStepResult)
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNavWallFollowStepArgX)
        sta     a:ABS16(wNavWallFollowStepTry)
        sta     a:ABS16(wDirFromX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNavWallFollowStepArgY)
        sta     a:ABS16(wNavWallFollowStepTempY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wNavWallFollowStepArgTargetX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wNavWallFollowStepArgTargetY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DistSq
        cmp     a:ABS16(wNavWallFollowStepStartDist)
        beq     @reset_hand
        bcs     @hand_exit
@reset_hand:  lda     a:ABS16(wNavWallFollowStepArgX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wNavWallFollowStepArgY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wNavWallFollowStepArgTargetX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wNavWallFollowStepArgTargetY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DirToTarget
        dec     a
        ldx     a:ABS16(wNavWallFollowStepArgHeadingPtr)
        sta     a:$00,x
        lda     #$0000
        ldx     a:ABS16(wNavWallFollowStepArgHandPtr)
        sta     a:$00,x
@hand_exit:  bra     @return
@hand_rotate:  lda     a:ABS16(wNavWallFollowStepHeadingCW)
        inc     a
        and     #$0007
        sta     a:ABS16(wNavWallFollowStepHeadingCW)
        lda     a:ABS16(wNavWallFollowStepHeadingCCW)
        dec     a
        and     #$0007
        sta     a:ABS16(wNavWallFollowStepHeadingCCW)
        inc     a:ABS16(wNavWallFollowStepTry)
        jmp     @hand_loop

; ----------------------------------------------------------------------------
@return:  lda     a:ABS16(wNavWallFollowStepResult)
        rtl

; repeats Nav_StepCloser up to 64 times along the path, stores the count to [F515]; returns -1 if the target is reachable greedily, else -2
Nav_GreedyRun:
        stz     a:ABS16(wNavGreedyRunStepCount)
        lda     a:ABS16(wNavGreedyRunArgLayer)
        sta     a:ABS16(wNestStepTowardArgLayer)
        lda     a:ABS16(wNavGreedyRunArgX)
        sta     a:ABS16(wNestStepTowardArgX)
        lda     a:ABS16(wNavGreedyRunArgY)
        sta     a:ABS16(wNestStepTowardArgY)
        lda     a:ABS16(wNavGreedyRunArgTargetX)
        sta     a:ABS16(wNestStepTowardArgTargetX)
        lda     a:ABS16(wNavGreedyRunArgTargetY)
        sta     a:ABS16(wNestStepTowardArgTargetY)
        jsl     Nav_StepCloser
        sta     a:ABS16(wNavGreedyRunResult)
        bmi     @finish
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNavGreedyRunArgX)
        sta     a:ABS16(wNavGreedyRunCurX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNavGreedyRunArgY)
        sta     a:ABS16(wNavGreedyRunCurY)
@loop:  lda     a:ABS16(wNavGreedyRunResult)
        bmi     @finish
        lda     a:ABS16(wNavGreedyRunStepCount)
        cmp     #$0040
        beq     @finish
        lda     a:ABS16(wNavGreedyRunArgLayer)
        sta     a:ABS16(wNestStepTowardArgLayer)
        lda     a:ABS16(wNavGreedyRunCurX)
        sta     a:ABS16(wNestStepTowardArgX)
        lda     a:ABS16(wNavGreedyRunCurY)
        sta     a:ABS16(wNestStepTowardArgY)
        lda     a:ABS16(wNavGreedyRunArgTargetX)
        sta     a:ABS16(wNestStepTowardArgTargetX)
        lda     a:ABS16(wNavGreedyRunArgTargetY)
        sta     a:ABS16(wNestStepTowardArgTargetY)
        jsl     Nav_StepCloser
        sta     a:ABS16(wNavGreedyRunResult)
        bmi     @next_step
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNavGreedyRunCurX)
        sta     a:ABS16(wNavGreedyRunCurX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNavGreedyRunCurY)
        sta     a:ABS16(wNavGreedyRunCurY)
@next_step:  inc     a:ABS16(wNavGreedyRunStepCount)
        bra     @loop
@finish:  lda     a:ABS16(wNavGreedyRunStepCount)
        ldx     a:ABS16(wNavGreedyRunArgCountPtr)
        sta     a:$00,x
        lda     a:ABS16(wNavGreedyRunResult)
        bmi     @return
        lda     #$FFFF
        sta     a:ABS16(wNavGreedyRunResult)
@return:  lda     a:ABS16(wNavGreedyRunResult)
        rtl

; runs Nav_GreedyRun (count to F535); if stuck ($FFFE) starts Nav_WallFollowStep with state EE82/EE84, else does one Nav_StepCloser
Nav_GreedyThenWallFollow:
        lda     #$F535
        sta     a:ABS16(wNavGreedyRunArgCountPtr)
        lda     a:ABS16(wNavGreedyThenWallFollowArgLayer)
        sta     a:ABS16(wNavGreedyRunArgLayer)
        lda     a:ABS16(wNavGreedyThenWallFollowArgX)
        sta     a:ABS16(wNavGreedyRunArgX)
        lda     a:ABS16(wNavGreedyThenWallFollowArgY)
        sta     a:ABS16(wNavGreedyRunArgY)
        lda     a:ABS16(wNavGreedyThenWallFollowArgTargetX)
        sta     a:ABS16(wNavGreedyRunArgTargetX)
        lda     a:ABS16(wNavGreedyThenWallFollowArgTargetY)
        sta     a:ABS16(wNavGreedyRunArgTargetY)
        jsl     Nav_GreedyRun
        sta     a:ABS16(wNavGreedyThenWallFollowResult)
        cmp     #$FFFE
        bne     @greedy
        lda     #$EE82
        sta     a:ABS16(wNavWallFollowStepArgHandPtr)
        lda     #$EE84
        sta     a:ABS16(wNavWallFollowStepArgHeadingPtr)
        lda     a:ABS16(wNavGreedyThenWallFollowArgLayer)
        sta     a:ABS16(wNavWallFollowStepArgLayer)
        lda     a:ABS16(wNavGreedyThenWallFollowArgX)
        sta     a:ABS16(wNavWallFollowStepArgX)
        lda     a:ABS16(wNavGreedyThenWallFollowArgY)
        sta     a:ABS16(wNavWallFollowStepArgY)
        lda     a:ABS16(wNavGreedyThenWallFollowArgTargetX)
        sta     a:ABS16(wNavWallFollowStepArgTargetX)
        lda     a:ABS16(wNavGreedyThenWallFollowArgTargetY)
        sta     a:ABS16(wNavWallFollowStepArgTargetY)
        jsl     Nav_WallFollowStep
        sta     a:ABS16(wNavGreedyThenWallFollowResult)
        bra     @done
@greedy:  lda     #$FFFF
        sta     $7C
        lda     a:ABS16(wNavGreedyThenWallFollowArgLayer)
        sta     a:ABS16(wNestStepTowardArgLayer)
        lda     a:ABS16(wNavGreedyThenWallFollowArgX)
        sta     a:ABS16(wNestStepTowardArgX)
        lda     a:ABS16(wNavGreedyThenWallFollowArgY)
        sta     a:ABS16(wNestStepTowardArgY)
        lda     a:ABS16(wNavGreedyThenWallFollowArgTargetX)
        sta     a:ABS16(wNestStepTowardArgTargetX)
        lda     a:ABS16(wNavGreedyThenWallFollowArgTargetY)
        sta     a:ABS16(wNestStepTowardArgTargetY)
        jsl     Nav_StepCloser
        sta     a:ABS16(wNavGreedyThenWallFollowResult)
@done:  lda     a:ABS16(wNavGreedyThenWallFollowResult)
        rtl

; initialises the wall-follow state (EE84 = DirToTarget-1, $7C=$10, EE82=0) and calls Nav_WallFollowStep
Nav_StartWallFollow:
        lda     a:ABS16(wNavStartWallFollowArgX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wNavStartWallFollowArgY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wNavStartWallFollowArgTargetX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wNavStartWallFollowArgTargetY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DirToTarget
        dec     a
        sta     a:ABS16(wNavWallFollowDir)
        lda     #$0010
        sta     $7C
        stz     a:ABS16(wNavWallFollowSteps)
        lda     #$EE82
        sta     a:ABS16(wNavWallFollowStepArgHandPtr)
        lda     #$EE84
        sta     a:ABS16(wNavWallFollowStepArgHeadingPtr)
        lda     a:ABS16(wNavStartWallFollowArgLayer)
        sta     a:ABS16(wNavWallFollowStepArgLayer)
        lda     a:ABS16(wNavStartWallFollowArgX)
        sta     a:ABS16(wNavWallFollowStepArgX)
        lda     a:ABS16(wNavStartWallFollowArgY)
        sta     a:ABS16(wNavWallFollowStepArgY)
        lda     a:ABS16(wNavStartWallFollowArgTargetX)
        sta     a:ABS16(wNavWallFollowStepArgTargetX)
        lda     a:ABS16(wNavStartWallFollowArgTargetY)
        sta     a:ABS16(wNavWallFollowStepArgTargetY)
        jsl     Nav_WallFollowStep
        rtl

; one navigation step using the countdown in $7C: negative = greedy (switches to wall-follow when stuck), else Nav_GreedyThenWallFollow and $7C--
Nav_StepWithState:
        lda     $7C
        bmi     @greedy_mode
        jmp     @counter_mode

; ----------------------------------------------------------------------------
@greedy_mode:  lda     a:ABS16(wNavStepWithStateArgLayer)
        sta     a:ABS16(wNestStepTowardArgLayer)
        lda     a:ABS16(wNavStepWithStateArgX)
        sta     a:ABS16(wNestStepTowardArgX)
        lda     a:ABS16(wNavStepWithStateArgY)
        sta     a:ABS16(wNestStepTowardArgY)
        lda     a:ABS16(wNavStepWithStateArgTargetX)
        sta     a:ABS16(wNestStepTowardArgTargetX)
        lda     a:ABS16(wNavStepWithStateArgTargetY)
        sta     a:ABS16(wNestStepTowardArgTargetY)
        jsl     Nav_StepCloser
        sta     a:ABS16(wNavStepWithStateResult)
        cmp     #$FFFE
        bne     @done
        lda     $7C
        cmp     #$FFFE
        bne     @done
        lda     #$EE82
        sta     a:ABS16(wNavStartWallFollowArgHandPtr)
        lda     #$EE84
        sta     a:ABS16(wNavStartWallFollowArgHeadingPtr)
        lda     a:ABS16(wNavStepWithStateArgLayer)
        sta     a:ABS16(wNavStartWallFollowArgLayer)
        lda     a:ABS16(wNavStepWithStateArgX)
        sta     a:ABS16(wNavStartWallFollowArgX)
        lda     a:ABS16(wNavStepWithStateArgY)
        sta     a:ABS16(wNavStartWallFollowArgY)
        lda     a:ABS16(wNavStepWithStateArgTargetX)
        sta     a:ABS16(wNavStartWallFollowArgTargetX)
        lda     a:ABS16(wNavStepWithStateArgTargetY)
        sta     a:ABS16(wNavStartWallFollowArgTargetY)
        jsl     Nav_StartWallFollow
        sta     a:ABS16(wNavStepWithStateResult)
        bra     @done
@counter_mode:  lda     a:ABS16(wNavStepWithStateArgLayer)
        sta     a:ABS16(wNavGreedyThenWallFollowArgLayer)
        lda     a:ABS16(wNavStepWithStateArgX)
        sta     a:ABS16(wNavGreedyThenWallFollowArgX)
        lda     a:ABS16(wNavStepWithStateArgY)
        sta     a:ABS16(wNavGreedyThenWallFollowArgY)
        lda     a:ABS16(wNavStepWithStateArgTargetX)
        sta     a:ABS16(wNavGreedyThenWallFollowArgTargetX)
        lda     a:ABS16(wNavStepWithStateArgTargetY)
        sta     a:ABS16(wNavGreedyThenWallFollowArgTargetY)
        jsl     Nav_GreedyThenWallFollow
        sta     a:ABS16(wNavStepWithStateResult)
        dec     $7C
@done:  lda     a:ABS16(wNavStepWithStateResult)
        rtl

; F551=from layer, F553/55 from x,y, F557=target layer, F559/5B target x,y: picks the intermediate target (nest entrance / EE40/EE44 exits) by layer and returns a direction via Nav_StepWithState
Nav_DirToTarget:
        lda     a:ABS16(wNavDirToTargetArgFromLayer)
        cmp     #$0001
        beq     @from_surface
        bcc     @from_surface
        jmp     @from_nest

; ----------------------------------------------------------------------------
@from_surface:  lda     a:ABS16(wNavDirToTargetArgToLayer)
        cmp     #$0001
        beq     @surface_target
        bcs     @to_nest
@surface_target:  lda     a:ABS16(wNavDirToTargetArgFromLayer)
        sta     a:ABS16(wNavStepWithStateArgLayer)
        lda     a:ABS16(wNavDirToTargetArgFromX)
        sta     a:ABS16(wNavStepWithStateArgX)
        lda     a:ABS16(wNavDirToTargetArgFromY)
        sta     a:ABS16(wNavStepWithStateArgY)
        lda     a:ABS16(wNavDirToTargetArgToX)
        sta     a:ABS16(wNavStepWithStateArgTargetX)
        lda     a:ABS16(wNavDirToTargetArgToY)
        sta     a:ABS16(wNavStepWithStateArgTargetY)
        jsl     Nav_StepWithState
        sta     a:ABS16(wNavDirToTargetResult)
        jmp     @done

; ----------------------------------------------------------------------------
@to_nest:  lda     a:ABS16(wNavDirToTargetArgToLayer)
        cmp     #$0002
        bne     @to_red_nest
        lda     a:ABS16(wNavDirToTargetArgFromLayer)
        sta     a:ABS16(wNavStepWithStateArgLayer)
        lda     a:ABS16(wNavDirToTargetArgFromX)
        sta     a:ABS16(wNavStepWithStateArgX)
        lda     a:ABS16(wNavDirToTargetArgFromY)
        sta     a:ABS16(wNavStepWithStateArgY)
        lda     a:ABS16(wBlackNestEntranceX)
        sta     a:ABS16(wNavStepWithStateArgTargetX)
        lda     a:ABS16(wBlackNestEntranceY)
        sta     a:ABS16(wNavStepWithStateArgTargetY)
        jsl     Nav_StepWithState
        sta     a:ABS16(wNavDirToTargetResult)
        jmp     @done

; ----------------------------------------------------------------------------
@to_red_nest:  lda     a:ABS16(wNavDirToTargetArgFromLayer)
        sta     a:ABS16(wNavStepWithStateArgLayer)
        lda     a:ABS16(wNavDirToTargetArgFromX)
        sta     a:ABS16(wNavStepWithStateArgX)
        lda     a:ABS16(wNavDirToTargetArgFromY)
        sta     a:ABS16(wNavStepWithStateArgY)
        lda     a:ABS16(wRedNestEntranceX)
        sta     a:ABS16(wNavStepWithStateArgTargetX)
        lda     a:ABS16(wRedNestEntranceY)
        sta     a:ABS16(wNavStepWithStateArgTargetY)
        jsl     Nav_StepWithState
        sta     a:ABS16(wNavDirToTargetResult)
        bra     @done
@from_nest:  cmp     a:ABS16(wNavDirToTargetArgToLayer)
        bne     @from_black_nest
        lda     a:ABS16(wNavDirToTargetArgFromLayer)
        sta     a:ABS16(wNavStepWithStateArgLayer)
        lda     a:ABS16(wNavDirToTargetArgFromX)
        sta     a:ABS16(wNavStepWithStateArgX)
        lda     a:ABS16(wNavDirToTargetArgFromY)
        sta     a:ABS16(wNavStepWithStateArgY)
        lda     a:ABS16(wNavDirToTargetArgToX)
        sta     a:ABS16(wNavStepWithStateArgTargetX)
        lda     a:ABS16(wNavDirToTargetArgToY)
        sta     a:ABS16(wNavStepWithStateArgTargetY)
        jsl     Nav_StepWithState
        sta     a:ABS16(wNavDirToTargetResult)
        bra     @done
@from_black_nest:  cmp     #$0002
        bne     @from_red_nest
        lda     a:ABS16(wNavDirToTargetArgFromLayer)
        sta     a:ABS16(wNavStepWithStateArgLayer)
        lda     a:ABS16(wNavDirToTargetArgFromX)
        sta     a:ABS16(wNavStepWithStateArgX)
        lda     a:ABS16(wNavDirToTargetArgFromY)
        sta     a:ABS16(wNavStepWithStateArgY)
        lda     a:ABS16(wNewEntranceY)
        sta     a:ABS16(wNavStepWithStateArgTargetX)
        lda     a:ABS16(wNewEntranceAux)
        sta     a:ABS16(wNavStepWithStateArgTargetY)
        jsl     Nav_StepWithState
        sta     a:ABS16(wNavDirToTargetResult)
        bra     @done
@from_red_nest:  lda     a:ABS16(wNavDirToTargetArgFromLayer)
        sta     a:ABS16(wNavStepWithStateArgLayer)
        lda     a:ABS16(wNavDirToTargetArgFromX)
        sta     a:ABS16(wNavStepWithStateArgX)
        lda     a:ABS16(wNavDirToTargetArgFromY)
        sta     a:ABS16(wNavStepWithStateArgY)
        lda     a:ABS16(wRedNestExitX)
        sta     a:ABS16(wNavStepWithStateArgTargetX)
        lda     a:ABS16(wRedNestExitY)
        sta     a:ABS16(wNavStepWithStateArgTargetY)
        jsl     Nav_StepWithState
        sta     a:ABS16(wNavDirToTargetResult)
@done:  lda     a:ABS16(wNavDirToTargetResult)
        rtl
; Sets wYellowLayer, wYellowX, wYellowY.
YA_SetPos:
        sta     z:SIMDP(wToolKind)
        sta     z:SIMDP(wYellowLayer)
        stx     z:SIMDP(wToolTargetX)
        stx     $6C
        stx     z:SIMDP(wYellowX)
        sty     z:SIMDP(wToolTargetY)
        sty     $6E
        sty     z:SIMDP(wYellowY)
        lda     #$0000
        sta     z:SIMDP(wYACmdMode)
        sta     z:SIMDP(wClickCommand)
        stz     z:SIMDP(wToolPending)
        stz     $76
        stz     $78
        stz     z:SIMDP(wYAStepCount)
        lda     #$FFFE
        sta     $7C
        rtl
; Places the yellow ant into a (new) nest: layer change, colony/caste bookkeeping (wBlackQueens,
; wRedQueenAlive, wBlackWorkers ...), lay-egg mode for YA_Cmd_LayEggs.
YA_EnterNewNest:
        lda     z:SIMDP(wYellowKind)
        sta     a:ABS16(wYAEnterNestSavedKind)
        stz     z:SIMDP(wYellowPossessMode)
        lda     a:ABS16(wYAEnterNestArgLayEggs)
        bne     @queen_mode
        lda     #$0001
        sta     $56
        lda     a:ABS16(wYAEnterNestArgLayer)
        sta     a:ABS16(wYASetOccLayer)
        lda     a:ABS16(wYAEnterNestArgX)
        sta     a:ABS16(wYASetOccX)
        lda     a:ABS16(wYAEnterNestArgY)
        sta     a:ABS16(wYASetOccY)
        stz     a:ABS16(wYASetOccKind)
        lda     z:SIMDP(wYellowHeading)
        sta     a:ABS16(wYASetOccHeading)
        lda     #$00FF
        sta     a:ABS16(wYASetOccMarker)
        jsl     YA_SetOccupancyAndPos
        bra     @after_place
@queen_mode:  lda     z:SIMDP(wYellowLayer)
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
        sta     a:ABS16(wYASetOccLayer)
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wYASetOccX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wYASetOccY)
        lda     #$0060
        sta     a:ABS16(wYASetOccKind)
        lda     z:SIMDP(wYellowHeading)
        sta     a:ABS16(wYASetOccHeading)
        lda     #$00FF
        sta     a:ABS16(wYASetOccMarker)
        jsl     YA_SetOccupancyAndPos
@after_place:  lda     a:ABS16(wYAEnterNestArgLayEggs)
        bne     @lay_check
        lda     #$0001
        sta     f:LOWRAM(wFollowYellowPending)
@lay_check:  lda     a:ABS16(wYAEnterNestArgLayEggs)
        beq     @set_pos
        lda     #$0009
        sta     $E3
@wait_e3:  lda     $E3
        bne     @wait_e3
        lda     a:ABS16(wYAEnterNestArgLayer)
        sta     a:ABS16(wCellSetLayer)
        lda     a:ABS16(wYAEnterNestArgX)
        sta     a:ABS16(wCellSetX)
        lda     a:ABS16(wYAEnterNestArgY)
        sta     a:ABS16(wCellSetY)
        lda     #$0001
        sta     a:ABS16(wCellSetMarker)
        jsl     Cell_SetOccupancy
@set_pos:  lda     z:SIMDP(wYellowLayer)
        ldx     z:SIMDP(wYellowX)
        ldy     z:SIMDP(wYellowY)
        jsl     YA_SetPos
        lda     #$0001
        sta     a:ABS16(wYellowFoundedNest)
        lda     #$0064
        jsl     YA_SetEnergy
        lda     a:ABS16(wYAEnterNestArgLayEggs)
        bne     @anim_init
        lda     a:ABS16(wYAEnterNestSavedKind)
        cmp     #$0060
        bne     @heading_non_queen
        lda     #$0002
        bra     @store_heading
@heading_non_queen:  lda     #$0006
@store_heading:  sta     z:SIMDP(wYellowHeading)
@anim_init:  lda     #$0000
        sta     a:ABS16(wYAEnterNestAnimStep)
@anim_loop:  lda     a:ABS16(wYAEnterNestAnimStep)
        cmp     #$0007
        beq     @anim_body
        bcs     @anim_done
@anim_body:  lda     $B9
        clc
        adc     #$000A
        sta     a:ABS16(wYAEnterNewNestTempFrame)
        lda     a:ABS16(wYAEnterNestArgLayEggs)
        bne     @anim_nest
        lda     a:ABS16(wYAEnterNestAnimStep)
        sta     $56
        lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYASetOccLayer)
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wYASetOccX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wYASetOccY)
        stz     a:ABS16(wYASetOccKind)
        lda     z:SIMDP(wYellowHeading)
        lda     a:ABS16(wYAEnterNestAnimStep)
        sta     a:ABS16(wYASetOccHeading)
        lda     #$00FF
        sta     a:ABS16(wYASetOccMarker)
        jsl     YA_SetOccupancyAndPos
        bra     @anim_wait
@anim_nest:  lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wCellSetLayer)
        lda     a:ABS16(wYAEnterNestArgX)
        sta     a:ABS16(wCellSetX)
        lda     a:ABS16(wYAEnterNestArgY)
        sta     a:ABS16(wCellSetY)
        lda     a:ABS16(wYAEnterNestAnimStep)
        sta     a:ABS16(wCellSetMarker)
        jsl     Cell_SetOccupancy
@anim_wait:  sep     #$20
        .a8
        lda     a:ABS16(wYAEnterNewNestTempFrame)
@anim_spin:  cmp     $B9
        bne     @anim_spin
        rep     #$20
        .a16
        inc     a:ABS16(wYAEnterNestAnimStep)
        bra     @anim_loop
@anim_done:  lda     a:ABS16(wYAEnterNestArgLayEggs)
        bne     @lay_finish
        lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYASetOccLayer)
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wYASetOccX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wYASetOccY)
        lda     #$0000
        sta     a:ABS16(wYASetOccKind)
        lda     z:SIMDP(wYellowHeading)
        sta     a:ABS16(wYASetOccHeading)
        lda     #$00FF
        sta     a:ABS16(wYASetOccMarker)
        jsl     YA_SetOccupancyAndPos
        jmp     @reborn_msg

; ----------------------------------------------------------------------------
@lay_finish:  lda     z:SIMDP(wYellowLayer)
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
        bne     @red_queen
        lda     z:SIMDP(wYellowHeading)
        ldx     z:SIMDP(wYellowX)
        ldy     z:SIMDP(wYellowY)
        jsl     Sim_PlaceBlackQueenRoom
        inc     a:ABS16(wBlackQueens)
        bra     @wait_frame
@red_queen:  lda     z:SIMDP(wYellowHeading)
        ldx     z:SIMDP(wYellowX)
        ldy     z:SIMDP(wYellowY)
        jsl     Sim_PlaceRedQueenRoom
        inc     a:ABS16(wRedQueenAlive)
@wait_frame:  lda     $B9
@wait_b9:  cmp     $B9
        beq     @wait_b9
        lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYASetOccLayer)
        lda     a:ABS16(wYAEnterNestArgX)
        sta     a:ABS16(wYASetOccX)
        lda     a:ABS16(wYAEnterNestArgY)
        sta     a:ABS16(wYASetOccY)
        lda     a:ABS16(wYAEnterNestArgKind)
        sta     a:ABS16(wYASetOccKind)
        lda     z:SIMDP(wYellowHeading)
        eor     #$0004
        sta     a:ABS16(wYASetOccHeading)
        lda     #$00FF
        sta     a:ABS16(wYASetOccMarker)
        jsl     YA_SetOccupancyAndPos
        lda     z:SIMDP(wYellowColony)
        bne     @red_worker
        inc     a:ABS16(wBlackWorkers)
        dec     a:ABS16(wBlackFemales)
        inc     a:ABS16(wBlackPopulation)
        bra     @reborn_msg
@red_worker:  inc     a:ABS16(wRedWorkers)
        dec     a:ABS16(wRedFemales)
        inc     a:ABS16(wRedPopulation)
@reborn_msg:  lda     #EVENT_REBORN
        jsl     ::Bank02::PostMessage
@wait_kind:  lda     z:SIMDP(wSimTaskState)
        cmp     #$0001
        beq     @tutorial_kind
        lda     z:SIMDP(wYellowKind)
        beq     @wait_kind
        bra     @finish
@tutorial_kind:  lda     #YA_KIND_WORKER
        sta     z:SIMDP(wYellowKind)
@finish:  lda     z:SIMDP(wYellowLayer)
        ldx     z:SIMDP(wYellowX)
        ldy     z:SIMDP(wYellowY)
        jsl     YA_SetPos
        rtl
