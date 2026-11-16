; engine/hazards/spider.asm -- spider

; Clears the spider block (wSpiderState, wSpiderVictim, timers) and sets its position to
; wSpiderSpawnX/Y.
Spider_Init:
        stz     z:SIMDP(wSpiderEatTimer)
        stz     z:SIMDP(wSpiderCorpseColor)
        stz     z:SIMDP(wSpiderAnimFrame)
        stz     z:SIMDP(wSpiderTickCounter)
        stz     z:SIMDP(wSpiderCounter18)
        stz     $1A
        stz     z:SIMDP(wSpiderHeading)
        stz     a:ABS16(wSpiderReverse)
        lda     #$000A
        sta     z:SIMDP(wSpiderCounter18)
        lda     a:ABS16(wSpiderSpawnX)
        sta     z:SIMDP(wSpiderPixelX)
        lda     a:ABS16(wSpiderSpawnY)
        sta     z:SIMDP(wSpiderPixelY)
        stz     z:SIMDP(wSpiderState)
        stz     z:SIMDP(wSpiderPlayerCommand)
        lda     #SPIDER_VICTIM_NONE
        sta     z:SIMDP(wSpiderVictim)
        lda     #$FFFF
        sta     z:SIMDP(wSpiderVictimFlags)
        lda     z:SIMDP(wSpiderPixelX)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     z:SIMDP(wSpiderHomeX)
        lda     z:SIMDP(wSpiderPixelY)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     z:SIMDP(wSpiderHomeY)
        rtl
; Every tick (not GameMode 0): runs Spider_AI and the per-state movement; the wYellowPossessMode == 1
; branches are dead code.
Spider_Tick:
        lda     z:SIMDP(wGameMode)
        cmp     #GAMEMODE_TUTORIAL
        bne     @enabled
        jmp     Spider_Return

; ----------------------------------------------------------------------------
@enabled:  lda     z:SIMDP(wSpiderTickCounter)
        inc     a
        and     #$03FF
        sta     z:SIMDP(wSpiderTickCounter)
        lda     z:SIMDP(wSpiderPixelX)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wSpiderTileX)
        lda     z:SIMDP(wSpiderPixelY)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wSpiderTileY)
        lda     z:SIMDP(wYellowPossessMode)
        cmp     #$0001
        beq     @possess_check
        jmp     Spider_AI

; ----------------------------------------------------------------------------
@possess_check:  lda     z:SIMDP(wSpiderState)
        cmp     #SPIDER_CHASE
        bne     @not_chase
        jmp     Spider_AI

; ----------------------------------------------------------------------------
@not_chase:  cmp     #$0003
        bne     @possess_cmd7
        jmp     Spider_AI

; ----------------------------------------------------------------------------
@possess_cmd7:  lda     z:SIMDP(wSpiderPlayerCommand)
        cmp     #$0007
        bne     @possess_cmd8
        jsl     Spider_FindPrey
        sta     z:SIMDP(wSpiderVictim)
        cmp     #$FFFE
        beq     @possess_walk
        lda     #SPIDER_CHASE
        sta     z:SIMDP(wSpiderState)
        lda     z:SIMDP(wSpiderVictim)
        bmi     @victim_yellow
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        bra     @set_victim_flags
@victim_yellow:  lda     #$0052
        jsl     JmpPlaySfx3Long
        lda     #$0007
        sta     $E3
@wait_e3:  lda     $E3
        bne     @wait_e3
        lda     #$00FF
@set_victim_flags:  sta     z:SIMDP(wSpiderVictimFlags)
        jmp     Spider_Return

; ----------------------------------------------------------------------------
@possess_cmd8:  lda     z:SIMDP(wSpiderPlayerCommand)
        cmp     #$0008
        bne     @possess_walk
        jsl     Spider_LookForPrey
@possess_walk:  lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wDirFromX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wDirFromY)
        lda     z:SIMDP(wSpiderHomeX)
        sta     a:ABS16(wDirToX)
        lda     z:SIMDP(wSpiderHomeY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DistSq
        sta     a:ABS16(wSpiderPossessHomeDist)
        cmp     #$0001
        bcs     @possess_nav
        lda     #$0002
        sta     z:SIMDP(wSpiderAnimFrame)
        jmp     Spider_Return

; ----------------------------------------------------------------------------
@possess_nav:  lda     #$0001
        sta     a:ABS16(wNestStepTowardArgLayer)
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wNestStepTowardArgX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wNestStepTowardArgY)
        lda     z:SIMDP(wSpiderHomeX)
        sta     a:ABS16(wNestStepTowardArgTargetX)
        lda     z:SIMDP(wSpiderHomeY)
        sta     a:ABS16(wNestStepTowardArgTargetY)
        jsl     ::Bank02::Nest_StepToward
        sta     a:ABS16(wSpiderTemp)
        cmp     #$FFFF
        bne     @possess_dir
        jmp     Spider_Return

; ----------------------------------------------------------------------------
@possess_dir:  cmp     #$FFFE
        bne     @possess_move
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wDirFromX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wDirFromY)
        lda     z:SIMDP(wSpiderHomeX)
        sta     a:ABS16(wDirToX)
        lda     z:SIMDP(wSpiderHomeY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DirToTarget
        dec     a
        sta     a:ABS16(wSpiderTemp)
        cmp     #$0000
        bpl     @possess_move
        jmp     Spider_Return

; ----------------------------------------------------------------------------
@possess_move:  ldx     z:SIMDP(wSpiderHeading)
        ldy     a:ABS16(wSpiderTemp)
        jsl     ::Bank02::TurnToward
        sta     z:SIMDP(wSpiderHeading)
        asl     a
        tax
        lda     z:SIMDP(wYACmdMode)
        cmp     #$0000
        beq     @possess_step
        lda     a:ABS16(wSpiderPossessHomeDist)
        cmp     #$0002
        beq     @possess_step
        bcs     @possess_fast_step
@possess_step:  lda     f:SpiderStepDX,x
        clc
        adc     z:SIMDP(wSpiderPixelX)
        sta     z:SIMDP(wSpiderPixelX)
        lda     f:SpiderStepDY,x
        clc
        adc     z:SIMDP(wSpiderPixelY)
        sta     z:SIMDP(wSpiderPixelY)
        lda     z:SIMDP(wSpiderAnimFrame)
        inc     a
        and     #$03FF
        sta     z:SIMDP(wSpiderAnimFrame)
        bra     @possess_sync_yellow
@possess_fast_step:  lda     f:SpiderStepDX,x
        jsl     ::Bank02::MulBy5
        clc
        adc     z:SIMDP(wSpiderPixelX)
        sta     z:SIMDP(wSpiderPixelX)
        lda     f:SpiderStepDY,x
        jsl     ::Bank02::MulBy5
        clc
        adc     z:SIMDP(wSpiderPixelY)
        sta     z:SIMDP(wSpiderPixelY)
        lda     z:SIMDP(wSpiderAnimFrame)
        inc     a
        inc     a
        and     #$03FF
        sta     z:SIMDP(wSpiderAnimFrame)
@possess_sync_yellow:  lda     z:SIMDP(wSpiderPixelX)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     z:SIMDP(wYellowX)
        lda     z:SIMDP(wSpiderPixelY)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     z:SIMDP(wYellowY)
        jmp     Spider_Return

; ----------------------------------------------------------------------------
; No spider: Rand(300)==0 spawns at wSpiderSpawnX/Y (state 1). Every 4 ticks: 9 cells occupied ->
; Spider_Kill + popup $49; 5-8 -> state 4.
Spider_AI:
        lda     z:SIMDP(wSpiderActive)
        bne     @active
        lda     z:SIMDP(wGameMode)
        cmp     #GAMEMODE_TUTORIAL
        bne     @roll_spawn
        jmp     Spider_Return

; ----------------------------------------------------------------------------
@roll_spawn:  lda     #$012C
        jsl     ::Bank02::Rand
        beq     @spawn
        jmp     Spider_Return

; ----------------------------------------------------------------------------
@spawn:  lda     a:ABS16(wSpiderSpawnX)
        sta     z:SIMDP(wSpiderPixelX)
        lda     a:ABS16(wSpiderSpawnY)
        sta     z:SIMDP(wSpiderPixelY)
        lda     #$0001
        sta     z:SIMDP(wSpiderActive)
        sta     z:SIMDP(wSpiderState)
        stz     a:ABS16(wSpiderReverse)
        stz     z:SIMDP(wSpiderHeading)
        jmp     Spider_Return

; ----------------------------------------------------------------------------
@active:  lda     z:SIMDP(wSpiderTickCounter)
        and     #$0003
        bne     @state_check
        lda     z:SIMDP(wSpiderState)
        cmp     #SPIDER_DYING
        bcs     @state_check
        jsl     Spider_CountSurrounding
        cmp     #$0008
        beq     @crowd_5_to_8
        bcc     @crowd_5_to_8
        jsl     Spider_Kill
        lda     #EVENT_SPIDER_KILLED
        jsl     ::Bank02::PostMessage
        lda     z:SIMDP(wYellowPossessMode)
        cmp     #$0001
        beq     @possess_die
        jmp     Spider_Return

; ----------------------------------------------------------------------------
@possess_die:  stz     z:SIMDP(wYellowPossessMode)
        lda     #DEATH_POSSESS_3
        jsl     YA_Die
        jmp     Spider_Return

; ----------------------------------------------------------------------------
@crowd_5_to_8:  cmp     #$0004
        beq     @state_check
        bcc     @state_check
        lda     #SPIDER_FLEE
        sta     z:SIMDP(wSpiderState)
@state_check:  lda     z:SIMDP(wSpiderState)
        cmp     #SPIDER_FLEE
        bcs     @state0_wander
        lda     z:SIMDP(wSpiderPlayerCommand)
        cmp     #$0008
        bne     @state0_wander
        jsl     Spider_LookForPrey
@state0_wander:  lda     z:SIMDP(wSpiderState)
        bne     Spider_State1_Stalk
        lda     #$0002
        sta     z:SIMDP(wSpiderAnimFrame)
        lda     #$0096
        jsl     ::Bank02::Rand
        bne     @look_for_prey
        lda     #SPIDER_STALK
        sta     z:SIMDP(wSpiderState)
@look_for_prey:  jsl     Spider_FindPrey
        sta     z:SIMDP(wSpiderVictim)
        cmp     #$FFFE
        beq     @no_prey
        lda     #SPIDER_CHASE
        sta     z:SIMDP(wSpiderState)
        lda     z:SIMDP(wSpiderVictim)
        bmi     @victim_yellow
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        bra     @set_victim_flags
@victim_yellow:  lda     #$0052
        jsl     JmpPlaySfx3Long
        lda     #$0007
        sta     $E3
@wait_e3:  lda     $E3
        bne     @wait_e3
        lda     #$00FF
@set_victim_flags:  sta     z:SIMDP(wSpiderVictimFlags)
        jmp     Spider_Return

; ----------------------------------------------------------------------------
@no_prey:  lda     #$001E
        jsl     ::Bank02::Rand
        bne     @command_check
        lda     #$0008
        jsl     ::Bank02::Rand
        tay
        ldx     z:SIMDP(wSpiderHeading)
        jsl     ::Bank02::TurnToward
        sta     z:SIMDP(wSpiderHeading)
@command_check:  lda     z:SIMDP(wSpiderPlayerCommand)
        cmp     #$0008
        beq     @cmd_look
        jmp     Spider_CheckBounds

; ----------------------------------------------------------------------------
@cmd_look:  jsl     Spider_LookForPrey
        jmp     Spider_CheckBounds

; ----------------------------------------------------------------------------
; State 1: moves 4px per step, Rand(20) turns, Rand(50) -> state 0; Spider_FindPrey -> state 2.
Spider_State1_Stalk:
        cmp     #$0001
        beq     @stalk
        jmp     Spider_State2_Chase

; ----------------------------------------------------------------------------
@stalk:  lda     z:SIMDP(wSpiderHeading)
        asl     a
        tax
        lda     a:ABS16(wSpiderReverse)
        beq     @forward
        lda     z:SIMDP(wSpiderPixelX)
        sec
        sbc     f:SpiderStepDX,x
        sta     a:ABS16(wSpiderNewX)
        lda     z:SIMDP(wSpiderPixelY)
        sec
        sbc     f:SpiderStepDY,x
        sta     a:ABS16(wSpiderNewY)
        lda     z:SIMDP(wSpiderAnimFrame)
        dec     a
        and     #$03FF
        sta     z:SIMDP(wSpiderAnimFrame)
        bra     @try_move
@forward:  lda     z:SIMDP(wSpiderPixelX)
        clc
        adc     f:SpiderStepDX,x
        sta     a:ABS16(wSpiderNewX)
        lda     z:SIMDP(wSpiderPixelY)
        clc
        adc     f:SpiderStepDY,x
        sta     a:ABS16(wSpiderNewY)
@bump_anim:  lda     z:SIMDP(wSpiderAnimFrame)
        inc     a
        and     #$03FF
        sta     z:SIMDP(wSpiderAnimFrame)
@try_move:  ldx     a:ABS16(wSpiderNewX)
        ldy     a:ABS16(wSpiderNewY)
        jsl     Spider_CanMoveTo
        cmp     #$0000
        beq     @maybe_turn
        lda     a:ABS16(wSpiderNewX)
        sta     z:SIMDP(wSpiderPixelX)
        lda     a:ABS16(wSpiderNewY)
        sta     z:SIMDP(wSpiderPixelY)
@maybe_turn:  lda     #$0014
        jsl     ::Bank02::Rand
        bne     @look_prey
        lda     #$0008
        jsl     ::Bank02::Rand
        tay
        ldx     z:SIMDP(wSpiderHeading)
        jsl     ::Bank02::TurnToward
        sta     z:SIMDP(wSpiderHeading)
@look_prey:  jsl     Spider_FindPrey
        sta     z:SIMDP(wSpiderVictim)
        cmp     #$FFFE
        beq     @no_prey
        lda     #SPIDER_CHASE
        sta     z:SIMDP(wSpiderState)
        lda     z:SIMDP(wSpiderVictim)
        bmi     @victim_yellow
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        bra     @set_victim_flags
@victim_yellow:  lda     #$0052
        jsl     JmpPlaySfx3Long
        lda     #$0007
        sta     $E3
@wait_e3:  lda     $E3
        bne     @wait_e3
        lda     #$00FF
@set_victim_flags:  sta     z:SIMDP(wSpiderVictimFlags)
        jmp     Spider_Return

; ----------------------------------------------------------------------------
@no_prey:  lda     #$0032
        jsl     ::Bank02::Rand
        beq     @go_wander
        jmp     Spider_CheckBounds

; ----------------------------------------------------------------------------
@go_wander:  stz     z:SIMDP(wSpiderState)
        lda     #$0002
        sta     z:SIMDP(wSpiderAnimFrame)
        jmp     Spider_CheckBounds

; ----------------------------------------------------------------------------
; State 2: steers to the victim (wSpiderVictim); drops the chase if its kind changed or > 64 away;
; within 2 -> state 3.
Spider_State2_Chase:
        cmp     #$0002
        beq     @begin
        jmp     Spider_State3_Eat

; ----------------------------------------------------------------------------
@begin:  lda     z:SIMDP(wSpiderVictim)
        bmi     @yellow_victim
        tax
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        and     #$00F0
        sta     a:ABS16(wSpiderTemp)
        lda     z:SIMDP(wSpiderVictimFlags)
        and     #$00F0
        cmp     a:ABS16(wSpiderTemp)
        beq     @in_chase
        stz     z:SIMDP(wSpiderState)
        lda     #SPIDER_VICTIM_NONE
        sta     z:SIMDP(wSpiderVictim)
        lda     z:SIMDP(wYellowPossessMode)
        cmp     #$0001
        beq     @possess_sync
        jmp     Spider_Return

; ----------------------------------------------------------------------------
@possess_sync:  lda     z:SIMDP(wSpiderPixelX)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     z:SIMDP(wSpiderHomeX)
        sta     z:SIMDP(wYellowX)
        lda     z:SIMDP(wSpiderPixelY)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     z:SIMDP(wSpiderHomeY)
        sta     z:SIMDP(wYellowY)
        lda     z:SIMDP(wSpiderPlayerCommand)
        cmp     #$0006
        bne     @possess_redraw
        stz     z:SIMDP(wSpiderPlayerCommand)
@possess_redraw:  lda     #$0001
        sta     f:LOWRAM(wFollowYellowPending)
        jmp     Spider_Return

; ----------------------------------------------------------------------------
@yellow_victim:  lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_SURFACE
        beq     @in_chase
        bcc     @in_chase
        stz     z:SIMDP(wSpiderState)
        lda     #SPIDER_VICTIM_NONE
        sta     z:SIMDP(wSpiderVictim)
        jmp     Spider_Return

; ----------------------------------------------------------------------------
@in_chase:  lda     a:ABS16(wSpiderTileX)
        sta     a:ABS16(wSpiderDistX1)
        lda     a:ABS16(wSpiderTileY)
        sta     a:ABS16(wSpiderDistY1)
        lda     z:SIMDP(wSpiderVictim)
        bpl     @victim_slot_pos
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wSpiderDistX2)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wSpiderDistY2)
        bra     @measure
@victim_slot_pos:  tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wSpiderDistX2)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wSpiderDistY2)
@measure:  jsl     Spider_DistToVictim
        sta     a:ABS16(wSpiderTemp)
        cmp     #$0040
        beq     @check_reach
        bcc     @check_reach
        lda     z:SIMDP(wYellowPossessMode)
        cmp     #$0001
        beq     @check_reach
        stz     z:SIMDP(wSpiderState)
        lda     #SPIDER_VICTIM_NONE
        sta     z:SIMDP(wSpiderVictim)
        jmp     Spider_Return

; ----------------------------------------------------------------------------
@check_reach:  lda     a:ABS16(wSpiderTemp)
        cmp     #$0002
        bcs     @steer
        lda     #SPIDER_EAT
        sta     z:SIMDP(wSpiderState)
        lda     z:SIMDP(wSpiderPixelX)
        and     #$FFF0
        clc
        adc     #$0008
        sta     z:SIMDP(wSpiderPixelX)
        lda     z:SIMDP(wSpiderPixelY)
        and     #$FFF0
        clc
        adc     #$0008
        sta     z:SIMDP(wSpiderPixelY)
        jmp     Spider_State3_Eat_Eat

; ----------------------------------------------------------------------------
@steer:  lda     a:ABS16(wSpiderTileX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wSpiderTileY)
        sta     a:ABS16(wDirFromY)
        lda     z:SIMDP(wSpiderVictim)
        bpl     @steer_slot
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wDirToX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wDirToY)
        bra     @heading
@steer_slot:  tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wDirToX)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wDirToY)
@heading:  jsl     ::Bank02::DirToTarget
        sta     a:ABS16(wSpiderTemp)
        ldx     z:SIMDP(wSpiderHeading)
        ldy     a:ABS16(wSpiderTemp)
        dey
        jsl     ::Bank02::TurnToward
        sta     z:SIMDP(wSpiderHeading)
        lda     z:SIMDP(wSpiderVictim)
        bpl     @move
        lda     a:ABS16(wSpiderTemp)
        cmp     #$0006
        bcs     @dead_branch
        bra     @move
@dead_branch:  bra     @move
@move:  lda     z:SIMDP(wSpiderHeading)
        asl     a
        tax
        lda     a:ABS16(wSpiderReverse)
        beq     @forward
        lda     f:SpiderStepDX,x
        jsl     ::Bank02::MulBy5
        sta     a:ABS16(wSpiderTemp)
        lda     z:SIMDP(wSpiderPixelX)
        sec
        sbc     a:ABS16(wSpiderTemp)
        sta     a:ABS16(wSpiderNewX)
        lda     f:SpiderStepDY,x
        jsl     ::Bank02::MulBy5
        sta     a:ABS16(wSpiderTemp)
        lda     z:SIMDP(wSpiderPixelY)
        sec
        sbc     a:ABS16(wSpiderTemp)
        sta     a:ABS16(wSpiderNewY)
        lda     z:SIMDP(wSpiderAnimFrame)
        dec     a
        dec     a
        and     #$03FF
        sta     z:SIMDP(wSpiderAnimFrame)
        bra     @try_move
@forward:  lda     f:SpiderStepDX,x
        jsl     ::Bank02::MulBy5
        clc
        adc     z:SIMDP(wSpiderPixelX)
        sta     a:ABS16(wSpiderNewX)
        lda     f:SpiderStepDY,x
        jsl     ::Bank02::MulBy5
        clc
        adc     z:SIMDP(wSpiderPixelY)
        sta     a:ABS16(wSpiderNewY)
        lda     z:SIMDP(wSpiderAnimFrame)
        inc     a
        inc     a
        and     #$03FF
        sta     z:SIMDP(wSpiderAnimFrame)
@try_move:  ldx     a:ABS16(wSpiderNewX)
        ldy     a:ABS16(wSpiderNewY)
        jsl     Spider_CanMoveTo
        cmp     #$0000
        beq     @possess_check
        lda     a:ABS16(wSpiderNewX)
        sta     z:SIMDP(wSpiderPixelX)
        lda     a:ABS16(wSpiderNewY)
        sta     z:SIMDP(wSpiderPixelY)
@possess_check:  lda     z:SIMDP(wYellowPossessMode)
        cmp     #$0001
        beq     @possess_sync_end
        jmp     Spider_CheckBounds

; ----------------------------------------------------------------------------
@possess_sync_end:  lda     z:SIMDP(wSpiderPixelX)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     z:SIMDP(wYellowX)
        lda     z:SIMDP(wSpiderPixelY)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     z:SIMDP(wYellowY)
        lda     #$0001
        sta     f:LOWRAM(wFollowYellowPending)
        jmp     Spider_CheckBounds

; ----------------------------------------------------------------------------
; State 3: deletes the victim (wStatBlackEaten / wStatRedEaten++) or YA_Die(1); draws a corpse,
; rests 50 ticks, then PlaceCorpse.
Spider_State3_Eat:
        cmp     #$0003
        beq     Spider_State3_Eat_Eat
        jmp     Spider_State4_Wander

; ----------------------------------------------------------------------------
; state 3 entry: (possess-mode sync is dead code)
Spider_State3_Eat_Eat:  lda     z:SIMDP(wYellowPossessMode)
        cmp     #$0001
        bne     @after_possess
        lda     z:SIMDP(wSpiderPixelX)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     z:SIMDP(wYellowX)
        lda     z:SIMDP(wSpiderPixelY)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     z:SIMDP(wYellowY)
        lda     z:SIMDP(wSpiderPlayerCommand)
        cmp     #$0006
        bne     @possess_redraw
        stz     z:SIMDP(wSpiderPlayerCommand)
@possess_redraw:  lda     #$0001
        sta     f:LOWRAM(wFollowYellowPending)
@after_possess:  lda     z:SIMDP(wSpiderVictim)
        cmp     #SPIDER_VICTIM_NONE
        bne     @has_victim
        jmp     @draw_corpse_tile

; ----------------------------------------------------------------------------
@has_victim:  lda     z:SIMDP(wSpiderVictim)
        bmi     @eat_yellow
        tax
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        and     #$00F0
        sta     a:ABS16(wSpiderTemp)
        lda     z:SIMDP(wSpiderVictimFlags)
        and     #$00F0
        cmp     a:ABS16(wSpiderTemp)
        bne     @victim_changed
        lda     z:SIMDP(wSpiderVictimFlags)
        and     #$0080
        beq     @black_eaten
        inc     a:ABS16(wStatRedEaten)
        bne     @red_no_carry
        inc     a:ABS16(wStatRedEatenHi)
@red_no_carry:  lda     #$0004
        sta     z:SIMDP(wSpiderCorpseColor)
        bra     @delete_victim
@black_eaten:  inc     a:ABS16(wStatBlackEaten)
        bne     @black_no_carry
        inc     a:ABS16(wStatBlackEatenHi)
@black_no_carry:  stz     z:SIMDP(wSpiderCorpseColor)
@delete_victim:  ldx     z:SIMDP(wSpiderVictim)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        stz     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        tay
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        tax
        jsl     ::Bank02::MapIndex128
        sep     #$20
        .a8
        stz     a:$00,x
        rep     #$20
        .a16
        bra     @eaten
@victim_changed:  lda     #SPIDER_VICTIM_NONE
        sta     z:SIMDP(wSpiderVictim)
        jmp     @back_to_wander

; ----------------------------------------------------------------------------
@eat_yellow:  lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYAMoveToLayer)
        lda     z:SIMDP(wSpiderHeading)
        asl     a
        tax
        lda     f:SpiderMouthDX,x
        clc
        adc     a:ABS16(wSpiderTileX)
        sta     a:ABS16(wYAMoveToX)
        lda     f:SpiderMouthDY,x
        clc
        adc     a:ABS16(wSpiderTileY)
        sta     a:ABS16(wYAMoveToY)
        lda     z:SIMDP(wYellowKind)
        sta     a:ABS16(wYAMoveToKind)
        lda     z:SIMDP(wYellowHeading)
        sta     a:ABS16(wYAMoveToHeading)
        jsl     YA_MoveTo
        lda     #DEATH_SPIDER
        jsl     YA_Die
        stz     z:SIMDP(wSpiderCorpseColor)
@eaten:  lda     #SPIDER_VICTIM_NONE
        sta     z:SIMDP(wSpiderVictim)
        lda     z:SIMDP(wSpiderPlayerCommand)
        cmp     #$0007
        bcc     @short_rest
        lda     #$000B
        bra     @set_timer
@short_rest:  lda     #$0032
@set_timer:  sta     z:SIMDP(wSpiderEatTimer)
@draw_corpse_tile:  lda     z:SIMDP(wSpiderHeading)
        asl     a
        tax
        lda     f:SpiderMouthDY,x
        clc
        adc     a:ABS16(wSpiderTileY)
        and     #$003F
        sta     a:ABS16(wSpiderCorpseTileY)
        tay
        lda     f:SpiderMouthDX,x
        clc
        adc     a:ABS16(wSpiderTileX)
        and     #$007F
        sta     a:ABS16(wSpiderCorpseTileX)
        tax
        jsl     ::Bank02::MapIndex128
        sep     #$20
        .a8
        lda     #$04
        jsl     ::Bank02::Rand_HW
        adc     #$10
        clc
        adc     z:SIMDP(wSpiderCorpseColor)
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        lda     z:SIMDP(wSpiderEatTimer)
        beq     @rest_done
        bmi     @rest_done
        dec     a
        sta     z:SIMDP(wSpiderEatTimer)
        jsl     ::Bank02::ModBy10
        cmp     #$0000
        bne     @done
        lda     #$0002
        jsl     ::Bank02::Rand
        beq     @done
        bra     @done
@rest_done:  lda     z:SIMDP(wSpiderCounter18)
        dec     a
        sta     z:SIMDP(wSpiderCounter18)
        bne     @place_corpse
        lda     #$000A
        sta     z:SIMDP(wSpiderCounter18)
@place_corpse:  ldx     a:ABS16(wSpiderCorpseTileX)
        ldy     a:ABS16(wSpiderCorpseTileY)
        lda     z:SIMDP(wSpiderCorpseColor)
        jsl     ::Bank02::PlaceCorpse
@back_to_wander:  stz     z:SIMDP(wSpiderState)
        lda     z:SIMDP(wYellowPossessMode)
        cmp     #$0001
        bne     @done
        lda     z:SIMDP(wSpiderPlayerCommand)
        cmp     #$0006
        bne     @possess_home
        stz     z:SIMDP(wSpiderPlayerCommand)
@possess_home:  lda     a:ABS16(wSpiderTileX)
        sta     z:SIMDP(wSpiderHomeX)
        lda     a:ABS16(wSpiderTileY)
        sta     z:SIMDP(wSpiderHomeY)
@done:  jmp     Spider_CheckBounds

; ----------------------------------------------------------------------------
; State 4: fast wander/flee with a double collision probe.
Spider_State4_Wander:
        cmp     #$0004
        beq     @wander
        jmp     Spider_State5_Dying

; ----------------------------------------------------------------------------
@wander:  lda     #$0008
        jsl     ::Bank02::Rand
        tay
        ldx     z:SIMDP(wSpiderHeading)
        jsl     ::Bank02::TurnToward
        sta     z:SIMDP(wSpiderHeading)
        asl     a
        tax
        lda     a:ABS16(wSpiderReverse)
        beq     @forward
        lda     f:SpiderStepDX,x
        jsl     ::Bank02::MulBy5
        sta     a:ABS16(wSpiderTemp)
        lda     z:SIMDP(wSpiderPixelX)
        sec
        sbc     a:ABS16(wSpiderTemp)
        sta     a:ABS16(wSpiderNewX)
        lda     f:SpiderStepDY,x
        jsl     ::Bank02::MulBy5
        sta     a:ABS16(wSpiderTemp)
        lda     z:SIMDP(wSpiderPixelY)
        sec
        sbc     a:ABS16(wSpiderTemp)
        sta     a:ABS16(wSpiderNewY)
        lda     z:SIMDP(wSpiderAnimFrame)
        dec     a
        dec     a
        and     #$03FF
        sta     z:SIMDP(wSpiderAnimFrame)
        bra     @try_move
@forward:  lda     f:SpiderStepDX,x
        jsl     ::Bank02::MulBy5
        clc
        adc     z:SIMDP(wSpiderPixelX)
        sta     a:ABS16(wSpiderNewX)
        lda     f:SpiderStepDX,x
        asl     a
        asl     a
        clc
        adc     z:SIMDP(wSpiderPixelX)
        sta     a:ABS16(wSpiderProbeX)
        lda     f:SpiderStepDY,x
        jsl     ::Bank02::MulBy5
        clc
        adc     z:SIMDP(wSpiderPixelY)
        sta     a:ABS16(wSpiderNewY)
        lda     f:SpiderStepDY,x
        asl     a
        asl     a
        clc
        adc     z:SIMDP(wSpiderPixelY)
        sta     a:ABS16(wSpiderProbeY)
        lda     z:SIMDP(wSpiderAnimFrame)
        inc     a
        inc     a
        and     #$03FF
        sta     z:SIMDP(wSpiderAnimFrame)
@try_move:  ldx     a:ABS16(wSpiderNewX)
        ldy     a:ABS16(wSpiderNewY)
        jsl     Spider_CanMoveTo
        cmp     #$0000
        beq     @maybe_calm
        ldx     a:ABS16(wSpiderProbeX)
        ldy     a:ABS16(wSpiderProbeY)
        jsl     Spider_CanMoveTo
        cmp     #$0000
        beq     @maybe_calm
        lda     a:ABS16(wSpiderNewX)
        sta     z:SIMDP(wSpiderPixelX)
        lda     a:ABS16(wSpiderNewY)
        sta     z:SIMDP(wSpiderPixelY)
@maybe_calm:  lda     #$0032
        jsl     ::Bank02::Rand
        bne     @done
        stz     z:SIMDP(wSpiderState)
        lda     #$0002
        sta     z:SIMDP(wSpiderAnimFrame)
@done:  jmp     Spider_CheckBounds

; ----------------------------------------------------------------------------
; State 5: after wSpiderDeathTimer (10) ticks removes the spider and drops food at SpiderFoodDropOffsets.
Spider_State5_Dying:
        dec     z:SIMDP(wSpiderDeathTimer)
        lda     z:SIMDP(wSpiderDeathTimer)
        beq     @remove
        jmp     SpiderFoodDropOffsets_Animate

; ----------------------------------------------------------------------------
@remove:  stz     z:SIMDP(wSpiderActive)
        stz     z:SIMDP(wSpiderState)
        ldx     #$0000
@drop_loop:  lda     f:SpiderFoodDropOffsets,x
        cmp     #$8000
        beq     @done
        clc
        adc     a:ABS16(wSpiderTileX)
        tay
        inx
        inx
        lda     f:SpiderFoodDropOffsets,x
        clc
        adc     a:ABS16(wSpiderTileY)
        phx
        tyx
        tay
        jsl     ::Bank02::Surface_DropFood
        plx
        inx
        inx
        bra     @drop_loop
@done:  jmp     Spider_Return

; ----------------------------------------------------------------------------
; ~18 (dx,dy) offsets where the dead spider turns into food.
SpiderFoodDropOffsets:
        .word   $FFFE, $FFFE
        .word   $0001, $FFFE
        .word   $FFFF, $FFFF
        .word   $FFFF, $FFFF
        .word   $0001, $FFFF
        .word   $0001, $FFFF
        .word   $0001, $FFFF
        .word   $0003, $FFFF
        .word   $FFFD, $0000
        .word   $FFFE, $0000
        .word   $FFFF, $0000
        .word   $FFFF, $0000
        .word   $FFFF, $0000
        .word   $0000, $0000
        .word   $0000, $0000
        .word   $0000, $0000
        .word   $0000, $0000
        .word   $0002, $0000
        .word   $FFFF, $0001
        .word   $FFFF, $0001
        .word   $0000, $0001
        .word   $0000, $0001
        .word   $0000, $0001
        .word   $0001, $0001
        .word   $0001, $0001
        .word   $0001, $0001
        .word   $FFFF, $0002
        .word   $0002, $0002
        .word   $8000
SpiderFoodDropOffsets_Animate:  lda     #$03E8
        jsl     ::Bank02::Rand
        cmp     z:SIMDP(wSpiderDeathTimer)
        bcs     Spider_CheckBounds
        lda     z:SIMDP(wSpiderDeathTimer)
        cmp     #$0190
        beq     @low_frame
        bcc     @low_frame
        lda     #$0003
        jsl     ::Bank02::Rand
        inc     a
        bra     @set_frame
@low_frame:  lda     #$0002
        jsl     ::Bank02::Rand
        adc     #$0002
@set_frame:  sta     z:SIMDP(wSpiderAnimFrame)
; Removes the spider off-map or, indoors (wIndoorArea), on terrain > $90.
; Bug: indoor check reads tile (0,0) (docs/bugs_and_glitches.md)
Spider_CheckBounds:
        lda     z:SIMDP(wSpiderPixelX)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tax
        lda     z:SIMDP(wSpiderPixelY)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tay
        jsl     InMapBounds
        cmp     #$0000
        bne     @indoor_check
        stz     z:SIMDP(wSpiderActive)
        lda     z:SIMDP(wYellowPossessMode)
        cmp     #$0001
        bne     @indoor_check
        stz     z:SIMDP(wYellowPossessMode)
        lda     #DEATH_POSSESS_4
        jsl     YA_Die
@indoor_check:  lda     z:SIMDP(wIndoorArea)
        beq     Spider_Return
        lda     z:SIMDP(wSpiderPixelX)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tax
        lda     z:SIMDP(wSpiderPixelY)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tay
        jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain)
        rep     #$20
        .a16
        cmp     #$0090
        beq     Spider_Return
        bcc     Spider_Return
        stz     z:SIMDP(wSpiderActive)

; shared rtl of the spider routines
Spider_Return:  rtl
; Spider pixel step x per heading.
SpiderStepDX:
        .word   $0000, $0003, $0004, $0003, $0000, $FFFD, $FFFC, $FFFD
; Spider pixel step y per heading.
SpiderStepDY:
        .word   $FFFC, $FFFD, $0000, $0003, $0004, $0003, $0000, $FFFD
; Tile offset x of the spider's mouth per heading.
SpiderMouthDX:
        .word   $0000, $0001, $0001, $0001, $0000, $FFFF, $FFFF, $FFFF
; Tile offset y of the spider's mouth per heading.
SpiderMouthDY:
        .word   $FFFF, $FFFF, $0000, $0001, $0001, $0001, $0000, $FFFF
; Counts nonzero SurfOcc bytes in the 3x3 around the spider's tile.
Spider_CountSurrounding:
        lda     z:SIMDP(wSpiderPixelX)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wSpiderCountCenterX)
        lda     z:SIMDP(wSpiderPixelY)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wSpiderCountCenterY)
        stz     a:ABS16(wSpiderCountResult)
        lda     #$FFFF
        sta     a:ABS16(wSpiderCountDX)
@row_loop:  lda     a:ABS16(wSpiderCountDX)
        cmp     #$0003
        beq     @done
        lda     #$FFFF
        sta     a:ABS16(wSpiderCountDY)
@col_loop:  lda     a:ABS16(wSpiderCountDY)
        cmp     #$0003
        beq     @next_row
        clc
        adc     a:ABS16(wSpiderCountCenterY)
        tay
        lda     a:ABS16(wSpiderCountDX)
        clc
        adc     a:ABS16(wSpiderCountCenterX)
        tax
        cpx     #$0000
        bmi     @next_col
        cpx     #$007F
        beq     @x_in_range
        bcs     @next_col
@x_in_range:  cpy     #$0000
        bmi     @next_col
        cpy     #$003F
        beq     @y_in_range
        bcs     @next_col
@y_in_range:  jsl     ::Bank02::MapIndex128
        sep     #$20
        .a8
        lda     a:$00,x
        beq     @restore_16bit
        inc     a:ABS16(wSpiderCountResult)
@restore_16bit:  rep     #$20
@next_col:  .a16
        inc     a:ABS16(wSpiderCountDY)
        bra     @col_loop
@next_row:  inc     a:ABS16(wSpiderCountDX)
        bra     @row_loop
@done:  lda     a:ABS16(wSpiderCountResult)
        rtl
; Spider dies: state 5, wSpiderDeathTimer = 10.
Spider_Kill:
        lda     z:SIMDP(wSpiderActive)
        beq     @done
        lda     z:SIMDP(wSpiderState)
        cmp     #SPIDER_DYING
        beq     @done
        lda     #SPIDER_DYING
        sta     z:SIMDP(wSpiderState)
        lda     #$000A
        sta     z:SIMDP(wSpiderDeathTimer)
        stz     z:SIMDP(wSpiderAnimFrame)
@done:  rtl
; Walks up to 20 cells along wSpiderHeading; first occupied in-bounds cell within distance 400 ->
; victim (yellow ant = $FFFF, sound $52).
Spider_FindPrey:
        lda     z:SIMDP(wSpiderPixelX)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wSpiderFindPreyOriginX)
        sta     a:ABS16(wSpiderFindPreyX)
        lda     z:SIMDP(wSpiderPixelY)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wSpiderFindPreyOriginY)
        sta     a:ABS16(wSpiderFindPreyY)
        stz     a:ABS16(wSpiderFindPreyStep)
@step_loop:  lda     a:ABS16(wSpiderFindPreyStep)
        cmp     #$0014
        bne     @step
        jmp     @not_found

; ----------------------------------------------------------------------------
@step:  lda     z:SIMDP(wSpiderHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wSpiderFindPreyX)
        sta     a:ABS16(wSpiderFindPreyX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wSpiderFindPreyY)
        sta     a:ABS16(wSpiderFindPreyY)
        tay
        ldx     a:ABS16(wSpiderFindPreyX)
        jsl     InMapBounds
        cmp     #$0000
        beq     @none
        lda     a:ABS16(wSpiderFindPreyOriginX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wSpiderFindPreyOriginY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wSpiderFindPreyX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wSpiderFindPreyY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DistSq
        cmp     #$0190
        beq     @in_range
        bcc     @in_range
@none:  lda     #$FFFE
        bra     @done
@in_range:  ldx     a:ABS16(wSpiderFindPreyX)
        ldy     a:ABS16(wSpiderFindPreyY)
        jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wSpiderFindPreyOcc)
        cmp     #$0000
        beq     @next_cell
        jsl     IsYellowAntCell
        cmp     #$0000
        beq     @not_yellow
        lda     #$FFFF
        bra     @done
@not_yellow:  lda     #$0001
        sta     a:ABS16(wFindExactLayer)
        lda     a:ABS16(wSpiderFindPreyX)
        sta     a:ABS16(wFindExactX)
        lda     a:ABS16(wSpiderFindPreyY)
        sta     a:ABS16(wFindExactY)
        lda     a:ABS16(wSpiderFindPreyOcc)
        sta     a:ABS16(wFindExactFlags)
        jsl     Creature_FindExact
        cmp     #$0000
        bpl     @done
@next_cell:  inc     a:ABS16(wSpiderFindPreyStep)
        jmp     @step_loop

; ----------------------------------------------------------------------------
@not_found:  lda     #$FFFE
@done:  rtl
; Looks for prey in a cone around wSpiderHeading: two passes over angles, each probing a cell at
; Rand(12)+1 cells via Sim_Cos/Sim_Sin; an occupied cell with a creature (Creature_FindExact) is returned
; (slot, 1 in 4 at once), else -1. Sim_Sin never goes negative, so the probes only land at y >= the spider.
Spider_LookForPrey:
        lda     z:SIMDP(wSpiderHeading)
        dec     a
        dec     a
        and     #$0007
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        sta     a:ABS16(wSpiderLookCenterAngle)
        lda     z:SIMDP(wSpiderPixelX)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wSpiderLookOriginX)
        lda     z:SIMDP(wSpiderPixelY)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wSpiderLookOriginY)
        lda     #$FFFF
        sta     a:ABS16(wSpiderLookResult)
        stz     a:ABS16(wSpiderLookKills)
        stz     a:ABS16(wSpiderLookPass)
@pass_loop:  lda     a:ABS16(wSpiderLookPass)
        cmp     #$0002
        bne     @pass_body
        jmp     @return_last

; ----------------------------------------------------------------------------
@pass_body:  lda     a:ABS16(wSpiderLookCenterAngle)
        sec
        sbc     #$0020
        sta     a:ABS16(wSpiderLookAngle)
@angle_loop:  lda     a:ABS16(wSpiderLookCenterAngle)
        clc
        adc     #$0020
        cmp     a:ABS16(wSpiderLookAngle)
        bne     @angle_cmp
        jmp     @next_pass

; ----------------------------------------------------------------------------
@angle_cmp:  bcs     @pick_cell
        jmp     @next_pass

; ----------------------------------------------------------------------------
@pick_cell:  lda     #$000C
        jsl     ::Bank02::Rand
        inc     a
        sta     a:ABS16(wSpiderLookDist)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wSpiderLookAngle)
        jsl     Sim_Cos
        sta     a:ABS16(wMathB)
        jsl     ::Bank02::Mul16x16Signed
        lda     a:ABS16(wMathProductHi)
        asl     a:ABS16(wMathProduct)
        rol     a
        clc
        adc     a:ABS16(wSpiderLookOriginX)
        sta     a:ABS16(wSpiderLookProbeX)
        lda     a:ABS16(wSpiderLookDist)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wSpiderLookAngle)
        jsl     Sim_Sin
        sta     a:ABS16(wMathB)
        jsl     ::Bank02::Mul16x16Signed
        lda     a:ABS16(wMathProductHi)
        asl     a:ABS16(wMathProduct)
        rol     a
        clc
        adc     a:ABS16(wSpiderLookOriginY)
        sta     a:ABS16(wSpiderLookProbeY)
        tay
        cpy     #$0000
        bpl     @y_nonneg
        jmp     @next_angle

; ----------------------------------------------------------------------------
@y_nonneg:  cpy     #$003F
        beq     @y_in_range
        bcc     @y_in_range
        jmp     @next_angle

; ----------------------------------------------------------------------------
@y_in_range:  ldx     a:ABS16(wSpiderLookProbeX)
        cpx     #$0000
        bpl     @x_nonneg
        jmp     @next_angle

; ----------------------------------------------------------------------------
@x_nonneg:  cpx     #$007F
        beq     @x_in_range
        bcc     @x_in_range
        jmp     @next_angle

; ----------------------------------------------------------------------------
@x_in_range:  jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wSpiderLookOcc)
        cmp     #$0000
        bne     @occupied
        jmp     @next_angle

; ----------------------------------------------------------------------------
@occupied:  lda     #$0001
        sta     a:ABS16(wFindExactLayer)
        lda     a:ABS16(wSpiderLookProbeX)
        sta     a:ABS16(wFindExactX)
        lda     a:ABS16(wSpiderLookProbeY)
        sta     a:ABS16(wFindExactY)
        lda     a:ABS16(wSpiderLookOcc)
        sta     a:ABS16(wFindExactFlags)
        jsl     Creature_FindExact
        sta     a:ABS16(wSpiderLookResult)
        cmp     #$0000
        bmi     @next_angle
        lda     #$0004
        jsl     ::Bank02::Rand
        beq     @return_victim
        ldx     a:ABS16(wSpiderLookProbeX)
        ldy     a:ABS16(wSpiderLookProbeY)
        jsl     ::Bank02::MapIndex128
        sep     #$20
        .a8
        stz     a:$00,x
        ldx     a:ABS16(wSpiderLookResult)
        stz     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        ldx     a:ABS16(wSpiderLookProbeX)
        ldy     a:ABS16(wSpiderLookProbeY)
        lda     a:ABS16(wSpiderLookOcc)
        and     #$0080
        jsl     ::Bank02::PlaceCorpse
        inc     a:ABS16(wSpiderLookKills)
@return_victim:  lda     a:ABS16(wSpiderLookResult)
        bra     @done
@next_angle:  inc     a:ABS16(wSpiderLookAngle)
        jmp     @angle_loop

; ----------------------------------------------------------------------------
@next_pass:  inc     a:ABS16(wSpiderLookPass)
        jmp     @pass_loop

; ----------------------------------------------------------------------------
@return_last:  lda     a:ABS16(wSpiderLookResult)
@done:  rtl
; Returns |dx| + |dy| between (wSpiderDistX1,wSpiderDistY1) and (wSpiderDistX2,wSpiderDistY2).
Spider_DistToVictim:
        lda     a:ABS16(wSpiderDistX1)
        sec
        sbc     a:ABS16(wSpiderDistX2)
        cmp     #$0000
        bpl     @abs_dx_done
        eor     #$FFFF
        inc     a
@abs_dx_done:  pha
        lda     a:ABS16(wSpiderDistY1)
        sec
        sbc     a:ABS16(wSpiderDistY2)
        cmp     #$0000
        bpl     @abs_dy_done
        eor     #$FFFF
        inc     a
@abs_dy_done:  clc
        adc     $01,s
        ply
        rtl
; Tests whether the spider may step onto the tile at pixel (X,Y) (wSurfaceTerrain). Mower/human init
; code follows.
Spider_CanMoveTo:
        txa
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tax
        tya
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tay
        jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        cmp     #$0051
        bcs     @blocked
        lda     #$0001
        bra     @done
@blocked:  lda     #$0000
@done:  rtl
