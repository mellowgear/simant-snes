; engine/yellow_ant/red_leader.asm -- red leader AI


; (no label in the source, bytes at $B921) wRedLeaderExists = 0; if wBlackPopulation >= 30, turns the last red surface creature (flags > $7F) into the red leader (flags $B0, state 19, aux 0), wRedLeaderMode = 0 and wRedLeaderExists = 1
RedLeader_Spawn:
        pha
        stz     a:ABS16(wRedLeaderExists)
        lda     a:ABS16(wBlackPopulation)
        cmp     #$001E
        bcc     @done
        lda     a:ABS16(wSurfaceCount)
        sta     $01,s
@loop:  lda     $01,s
        beq     @done
        dec     a
        sta     $01,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        cmp     #$007F
        beq     @next
        bcc     @next
        sep     #$20
        .a8
        lda     #$B0
        sta     a:ABS16(wSurfaceFlags),x
        lda     #$13
        sta     a:ABS16(wSurfaceState),x
        stz     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        stz     a:ABS16(wRedLeaderMode)
        lda     #$0001
        sta     a:ABS16(wRedLeaderExists)
        bra     @done
@next:  bra     @loop
@done:  ply
        rtl
; Red leader (surface state 19): sets wRedLeaderX/Y and red command mode, then decides targets from
; wRedWorkers/wRedSoldiers and the yellow ant's position (wYellowX/Y); can fight the yellow ant.
RedLeaderAI:
        sta     a:ABS16(wSt5ScatterArgA)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestStDefaultArgY)
        sta     a:ABS16(wRedLeaderY)
        tay
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestStDefaultArgX)
        sta     a:ABS16(wRedLeaderX)
        tax
        jsl     ::Bank02::MapIndex128
        stx     a:ABS16(wNestStDefaultCellIndex)
        ldx     a:ABS16(wSt5ScatterArgA)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt5ScatterTemp1)
        and     #$00F8
        sta     a:ABS16(wSt5ScatterTemp0)
        lda     #$0001
        sta     a:ABS16(wSteerCommandRedTemp0)
        lda     a:ABS16(wRedLeaderMode)
        bne     @check_chase
        jsl     RedLeader_PickTarget
        bra     @pick_dir
@check_chase:  cmp     #$0002
        bne     @pick_dir
        lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_SURFACE
        bne     @pick_dir
        lda     a:ABS16(wBlackRallyX)
        sta     a:ABS16(wRedLeaderTargetX)
        lda     a:ABS16(wBlackRallyY)
        sta     a:ABS16(wRedLeaderTargetY)
@pick_dir:  lda     #$0001
        sta     a:ABS16(wNestCMoveToTargetArgLayer)
        lda     a:ABS16(wRedLeaderX)
        sta     a:ABS16(wNestCMoveToTargetArgX)
        lda     a:ABS16(wRedLeaderY)
        sta     a:ABS16(wNestCMoveToTargetArgY)
        lda     a:ABS16(wRedLeaderTargetX)
        sta     a:ABS16(wNestCMoveToTargetArgTargetX)
        lda     a:ABS16(wRedLeaderTargetY)
        sta     a:ABS16(wNestCMoveToTargetArgTargetY)
        jsl     Nav_PickStepDir
        sta     a:ABS16(wNestStDefaultArgA)
        cmp     #$0000
        bpl     @have_dir
        lda     #$000A
        jsl     ::Bank02::Rand
        bne     @no_dir
        stz     a:ABS16(wRedLeaderMode)
@no_dir:  ldx     a:ABS16(wSt5ScatterArgA)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wNestStDefaultCellIndex)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
@have_dir:  lda     a:ABS16(wNestStDefaultArgA)
        asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestStDefaultArgY)
        sta     a:ABS16(wNestStDefaultNextY)
        tay
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestStDefaultArgX)
        sta     a:ABS16(wNestStDefaultNextX)
        tax
        jsl     ::Bank02::MapIndex128
        stx     a:ABS16(wNestStDefaultNextCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wRedLeaderAITargetOccupant)
        bne     @occupied
        sep     #$20
        .a8
        lda     a:ABS16(wNestStDefaultArgA)
        ora     a:ABS16(wSt5ScatterTemp0)
        ldx     a:ABS16(wNestStDefaultNextCellIndex)
        sta     a:$00,x
        ldx     a:ABS16(wSt5ScatterArgA)
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wNestStDefaultCellIndex)
        stz     a:$00,x
        ldx     a:ABS16(wSt5ScatterArgA)
        lda     a:ABS16(wNestStDefaultNextX)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wNestStDefaultNextY)
        sta     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        bra     @done
@occupied:  jsl     IsYellowAntCell
        cmp     #$0000
        beq     @check_red_blocker
        lda     #$0001
        ldx     a:ABS16(wSt5ScatterArgA)
        jsl     FightYellowAnt
        bra     @done
@check_red_blocker:  lda     a:ABS16(wRedLeaderAITargetOccupant)
        cmp     #$007F
        beq     @done
        bcc     @done
        lda     a:ABS16(wSt5ScatterTemp1)
        and     #$0007
        jsl     ::Bank02::TurnRandom
        ora     a:ABS16(wSt5ScatterTemp0)
        ldx     a:ABS16(wSt5ScatterArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wNestStDefaultCellIndex)
        sta     a:$00,x
        rep     #$20
@done:  .a16
        rtl

; Red_ReleaseRecruits, then sets wRedLeaderMode: 2 = go for the yellow ant (on the surface, yellow x > $40+Rand(32),
; Rand(10) < wBlackRecruitTally = black recruit count; Red_Recruit(that count)); else 1 = rally at wFoodClusterX/EB54 pulled
; 5 toward x <= $1E, y $14-$28 (wRedLeaderTargetX/EE7C) with Red_Recruit((red workers + soldiers) / 8)
RedLeader_PickTarget:
        jsl     ::Bank02::Red_ReleaseRecruits
        lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_SURFACE
        bne     @default_target
        lda     #$0020
        jsl     ::Bank02::Rand
        adc     #$0040
        cmp     z:SIMDP(wYellowX)
        bcs     @default_target
        lda     #$000A
        jsl     ::Bank02::Rand
        cmp     a:ABS16(wBlackRecruitTally)
        bcs     @default_target
        lda     #$0002
        sta     a:ABS16(wRedLeaderMode)
        lda     a:ABS16(wBlackRecruitTally)
        jsl     ::Bank02::Red_Recruit
        rtl
@default_target:  lda     a:ABS16(wFoodClusterY)
        sta     a:ABS16(wRedLeaderTargetY)
        lda     a:ABS16(wFoodClusterX)
        sta     a:ABS16(wRedLeaderTargetX)
        cmp     #$001E
        beq     @check_y_low
        bcc     @check_y_low
        sec
        sbc     #$0005
        sta     a:ABS16(wRedLeaderTargetX)
        bra     @set_mode
@check_y_low:  lda     a:ABS16(wRedLeaderTargetY)
        cmp     #$0014
        bcs     @check_y_high
        clc
        adc     #$0005
        sta     a:ABS16(wRedLeaderTargetY)
        bra     @set_mode
@check_y_high:  cmp     #$0028
        beq     @set_mode
        bcc     @set_mode
        sec
        sbc     #$0005
        sta     a:ABS16(wRedLeaderTargetY)
@set_mode:  lda     a:ABS16(wRedWorkers)
        clc
        adc     a:ABS16(wRedSoldiers)
        lsr     a
        lsr     a
        lsr     a
        jsl     ::Bank02::Red_Recruit
        lda     #$0001
        sta     a:ABS16(wRedLeaderMode)
        rtl

; wNestCMoveToTargetArgLayer = layer, F4CF/F4D1 = x,y, F4D3/F4D5 = target x,y: picks the heading 0-7 whose neighbour is closest (DistSq) to the target and passes Nav_CanEnterCell, preferring free cells (Cell_IsOpen); A = heading or $FFFF
Nav_PickStepDir:
        lda     #$FFFF
        sta     a:ABS16(wNestStepTowardArgA)
        lda     a:ABS16(wNestCMoveToTargetArgX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wNestCMoveToTargetArgY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wNestCMoveToTargetArgTargetX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wNestCMoveToTargetArgTargetY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DistSq
        sta     a:ABS16(wNestStepTowardTemp5)
        cmp     #$0000
        bpl     @start_search
        jmp     @done

; ----------------------------------------------------------------------------
@start_search:  lda     #$FFFE
        sta     a:ABS16(wNestStepTowardTemp4)
        lda     #$0000
        sta     a:ABS16(wNestStepTowardTemp2)
@dir_loop:  lda     a:ABS16(wNestStepTowardTemp2)
        cmp     #$0008
        bne     @try_dir
        jmp     @fallback

; ----------------------------------------------------------------------------
@try_dir:  asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestCMoveToTargetArgX)
        sta     a:ABS16(wNestStepTowardTemp0)
        sta     a:ABS16(wNavCanEnterArgX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestCMoveToTargetArgY)
        sta     a:ABS16(wNestStepTowardTemp1)
        sta     a:ABS16(wNavCanEnterArgY)
        lda     a:ABS16(wNestCMoveToTargetArgLayer)
        sta     a:ABS16(wNavCanEnterArgLayer)
        sta     a:ABS16(wNavCanEnterArgTargetLayer)
        lda     a:ABS16(wNestCMoveToTargetArgTargetX)
        sta     a:ABS16(wNavCanEnterArgTargetX)
        lda     a:ABS16(wNestCMoveToTargetArgTargetY)
        sta     a:ABS16(wNavCanEnterArgTargetY)
        stz     a:ABS16(wNavCanEnterArgCanDig)
        jsl     Nav_CanEnterCell
        cmp     #$0000
        beq     @next_dir
        lda     a:ABS16(wNestStepTowardTemp0)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wNestStepTowardTemp1)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wNestCMoveToTargetArgTargetX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wNestCMoveToTargetArgTargetY)
        sta     a:ABS16(wDirToY)
        jsl     ::Bank02::DistSq
        sta     a:ABS16(wNestStepTowardTemp3)
        cmp     a:ABS16(wNestStepTowardTemp5)
        bcs     @next_dir
        lda     a:ABS16(wNestCMoveToTargetArgLayer)
        ldx     a:ABS16(wNestStepTowardTemp0)
        ldy     a:ABS16(wNestStepTowardTemp1)
        jsl     Cell_GetOccupant
        cmp     #$0000
        beq     @check_free
        bpl     @blocked_dir
@check_free:  lda     a:ABS16(wNestCMoveToTargetArgLayer)
        ldx     a:ABS16(wNestStepTowardTemp0)
        ldy     a:ABS16(wNestStepTowardTemp1)
        jsl     Cell_IsOpen
        cmp     #$0000
        beq     @blocked_dir
        lda     a:ABS16(wNestStepTowardTemp2)
        sta     a:ABS16(wNestStepTowardArgA)
        bra     @update_best
@blocked_dir:  lda     a:ABS16(wNestStepTowardTemp2)
        sta     a:ABS16(wNestStepTowardTemp4)
@update_best:  lda     a:ABS16(wNestStepTowardTemp3)
        sta     a:ABS16(wNestStepTowardTemp5)
@next_dir:  inc     a:ABS16(wNestStepTowardTemp2)
        jmp     @dir_loop

; ----------------------------------------------------------------------------
@fallback:  lda     a:ABS16(wNestStepTowardArgA)
        bpl     @done
        lda     a:ABS16(wNestStepTowardTemp4)
        sta     a:ABS16(wNestStepTowardArgA)
@done:  lda     a:ABS16(wNestStepTowardArgA)
        rtl
