; engine/sim/nest_red.asm -- red nest creature loop and handlers

; Sweeps the red nest table from wRedNestCount-1 down to 0 (wSweepIndex), calling NestC_Creature.
NestC_RunAll:
        lda     a:ABS16(wRedNestCount)
        sta     a:ABS16(wSweepIndex)
NestC_RunAll_Loop:  lda     a:ABS16(wSweepIndex)
        beq     NestC_RunAll_Done
        dec     a:ABS16(wSweepIndex)
        ldx     a:ABS16(wSweepIndex)
        ; Y = nest y, A = flags, X = nest x; empty slots (flags 0) skipped
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestY),x
        rep     #$20
        .a16
        tay
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        beq     NestC_RunAll_NextCreature
        pha
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestX),x
        rep     #$20
        .a16
        tax
        pla
        jsl     NestC_Creature
NestC_RunAll_NextCreature:  bra     NestC_RunAll_Loop
NestC_RunAll_Done:  rtl
; One red-nest creature: same as NestB_Creature on the wRedNest* table, dispatching via NestC_StateTable.
NestC_Creature:
        sta     a:ABS16(wNestCreatureFlags)
        stx     a:ABS16(wNestCreatureX)
        sty     a:ABS16(wNestCreatureY)
        jsl     MapIndex64
        stx     a:ABS16(wNestCreatureCellIndex)
        lda     a:ABS16(wNestCreatureFlags)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wNestCreatureKind)
        ; bit 7 of flags = red colony
        lda     a:ABS16(wNestCreatureFlags)
        and     #$0080
        sta     a:ABS16(wNestCreatureIsRed)
        beq     NestC_Creature_BlackCreature
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestState),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestCreatureState)
        asl     a
        tax
        inc     a:ABS16(wSurfaceStateCountRed),x
        ; state >= 18 is invalid -> fatal error $1B00
        lda     a:ABS16(wNestCreatureState)
        cmp     #$0012
        bcc     NestC_Creature_Dispatch
        jmp     NestC_DoWander_BadState

NestC_Creature_Dispatch:  asl     a
        tax
        jmp     (NestC_StateTable,x)
        ; black ant in the red nest: counted in the red state counts too
NestC_Creature_BlackCreature:  ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestState),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestCreatureState)
        asl     a
        tax
        inc     a:ABS16(wSurfaceStateCountRed),x
        ; a black egg (flags < 8) here just vanishes
        lda     a:ABS16(wNestCreatureFlags)
        cmp     #$0008
        bcs     NestC_Creature_NotEgg
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        stz     a:ABS16(wRedNestFlags),x
        lda     a:ABS16(wRedNestY),x
        rep     #$20
        .a16
        tay
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestX),x
        rep     #$20
        .a16
        tax
        jsl     MapIndex64
        sep     #$20
        .a8
        stz     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        rtl
        ; flags > $6F: a fight cloud owned by the black side
NestC_Creature_NotEgg:  lda     a:ABS16(wNestCreatureFlags)
        cmp     #$006F
        beq     NestC_Creature_NotIntruder
        bcc     NestC_Creature_NotIntruder
        ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        jsl     NestC_Intruder
        rtl
        ; occupant $81-$E7 (a red ant) on its cell is a target
NestC_Creature_NotIntruder:  ldx     a:ABS16(wNestCreatureCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestCreatureAheadOccupant)
        cmp     #$0080
        bne     NestC_Creature_CellNotRed
        jmp     NestC_Creature_NoTarget

NestC_Creature_CellNotRed:  bcs     NestC_Creature_RedAhead
        jmp     NestC_Creature_NoTarget

NestC_Creature_RedAhead:  cmp     #$00E8
        bcc     NestC_Creature_FindTarget
        jmp     NestC_Creature_NoTarget

NestC_Creature_FindTarget:  ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        lda     a:ABS16(wNestCreatureAheadOccupant)
        jsl     NestC_FindCreatureAt
        sta     a:ABS16(wNestCreatureTargetSlot)
        bpl     NestC_Creature_TargetFound
        jmp     NestC_Creature_NoTarget

        ; occupant > $DF (queen head kinds): remove it from the table first
NestC_Creature_TargetFound:  lda     a:ABS16(wNestCreatureAheadOccupant)
        cmp     #$00DF
        beq     NestC_Creature_GrabOrFight
        bcc     NestC_Creature_GrabOrFight
        lda     a:ABS16(wNestCreatureTargetSlot)
        jsl     NestC_Remove
        ; a red egg (< $88): grab it and become a food carrier (not counted)
NestC_Creature_GrabOrFight:  lda     a:ABS16(wNestCreatureAheadOccupant)
        cmp     #$0088
        bcs     NestC_Creature_FightTarget
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     #NEST_ST_CARRY
        sta     a:ABS16(wRedNestState),x
        lda     a:ABS16(wRedNestFlags),x
        ora     #$08
        sta     a:ABS16(wRedNestFlags),x
        ldx     a:ABS16(wNestCreatureCellIndex)
        sta     a:ABS16(wRedNestOccupancy),x
        ldx     a:ABS16(wNestCreatureTargetSlot)
        stz     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        rtl
        ; otherwise fight: the winner's flags go into our aux, we become a fight cloud
NestC_Creature_FightTarget:  ldx     a:ABS16(wNestCreatureTargetSlot)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestCreatureFlags)
        jsl     FightWinner
        sta     a:ABS16(wNestCreatureFightResult)
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        stz     a:ABS16(wRedNestFlags),x
        ldx     a:ABS16(wNestCreatureTargetSlot)
        lda     a:ABS16(wNestCreatureFightResult)
        sta     a:ABS16(wRedNestAux),x
        and     #$80
        clc
        adc     #$70
        sta     a:ABS16(wRedNestFlags),x
        lda     #NEST_ST_FIGHT
        sta     a:ABS16(wRedNestState),x
        lda     a:ABS16(wRedNestFlags),x
        ldx     a:ABS16(wNestCreatureCellIndex)
        sta     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        rtl
        ; no target: commanded (6) with the yellow ant in the red nest -> steal food;
        ; raider (7) steals food; others wander
NestC_Creature_NoTarget:  lda     a:ABS16(wNestCreatureState)
        cmp     #$0006
        bne     NestC_Creature_NotCommanded
        lda     z:SIMDP(wYellowLayer)
        cmp     #$0003
        bne     NestC_Creature_Wander6
        ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        lda     a:ABS16(wNestCreatureFlags)
        jsl     NestC_TakeStoredFood2
        bra     NestC_Creature_Done6
NestC_Creature_Wander6:  ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        lda     a:ABS16(wNestCreatureFlags)
        jsl     NestCSt7_Wander
NestC_Creature_Done6:  rtl
NestC_Creature_NotCommanded:  cmp     #$0007
        bne     NestC_Creature_Wander
        ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        lda     a:ABS16(wNestCreatureFlags)
        jsl     NestCSt7_TakeStoredFood
        rtl
NestC_Creature_Wander:  ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        lda     a:ABS16(wNestCreatureFlags)
        jsl     NestCSt7_Wander
        rtl
; Red-nest twin of NestB_DoWander.
NestC_DoWander:
        lda     a:ABS16(wNestCreatureX)
        sta     a:ABS16(wNestDoWanderArgX)
        lda     a:ABS16(wNestCreatureY)
        sta     a:ABS16(wNestDoWanderArgY)
        lda     a:ABS16(wNestCreatureFlags)
        sta     a:ABS16(wNestDoWanderArgFlags)
        lda     a:ABS16(wNestCreatureKind)
        sta     a:ABS16(wNestDoWanderArgCaste)
        jsl     NestCSt0_Wander
        rtl
NestC_DoWander_BadState:  lda     a:ABS16(wNestCreatureState)
        sep     #$20
        .a8
        ldx     #$1B1D
        jsl     JmpFatalError
        rep     #$20
        .a16
        rtl
; Red-nest twin of NestB_DoNurse.
NestC_DoNurse:
        lda     a:ABS16(wNestCreatureX)
        sta     a:ABS16(wNestDoNurseArgX)
        lda     a:ABS16(wNestCreatureY)
        sta     a:ABS16(wNestDoNurseArgY)
        lda     a:ABS16(wNestCreatureFlags)
        sta     a:ABS16(wNestDoNurseArgFlags)
        lda     a:ABS16(wNestCreatureKind)
        sta     a:ABS16(wNestDoNurseArgKind)
        jsl     NestCSt1_Nurse
        rtl
; Red-nest twin of NestB_DoStoreFood.
NestC_DoStoreFood:
        ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        lda     a:ABS16(wNestCreatureFlags)
        jsl     NestCSt3_StoreFood
        rtl
; Red-nest twin of NestB_DoDig.
NestC_DoDig:
        lda     a:ABS16(wNestCreatureX)
        sta     a:ABS16(wNestDoDigArgX)
        lda     a:ABS16(wNestCreatureY)
        sta     a:ABS16(wNestDoDigArgY)
        lda     a:ABS16(wNestCreatureFlags)
        sta     a:ABS16(wNestDoDigArgFlags)
        lda     a:ABS16(wNestCreatureKind)
        sta     a:ABS16(wNestDoDigArgCaste)
        jsl     NestCSt4_Dig
        rtl
; Red-nest twin of NestB_DoDefault.
NestC_DoDefault:
        ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        lda     a:ABS16(wNestCreatureFlags)
        jsl     NestCSt_Default
        rtl
; Red-nest twin of NestB_DoEgg.
NestC_DoEgg:
        ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        jsl     NestCSt8_Egg
        rtl
; Red-nest twin of NestB_DoQueen.
NestC_DoQueen:
        lda     a:ABS16(wNestCreatureX)
        sta     a:ABS16(wNestDoQueenArgX)
        lda     a:ABS16(wNestCreatureY)
        sta     a:ABS16(wNestDoQueenArgY)
        lda     a:ABS16(wNestCreatureKind)
        sta     a:ABS16(wNestDoQueenArgKind)
        lda     a:ABS16(wNestCreatureFlags)
        sta     a:ABS16(wNestDoQueenArgFlags)
        jsl     NestCSt9_Queen
        rtl
; Red-nest twin of NestB_DoFight.
NestC_DoFight:
        ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        jsl     NestC_Intruder
        rtl
; Red-nest twin of NestB_DoRest.
NestC_DoRest:
        ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        lda     a:ABS16(wNestCreatureFlags)
        jsl     NestCSt13_Rest
        rtl
; Red-nest twin of NestB_DoBreeder.
NestC_DoBreeder:
        lda     a:ABS16(wNestCreatureX)
        sta     a:ABS16(wNestDoWanderArgX)
        lda     a:ABS16(wNestCreatureY)
        sta     a:ABS16(wNestDoWanderArgY)
        lda     a:ABS16(wNestCreatureFlags)
        sta     a:ABS16(wNestDoWanderArgFlags)
        lda     a:ABS16(wNestCreatureKind)
        sta     a:ABS16(wNestDoWanderArgCaste)
        jsl     NestCSt0_Wander
        ; breeder (14): once the red breeding season passes 100 -> state 15 (fly out)
        lda     a:ABS16(wBreedSeasonRed)
        cmp     #$0064
        beq     NestC_DoBreeder_Done
        bcc     NestC_DoBreeder_Done
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     #$0F
        sta     a:ABS16(wRedNestState),x
        rep     #$20
NestC_DoBreeder_Done:  .a16
        rtl
; Red-nest twin of NestB_DoDrowning.
NestC_DoDrowning:
        ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        lda     a:ABS16(wNestCreatureFlags)
        jsl     NestCSt17_Drowning
        rtl
; 18 red-nest state handlers (same layout as NestB_StateTable; 6/7 use the default). The red-nest
; handler bodies follow (wRedNest*, wStatRedDrowned, wRedNestFood, wRedColonyEnergy).
NestC_StateTable:
        .addr   NestC_DoWander           ; 0
        .addr   NestC_DoNurse            ; 1
        .addr   NestC_DoDefault          ; 2
        .addr   NestC_DoStoreFood        ; 3
        .addr   NestC_DoDig              ; 4
        .addr   NestC_DoDefault          ; 5
        .addr   NestC_DoDefault          ; 6
        .addr   NestC_DoDefault          ; 7
        .addr   NestC_DoEgg              ; 8
        .addr   NestC_DoQueen            ; 9
        .addr   NestC_DoFight            ; 10
        .addr   NestC_DoDefault          ; 11
        .addr   NestC_DoDefault          ; 12
        .addr   NestC_DoRest             ; 13
        .addr   NestC_DoBreeder          ; 14
        .addr   NestC_DoDefault          ; 15
        .addr   NestC_DoDefault          ; 16
        .addr   NestC_DoDrowning         ; 17
; Red-nest twin of NestSt7_TakeStoredFood.
NestCSt7_TakeStoredFood:
        ; only acts on a food-store tile ($10-$13)
        sta     a:ABS16(wNestSt7TakeStoredFoodArgA)
        stx     a:ABS16(wNestSt7TakeStoredFoodArgX)
        sty     a:ABS16(wNestSt7TakeStoredFoodArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestSt7TakeStoredFoodCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0010
        bcc     NestCSt7_TakeStoredFood_NotStore
        cmp     #$0013
        beq     NestCSt7_TakeStoredFood_AtStore
        bcs     NestCSt7_TakeStoredFood_NotStore
        ; take one unit, become a carrier (state 3, kind+1)
NestCSt7_TakeStoredFood_AtStore:  ldx     a:ABS16(wNestSt7TakeStoredFoodArgX)
        ldy     a:ABS16(wNestSt7TakeStoredFoodArgY)
        jsl     NestC_TakeFood
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     #NEST_ST_CARRY
        sta     a:ABS16(wRedNestState),x
        lda     a:ABS16(wRedNestFlags),x
        ora     #$08
        sta     a:ABS16(wRedNestFlags),x
        ldx     a:ABS16(wNestSt7TakeStoredFoodCellIndex)
        sta     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        rtl
        ; not on food: turn up to +-1 from the heading and try a step
NestCSt7_TakeStoredFood_NotStore:  lda     a:ABS16(wNestSt7TakeStoredFoodArgA)
        and     #$0007
        sta     a:ABS16(wNestSt7TakeStoredFoodDir)
        lda     #$0003
        jsl     Rand
        adc     a:ABS16(wNestSt7TakeStoredFoodDir)
        clc
        adc     #$0006
        and     #$0007
        sta     a:ABS16(wNestSt7TakeStoredFoodDir)
        ldx     a:ABS16(wNestSt7TakeStoredFoodArgX)
        ldy     a:ABS16(wNestSt7TakeStoredFoodArgY)
        lda     a:ABS16(wNestSt7TakeStoredFoodDir)
        jsl     NestC_TryStep
        cmp     #$0000
        bne     NestCSt7_TakeStoredFood_Done
        ; blocked: follow the exit gradient down (random if none)
        ldx     a:ABS16(wNestSt7TakeStoredFoodArgX)
        ldy     a:ABS16(wNestSt7TakeStoredFoodArgY)
        lda     a:ABS16(wNestSt7TakeStoredFoodArgA)
        and     #$0007
        jsl     NestC_FollowGradient
        sta     a:ABS16(wNestSt7TakeStoredFoodDir)
        cmp     #$0000
        bpl     NestCSt7_TakeStoredFood_HaveDir
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        sta     a:ABS16(wNestSt7TakeStoredFoodDir)
NestCSt7_TakeStoredFood_HaveDir:  ldx     a:ABS16(wNestSt7TakeStoredFoodArgX)
        ldy     a:ABS16(wNestSt7TakeStoredFoodArgY)
        lda     a:ABS16(wNestSt7TakeStoredFoodDir)
        jsl     NestC_TryStep
        cmp     #$0000
        bne     NestCSt7_TakeStoredFood_Done
        ; still stuck: become state 1 and re-mark its own cell
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     #NEST_ST_NURSE
        sta     a:ABS16(wRedNestState),x
        lda     a:ABS16(wRedNestFlags),x
        ldx     a:ABS16(wNestSt7TakeStoredFoodCellIndex)
        sta     a:ABS16(wRedNestOccupancy),x
        rep     #$20
NestCSt7_TakeStoredFood_Done:  .a16
        rtl
; NestCSt7_TakeStoredFood without the not-at-store wandering: on a store tile takes food and becomes a
; carrier, else does nothing (NestC_Creature, state 6 with the yellow ant in the red nest).
NestC_TakeStoredFood2:
        sta     a:ABS16(wNestCTakeStoredFood2ArgA)
        stx     a:ABS16(wNestCTakeStoredFood2ArgX)
        sty     a:ABS16(wNestCTakeStoredFood2ArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestCTakeStoredFood2Temp1)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0010
        bcc     NestC_TakeStoredFood2_NotStore
        cmp     #$0013
        beq     NestC_TakeStoredFood2_AtStore
        bcs     NestC_TakeStoredFood2_NotStore
NestC_TakeStoredFood2_AtStore:  ldx     a:ABS16(wNestCTakeStoredFood2ArgX)
        ldy     a:ABS16(wNestCTakeStoredFood2ArgY)
        jsl     NestC_TakeFood
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     #NEST_ST_CARRY
        sta     a:ABS16(wRedNestState),x
        lda     a:ABS16(wRedNestFlags),x
        ora     #$08
        sta     a:ABS16(wRedNestFlags),x
        ldx     a:ABS16(wNestCTakeStoredFood2Temp1)
        sta     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        rtl
NestC_TakeStoredFood2_NotStore:  lda     a:ABS16(wNestCTakeStoredFood2ArgX)
        and     #$0007
        sta     a:ABS16(wNestCTakeStoredFood2Temp0)
        lda     #$0003
        jsl     Rand
        adc     a:ABS16(wNestCTakeStoredFood2Temp0)
        clc
        adc     #$0006
        and     #$0007
        sta     a:ABS16(wNestCTakeStoredFood2Temp0)
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        and     #$F8
        ora     a:ABS16(wNestCTakeStoredFood2Temp0)
        sta     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestCTakeStoredFood2ArgX)
        ldy     a:ABS16(wNestCTakeStoredFood2ArgY)
        lda     a:ABS16(wNestCTakeStoredFood2Temp0)
        jsl     NestC_TryStep
        cmp     #$0000
        bne     NestC_TakeStoredFood2_Done
        ldx     a:ABS16(wNestCTakeStoredFood2ArgX)
        ldy     a:ABS16(wNestCTakeStoredFood2ArgY)
        lda     a:ABS16(wNestCTakeStoredFood2ArgA)
        and     #$0007
        jsl     NestC_FollowGradient
        sta     a:ABS16(wNestCTakeStoredFood2Temp0)
        cmp     #$0000
        bpl     NestC_TakeStoredFood2_HaveDir
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        sta     a:ABS16(wNestCTakeStoredFood2Temp0)
NestC_TakeStoredFood2_HaveDir:  ldx     a:ABS16(wNestCTakeStoredFood2ArgX)
        ldy     a:ABS16(wNestCTakeStoredFood2ArgY)
        lda     a:ABS16(wNestCTakeStoredFood2Temp0)
        jsl     NestC_TryStep
        cmp     #$0000
        bne     NestC_TakeStoredFood2_Done
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        ldx     a:ABS16(wNestCTakeStoredFood2Temp1)
        sta     a:ABS16(wRedNestOccupancy),x
        rep     #$20
NestC_TakeStoredFood2_Done:  .a16
        rtl
; Red-nest twin of NestSt7_Wander.
NestCSt7_Wander:
        sta     a:ABS16(wNestSt7WanderArgA)
        stx     a:ABS16(wNestSt7WanderArgX)
        sty     a:ABS16(wNestSt7WanderArgY)
        ; climb the exit gradient (A=8: no back heading to skip); random if none
        lda     #$0008
        jsl     NestC_FindDir
        sta     a:ABS16(wNestSt7WanderDir)
        cmp     #$0000
        bne     NestCSt7_Wander_HaveDir
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        bra     NestCSt7_Wander_SetDir
NestCSt7_Wander_HaveDir:  dec     a
NestCSt7_Wander_SetDir:  sta     a:ABS16(wNestSt7WanderDir)
        ldx     a:ABS16(wNestSt7WanderArgX)
        ldy     a:ABS16(wNestSt7WanderArgY)
        lda     a:ABS16(wNestSt7WanderDir)
        jsl     NestC_TryStep
        cmp     #$0000
        bne     NestCSt7_Wander_Done
        ldx     a:ABS16(wNestSt7WanderArgX)
        ldy     a:ABS16(wNestSt7WanderArgY)
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        jsl     NestC_TryStep
        cmp     #$0000
        bne     NestCSt7_Wander_Done
        ldx     a:ABS16(wNestSt7WanderArgX)
        ldy     a:ABS16(wNestSt7WanderArgY)
        jsl     MapIndex64
        txy
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        tyx
        sta     a:ABS16(wRedNestOccupancy),x
        rep     #$20
NestCSt7_Wander_Done:  .a16
        rtl
; Red-nest twin of NestSt13_Rest.
NestCSt13_Rest:
        sta     a:ABS16(wNestSt13RestArgA)
        stx     a:ABS16(wNestSt13RestArgX)
        sty     a:ABS16(wNestSt13RestArgY)
        lda     a:ABS16(wNestSt13RestArgA)
        jsl     NestC_CheckBlocked
        cmp     #$0000
        beq     NestCSt13_Rest_NotBlocked
        rtl
NestCSt13_Rest_NotBlocked:  ldx     a:ABS16(wNestSt13RestArgX)
        ldy     a:ABS16(wNestSt13RestArgY)
        jsl     MapIndex64
        txy
        sep     #$20
        .a8
        ldx     a:ABS16(wSweepIndex)
        lda     a:ABS16(wRedNestFlags),x
        tyx
        sta     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        ; every 16 frames: pick a new state for its kind
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$000F
        bne     NestCSt13_Rest_Done
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestSt13RestFlags)
        tax
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wNestSt13RestKind)
        jsl     PickNextState
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestState),x
        rep     #$20
        .a16
        bra     NestCSt13_Rest_Done
NestCSt13_Rest_Done:  rtl
; Red-nest twin of NestSt17_Drowning.
NestCSt17_Drowning:
        ; dry tile (< $14): out of the water, pick a new state
        sta     a:ABS16(wNestSt17DrowningArgA)
        stx     a:ABS16(wNestSt17DrowningArgX)
        sty     a:ABS16(wNestSt17DrowningArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestSt17DrowningCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0014
        bcs     NestCSt17_Drowning_Flooded
        lda     a:ABS16(wNestSt17DrowningArgA)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        jsl     PickNextState_Red
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestState),x
        rep     #$20
        .a16
        rtl
        ; flooded: heading jitters by -1..+1
NestCSt17_Drowning_Flooded:  lda     a:ABS16(wNestSt17DrowningArgA)
        dec     a
        sta     a:ABS16(wNestSt17DrowningDir)
        lda     #$0003
        jsl     Rand
        adc     a:ABS16(wNestSt17DrowningDir)
        and     #$0007
        sta     a:ABS16(wNestSt17DrowningDir)
        lda     a:ABS16(wNestSt17DrowningArgA)
        and     #$00F8
        ora     a:ABS16(wNestSt17DrowningDir)
        sta     a:ABS16(wNestSt17DrowningArgA)
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestFlags),x
        ldx     a:ABS16(wNestSt17DrowningCellIndex)
        sta     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        ; 1 in 100: it drowns; count by colony
        lda     #$0064
        jsl     Rand
        bne     NestCSt17_Drowning_Done
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        stz     a:ABS16(wRedNestOccupancy),x
        ldx     a:ABS16(wNestSt17DrowningCellIndex)
        stz     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        lda     a:ABS16(wNestSt17DrowningArgA)
        and     #$0080
        beq     NestCSt17_Drowning_CountBlack
        inc     a:ABS16(wStatRedDrowned)
        lda     a:ABS16(wStatRedDrowned)
        bne     NestCSt17_Drowning_Done
        inc     a:ABS16(wStatRedDrowned+2)
        bra     NestCSt17_Drowning_Done
NestCSt17_Drowning_CountBlack:  inc     a:ABS16(wStatRedDrowned)     ; black creature, but counted as red
        lda     a:ABS16(wStatRedDrowned)
        bne     NestCSt17_Drowning_Done
        inc     a:ABS16(wStatRedDrowned+2)
NestCSt17_Drowning_Done:  rtl
; Red-nest twin of NestSt0_Wander.
NestCSt0_Wander:
        ; every 32 frames: pick a new state for its kind
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$001F
        bne     NestCSt0_Wander_NoRepick
        lda     a:ABS16(wNestDoWanderArgCaste)
        jsl     PickNextState_Red
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestState),x
        rep     #$20
NestCSt0_Wander_NoRepick:  .a16
        ldx     a:ABS16(wNestDoWanderArgX)
        ldy     a:ABS16(wNestDoWanderArgY)
        lda     a:ABS16(wNestDoWanderArgFlags)
        jsl     NestC_CheckBlocked
        cmp     #$0000
        beq     NestCSt0_Wander_NotBlocked
        rtl
NestCSt0_Wander_NotBlocked:  lda     a:ABS16(wNestDoWanderArgFlags)
        and     #$0007
        ldx     a:ABS16(wNestDoWanderArgX)
        ldy     a:ABS16(wNestDoWanderArgY)
        jsl     NestC_TryStep
        cmp     #$0000
        bne     NestCSt0_Wander_Done
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        ldx     a:ABS16(wNestDoWanderArgX)
        ldy     a:ABS16(wNestDoWanderArgY)
        jsl     NestC_TryStep
NestCSt0_Wander_Done:  rtl
; Red-nest twin of NestB_Intruder.
NestC_Intruder:
        ; spin the cloud: random heading in the low 3 bits
        stx     a:ABS16(wNestIntruderArgX)
        sty     a:ABS16(wNestIntruderArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestIntruderMapIdx)
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        and     #$F8
        sta     a:ABS16(wRedNestFlags),x
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$07
        clc
        adc     a:ABS16(wRedNestFlags),x
        sta     a:ABS16(wRedNestFlags),x
        ldx     a:ABS16(wNestIntruderMapIdx)
        sta     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        ; every 16 frames the cloud resolves
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$000F
        cmp     #$0000
        bne     NestC_Intruder_Done
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestAux),x
        ldx     a:ABS16(wNestIntruderMapIdx)
        sta     a:ABS16(wRedNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        sta     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        ; a queen head (kind 12) winner also respawns its tail (bug: reads stale args)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        cmp     #$000C
        bne     NestC_Intruder_NotQueenKind
        lda     a:ABS16(wSweepIndex)
        jsl     NestC_SpawnOffspring
        ; black winner -> raider (state 7)
NestC_Intruder_NotQueenKind:  ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        and     #$0080
        bne     NestC_Intruder_Red
        sep     #$20
        .a8
        lda     #$07
        sta     a:ABS16(wRedNestState),x
        rep     #$20
        .a16
        bra     NestC_Intruder_StateSet
        ; red winner: state from NestC_IntruderStateByKind
NestC_Intruder_Red:  ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wNestIntruderKind)
        tax
        sep     #$20
        .a8
        lda     f:NestC_IntruderStateByKind,x
        ldx     a:ABS16(wSweepIndex)
        sta     a:ABS16(wRedNestState),x
        rep     #$20
NestC_Intruder_StateSet:  .a16
        bra     NestC_Intruder_Done
NestC_Intruder_Done:  rtl
; Red nest state given to an intruder, indexed by its kind (CRF bits 3-6).
NestC_IntruderStateByKind:
        .byte   $01, $01, $01, $03, $00, $05, $02, $03
        .byte   $00, $05, $00, $00, $09, $09, $0A, $00
; Red-nest twin of Nest_CheckBlocked.
NestC_CheckBlocked:
        sta     a:ABS16(wNestCheckBlockedArgA)
        stx     a:ABS16(wNestCheckBlockedArgX)
        sty     a:ABS16(wNestCheckBlockedArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestCheckBlockedCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestCheckBlockedOccupant)
        ; a black ant ($08-$67) there: fight it
        cmp     #$0007
        beq     NestC_CheckBlocked_NoCreature
        bcc     NestC_CheckBlocked_NoCreature
        cmp     #$0068
        bcs     NestC_CheckBlocked_NoCreature
        ldx     a:ABS16(wNestCheckBlockedArgX)
        ldy     a:ABS16(wNestCheckBlockedArgY)
        lda     a:ABS16(wNestCheckBlockedOccupant)
        jsl     NestC_FindCreatureAt
        sta     a:ABS16(wNestCheckBlockedTargetSlot)
        cmp     #$0000
        bmi     NestC_CheckBlocked_NotBlocked
        ; resolve: the target slot becomes a fight cloud holding the winner
        ldx     a:ABS16(wNestCheckBlockedArgA)
        lda     a:ABS16(wNestCheckBlockedOccupant)
        jsl     FightWinner
        sta     a:ABS16(wNestCheckBlockedWinner)
        ldx     a:ABS16(wNestCheckBlockedTargetSlot)
        lda     a:ABS16(wNestCheckBlockedWinner)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestAux),x
        and     #$80
        clc
        adc     #$70
        sta     a:ABS16(wRedNestFlags),x
        lda     #NEST_ST_FIGHT
        sta     a:ABS16(wRedNestState),x
        lda     a:ABS16(wRedNestFlags),x
        ldx     a:ABS16(wNestCheckBlockedCellIndex)
        sta     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        lda     #$0001
        rtl
        ; no black ant: a yellow ant there while the player is black -> fight it
NestC_CheckBlocked_NoCreature:  jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        beq     NestC_CheckBlocked_NotBlocked
        lda     z:SIMDP(wYellowColony)
        bne     NestC_CheckBlocked_NotBlocked
        ldx     a:ABS16(wSweepIndex)
        lda     #$0003
        jsl     ::Bank03::FightYellowAnt
        lda     #$0001
        rtl
NestC_CheckBlocked_NotBlocked:  lda     #$0000
        rtl
; Red-nest twin of NestB_DepositFood.
NestC_DepositFood:
        ; $01,s = result (0 = not stored)
        pha
        lda     #$0000
        sta     $01,s
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        ; not a store yet (< $10): start a pile at $10
        lda     a:ABS16(wRedNestTerrain),x
        cmp     #$10
        bcs     NestC_DepositFood_NotStore
        lda     #$10
        sta     a:ABS16(wRedNestTerrain),x
        lda     #$01
        sta     $01,s
        bra     NestC_DepositFood_CheckCarrying
        ; a pile below $13: grow it
NestC_DepositFood_NotStore:  cmp     #$13
        bcs     NestC_DepositFood_CheckCarrying
        inc     a:ABS16(wRedNestTerrain),x
        lda     #$01
        sta     $01,s
        ; count the food and clear the carry bit (kind 3 -> 2)
NestC_DepositFood_CheckCarrying:  rep     #$20
        .a16
        inc     a:ABS16(wRedNestFood)
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        and     #$08
        beq     NestC_DepositFood_Done
        lda     a:ABS16(wRedNestFlags),x
        sec
        sbc     #$08
        sta     a:ABS16(wRedNestFlags),x
NestC_DepositFood_Done:  lda     $01,s
        rep     #$20
        .a16
        ply
        rtl
; Red-nest twin of NestSt8_Egg.
NestCSt8_Egg:
        stx     a:ABS16(wNestSt8EggArgX)
        sty     a:ABS16(wNestSt8EggArgY)
        ; age step: every 32 ticks while the colony is tiny, else every 128
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestSt8EggFlags)
        lda     a:ABS16(wRedPopulation)
        cmp     #$0002
        beq     NestCSt8_Egg_FewAnts
        bcs     NestCSt8_Egg_ManyAnts
NestCSt8_Egg_FewAnts:  lda     #$001F
        bra     NestCSt8_Egg_HaveRate
NestCSt8_Egg_ManyAnts:  lda     #$007F
NestCSt8_Egg_HaveRate:  sta     a:ABS16(wNestSt8EggRateMask)
        ; default: no caste (stays an egg)
        lda     #$FFFF
        sta     a:ABS16(wNestSt8EggCaste)
        lda     a:ABS16(wSimTick)
        and     a:ABS16(wNestSt8EggRateMask)
        bne     NestCSt8_Egg_Done
        ; age++; hatch at 8
        inc     a:ABS16(wNestSt8EggFlags)
        lda     a:ABS16(wNestSt8EggFlags)
        and     #$000F
        cmp     #$0008
        bne     NestCSt8_Egg_Done
        ; hatch: kind = RedEggKindByRow[wRedBehaviorRow][Rand 0-7] (Scenario table in mode 1)
        lda     a:ABS16(wRedBehaviorRow)
        and     #$0007
        asl     a
        asl     a
        asl     a
        sta     a:ABS16(wNestSt8EggRoll)
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        clc
        adc     a:ABS16(wNestSt8EggRoll)
        asl     a
        tax
        lda     z:SIMDP(wGameMode)
        cmp     #$0001
        beq     NestCSt8_Egg_Scenario
        lda     f:RedEggKindByRow,x
        bra     NestCSt8_Egg_HaveKind
NestCSt8_Egg_Scenario:  lda     f:RedEggKindByRowScenario,x
        ; flags = kind*8 + $82 (red, heading 2), state from PickNextState_Red
NestCSt8_Egg_HaveKind:  sta     a:ABS16(wNestSt8EggCaste)
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0082
        sta     a:ABS16(wNestSt8EggFlags)
        lda     a:ABS16(wNestSt8EggCaste)
        jsl     PickNextState_Red
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestState),x
        rep     #$20
NestCSt8_Egg_Done:  .a16
        ldx     a:ABS16(wNestSt8EggArgX)
        ldy     a:ABS16(wNestSt8EggArgY)
        jsl     MapIndex64
        lda     a:ABS16(wNestSt8EggFlags)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        lda     a:ABS16(wNestSt8EggFlags)
        sta     a:ABS16(wRedNestFlags),x
        stz     a:ABS16(wRedNestAux),x
        rep     #$20
        .a16
        rtl
; Kind of a hatching red egg, [wRedBehaviorRow 0-5][random 0-7] (words); Scenario uses RedEggKindByRowScenario.
RedEggKindByRow:
        .word   $0002, $0002, $0002, $0002, $0002, $0006, $0006, $0006
        .word   $0004, $0004, $0008, $0008, $0002, $0002, $0002, $0006
        .word   $0004, $0008, $0002, $0002, $0002, $0002, $0006, $0006
        .word   $0002, $0002, $0002, $0002, $0002, $0006, $0006, $0006
        .word   $0002, $0002, $0002, $0002, $0002, $0002, $0006, $0006
        .word   $0002, $0002, $0002, $0002, $0002, $0002, $0002, $0006
; Scenario-mode twin of RedEggKindByRow (6 rows x 8 kinds).
RedEggKindByRowScenario:
        .word   $0002, $0002, $0002, $0002, $0002, $0006, $0006, $0006
        .word   $0002, $0002, $0002, $0002, $0002, $0002, $0002, $0006
        .word   $0002, $0002, $0002, $0002, $0002, $0002, $0006, $0006
        .word   $0002, $0002, $0002, $0002, $0002, $0006, $0006, $0006
        .word   $0002, $0002, $0002, $0002, $0002, $0002, $0006, $0006
        .word   $0002, $0002, $0002, $0002, $0002, $0002, $0002, $0006
; Red-nest twin of NestSt9_Queen.
NestCSt9_Queen:
        ; the queen's tail (kind 13) only follows the head
        ldx     a:ABS16(wNestDoQueenArgX)
        ldy     a:ABS16(wNestDoQueenArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestSt9QueenCellIndex)
        lda     a:ABS16(wNestDoQueenArgKind)
        cmp     #$000C
        beq     NestCSt9_Queen_QueenHead
        jmp     NestCSt9_Queen_NotHead

        ; head: acts once every 64 frames
NestCSt9_Queen_QueenHead:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$003F
        bne     NestCSt9_Queen_NoMove
        ; no colony energy: the queen dies
        lda     a:ABS16(wRedColonyEnergy)
        bne     NestCSt9_Queen_HaveEnergy
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        stz     a:ABS16(wRedNestFlags),x
        ldx     a:ABS16(wNestSt9QueenCellIndex)
        stz     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        rtl
NestCSt9_Queen_HaveEnergy:
        ldx     a:ABS16(wNestDoQueenArgX)
        ldy     a:ABS16(wNestDoQueenArgY)
        lda     a:ABS16(wNestDoQueenArgFlags)
        jsl     NestC_MoveToTarget
        cmp     #$0000
        beq     NestCSt9_Queen_NoMove
        rtl
NestCSt9_Queen_NoMove:
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestSt9QueenFlags)
        ldx     a:ABS16(wNestDoQueenArgX)
        ldy     a:ABS16(wNestDoQueenArgY)
        jsl     NestC_CheckBehind
        cmp     #$0000
        beq     NestCSt9_Queen_NotBehind
        ; tail lost: the head goes too (wRedQueenInNest = -1, not dec as in black)
        lda     #$0000
        sta     a:ABS16(wNestSt9QueenFlags)
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        stz     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        lda     #$FFFF
        sta     a:ABS16(wRedQueenInNest)
NestCSt9_Queen_NotBehind:
        ldx     a:ABS16(wNestSt9QueenCellIndex)
        lda     a:ABS16(wNestSt9QueenFlags)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        rtl
        ; tail (kind 13): re-mark the cell
NestCSt9_Queen_NotHead:
        lda     a:ABS16(wNestDoQueenArgKind)
        cmp     #$000D
        beq     NestCSt9_Queen_QueenTail
        jmp     NestCSt9_Queen_Done
NestCSt9_Queen_QueenTail:
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestSt9QueenFlags)
        ldx     a:ABS16(wNestSt9QueenCellIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        ; head gone: the tail vanishes as well
        lda     a:ABS16(wRedQueenInNest)
        beq     NestCSt9_Queen_MaybeLay
        ldx     a:ABS16(wNestDoQueenArgX)
        ldy     a:ABS16(wNestDoQueenArgY)
        lda     a:ABS16(wNestSt9QueenFlags)
        jsl     NestC_CheckAhead
        cmp     #$0000
        beq     NestCSt9_Queen_MaybeLay
        dec     a:ABS16(wRedQueenInNest)
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        stz     a:ABS16(wRedNestFlags),x
        ldx     a:ABS16(wNestSt9QueenCellIndex)
        stz     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        bra     NestCSt9_Queen_Done
        ; the lay cell is one step behind the tail
NestCSt9_Queen_MaybeLay:
        lda     a:ABS16(wNestDoQueenArgFlags)
        and     #$0007
        eor     #$0004
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestDoQueenArgX)
        sta     a:ABS16(wNestSt9QueenLayX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestDoQueenArgY)
        sta     a:ABS16(wNestSt9QueenLayY)
        tay
        ldx     a:ABS16(wNestSt9QueenLayX)
        jsl     InNestBounds
        cmp     #$0000
        beq     NestCSt9_Queen_Done
        lda     a:ABS16(wNestSt9QueenLayX)
        sta     a:ABS16(wRedQueenLayX)
        lda     a:ABS16(wNestSt9QueenLayY)
        sta     a:ABS16(wRedQueenLayY)
        ; every 16 ticks, Rand(128) < energy: lay an egg and pay for it
        lda     a:ABS16(wSimTick)
        and     #$000F
        bne     NestCSt9_Queen_Done
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$007F
        cmp     a:ABS16(wRedColonyEnergy)
        beq     NestCSt9_Queen_Done
        bcs     NestCSt9_Queen_Done
        ldx     a:ABS16(wNestSt9QueenLayX)
        ldy     a:ABS16(wNestSt9QueenLayY)
        lda     #$0081
        jsl     Queen_LayEggRed
        jsl     NestC_EnergyDrain
NestCSt9_Queen_Done:  rtl
; Red-nest twin of NestB_MoveToTarget.
NestC_MoveToTarget:
        ; set up Nest_StepToward on layer 3 (red nest), target = dug centroid
        sta     a:ABS16(wNestBMoveToTargetArgA)
        stx     a:ABS16(wNestBMoveToTargetArgX)
        stx     a:ABS16(wNestStepTowardArgX)
        sty     a:ABS16(wNestBMoveToTargetArgY)
        sty     a:ABS16(wNestStepTowardArgY)
        lda     #$0003
        sta     a:ABS16(wNestStepTowardArgLayer)
        lda     a:ABS16(wRedDugCentroidX)
        sta     a:ABS16(wNestStepTowardArgTargetX)
        lda     a:ABS16(wRedDugCentroidY)
        sta     a:ABS16(wNestStepTowardArgTargetY)
        jsl     Nest_StepToward
        sta     a:ABS16(wNestBMoveToTargetDir)
        cmp     #$0000
        bpl     NestC_MoveToTarget_Stepping
        ; -1: arrived; -2: random heading
        cmp     #$FFFF
        bne     NestC_MoveToTarget_HaveDir
        lda     #$0000
        rtl
NestC_MoveToTarget_HaveDir:
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        sta     a:ABS16(wNestBMoveToTargetDir)
NestC_MoveToTarget_Stepping:
        lda     a:ABS16(wNestBMoveToTargetArgY)
        cmp     #$0003
        bcs     NestC_MoveToTarget_TryStep
        lda     a:ABS16(wNestBMoveToTargetDir)
        cmp     #$0005
        beq     NestC_MoveToTarget_CheckClose
        bcs     NestC_MoveToTarget_Arrived
NestC_MoveToTarget_CheckClose:
        cmp     #$0003
        bcs     NestC_MoveToTarget_TryStep
NestC_MoveToTarget_Arrived:
        lda     #$0000
        rtl
NestC_MoveToTarget_TryStep:  ldx     a:ABS16(wNestBMoveToTargetArgX)
        ldy     a:ABS16(wNestBMoveToTargetArgY)
        lda     a:ABS16(wNestBMoveToTargetDir)
        jsl     NestC_TryStep
        cmp     #$0000
        bne     NestC_MoveToTarget_Moved
        jmp     NestC_MoveToTarget_Blocked

        ; moved: clear the cell behind it (where the tail was)
NestC_MoveToTarget_Moved:  lda     a:ABS16(wNestBMoveToTargetArgA)
        and     #$0007
        eor     #$0004
        asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestBMoveToTargetArgY)
        sta     a:ABS16(wNestBMoveToTargetBehindY)
        tay
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestBMoveToTargetArgX)
        sta     a:ABS16(wNestBMoveToTargetBehindX)
        tax
        jsl     MapIndex64
        sep     #$20
        .a8
        stz     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        ; find the tail (kind 13, $68+heading) there and pull it into the head's old cell
        ldx     a:ABS16(wNestBMoveToTargetBehindX)
        ldy     a:ABS16(wNestBMoveToTargetBehindY)
        lda     a:ABS16(wNestBMoveToTargetArgA)
        and     #$0007
        clc
        adc     #$00E8
        jsl     NestC_FindCreatureAt
        sta     a:ABS16(wNestBMoveToTargetTailSlot)
        cmp     #$0000
        bmi     NestC_MoveToTarget_Done
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        beq     NestC_MoveToTarget_Done
        sep     #$20
        .a8
        lda     a:ABS16(wNestBMoveToTargetArgX)
        sta     a:ABS16(wRedNestX),x
        lda     a:ABS16(wNestBMoveToTargetArgY)
        sta     a:ABS16(wRedNestY),x
        lda     a:ABS16(wNestBMoveToTargetDir)
        clc
        adc     #$E8
        sta     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestBMoveToTargetArgX)
        ldy     a:ABS16(wNestBMoveToTargetArgY)
        jsl     MapIndex64
        lda     a:ABS16(wNestBMoveToTargetDir)
        clc
        adc     #$00E8
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestOccupancy),x
        rep     #$20
NestC_MoveToTarget_Done:  .a16
        lda     #$0001
        rtl
NestC_MoveToTarget_Blocked:  lda     #$0000
        rtl
; Red-nest twin of NestB_SpawnOffspring (same argument mismatch).
NestC_SpawnOffspring:
        pha
        ; child flags = parent flags + 8 (next kind)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        sta     $01,s
        clc
        adc     #$0008
        sta     a:ABS16(wSpawnFlags)
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestX),x
        rep     #$20
        .a16
        sta     a:ABS16(wSpawnX)
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestY),x
        rep     #$20
        .a16
        sta     a:ABS16(wSpawnY)
        ; place it one step behind the parent, state 9 (queen), aux 0
        lda     $01,s
        and     #$0007
        eor     #$0004
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wSpawnX)
        sta     a:ABS16(wSpawnX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wSpawnY)
        sta     a:ABS16(wSpawnY)
        lda     #$0009
        sta     a:ABS16(wSpawnState)
        stz     a:ABS16(wSpawnAux)
        jsl     NestC_Add
        ply
        rtl
; Red-nest twin of NestB_Remove.
NestC_Remove:
        tax
        lda     #$0000
        sep     #$20
        .a8
        stz     a:ABS16(wRedNestFlags),x
        lda     a:ABS16(wRedNestY),x
        rep     #$20
        .a16
        tay
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestX),x
        rep     #$20
        .a16
        tax
        jsl     MapIndex64
        sep     #$20
        .a8
        stz     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        rtl
; Red-nest twin of NestB_CheckAhead.
NestC_CheckAhead:
        sta     a:ABS16(wQueenPartnerGoneArgA)
        stx     a:ABS16(wNestCheckAheadArgX)
        sty     a:ABS16(wNestCheckAheadArgY)
        and     #$0007
        asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestCheckAheadArgY)
        sta     a:ABS16(wNestCheckAheadY)
        tay
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestCheckAheadArgX)
        sta     a:ABS16(wNestCheckAheadX)
        tax
        ; the head's flags = tail flags - 8
        lda     a:ABS16(wQueenPartnerGoneArgA)
        sec
        sbc     #$0008
        sta     a:ABS16(wNestCheckAheadMarker)
        jsl     MapIndex64
        ; head's marker in that cell, or its slot nearby -> 0 (linked)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        cmp     a:ABS16(wNestCheckAheadMarker)
        bne     NestC_CheckAhead_CheckCreature
        lda     #$0000
        rtl
NestC_CheckAhead_CheckCreature:  ldx     a:ABS16(wNestCheckAheadX)
        ldy     a:ABS16(wNestCheckAheadY)
        lda     a:ABS16(wNestCheckAheadMarker)
        jsl     NestC_FindCreatureAt
        cmp     #$0000
        bmi     NestC_CheckAhead_Clear
        lda     #$0000
        rtl
NestC_CheckAhead_Clear:  lda     #$0001
        rtl
; Red-nest twin of NestB_CheckBehind.
NestC_CheckBehind:
        sta     a:ABS16(wNestCheckBehindArgA)
        stx     a:ABS16(wSteerCommandBlackArgX)
        sty     a:ABS16(wSteerCommandBlackArgY)
        and     #$0007
        eor     #$0004
        asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wSteerCommandBlackArgY)
        sta     a:ABS16(wNestCheckBehindY)
        tay
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wSteerCommandBlackArgX)
        sta     a:ABS16(wNestCheckBehindX)
        tax
        ; the tail's flags = head flags + 8
        lda     a:ABS16(wNestCheckBehindArgA)
        clc
        adc     #$0008
        sta     a:ABS16(wNestCheckBehindMarker)
        jsl     MapIndex64
        ; tail's marker there, or its slot -> 0 (linked)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        cmp     a:ABS16(wNestCheckBehindMarker)
        bne     NestC_CheckBehind_CheckCreature
        lda     #$0000
        rtl
NestC_CheckBehind_CheckCreature:
        ldx     a:ABS16(wNestCheckBehindX)
        ldy     a:ABS16(wNestCheckBehindY)
        lda     a:ABS16(wNestCheckBehindMarker)
        jsl     NestC_FindCreatureAt
        cmp     #$0000
        bmi     NestC_CheckBehind_Clear
        lda     #$0000
        rtl
NestC_CheckBehind_Clear:
        lda     #$0001
        rtl
; Red-nest twin of Nest_TryStep, without the yellow-ant JoinRecruits check.
NestC_TryStep:
        sta     a:ABS16(wNestTryStepArgA)
        stx     a:ABS16(wNestTryStepArgX)
        sty     a:ABS16(wNestTryStepArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestTryStepCellIndex)
        lda     a:ABS16(wNestTryStepArgA)
        asl     a
        tax
        ; off the map (x > 63 or < 0, y > 63) -> 0
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestTryStepArgX)
        sta     a:ABS16(wNestTryStepNextX)
        cmp     #$003F
        beq     NestC_TryStep_XInRange
        bcc     NestC_TryStep_XInRange
        lda     #$0000
        rtl
NestC_TryStep_XInRange:  cmp     #$0000
        bpl     NestC_TryStep_XValid
        lda     #$0000
        rtl
NestC_TryStep_XValid:  lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestTryStepArgY)
        sta     a:ABS16(wNestTryStepNextY)
        cmp     #$003F
        beq     NestC_TryStep_YInRange
        bcc     NestC_TryStep_YInRange
        lda     #$0000
        rtl
NestC_TryStep_YInRange:  cmp     #$0001
        bcs     NestC_TryStep_NotTopRow
        lda     a:ABS16(wNestTryStepArgX)
        jsl     NestC_ExitToSurface
        rtl
NestC_TryStep_NotTopRow:  ldx     a:ABS16(wNestTryStepNextX)
        ldy     a:ABS16(wNestTryStepNextY)
        jsl     MapIndex64
        stx     a:ABS16(wNestTryStepNextCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        cmp     #$001C
        bcc     NestC_TryStep_Open
        lda     #$0000
        rtl
NestC_TryStep_Open:  ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        and     #$F8
        ora     a:ABS16(wNestTryStepArgA)
        ldx     a:ABS16(wNestTryStepNextCellIndex)
        sta     a:ABS16(wRedNestOccupancy),x
        ldx     a:ABS16(wNestTryStepCellIndex)
        stz     a:ABS16(wRedNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        lda     a:ABS16(wNestTryStepNextX)
        sta     a:ABS16(wRedNestX),x
        lda     a:ABS16(wNestTryStepNextY)
        sta     a:ABS16(wRedNestY),x
        ldx     a:ABS16(wNestTryStepNextCellIndex)
        lda     a:ABS16(wRedNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        sta     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        lda     #$0001
        rtl
; Red-nest nurse (state 1), simpler than NestSt1_Nurse: kind 2 picks up an egg on its cell and turns
; kind 1; kind 1 carries it down the exit gradient and lays it back (Queen_LayEggRed) on a non-store
; tile, then repicks. No aux bookkeeping.
NestCSt1_Nurse:
        ldx     a:ABS16(wNestDoNurseArgX)
        ldy     a:ABS16(wNestDoNurseArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestSt1NurseCellIndex)
        lda     a:ABS16(wNestDoNurseArgFlags)
        and     #$0007
        sta     a:ABS16(wNestSt1NurseArgA)
        lda     a:ABS16(wNestDoNurseArgKind)
        cmp     #$0001
        beq     NestCSt1_Nurse_Kind1
        jmp     NestCSt1_Nurse_NotKind1

        ; kind 1 (carrying an egg): every 4 frames, off a food store, put it down here
NestCSt1_Nurse_Kind1:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0003
        bne     NestCSt1_Nurse_NoLayEgg
        ldx     a:ABS16(wNestSt1NurseCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0010
        bcs     NestCSt1_Nurse_NoLayEgg
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        clc
        adc     #$08
        sta     a:ABS16(wRedNestFlags),x
        ldx     a:ABS16(wNestSt1NurseCellIndex)
        sta     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestDoNurseArgX)
        ldy     a:ABS16(wNestDoNurseArgY)
        lda     #$0082
        jsl     Queen_LayEggRed
        lda     a:ABS16(wNestDoNurseArgKind)
        jsl     PickNextState_Red
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestState),x
        stz     a:ABS16(wRedNestAux),x
        rep     #$20
        .a16
        rtl
        ; else carry it down the exit gradient (random heading 1 frame in 4)
NestCSt1_Nurse_NoLayEgg:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0003
        beq     NestCSt1_Nurse_RandomHeading
        ldx     a:ABS16(wNestDoNurseArgX)
        ldy     a:ABS16(wNestDoNurseArgY)
        lda     a:ABS16(wNestDoNurseArgFlags)
        and     #$0007
        jsl     NestC_FollowGradient
        sta     a:ABS16(wNestSt1NurseArgA)
        cmp     #$0000
        bpl     NestCSt1_Nurse_Kind1Done
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        sta     a:ABS16(wNestSt1NurseArgA)
        bra     NestCSt1_Nurse_Kind1Done
NestCSt1_Nurse_RandomHeading:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        sta     a:ABS16(wNestSt1NurseArgA)
NestCSt1_Nurse_Kind1Done:  jmp     NestCSt1_Nurse_Step

NestCSt1_Nurse_NotKind1:  cmp     #$0002
        beq     NestCSt1_Nurse_Kind2
        jmp     NestCSt1_Nurse_OtherKind

        ; every 4 frames: an egg (< 8) on its cell -> pick it up (becomes kind 1)
NestCSt1_Nurse_Kind2:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0003
        bne     NestCSt1_Nurse_Kind2Move
        ldx     a:ABS16(wNestSt1NurseCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestSt1NurseTemp3)
        beq     NestCSt1_Nurse_NothingToPick
        and     #$007F
        cmp     #$0008
        bcs     NestCSt1_Nurse_NothingToPick
        ldx     a:ABS16(wNestDoNurseArgX)
        ldy     a:ABS16(wNestDoNurseArgY)
        lda     a:ABS16(wNestSt1NurseTemp3)
        jsl     NestC_FindCreatureAt
        sta     a:ABS16(wNestSt1NurseFoundSlot)
        bmi     NestCSt1_Nurse_Kind2Move
        tax
        sep     #$20
        .a8
        stz     a:ABS16(wRedNestFlags),x
        ldx     a:ABS16(wSweepIndex)
        lda     a:ABS16(wRedNestFlags),x
        sec
        sbc     #$08
        sta     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        rtl
        ; nothing to pick: Rand(100) < energy -> eat from the store
NestCSt1_Nurse_NothingToPick:  lda     #$0064
        jsl     Rand
        cmp     a:ABS16(wRedColonyEnergy)
        bcs     NestCSt1_Nurse_NoEat
        ldx     a:ABS16(wNestDoNurseArgX)
        ldy     a:ABS16(wNestDoNurseArgY)
        jsl     NestC_EatStoredFood
        bra     NestCSt1_Nurse_Kind2Move
        ; else pick a new state at once (black waits for frame & 15)
NestCSt1_Nurse_NoEat:
        lda     a:ABS16(wNestDoNurseArgKind)
        tax
        jsl     PickNextState_Red
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestState),x
        rep     #$20
        ; keep the heading, 1 frame in 4 random
NestCSt1_Nurse_Kind2Move:  .a16
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0003
        beq     NestCSt1_Nurse_RandomHeading2
        lda     a:ABS16(wNestDoNurseArgFlags)
        and     #$0007
        sta     a:ABS16(wNestSt1NurseArgA)
        bra     NestCSt1_Nurse_Kind2Done
NestCSt1_Nurse_RandomHeading2:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        sta     a:ABS16(wNestSt1NurseArgA)
NestCSt1_Nurse_Kind2Done:  bra     NestCSt1_Nurse_Step
        ; other kinds: just pick a new state
NestCSt1_Nurse_OtherKind:  lda     a:ABS16(wNestDoNurseArgKind)
        jsl     PickNextState_Red
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestState),x
        rep     #$20
NestCSt1_Nurse_Step:  .a16
        ldx     a:ABS16(wNestDoNurseArgX)
        ldy     a:ABS16(wNestDoNurseArgY)
        lda     a:ABS16(wNestSt1NurseArgA)
        jsl     NestC_TryStep
        cmp     #$0000
        bne     NestCSt1_Nurse_Done
        ldx     a:ABS16(wNestDoNurseArgX)
        ldy     a:ABS16(wNestDoNurseArgY)
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        jsl     NestC_TryStep
NestCSt1_Nurse_Done:  rtl
; Red-nest twin of NestB_EatStoredFood.
NestC_EatStoredFood:
        ; only on a food-store tile ($10-$13)
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0010
        bcs     NestC_EatStoredFood_MaybeStore
        rtl
NestC_EatStoredFood_MaybeStore:  cmp     #$0013
        beq     NestC_EatStoredFood_AtStore
        bcc     NestC_EatStoredFood_AtStore
        rtl
        ; one unit less; the last unit ($10) leaves a random tunnel tile 0-7
NestC_EatStoredFood_AtStore:  cmp     #$0010
        bne     NestC_EatStoredFood_HaveDir
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        bra     NestC_EatStoredFood_SetDir
NestC_EatStoredFood_HaveDir:  dec     a
NestC_EatStoredFood_SetDir:  sep     #$20
        .a8
        sta     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        lda     a:ABS16(wRedNestFood)
        beq     NestC_EatStoredFood_NoFood
        dec     a:ABS16(wRedNestFood)
        ; every (population+soldiers)/16 meals (in steps of 5) -> energy +1, max 100
NestC_EatStoredFood_NoFood:  lda     a:ABS16(wRedMealCounter)
        clc
        adc     #$0005
        sta     a:ABS16(wRedMealCounter)
        lda     a:ABS16(wRedPopulation)
        clc
        adc     a:ABS16(wRedSoldiers)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     a:ABS16(wRedMealCounter)
        bcs     NestC_EatStoredFood_Done
        stz     a:ABS16(wRedMealCounter)
        lda     a:ABS16(wRedColonyEnergy)
        cmp     #$0064
        bcs     NestC_EatStoredFood_Done
        inc     a:ABS16(wRedColonyEnergy)
NestC_EatStoredFood_Done:  rtl
; Red-nest twin of NestB_EatStoredFood2.
NestC_EatStoredFood2:
        ; no tile-range check: callers are on a store already
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0010
        bne     NestC_EatStoredFood2_HaveDir
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        bra     NestC_EatStoredFood2_SetDir
NestC_EatStoredFood2_HaveDir:  dec     a
NestC_EatStoredFood2_SetDir:  sep     #$20
        .a8
        sta     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        lda     a:ABS16(wRedNestFood)
        beq     NestC_EatStoredFood2_NoFood
        dec     a:ABS16(wRedNestFood)
NestC_EatStoredFood2_NoFood:  lda     a:ABS16(wRedMealCounter)
        clc
        adc     #$0005
        sta     a:ABS16(wRedMealCounter)
        lda     a:ABS16(wRedPopulation)
        clc
        adc     a:ABS16(wRedSoldiers)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     a:ABS16(wRedMealCounter)
        bcs     NestC_EatStoredFood2_Done
        stz     a:ABS16(wRedMealCounter)
        lda     a:ABS16(wRedColonyEnergy)
        cmp     #$0064
        bcs     NestC_EatStoredFood2_Done
        inc     a:ABS16(wRedColonyEnergy)
NestC_EatStoredFood2_Done:  rtl
; Red-nest twin of Nest_TakeFood.
NestC_TakeFood:
        ; one unit off the tile; $10 (last) becomes random tunnel 0-7
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0010
        bne     NestC_TakeFood_HaveDir
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        bra     NestC_TakeFood_SetDir
NestC_TakeFood_HaveDir:  dec     a
NestC_TakeFood_SetDir:  sep     #$20
        .a8
        sta     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        lda     a:ABS16(wRedNestFood)
        beq     NestC_TakeFood_Done
        dec     a:ABS16(wRedNestFood)
NestC_TakeFood_Done:  rtl
; Red-nest twin of NestB_EnergyDrain.
NestC_EnergyDrain:
        ; timer runs out: reload with population/32 and drain one energy
        dec     a:ABS16(wRedMealCounter)
        lda     a:ABS16(wRedMealCounter)
        bpl     NestC_EnergyDrain_Done
        lda     a:ABS16(wRedPopulation)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wRedMealCounter)
        lda     a:ABS16(wRedColonyEnergy)
        ; unless energy draining is off (wRedEnergyDrainOff)
        beq     NestC_EnergyDrain_Done
        dec     a:ABS16(wRedColonyEnergy)
NestC_EnergyDrain_Done:  rtl
; Red-nest twin of NestSt3_StoreFood.
NestCSt3_StoreFood:
        sta     a:ABS16(wNestSt3StoreFoodArgA)
        stx     a:ABS16(wNestSt3StoreFoodArgX)
        sty     a:ABS16(wNestSt3StoreFoodArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestSt3StoreFoodCellIndex)
        ; carry food down the exit gradient
        ldx     a:ABS16(wNestSt3StoreFoodArgX)
        ldy     a:ABS16(wNestSt3StoreFoodArgY)
        lda     a:ABS16(wNestSt3StoreFoodArgA)
        and     #$0007
        jsl     NestC_FollowGradient
        sta     a:ABS16(wNestSt3StoreFoodDir)
        bmi     NestCSt3_StoreFood_Deposit
        ; at the bottom, or every 16 frames: drop it here
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$000F
        bne     NestCSt3_StoreFood_Move
NestCSt3_StoreFood_Deposit:  ldx     a:ABS16(wNestSt3StoreFoodArgX)
        ldy     a:ABS16(wNestSt3StoreFoodArgY)
        jsl     NestC_DepositFood
        ; Rand(100) > energy: eat one unit on the spot
        lda     #$0064
        jsl     Rand
        cmp     a:ABS16(wRedColonyEnergy)
        beq     NestCSt3_StoreFood_Repick
        bcc     NestCSt3_StoreFood_Repick
        ldx     a:ABS16(wNestSt3StoreFoodArgX)
        ldy     a:ABS16(wNestSt3StoreFoodArgY)
        jsl     NestC_EatStoredFood2
        ; stored: pick a new state for its (now empty) kind
NestCSt3_StoreFood_Repick:  lda     a:ABS16(wNestSt3StoreFoodArgA)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        jsl     PickNextState_Red
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestState),x
        rep     #$20
        .a16
        rtl
        ; not yet: turn to the gradient heading and step
NestCSt3_StoreFood_Move:  lda     a:ABS16(wNestSt3StoreFoodArgA)
        and     #$00F8
        ora     a:ABS16(wNestSt3StoreFoodDir)
        sta     a:ABS16(wNestSt3StoreFoodNewFlags)
        ldx     a:ABS16(wNestSt3StoreFoodCellIndex)
        lda     a:ABS16(wNestSt3StoreFoodNewFlags)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        sta     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        lda     a:ABS16(wNestSt3StoreFoodDir)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestSt3StoreFoodArgX)
        sta     a:ABS16(wNestSt3StoreFoodNextX)
        cmp     #$003F
        beq     NestCSt3_StoreFood_XClamped
        bcc     NestCSt3_StoreFood_XClamped
        rtl
NestCSt3_StoreFood_XClamped:
        cmp     #$0000
        bpl     NestCSt3_StoreFood_XValid
        rtl
NestCSt3_StoreFood_XValid:
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestSt3StoreFoodArgY)
        sta     a:ABS16(wNestSt3StoreFoodNextY)
        cmp     #$003F
        beq     NestCSt3_StoreFood_YClamped
        bcc     NestCSt3_StoreFood_YClamped
        rtl
NestCSt3_StoreFood_YClamped:  cmp     #$0001
        bcs     NestCSt3_StoreFood_NotTopRow
        lda     a:ABS16(wNestSt3StoreFoodArgX)
        jsl     NestC_ExitToSurface
        rtl
NestCSt3_StoreFood_NotTopRow:  ldx     a:ABS16(wNestSt3StoreFoodNextX)
        ldy     a:ABS16(wNestSt3StoreFoodNextY)
        jsl     MapIndex64
        stx     a:ABS16(wNestSt3StoreFoodNextCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0030
        bcc     NestCSt3_StoreFood_Passable
        rtl
        ; vacate its cell; a red ant or a hostile yellow ant ahead -> fight
NestCSt3_StoreFood_Passable:  ldx     a:ABS16(wNestSt3StoreFoodCellIndex)
        sep     #$20
        .a8
        stz     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestSt3StoreFoodNextX)
        ldy     a:ABS16(wNestSt3StoreFoodNextY)
        lda     a:ABS16(wNestSt3StoreFoodNewFlags)
        jsl     NestC_CheckBlocked
        cmp     #$0000
        beq     NestCSt3_StoreFood_NotBlocked
        rtl
NestCSt3_StoreFood_NotBlocked:  ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        and     #$00F8
        ora     a:ABS16(wNestSt3StoreFoodDir)
        sta     a:ABS16(wNestSt3StoreFoodNewFlags)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestFlags),x
        ldx     a:ABS16(wNestSt3StoreFoodNextCellIndex)
        sta     a:ABS16(wRedNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        lda     a:ABS16(wNestSt3StoreFoodNextX)
        sta     a:ABS16(wRedNestX),x
        lda     a:ABS16(wNestSt3StoreFoodNextY)
        sta     a:ABS16(wRedNestY),x
        rep     #$20
        .a16
        rtl
; Red-nest twin of NestSt4_Dig.
NestCSt4_Dig:
        ; only workers (2) and soldiers (6) dig; others pick a new state
        ldx     a:ABS16(wNestDoDigArgX)
        ldy     a:ABS16(wNestDoDigArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestDigCellIndex)
        lda     a:ABS16(wNestDoDigArgCaste)
        cmp     #$0002
        beq     NestCSt4_Dig_FollowGradient
        cmp     #$0006
        beq     NestCSt4_Dig_FollowGradient
        jsl     PickNextState_Red
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestState),x
        rep     #$20
        .a16
        rtl
NestCSt4_Dig_FollowGradient:  ldx     a:ABS16(wNestDoDigArgX)
        ldy     a:ABS16(wNestDoDigArgY)
        lda     a:ABS16(wNestDoDigArgFlags)
        and     #$0007
        jsl     NestC_FollowGradient
        bpl     NestCSt4_Dig_HaveDir
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
NestCSt4_Dig_HaveDir:  sta     a:ABS16(wNestDigHeading)
        lda     a:ABS16(wNestDoDigArgFlags)
        and     #$00F8
        ora     a:ABS16(wNestDigHeading)
        sta     a:ABS16(wNestDigNewFlags)
        ldx     a:ABS16(wNestDigCellIndex)
        lda     a:ABS16(wNestDigNewFlags)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        sta     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        ; bottom row (y = 63): give up, new state
        lda     a:ABS16(wNestDoDigArgY)
        cmp     #$003F
        bne     NestCSt4_Dig_NotBottomRow
        lda     a:ABS16(wNestDoDigArgCaste)
        jsl     PickNextState_Red
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestState),x
        rep     #$20
        .a16
        rtl
NestCSt4_Dig_NotBottomRow:  lda     a:ABS16(wNestDigHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestDoDigArgX)
        sta     a:ABS16(wNestDigTargetX)
        cmp     #$003F
        beq     NestCSt4_Dig_XClamped
        bcc     NestCSt4_Dig_XClamped
        rtl
NestCSt4_Dig_XClamped:  cmp     #$0000
        bpl     NestCSt4_Dig_XValid
        rtl
NestCSt4_Dig_XValid:  lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestDoDigArgY)
        sta     a:ABS16(wNestDigTargetY)
        cmp     #$003F
        beq     NestCSt4_Dig_YClamped
        bcc     NestCSt4_Dig_YClamped
        rtl
NestCSt4_Dig_YClamped:  cmp     #$0001
        bcs     NestCSt4_Dig_NotTopRow
        lda     a:ABS16(wNestDoDigArgX)
        jsl     NestC_ExitToSurface
        rtl
NestCSt4_Dig_NotTopRow:  ldx     a:ABS16(wNestDigTargetX)
        ldy     a:ABS16(wNestDigTargetY)
        jsl     MapIndex64
        stx     a:ABS16(wNestDigTargetIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0030
        bcc     NestCSt4_Dig_Passable
        rtl
NestCSt4_Dig_Passable:
        jsl     IsSoilTile
        cmp     #$0000
        beq     NestCSt4_Dig_NotSoil
        ldx     a:ABS16(wNestDigTargetX)
        ldy     a:ABS16(wNestDigTargetY)
        jsl     NestC_CanDig
        cmp     #$0000
        beq     NestCSt4_Dig_CantDig
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        clc
        adc     #$18
        sta     a:ABS16(wRedNestFlags),x
        lda     #$05
        sta     a:ABS16(wRedNestState),x
        rep     #$20
        .a16
        bra     NestCSt4_Dig_NotSoil
        ; soil it can't dig: back to state 0
NestCSt4_Dig_CantDig:
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        stz     a:ABS16(wRedNestState),x
        rep     #$20
        .a16
        rtl
NestCSt4_Dig_NotSoil:  ldx     a:ABS16(wNestDigCellIndex)
        sep     #$20
        .a8
        stz     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestDigTargetX)
        ldy     a:ABS16(wNestDigTargetY)
        lda     a:ABS16(wNestDigNewFlags)
        jsl     NestC_CheckBlocked
        cmp     #$0000
        beq     NestCSt4_Dig_NotBlocked
        rtl
NestCSt4_Dig_NotBlocked:  ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        and     #$00F8
        ora     a:ABS16(wNestDigHeading)
        sta     a:ABS16(wNestDigNewFlags)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestFlags),x
        ldx     a:ABS16(wNestDigTargetIndex)
        sta     a:ABS16(wRedNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        lda     a:ABS16(wNestDigTargetX)
        sta     a:ABS16(wRedNestX),x
        lda     a:ABS16(wNestDigTargetY)
        sta     a:ABS16(wRedNestY),x
        rep     #$20
        .a16
        ; frame/2 & 63 > energy: eat from the store there
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$003F
        cmp     a:ABS16(wRedColonyEnergy)
        beq     NestCSt4_Dig_NoEat
        bcc     NestCSt4_Dig_NoEat
        ldx     a:ABS16(wNestDoDigArgX)
        ldy     a:ABS16(wNestDoDigArgY)
        jsl     NestC_EatStoredFood
        ; every 4 frames: raise the exit gradient here (Nest_MarkExit)
NestCSt4_Dig_NoEat:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0003
        bne     NestCSt4_Dig_CheckCrossing
        ldx     a:ABS16(wNestDigTargetX)
        ldy     a:ABS16(wNestDigTargetY)
        jsl     NestC_MarkExit
        ; dug into NEST_CROSSING: the ant leaves the red nest and is re-added to the BLACK nest
        ; table via NestB_Add as a red carrier (state 3): $90+heading worker, $B0+heading soldier
NestCSt4_Dig_CheckCrossing:  ldx     a:ABS16(wNestDigTargetIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        cmp     #NEST_CROSSING
        bne     NestCSt4_Dig_Done
        sep     #$20
        .a8
        stz     a:ABS16(wRedNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        stz     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        lda     a:ABS16(wNestDigNewFlags)
        and     #$007F
        cmp     #$0030
        bcs     NestCSt4_Dig_RandomTile
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        clc
        adc     #$0090
        bra     NestCSt4_Dig_SetTile
NestCSt4_Dig_RandomTile:
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        clc
        adc     #$00B0
NestCSt4_Dig_SetTile:
        sta     a:ABS16(wNestDigNewFlags)
        sta     a:ABS16(wSpawnFlags)
        lda     a:ABS16(wNestDigTargetX)
        sta     a:ABS16(wSpawnX)
        lda     a:ABS16(wNestDigTargetY)
        sta     a:ABS16(wSpawnY)
        lda     #$0003
        sta     a:ABS16(wSpawnState)
        stz     a:ABS16(wSpawnAux)
        jsl     NestB_Add
        ldx     a:ABS16(wNestDigTargetIndex)
        lda     a:ABS16(wNestDigNewFlags)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
NestCSt4_Dig_Done:  rtl
; Red-nest twin of NestSt_Default.
NestCSt_Default:
        ; climb the exit gradient; none -> random turn
        sta     a:ABS16(wNestStDefaultArgA)
        stx     a:ABS16(wNestStDefaultArgX)
        sty     a:ABS16(wNestStDefaultArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestStDefaultCellIndex)
        ldx     a:ABS16(wNestStDefaultArgX)
        ldy     a:ABS16(wNestStDefaultArgY)
        lda     a:ABS16(wNestStDefaultArgA)
        and     #$0007
        jsl     NestC_FindDir
        sta     a:ABS16(wNestStDefaultDir)
        beq     NestCSt_Default_RandomDir
        dec     a
        bra     NestCSt_Default_HaveDir
NestCSt_Default_RandomDir:  lda     a:ABS16(wNestStDefaultArgA)
        and     #$0007
        jsl     TurnRandom
NestCSt_Default_HaveDir:
        sta     a:ABS16(wNestStDefaultDir)
        lda     a:ABS16(wNestStDefaultArgA)
        and     #$00F8
        ora     a:ABS16(wNestStDefaultDir)
        sta     a:ABS16(wNestStDefaultNewFlags)
        ldx     a:ABS16(wNestStDefaultCellIndex)
        lda     a:ABS16(wNestStDefaultNewFlags)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        sta     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        lda     a:ABS16(wNestStDefaultDir)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestStDefaultArgX)
        sta     a:ABS16(wNestStDefaultNextX)
        cmp     #$003F
        beq     NestCSt_Default_XClamped
        bcc     NestCSt_Default_XClamped
        rtl
NestCSt_Default_XClamped:  cmp     #$0000
        bpl     NestCSt_Default_XValid
        rtl
NestCSt_Default_XValid:
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestStDefaultArgY)
        sta     a:ABS16(wNestStDefaultNextY)
        cmp     #$003F
        beq     NestCSt_Default_YClamped
        bcc     NestCSt_Default_YClamped
        rtl
NestCSt_Default_YClamped:
        cmp     #$0001
        bcs     NestCSt_Default_NotTopRow
        lda     a:ABS16(wNestStDefaultArgX)
        jsl     NestC_ExitToSurface
        rtl
NestCSt_Default_NotTopRow:
        ldx     a:ABS16(wNestStDefaultNextX)
        ldy     a:ABS16(wNestStDefaultNextY)
        jsl     MapIndex64
        stx     a:ABS16(wNestStDefaultNextCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0030
        bcc     NestCSt_Default_Passable
        ldx     a:ABS16(wNestStDefaultCellIndex)
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestExitGradient),x
        beq     NestCSt_Default_HaveGradient
        dec     a:ABS16(wRedNestExitGradient),x
        ; (a dead end lowers the gradient, as in black, but never below 0)
NestCSt_Default_HaveGradient:
        rep     #$20
        .a16
        ; excited workers/soldiers (5/9) start digging instead
        lda     a:ABS16(wNestStDefaultArgA)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wNestStDefaultKind)
        cmp     #$0005
        beq     NestCSt_Default_Excited
        cmp     #$0009
        bne     NestCSt_Default_CheckTask
NestCSt_Default_Excited:
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        sec
        sbc     #$18
        sta     a:ABS16(wRedNestFlags),x
        lda     #NEST_ST_DIG
        sta     a:ABS16(wRedNestState),x
        rep     #$20
        ; workers/soldiers (2/6) dig too; bug: X is still the cell index here
NestCSt_Default_CheckTask:  .a16
        lda     a:ABS16(wNestStDefaultKind)
        cmp     #$0002
        beq     NestCSt_Default_WorkerDigs
        cmp     #$0006
        bne     NestCSt_Default_Done2
NestCSt_Default_WorkerDigs:
        sep     #$20
        .a8
        lda     #NEST_ST_DIG
        sta     a:ABS16(wRedNestState),x
        rep     #$20
        ; (so wRedNestState[cell] is written, not the creature's slot)
NestCSt_Default_Done2:  .a16
        rtl
NestCSt_Default_Passable:
        jsl     IsSoilTile
        cmp     #$0000
        beq     NestCSt_Default_NotSoil
        rtl
NestCSt_Default_NotSoil:
        ldx     a:ABS16(wNestStDefaultCellIndex)
        sep     #$20
        .a8
        stz     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestStDefaultNextX)
        ldy     a:ABS16(wNestStDefaultNextY)
        lda     a:ABS16(wNestStDefaultNewFlags)
        jsl     NestC_CheckBlocked
        cmp     #$0000
        beq     NestCSt_Default_NotBlocked
        rtl
NestCSt_Default_NotBlocked:
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        and     #$00F8
        ora     a:ABS16(wNestStDefaultDir)
        sta     a:ABS16(wNestStDefaultNewFlags)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestFlags),x
        ldx     a:ABS16(wNestStDefaultNextCellIndex)
        sta     a:ABS16(wRedNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        lda     a:ABS16(wNestStDefaultNextX)
        sta     a:ABS16(wRedNestX),x
        lda     a:ABS16(wNestStDefaultNextY)
        sta     a:ABS16(wRedNestY),x
        rep     #$20
        .a16
        ; frame/2 & 63 > energy: eat from the store there
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$003F
        cmp     a:ABS16(wRedColonyEnergy)
        beq     NestCSt_Default_Done
        bcc     NestCSt_Default_Done
        ldx     a:ABS16(wNestStDefaultArgX)
        ldy     a:ABS16(wNestStDefaultArgY)
        jsl     NestC_EatStoredFood
NestCSt_Default_Done:  rtl
; Red-nest twin of Nest_ExitToSurface.
NestC_ExitToSurface:  pha
        pha
        tax
        ldy     #$0000
        ; row-0 tile in this column is the exit ($18)?
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0018
        beq     NestC_ExitToSurface_AtExit
        jmp     NestC_ExitToSurface_NoExit

NestC_ExitToSurface_AtExit:
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        stz     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        sta     $01,s
        lda     $03,s
        asl     a
        tax
        lda     a:ABS16(wRedEntranceXByRow),x
        bne     NestC_ExitToSurface_HaveEntrance
        ; this surface row has no red entrance yet: open one
        lda     $03,s
        jsl     Surf_OpenRedEntrance
NestC_ExitToSurface_HaveEntrance:
        lda     $03,s
        sta     a:ABS16(wSurfAddBesideY)
        asl     a
        tax
        lda     a:ABS16(wRedEntranceXByRow),x
        sta     a:ABS16(wSurfAddBesideX)
        lda     $01,s
        and     #$00F8
        sta     a:ABS16(wSurfAddBesideFlags)
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        clc
        adc     a:ABS16(wSurfAddBesideFlags)
        sta     a:ABS16(wSurfAddBesideFlags)
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestState),x
        rep     #$20
        .a16
        sta     a:ABS16(wSurfAddBesideState)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestAux),x
        rep     #$20
        .a16
        sta     a:ABS16(wSurfAddBesideAux)
        jsl     Surf_AddBeside
        cmp     #$0000
        beq     NestC_ExitToSurface_NoRoom
        ; placed: clear its row-1 nest cell; A = 1
        lda     $03,s
        tax
        ldy     #$0001
        jsl     MapIndex64
        sep     #$20
        .a8
        stz     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        lda     #$0001
        jmp     NestC_ExitToSurface_Done

NestC_ExitToSurface_NoRoom:
        ldx     a:ABS16(wSweepIndex)
        lda     $01,s
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestFlags),x
        stz     a:ABS16(wRedNestState),x
        rep     #$20
        .a16
        lda     #$0000
        jmp     NestC_ExitToSurface_Done

NestC_ExitToSurface_NoExit:
        lda     $03,s
        tax
        ldy     #$0000
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestExitGradient),x
        beq     NestC_ExitToSurface_HaveGradient
        dec     a:ABS16(wRedNestExitGradient),x
NestC_ExitToSurface_HaveGradient:  rep     #$20
        .a16
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0001
        beq     NestC_ExitToSurface_DigRight
        lda     $03,s
        bmi     NestC_ExitToSurface_Step
        beq     NestC_ExitToSurface_Step
        lda     $03,s
        dec     a
        tax
        ldy     #$0001
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        jsl     IsSoilTile
        cmp     #$0000
        beq     NestC_ExitToSurface_Step
        lda     $03,s
        dec     a
        tax
        ldy     #$0001
        jsl     NestC_CanDig
        bra     NestC_ExitToSurface_Step
NestC_ExitToSurface_DigRight:
        lda     $03,s
        cmp     #$003F
        bcs     NestC_ExitToSurface_Step
        lda     $03,s
        inc     a
        tax
        ldy     #$0001
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        jsl     IsSoilTile
        cmp     #$0000
        beq     NestC_ExitToSurface_Step
        lda     $03,s
        inc     a
        tax
        ldy     #$0001
        jsl     NestC_CanDig
NestC_ExitToSurface_Step:  lda     $03,s
        tax
        ldy     #$0001
        lda     #$0008
        jsl     Rand
        jsl     NestC_TryStep
        lda     #$0000
NestC_ExitToSurface_Done:  ply
        ply
        rtl
; A = n: returns Rand(n), negated half the time (coin flip). Uses $F1 as scratch.
Rand_Signed:
        jsl     Rand
        sta     $F1
        lda     #$0002
        jsl     Rand
        and     #$0001
        beq     Rand_Signed_Positive
        lda     $F1
        eor     #$FFFF
        inc     a
        sta     $F1
Rand_Signed_Positive:  lda     $F1
        rtl
