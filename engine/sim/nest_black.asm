; engine/sim/nest_black.asm -- black nest creature loop and handlers

; Sweeps the black nest table from wBlackNestCount-1 down to 0 (wSweepIndex), calling NestB_Creature.
NestB_RunAll:
        lda     a:ABS16(wBlackNestCount)
        sta     a:ABS16(wSweepIndex)
NestB_RunAll_Loop:  lda     a:ABS16(wSweepIndex)
        beq     NestB_RunAll_Done
        dec     a:ABS16(wSweepIndex)
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestY),x
        rep     #$20
        .a16
        tay
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        beq     NestB_RunAll_NextCreature
        pha
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestX),x
        rep     #$20
        .a16
        tax
        pla
        jsl     NestB_Creature
NestB_RunAll_NextCreature:  bra     NestB_RunAll_Loop
NestB_RunAll_Done:  rtl
; One black-nest creature: counts its state; own colony -> jmp (NestB_StateTable,x) (state >= 18 -> trap
; X=$1B00); intruders fight/grab (wStatEggsLost) or steal food / wander.
NestB_Creature:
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
        lda     a:ABS16(wNestCreatureFlags)
        and     #$0080
        sta     a:ABS16(wNestCreatureIsRed)
        bne     NestB_Creature_RedCreature
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestState),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestCreatureState)
        asl     a
        tax
        inc     a:ABS16(wSurfaceStateCountBlack),x
        lda     a:ABS16(wNestCreatureState)
        cmp     #$0012
        bcc     NestB_Creature_Dispatch
        jmp     NestB_DoWander_BadState

NestB_Creature_Dispatch:  asl     a
        tax
        jmp     (NestB_StateTable,x)
NestB_Creature_RedCreature:  ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestState),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestCreatureState)
        tax
        inc     a:ABS16(wSurfaceStateCountRed),x
        lda     a:ABS16(wNestCreatureFlags)
        cmp     #$00EF
        beq     NestB_Creature_NotIntruder
        bcc     NestB_Creature_NotIntruder
        ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        jsl     NestB_Intruder
        rtl
NestB_Creature_NotIntruder:  ldx     a:ABS16(wNestCreatureCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestCreatureAheadOccupant)
        jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        beq     NestB_Creature_NoYellowFight
        lda     z:SIMDP(wYellowColony)
        bne     NestB_Creature_NoYellowFight
        ldx     a:ABS16(wSweepIndex)
        lda     #$0002
        jsl     ::Bank03::FightYellowAnt
        rtl
NestB_Creature_NoYellowFight:  lda     a:ABS16(wNestCreatureAheadOccupant)
        bne     NestB_Creature_HaveTarget
        jmp     NestB_Creature_NoTarget

NestB_Creature_HaveTarget:  cmp     #$0068
        bcc     NestB_Creature_FindTarget
        jmp     NestB_Creature_NoTarget

NestB_Creature_FindTarget:  ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        lda     a:ABS16(wNestCreatureAheadOccupant)
        jsl     NestB_FindCreatureAt
        sta     a:ABS16(wNestCreatureTargetSlot)
        bpl     NestB_Creature_TargetFound
        jmp     NestB_Creature_NoTarget

NestB_Creature_TargetFound:  lda     a:ABS16(wNestCreatureAheadOccupant)
        cmp     #$005F
        beq     NestB_Creature_GrabOrFight
        bcc     NestB_Creature_GrabOrFight
        lda     a:ABS16(wNestCreatureTargetSlot)
        jsl     NestB_Remove
NestB_Creature_GrabOrFight:  lda     a:ABS16(wNestCreatureAheadOccupant)
        cmp     #$0008
        bcs     NestB_Creature_FightTarget
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     #NEST_ST_CARRY
        sta     a:ABS16(wBlackNestState),x
        lda     a:ABS16(wBlackNestFlags),x
        ora     #$08
        sta     a:ABS16(wBlackNestFlags),x
        ldx     a:ABS16(wSweepIndex)
        lda     a:ABS16(wBlackNestFlags),x
        ldx     a:ABS16(wNestCreatureCellIndex)
        sta     a:ABS16(wBlackNestOccupancy),x
        ldx     a:ABS16(wNestCreatureTargetSlot)
        stz     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        lda     a:ABS16(wStatEggsLost)
        clc
        adc     #$0001
        sta     a:ABS16(wStatEggsLost)
        lda     a:ABS16(wStatEggsLost+2)
        adc     #$0000
        sta     a:ABS16(wStatEggsLost+2)
        rtl
NestB_Creature_FightTarget:  ldx     a:ABS16(wNestCreatureTargetSlot)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestCreatureFlags)
        jsl     FightWinner
        sta     a:ABS16(wNestCreatureFightResult)
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        stz     a:ABS16(wBlackNestFlags),x
        lda     a:ABS16(wNestCreatureTargetSlot)
        lda     a:ABS16(wNestCreatureFightResult)
        sta     a:ABS16(wBlackNestAux),x
        and     #$80
        clc
        adc     #$70
        sta     a:ABS16(wBlackNestFlags),x
        lda     #NEST_ST_FIGHT
        sta     a:ABS16(wBlackNestState),x
        ldx     a:ABS16(wNestCreatureTargetSlot)
        lda     a:ABS16(wBlackNestFlags),x
        ldx     a:ABS16(wNestCreatureCellIndex)
        sta     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        rtl
NestB_Creature_NoTarget:  lda     a:ABS16(wNestCreatureState)
        cmp     #$0007
        bne     NestB_Creature_Wander
        ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        lda     a:ABS16(wNestCreatureFlags)
        jsl     NestSt7_TakeStoredFood
        rtl
NestB_Creature_Wander:  ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        lda     a:ABS16(wNestCreatureFlags)
        jsl     NestSt7_Wander
        rtl
; Black-nest state stub: passes wNestCreatureX/Y/Flags to the handler.
NestB_DoWander:
        lda     a:ABS16(wNestCreatureX)
        sta     a:ABS16(wNestBDoWanderArgA)
        lda     a:ABS16(wNestCreatureY)
        sta     a:ABS16(wNestBDoWanderArgY)
        lda     a:ABS16(wNestCreatureFlags)
        sta     a:ABS16(wNestBDoWanderArgFlags)
        lda     a:ABS16(wNestCreatureKind)
        sta     a:ABS16(wNestBDoWanderArgCaste)
        jsl     NestSt0_Wander
        rtl
        lda     a:ABS16(wNestCreatureX)
        sta     a:ABS16(wNestBDoWanderArgA)
        lda     a:ABS16(wNestCreatureY)
        sta     a:ABS16(wNestBDoWanderArgY)
        lda     a:ABS16(wNestCreatureFlags)
        sta     a:ABS16(wNestBDoWanderArgFlags)
        lda     a:ABS16(wNestCreatureKind)
        sta     a:ABS16(wNestBDoWanderArgCaste)
        jsl     NestSt0_Wander
        rtl
NestB_DoWander_BadState:  lda     a:ABS16(wNestCreatureState)
        sep     #$20
        .a8
        ldx     #$1B00
        jsl     JmpFatalError
        rep     #$20
        .a16
        rtl
; Black-nest state stub: passes wNestCreatureX/Y/Flags to the handler.
NestB_DoNurse:
        lda     a:ABS16(wNestCreatureX)
        sta     a:ABS16(wNestBDoNurseArgA)
        lda     a:ABS16(wNestCreatureY)
        sta     a:ABS16(wNestBDoNurseArgY)
        lda     a:ABS16(wNestCreatureFlags)
        sta     a:ABS16(wNestBDoNurseArgFlags)
        lda     a:ABS16(wNestCreatureKind)
        sta     a:ABS16(wNestBDoNurseArgKind)
        jsl     NestSt1_Nurse
        rtl
; Black-nest state stub: passes wNestCreatureX/Y/Flags to the handler.
NestB_DoStoreFood:
        ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        lda     a:ABS16(wNestCreatureFlags)
        jsl     NestSt3_StoreFood
        rtl
; Black-nest state stub: passes wNestCreatureX/Y/Flags to the handler.
NestB_DoDig:
        lda     a:ABS16(wNestCreatureX)
        sta     a:ABS16(wNestBDoDigArgA)
        lda     a:ABS16(wNestCreatureY)
        sta     a:ABS16(wNestBDoDigArgY)
        lda     a:ABS16(wNestCreatureFlags)
        sta     a:ABS16(wNestBDoDigArgFlags)
        lda     a:ABS16(wNestCreatureKind)
        sta     a:ABS16(wNestBDoDigArgCaste)
        jsl     NestSt4_Dig
        rtl
; Black-nest state stub: passes wNestCreatureX/Y/Flags to the handler.
NestB_DoCommanded:
        ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        lda     a:ABS16(wNestCreatureFlags)
        jsl     NestSt6_Commanded
        rtl
; Black-nest state stub: passes wNestCreatureX/Y/Flags to the handler.
NestB_DoDefault:
        ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        lda     a:ABS16(wNestCreatureFlags)
        jsl     NestSt_Default
        rtl
; Black-nest state stub: passes wNestCreatureX/Y/Flags to the handler.
NestB_DoEgg:
        ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        jsl     NestSt8_Egg
        rtl
; Black-nest state stub: passes wNestCreatureX/Y/Flags to the handler.
NestB_DoQueen:
        lda     a:ABS16(wNestCreatureX)
        sta     a:ABS16(wNestBDoQueenArgA)
        lda     a:ABS16(wNestCreatureY)
        sta     a:ABS16(wNestBDoQueenArgY)
        lda     a:ABS16(wNestCreatureKind)
        sta     a:ABS16(wNestBDoQueenArgKind)
        lda     a:ABS16(wNestCreatureFlags)
        sta     a:ABS16(wNestBDoQueenArgFlags)
        jsl     NestSt9_Queen
        rtl
; Black-nest state stub: passes wNestCreatureX/Y/Flags to the handler.
NestB_DoFight:
        ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        jsl     NestB_Intruder
        rtl
; Black-nest state stub: passes wNestCreatureX/Y/Flags to the handler.
NestB_DoRest:
        ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        lda     a:ABS16(wNestCreatureFlags)
        jsl     NestSt13_Rest
        rtl
; Black-nest state stub: passes wNestCreatureX/Y/Flags to the handler.
NestB_DoBreeder:
        lda     a:ABS16(wNestCreatureX)
        sta     a:ABS16(wNestBDoWanderArgA)
        lda     a:ABS16(wNestCreatureY)
        sta     a:ABS16(wNestBDoWanderArgY)
        lda     a:ABS16(wNestCreatureFlags)
        sta     a:ABS16(wNestBDoWanderArgFlags)
        lda     a:ABS16(wNestCreatureKind)
        sta     a:ABS16(wNestBDoWanderArgCaste)
        jsl     NestSt0_Wander
        lda     a:ABS16(wBreedSeasonBlack)
        cmp     #$0064
        beq     NestB_DoBreeder_Done
        bcc     NestB_DoBreeder_Done
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     #$0F
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
NestB_DoBreeder_Done:  .a16
        rtl
; Black-nest state stub: passes wNestCreatureX/Y/Flags to the handler.
NestB_DoDrowning:
        ldx     a:ABS16(wNestCreatureX)
        ldy     a:ABS16(wNestCreatureY)
        lda     a:ABS16(wNestCreatureFlags)
        jsl     NestSt17_Drowning
        rtl
; 18 black-nest state handlers (0/13/14 wander, 1 nurse, 3 store food, 4 dig, 6 commanded, 8 egg,
; 9 queen, 10 fight, 17 drowning, others default/exit).
NestB_StateTable:
        .addr   NestB_DoWander           ; 0
        .addr   NestB_DoNurse            ; 1
        .addr   NestB_DoDefault          ; 2
        .addr   NestB_DoStoreFood        ; 3
        .addr   NestB_DoDig              ; 4
        .addr   NestB_DoDefault          ; 5
        .addr   NestB_DoCommanded        ; 6
        .addr   NestB_DoDefault          ; 7
        .addr   NestB_DoEgg              ; 8
        .addr   NestB_DoQueen            ; 9
        .addr   NestB_DoFight            ; 10
        .addr   NestB_DoDefault          ; 11
        .addr   NestB_DoDefault          ; 12
        .addr   NestB_DoRest             ; 13
        .addr   NestB_DoBreeder          ; 14
        .addr   NestB_DoDefault          ; 15
        .addr   NestB_DoDefault          ; 16
        .addr   NestB_DoDrowning         ; 17
; Enemy raider in the black nest: takes stored food from a food tile (wBlackNestTerrain) and turns to leave.
NestSt7_TakeStoredFood:
        sta     a:ABS16(wNestSt7TakeStoredFoodArgA)
        stx     a:ABS16(wNestSt7TakeStoredFoodArgX)
        sty     a:ABS16(wNestSt7TakeStoredFoodArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestSt7TakeStoredFoodCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0010
        bcc     NestSt7_TakeStoredFood_NotStore
        cmp     #$0013
        beq     NestSt7_TakeStoredFood_AtStore
        bcs     NestSt7_TakeStoredFood_NotStore
NestSt7_TakeStoredFood_AtStore:  ldx     a:ABS16(wNestSt7TakeStoredFoodArgX)
        ldy     a:ABS16(wNestSt7TakeStoredFoodArgY)
        jsl     Nest_TakeFood
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     #NEST_ST_CARRY
        sta     a:ABS16(wBlackNestState),x
        lda     a:ABS16(wBlackNestFlags),x
        ora     #$08
        sta     a:ABS16(wBlackNestFlags),x
        lda     a:ABS16(wBlackNestFlags),x
        ldx     a:ABS16(wNestSt7TakeStoredFoodCellIndex)
        sta     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        rtl
NestSt7_TakeStoredFood_NotStore:  lda     a:ABS16(wNestSt7TakeStoredFoodArgA)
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
        jsl     Nest_TryStep
        cmp     #$0000
        bne     NestSt7_TakeStoredFood_Done
        ldx     a:ABS16(wNestSt7TakeStoredFoodArgX)
        ldy     a:ABS16(wNestSt7TakeStoredFoodArgY)
        lda     a:ABS16(wNestSt7TakeStoredFoodArgA)
        and     #$0007
        jsl     Nest_FollowGradient
        sta     a:ABS16(wNestSt7TakeStoredFoodDir)
        cmp     #$0000
        bpl     NestSt7_TakeStoredFood_HaveDir
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        sta     a:ABS16(wNestSt7TakeStoredFoodDir)
NestSt7_TakeStoredFood_HaveDir:  ldx     a:ABS16(wNestSt7TakeStoredFoodArgX)
        ldy     a:ABS16(wNestSt7TakeStoredFoodArgY)
        lda     a:ABS16(wNestSt7TakeStoredFoodDir)
        jsl     Nest_TryStep
        cmp     #$0000
        bne     NestSt7_TakeStoredFood_Done
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     #NEST_ST_NURSE
        sta     a:ABS16(wBlackNestState),x
        lda     a:ABS16(wBlackNestFlags),x
        ldx     a:ABS16(wNestSt7TakeStoredFoodCellIndex)
        sta     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
NestSt7_TakeStoredFood_Done:  .a16
        rtl
; Enemy in the black nest with nothing to take: wanders through the tunnels (Nest_FindDir / Nest_TryStep).
NestSt7_Wander:
        sta     a:ABS16(wNestSt7WanderArgA)
        stx     a:ABS16(wNestSt7WanderArgX)
        sty     a:ABS16(wNestSt7WanderArgY)
        lda     #$0008
        jsl     Nest_FindDir
        sta     a:ABS16(wNestSt7WanderDir)
        cmp     #$0000
        bne     NestSt7_Wander_HaveDir
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        bra     NestSt7_Wander_SetDir
NestSt7_Wander_HaveDir:  dec     a
NestSt7_Wander_SetDir:  sta     a:ABS16(wNestSt7WanderDir)
        ldx     a:ABS16(wNestSt7WanderArgX)
        ldy     a:ABS16(wNestSt7WanderArgY)
        lda     a:ABS16(wNestSt7WanderDir)
        jsl     Nest_TryStep
        cmp     #$0000
        bne     NestSt7_Wander_Done
        ldx     a:ABS16(wNestSt7WanderArgX)
        ldy     a:ABS16(wNestSt7WanderArgY)
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        jsl     Nest_TryStep
        cmp     #$0000
        bne     NestSt7_Wander_Done
        ldx     a:ABS16(wNestSt7WanderArgX)
        ldy     a:ABS16(wNestSt7WanderArgY)
        jsl     MapIndex64
        txy
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        tyx
        sta     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
NestSt7_Wander_Done:  .a16
        rtl
; States 13/14 in the nest: rest/wander; every 16 frames -> PickNextState; 14 -> 15 when
; wBreedSeasonBlack > 100.
NestSt13_Rest:
        sta     a:ABS16(wNestSt13RestArgA)
        stx     a:ABS16(wNestSt13RestArgX)
        sty     a:ABS16(wNestSt13RestArgY)
        lda     a:ABS16(wNestSt13RestArgA)
        jsl     Nest_CheckBlocked
        cmp     #$0000
        beq     NestSt13_Rest_NotBlocked
        rtl
NestSt13_Rest_NotBlocked:  ldx     a:ABS16(wNestSt13RestArgX)
        ldy     a:ABS16(wNestSt13RestArgY)
        jsl     MapIndex64
        txy
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        tyx
        sta     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$000F
        bne     NestSt13_Rest_Done
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestSt13RestFlags)
        tax
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wNestSt13RestKind)
        jsl     PickNextState_Black
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
        .a16
        bra     NestSt13_Rest_Done
NestSt13_Rest_Done:  rtl
; State 17, drowning (flooded nest): tile >= $14 -> heading jitter, Rand(100)==0 kills it
; (wStatBlackStarvedDrowned); dry -> PickNextState.
NestSt17_Drowning:
        sta     a:ABS16(wNestSt17DrowningArgA)
        stx     a:ABS16(wNestSt17DrowningArgX)
        sty     a:ABS16(wNestSt17DrowningArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestSt17DrowningCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0014
        bcs     NestSt17_Drowning_Flooded
        lda     a:ABS16(wNestSt17DrowningArgA)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        jsl     PickNextState_Black
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
        .a16
        rtl
NestSt17_Drowning_Flooded:  lda     a:ABS16(wNestSt17DrowningArgA)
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
        sta     a:ABS16(wBlackNestFlags),x
        ldx     a:ABS16(wNestSt17DrowningCellIndex)
        sta     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        lda     #$0064
        jsl     Rand
        bne     NestSt17_Drowning_Done
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        stz     a:ABS16(wBlackNestFlags),x
        ldx     a:ABS16(wNestSt17DrowningCellIndex)
        stz     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        lda     a:ABS16(wNestSt17DrowningArgA)
        and     #$0080
        beq     NestSt17_Drowning_CountBlack
        inc     a:ABS16(wStatRedDrowned)
        lda     a:ABS16(wStatRedDrowned)
        bne     NestSt17_Drowning_Done
        inc     a:ABS16(wStatRedDrowned+2)
        bra     NestSt17_Drowning_Done
NestSt17_Drowning_CountBlack:  inc     a:ABS16(wStatBlackStarvedDrowned)
        lda     a:ABS16(wStatBlackStarvedDrowned)
        bne     NestSt17_Drowning_Done
        inc     a:ABS16(wStatBlackStarvedDrowned+2)
NestSt17_Drowning_Done:  rtl
; State 0 in the nest: wander via Nest_TryStep; every 32 frames -> PickNextState.
NestSt0_Wander:
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$001F
        bne     NestSt0_Wander_NoRepick
        lda     a:ABS16(wNestBDoWanderArgCaste)
        jsl     PickNextState_Black
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
NestSt0_Wander_NoRepick:  .a16
        ldx     a:ABS16(wNestBDoWanderArgA)
        ldy     a:ABS16(wNestBDoWanderArgY)
        lda     a:ABS16(wNestBDoWanderArgFlags)
        jsl     Nest_CheckBlocked
        cmp     #$0000
        beq     NestSt0_Wander_NotBlocked
        rtl
NestSt0_Wander_NotBlocked:  lda     a:ABS16(wNestBDoWanderArgFlags)
        and     #$0007
        ldx     a:ABS16(wNestBDoWanderArgA)
        ldy     a:ABS16(wNestBDoWanderArgY)
        jsl     Nest_TryStep
        cmp     #$0000
        bne     NestSt0_Wander_Done
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        ldx     a:ABS16(wNestBDoWanderArgA)
        ldy     a:ABS16(wNestBDoWanderArgY)
        jsl     Nest_TryStep
NestSt0_Wander_Done:  rtl
; State 6 (commanded): while the yellow ant is in the black nest (layer 2) it steps along its heading
; (random if blocked) after Nest_CheckBlocked; otherwise NestSt_Default.
NestSt6_Commanded:
        sta     a:ABS16(wNestSt6CommandedArgA)
        stx     a:ABS16(wNestSt6CommandedArgX)
        sty     a:ABS16(wNestSt6CommandedArgY)
        lda     z:SIMDP(wYellowLayer)
        cmp     #$0002
        beq     NestSt6_Commanded_YellowInBlackNest
        lda     a:ABS16(wNestSt6CommandedArgA)
        jsl     NestSt_Default
        rtl
NestSt6_Commanded_YellowInBlackNest:  lda     a:ABS16(wNestSt6CommandedArgA)
        jsl     Nest_CheckBlocked
        cmp     #$0000
        beq     NestSt6_Commanded_NotBlocked
        rtl
NestSt6_Commanded_NotBlocked:  ldx     a:ABS16(wNestSt6CommandedArgX)
        ldy     a:ABS16(wNestSt6CommandedArgY)
        lda     a:ABS16(wNestSt6CommandedArgA)
        and     #$0007
        jsl     Nest_TryStep
        cmp     #$0000
        bne     NestSt6_Commanded_Done
        ldx     a:ABS16(wNestSt6CommandedArgX)
        ldy     a:ABS16(wNestSt6CommandedArgY)
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        jsl     Nest_TryStep
NestSt6_Commanded_Done:  rtl
; Fight cloud / intruder (flags > $EF) in the black nest: resolves the fight and picks the next state.
NestB_Intruder:
        stx     a:ABS16(wNestBIntruderArgX)
        sty     a:ABS16(wNestBIntruderArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestIntruderMapIdx)
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        and     #$F8
        sta     a:ABS16(wBlackNestFlags),x
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$07
        clc
        adc     a:ABS16(wBlackNestFlags),x
        sta     a:ABS16(wBlackNestFlags),x
        ldx     a:ABS16(wNestIntruderMapIdx)
        sta     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$000F
        cmp     #$0000
        beq     NestB_Intruder_Resolve
        jmp     NestB_Intruder_Done

NestB_Intruder_Resolve:  ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestAux),x
        ldx     a:ABS16(wNestIntruderMapIdx)
        sta     a:ABS16(wBlackNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        sta     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        cmp     #$000C
        bne     NestB_Intruder_NotQueenKind
        lda     a:ABS16(wSweepIndex)
        jsl     NestB_SpawnOffspring
NestB_Intruder_NotQueenKind:  ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        and     #$0080
        beq     NestB_Intruder_Black
        sep     #$20
        .a8
        lda     #$07
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
        .a16
        bra     NestB_Intruder_StateSet
NestB_Intruder_Black:  ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wNestIntruderKind)
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        tax
        lda     a:ABS16(wNestIntruderKind)
        jsl     PickNextState_Black
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
NestB_Intruder_StateSet:  .a16
        bra     NestB_Intruder_Done
NestB_Intruder_Done:  rtl
; A = flags, X,Y = cell ahead: a red yellow ant there -> FightYellowAnt; a red creature (occupancy
; \$88-\$E7) -> FightWinner and the target becomes a fight cloud (state 10). A = 1 if a fight started.
Nest_CheckBlocked:
        sta     a:ABS16(wNestCheckBlockedArgA)
        stx     a:ABS16(wNestCheckBlockedArgX)
        sty     a:ABS16(wNestCheckBlockedArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestCheckBlockedCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestCheckBlockedOccupant)
        jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        beq     Nest_CheckBlocked_NoYellowFight
        lda     z:SIMDP(wYellowColony)
        beq     Nest_CheckBlocked_NoYellowFight
        ldx     a:ABS16(wSweepIndex)
        lda     #$0002
        jsl     ::Bank03::FightYellowAnt
        lda     #$0001
        rtl
Nest_CheckBlocked_NoYellowFight:  lda     a:ABS16(wNestCheckBlockedOccupant)
        cmp     #$0087
        beq     Nest_CheckBlocked_NotBlocked
        bcc     Nest_CheckBlocked_NotBlocked
        cmp     #$00E8
        bcs     Nest_CheckBlocked_NotBlocked
        ldx     a:ABS16(wNestCheckBlockedArgX)
        ldy     a:ABS16(wNestCheckBlockedArgY)
        lda     a:ABS16(wNestCheckBlockedOccupant)
        jsl     NestB_FindCreatureAt
        sta     a:ABS16(wNestCCheckBlockedTemp0)
        cmp     #$0000
        bmi     Nest_CheckBlocked_NotBlocked
        ldx     a:ABS16(wNestCheckBlockedArgA)
        lda     a:ABS16(wNestCheckBlockedOccupant)
        jsl     FightWinner
        sta     a:ABS16(wNestCCheckBlockedTemp1)
        ldx     a:ABS16(wNestCCheckBlockedTemp0)
        lda     a:ABS16(wNestCCheckBlockedTemp1)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestAux),x
        and     #$80
        clc
        adc     #$70
        sta     a:ABS16(wBlackNestFlags),x
        lda     #$0A
        sta     a:ABS16(wBlackNestState),x
        lda     a:ABS16(wBlackNestFlags),x
        ldx     a:ABS16(wNestCheckBlockedCellIndex)
        sta     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        lda     #$0001
        rtl
Nest_CheckBlocked_NotBlocked:  lda     #$0000
        rtl
; Drops carried food on the black-nest cell at X/Y (terrain $10-$13 grows by one), bumps
; wBlackNestFood and clears the carry bit of the current creature. A = 1 if stored.
NestB_DepositFood:
        pha
        lda     #$0000
        sta     $01,s
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        cmp     #$10
        bcs     NestB_DepositFood_NotStore
        lda     #$10
        sta     a:ABS16(wBlackNestTerrain),x
        lda     #$01
        sta     $01,s
        bra     NestB_DepositFood_CheckCarrying
NestB_DepositFood_NotStore:  cmp     #$13
        bcs     NestB_DepositFood_CheckCarrying
        inc     a:ABS16(wBlackNestTerrain),x
        lda     #$01
        sta     $01,s
NestB_DepositFood_CheckCarrying:  rep     #$20
        .a16
        inc     a:ABS16(wBlackNestFood)
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        and     #$08
        beq     NestB_DepositFood_Done
        lda     a:ABS16(wBlackNestFlags),x
        sec
        sbc     #$08
        sta     a:ABS16(wBlackNestFlags),x
NestB_DepositFood_Done:  lda     #$00
        xba
        lda     $01,s
        rep     #$20
        .a16
        ply
        rtl
; State 8, egg: low nibble of flags is an age counter, bumped every 32 ticks (pop <= 2) or 128 (wSimTick);
; at 8 it hatches: kind = wEggCaste, workers -> state 1 else PickNextState; gated by wNurseRatio when wBlackUseBehaviorTable == 0.
NestSt8_Egg:
        stx     a:ABS16(wNestSt8EggArgX)
        sty     a:ABS16(wNestSt8EggArgY)
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestSt8EggFlags)
        lda     a:ABS16(wBlackPopulation)
        cmp     #$0002
        beq     NestSt8_Egg_FewAnts
        bcs     NestSt8_Egg_ManyAnts
NestSt8_Egg_FewAnts:  lda     #$001F
        bra     NestSt8_Egg_HaveRate
NestSt8_Egg_ManyAnts:  lda     #$007F
NestSt8_Egg_HaveRate:  sta     a:ABS16(wNestSt8EggRateMask)
        lda     #$FFFF
        sta     a:ABS16(wNestSt8EggCaste)
        lda     a:ABS16(wSimTick)
        and     a:ABS16(wNestSt8EggRateMask)
        bne     NestSt8_Egg_Done
        inc     a:ABS16(wNestSt8EggFlags)
        lda     a:ABS16(wNestSt8EggFlags)
        and     #$000F
        cmp     #$0008
        bne     NestSt8_Egg_Done
        lda     z:SIMDP(wBlackUseBehaviorTable)
        bne     NestSt8_Egg_UseCaste
        lda     #$0032
        jsl     Rand_Min2
        sta     a:ABS16(wNestSt8EggRoll)
        lda     z:SIMDP(wNurseRatio)
        cmp     a:ABS16(wNestSt8EggRoll)
        bcs     NestSt8_Egg_UseCaste
        lda     #$0000
        sta     a:ABS16(wNestSt8EggFlags)
        inc     a:ABS16(wStatEggsLost)
        bne     NestSt8_Egg_Delayed
        inc     a:ABS16(wStatEggsLost+2)
NestSt8_Egg_Delayed:  bra     NestSt8_Egg_Done
NestSt8_Egg_UseCaste:  lda     a:ABS16(wEggCaste)
        sta     a:ABS16(wNestSt8EggCaste)
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0002
        sta     a:ABS16(wNestSt8EggFlags)
        lda     a:ABS16(wNestSt8EggCaste)
        cmp     #$0002
        bne     NestSt8_Egg_Repick
        lda     #$0001
        bra     NestSt8_Egg_SetState
NestSt8_Egg_Repick:  jsl     PickNextState_Black
NestSt8_Egg_SetState:  ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
NestSt8_Egg_Done:  .a16
        ldx     a:ABS16(wNestSt8EggArgX)
        ldy     a:ABS16(wNestSt8EggArgY)
        jsl     MapIndex64
        lda     a:ABS16(wNestSt8EggFlags)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        sta     a:ABS16(wBlackNestFlags),x
        stz     a:ABS16(wBlackNestAux),x
        rep     #$20
        .a16
        rtl
; State 9, black queen: moves, lays eggs (Queen_LayEgg; cell in wBlackQueenLayX/Y), bumps wStatEggsLaid,
; uses wBlackColonyEnergy; also calls UI/sound helpers in bank 3.
NestSt9_Queen:
        ldx     a:ABS16(wNestBDoQueenArgA)
        ldy     a:ABS16(wNestBDoQueenArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestSt9QueenCellIndex)
        lda     a:ABS16(wNestBDoQueenArgKind)
        cmp     #$000C
        beq     NestSt9_Queen_QueenHead
        jmp     NestSt9_Queen_NotHead

NestSt9_Queen_QueenHead:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$003F
        bne     NestSt9_Queen_NoMove
        lda     a:ABS16(wBlackColonyEnergy)
        bne     NestSt9_Queen_HaveEnergy
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        stz     a:ABS16(wBlackNestFlags),x
        ldx     a:ABS16(wNestSt9QueenCellIndex)
        stz     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        rtl
NestSt9_Queen_HaveEnergy:  ldx     a:ABS16(wNestBDoQueenArgA)
        ldy     a:ABS16(wNestBDoQueenArgY)
        lda     a:ABS16(wNestBDoQueenArgFlags)
        jsl     NestB_MoveToTarget
        cmp     #$0000
        beq     NestSt9_Queen_NoMove
        rtl
NestSt9_Queen_NoMove:  ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestSt9QueenFlags)
        ldx     a:ABS16(wNestBDoQueenArgA)
        ldy     a:ABS16(wNestBDoQueenArgY)
        jsl     NestB_CheckBehind
        cmp     #$0000
        beq     NestSt9_Queen_NotBehind
        stz     a:ABS16(wNestSt9QueenFlags)
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        stz     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        dec     a:ABS16(wBlackQueenInNest)
NestSt9_Queen_NotBehind:  lda     a:ABS16(wNestSt9QueenFlags)
        ldx     a:ABS16(wNestSt9QueenCellIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        rtl
NestSt9_Queen_NotHead:  ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestSt9QueenFlags)
        ldx     a:ABS16(wNestSt9QueenCellIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        lda     a:ABS16(wBlackQueenInNest)
        beq     NestSt9_Queen_MaybeLay
        ldx     a:ABS16(wNestBDoQueenArgA)
        ldy     a:ABS16(wNestBDoQueenArgY)
        lda     a:ABS16(wNestSt9QueenFlags)
        jsl     NestB_CheckAhead
        cmp     #$0000
        beq     NestSt9_Queen_MaybeLay
        dec     a:ABS16(wBlackQueenInNest)
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        stz     a:ABS16(wBlackNestFlags),x
        ldx     a:ABS16(wNestSt9QueenCellIndex)
        stz     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        bra     NestSt9_Queen_Done
NestSt9_Queen_MaybeLay:  lda     a:ABS16(wNestBDoQueenArgFlags)
        and     #$0007
        eor     #$0004
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestBDoQueenArgA)
        sta     a:ABS16(wNestSt9QueenLayX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestBDoQueenArgY)
        sta     a:ABS16(wNestSt9QueenLayY)
        tay
        ldx     a:ABS16(wNestSt9QueenLayX)
        jsl     InNestBounds
        cmp     #$0000
        beq     NestSt9_Queen_Done
        lda     a:ABS16(wNestSt9QueenLayX)
        sta     a:ABS16(wBlackQueenLayX)
        lda     a:ABS16(wNestSt9QueenLayY)
        sta     a:ABS16(wBlackQueenLayY)
        lda     a:ABS16(wSimTick)
        and     #$000F
        bne     NestSt9_Queen_Done
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$007F
        cmp     a:ABS16(wBlackColonyEnergy)
        beq     NestSt9_Queen_Done
        bcs     NestSt9_Queen_Done
        ldx     a:ABS16(wNestSt9QueenLayX)
        ldy     a:ABS16(wNestSt9QueenLayY)
        lda     #$0001
        jsl     Queen_LayEgg
        jsl     NestB_EnergyDrain
        inc     a:ABS16(wStatEggsLaid)
        bne     NestSt9_Queen_Done
        inc     a:ABS16(wStatEggsLaid+2)
NestSt9_Queen_Done:  rtl
; Picks the heading (0-7) that brings the creature closest to a target by DistSq; -1/-2
; when already there or blocked.
Nest_StepToward:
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
        jsl     DistSq
        sta     a:ABS16(wNestStepTowardTemp5)
        cmp     #$0000
        bne     Nest_StepToward_NotThere
        jmp     Nest_StepToward_Done

Nest_StepToward_NotThere:  bpl     Nest_StepToward_Scan
        .byte   $4C
        .byte   $1C
        .byte   $D1
Nest_StepToward_Scan:  lda     #$FFFE
        sta     a:ABS16(wNestStepTowardTemp4)
        lda     #$0000
        sta     a:ABS16(wNestStepTowardTemp2)
Nest_StepToward_Loop:  lda     a:ABS16(wNestStepTowardTemp2)
        cmp     #$0008
        bne     Nest_StepToward_TryHeading
        jmp     Nest_StepToward_ScanDone

Nest_StepToward_TryHeading:  asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestCMoveToTargetArgY)
        sta     a:ABS16(wNestStepTowardTemp1)
        tay
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestCMoveToTargetArgX)
        sta     a:ABS16(wNestStepTowardTemp0)
        tax
        lda     a:ABS16(wNestCMoveToTargetArgLayer)
        jsl     ::Bank03::Cell_GetTerrain
        sta     a:ABS16(wNestStepTowardTemp6)
        ldx     a:ABS16(wNestStepTowardTemp0)
        ldy     a:ABS16(wNestStepTowardTemp1)
        lda     a:ABS16(wNestCMoveToTargetArgLayer)
        jsl     ::Bank03::Cell_IsPassable
        cmp     #$0000
        beq     Nest_StepToward_NextHeading
        ldx     a:ABS16(wNestStepTowardTemp6)
        lda     a:ABS16(wNestCMoveToTargetArgLayer)
        jsl     ::Bank03::Tile_IsPebble
        cmp     #$0000
        bne     Nest_StepToward_NextHeading
        lda     a:ABS16(wNestStepTowardTemp0)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wNestStepTowardTemp1)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wNestCMoveToTargetArgTargetX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wNestCMoveToTargetArgTargetY)
        sta     a:ABS16(wDirToY)
        jsl     DistSq
        sta     a:ABS16(wNestStepTowardTemp3)
        cmp     a:ABS16(wNestStepTowardTemp5)
        bcs     Nest_StepToward_NextHeading
        ldx     a:ABS16(wNestStepTowardTemp0)
        ldy     a:ABS16(wNestStepTowardTemp1)
        lda     a:ABS16(wNestCMoveToTargetArgLayer)
        jsl     ::Bank03::Cell_GetOccupant
        cmp     #$0000
        beq     Nest_StepToward_CellFree
        bpl     Nest_StepToward_Fallback
Nest_StepToward_CellFree:  ldx     a:ABS16(wNestStepTowardTemp0)
        ldy     a:ABS16(wNestStepTowardTemp1)
        lda     a:ABS16(wNestCMoveToTargetArgLayer)
        jsl     ::Bank03::Cell_IsOpen
        cmp     #$0000
        beq     Nest_StepToward_Fallback
        lda     a:ABS16(wNestStepTowardTemp2)
        sta     a:ABS16(wNestStepTowardArgA)
        bra     Nest_StepToward_SaveDist
Nest_StepToward_Fallback:  lda     a:ABS16(wNestStepTowardTemp2)
        sta     a:ABS16(wNestStepTowardTemp4)
Nest_StepToward_SaveDist:  lda     a:ABS16(wNestStepTowardTemp3)
        sta     a:ABS16(wNestStepTowardTemp5)
Nest_StepToward_NextHeading:  inc     a:ABS16(wNestStepTowardTemp2)
        jmp     Nest_StepToward_Loop

Nest_StepToward_ScanDone:  lda     a:ABS16(wNestStepTowardArgA)
        bpl     Nest_StepToward_Done
        lda     a:ABS16(wNestStepTowardTemp4)
        sta     a:ABS16(wNestStepTowardArgA)
Nest_StepToward_Done:  lda     a:ABS16(wNestStepTowardArgA)
        rtl
; Moves a black-nest creature toward the target tile at $7F:E75A/E75C (Nest_StepToward).
NestB_MoveToTarget:
        sta     a:ABS16(wNestBMoveToTargetArgA)
        stx     a:ABS16(wNestBMoveToTargetArgX)
        stx     a:ABS16(wNestCMoveToTargetArgX)
        sty     a:ABS16(wNestBMoveToTargetArgY)
        sty     a:ABS16(wNestCMoveToTargetArgY)
        lda     #$0002
        sta     a:ABS16(wNestCMoveToTargetArgLayer)
        lda     a:ABS16(wBlackDugCentroidX)
        sta     a:ABS16(wNestCMoveToTargetArgTargetX)
        lda     a:ABS16(wBlackDugCentroidY)
        sta     a:ABS16(wNestCMoveToTargetArgTargetY)
        jsl     Nest_StepToward
        sta     a:ABS16(wNestBMoveToTargetDir)
        cmp     #$0000
        bpl     NestB_MoveToTarget_Stepping
        cmp     #$FFFF
        bne     NestB_MoveToTarget_HaveDir
        lda     #$0000
        rtl
NestB_MoveToTarget_HaveDir:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        sta     a:ABS16(wNestBMoveToTargetDir)
NestB_MoveToTarget_Stepping:  lda     a:ABS16(wNestBMoveToTargetArgY)
        cmp     #$0003
        bcs     NestB_MoveToTarget_TryStep
        lda     a:ABS16(wNestBMoveToTargetDir)
        cmp     #$0005
        beq     NestB_MoveToTarget_CheckClose
        bcs     NestB_MoveToTarget_Arrived
NestB_MoveToTarget_CheckClose:  cmp     #$0003
        bcs     NestB_MoveToTarget_TryStep
NestB_MoveToTarget_Arrived:
        lda     #$0000
        rtl
NestB_MoveToTarget_TryStep:  ldx     a:ABS16(wNestBMoveToTargetArgX)
        ldy     a:ABS16(wNestBMoveToTargetArgY)
        lda     a:ABS16(wNestBMoveToTargetDir)
        jsl     Nest_TryStep
        cmp     #$0000
        bne     NestB_MoveToTarget_Moved
        jmp     NestB_MoveToTarget_Blocked

NestB_MoveToTarget_Moved:  lda     a:ABS16(wNestBMoveToTargetArgA)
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
        stz     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestBMoveToTargetBehindX)
        ldy     a:ABS16(wNestBMoveToTargetBehindY)
        lda     a:ABS16(wNestBMoveToTargetArgA)
        and     #$0007
        clc
        adc     #$0068
        jsl     NestB_FindCreatureAt
        sta     a:ABS16(wNestBMoveToTargetTailSlot)
        cmp     #$0000
        bmi     NestB_MoveToTarget_Done
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        beq     NestB_MoveToTarget_Done
        sep     #$20
        .a8
        lda     a:ABS16(wNestBMoveToTargetArgX)
        sta     a:ABS16(wBlackNestX),x
        lda     a:ABS16(wNestBMoveToTargetArgY)
        sta     a:ABS16(wBlackNestY),x
        lda     a:ABS16(wNestBMoveToTargetDir)
        clc
        adc     #$68
        sta     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestBMoveToTargetArgX)
        ldy     a:ABS16(wNestBMoveToTargetArgY)
        jsl     MapIndex64
        lda     a:ABS16(wNestBMoveToTargetDir)
        clc
        adc     #$0068
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
NestB_MoveToTarget_Done:  .a16
        lda     #$0001
        rtl
NestB_MoveToTarget_Blocked:  lda     #$0000
        rtl
; Spawns a creature of the next kind (flags+8) on the tile behind the current one, state 9.
; Bug: it fills wSpawnX.. ($7F:EFCD-EFD5) but NestB_Add reads wNestAddX.. ($7F:EFD7-EFDF), so the new
; creature gets the last NestB_Add arguments (docs/bugs_and_glitches.md). Not fixed.
NestB_SpawnOffspring:
        pha
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        sta     $01,s
        clc
        adc     #$0008
        sta     a:ABS16(wSpawnFlags)
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestX),x
        rep     #$20
        .a16
        sta     a:ABS16(wSpawnX)
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestY),x
        rep     #$20
        .a16
        sta     a:ABS16(wSpawnY)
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
        jsl     NestB_Add
        ply
        rtl
; A = slot: empties the black-nest slot and clears its occupancy cell.
NestB_Remove:
        tax
        lda     #$0000
        sep     #$20
        .a8
        stz     a:ABS16(wBlackNestFlags),x
        lda     a:ABS16(wBlackNestY),x
        rep     #$20
        .a16
        tay
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestX),x
        rep     #$20
        .a16
        tax
        jsl     MapIndex64
        sep     #$20
        .a8
        stz     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        rtl
; Queen link test. A = queen-tail flags, X,Y = tail cell: 0 if the head (flags-8) is on the cell ahead
; (occupancy or NestB_FindCreatureAt), 1 if it is missing.
NestB_CheckAhead:
        sta     a:ABS16(wQueenPartnerGoneArgA)
        stx     a:ABS16(wNestBCheckAheadArgX)
        sty     a:ABS16(wNestBCheckAheadArgY)
        and     #$0007
        asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestBCheckAheadArgY)
        sta     a:ABS16(wNestBCheckAheadY)
        tay
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestBCheckAheadArgX)
        sta     a:ABS16(wNestBCheckAheadX)
        tax
        lda     a:ABS16(wQueenPartnerGoneArgA)
        sec
        sbc     #$0008
        sta     a:ABS16(wNestBCheckAheadMarker)
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        cmp     a:ABS16(wNestBCheckAheadMarker)
        bne     NestB_CheckAhead_CheckCreature
        lda     #$0000
        rtl
NestB_CheckAhead_CheckCreature:  ldx     a:ABS16(wNestBCheckAheadX)
        ldy     a:ABS16(wNestBCheckAheadY)
        lda     a:ABS16(wNestBCheckAheadMarker)
        jsl     NestB_FindCreatureAt
        cmp     #$0000
        bmi     NestB_CheckAhead_Clear
        lda     #$0000
        rtl
NestB_CheckAhead_Clear:  lda     #$0001
        rtl
; Queen link test. A = queen-head flags, X,Y = head cell: 0 if the tail (flags+8) is on the cell behind,
; 1 if it is missing.
NestB_CheckBehind:
        sta     a:ABS16(wNestBCheckBehindArgA)
        stx     a:ABS16(wSteerCommandBlackArgX)
        sty     a:ABS16(wSteerCommandBlackArgY)
        and     #$0007
        eor     #$0004
        asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wSteerCommandBlackArgY)
        sta     a:ABS16(wNestBCheckBehindY)
        tay
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wSteerCommandBlackArgX)
        sta     a:ABS16(wNestBCheckBehindX)
        tax
        lda     a:ABS16(wNestBCheckBehindArgA)
        clc
        adc     #$0008
        sta     a:ABS16(wNestBCheckBehindMarker)
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        cmp     a:ABS16(wNestBCheckBehindMarker)
        bne     NestB_CheckBehind_CheckCreature
        lda     #$0000
        rtl
NestB_CheckBehind_CheckCreature:
        ldx     a:ABS16(wNestBCheckBehindX)
        ldy     a:ABS16(wNestBCheckBehindY)
        lda     a:ABS16(wNestBCheckBehindMarker)
        jsl     NestB_FindCreatureAt
        cmp     #$0000
        bmi     NestB_CheckBehind_Clear
        lda     #$0000
        rtl
NestB_CheckBehind_Clear:
        lda     #$0001
        rtl
; Tries to move a black-nest creature one step: free tunnel -> moves, updates wBlackNestOccupancy;
; at the top row -> Nest_ExitToSurface; hungry yellow ant ahead -> JoinRecruits (wYellowHungry).
Nest_TryStep:
        sta     a:ABS16(wNestTryStepArgA)
        stx     a:ABS16(wNestTryStepArgX)
        sty     a:ABS16(wNestTryStepArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestTryStepCellIndex)
        lda     a:ABS16(wNestTryStepArgA)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestTryStepArgX)
        sta     a:ABS16(wNestTryStepNextX)
        cmp     #$003F
        beq     Nest_TryStep_XInRange
        bcc     Nest_TryStep_XInRange
        lda     #$0000
        rtl
Nest_TryStep_XInRange:  cmp     #$0000
        bpl     Nest_TryStep_XValid
        lda     #$0000
        rtl
Nest_TryStep_XValid:  lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestTryStepArgY)
        sta     a:ABS16(wNestTryStepNextY)
        cmp     #$003F
        beq     Nest_TryStep_YInRange
        bcc     Nest_TryStep_YInRange
        lda     #$0000
        rtl
Nest_TryStep_YInRange:  cmp     #$0001
        bcs     Nest_TryStep_NotTopRow
        lda     a:ABS16(wNestTryStepArgX)
        jsl     Nest_ExitToSurface
        rtl
Nest_TryStep_NotTopRow:  ldx     a:ABS16(wNestTryStepNextX)
        ldy     a:ABS16(wNestTryStepNextY)
        jsl     MapIndex64
        stx     a:ABS16(wNestTryStepNextCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        cmp     #$001C
        bcc     Nest_TryStep_Open
        lda     #$0000
        rtl
Nest_TryStep_Open:  lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        cmp     #$00FF
        bne     Nest_TryStep_Moved
        lda     a:ABS16(wYellowHungry)
        beq     Nest_TryStep_Moved
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestX),x
        rep     #$20
        .a16
        cmp     #$0080
        bcs     Nest_TryStep_Moved
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        and     #$F8
        ora     a:ABS16(wNestTryStepArgA)
        ldx     a:ABS16(wNestTryStepCellIndex)
        sta     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestTryStepArgX)
        ldy     a:ABS16(wNestTryStepArgY)
        lda     a:ABS16(wNestTryStepArgA)
        jsl     ::Bank03::JoinRecruits
Nest_TryStep_Moved:  ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        and     #$F8
        ora     a:ABS16(wNestTryStepArgA)
        ldx     a:ABS16(wNestTryStepNextCellIndex)
        sta     a:ABS16(wBlackNestOccupancy),x
        ldx     a:ABS16(wNestTryStepCellIndex)
        stz     a:ABS16(wBlackNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        lda     a:ABS16(wNestTryStepNextX)
        sta     a:ABS16(wBlackNestX),x
        lda     a:ABS16(wNestTryStepNextY)
        sta     a:ABS16(wBlackNestY),x
        ldx     a:ABS16(wNestTryStepNextCellIndex)
        lda     a:ABS16(wBlackNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        sta     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        lda     #$0001
        rtl
; State 1, nurse: tends/moves eggs and the queen, lays via Queen_LayEgg; checks wBlackNestFood,
; wBlackColonyEnergy, wBlackPopulation, wBlackSoldiers.
NestSt1_Nurse:
        lda     a:ABS16(wNestBDoNurseArgFlags)
        and     #$0007
        sta     a:ABS16(wNestSt1NurseArgA)
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestAux),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestSt1NurseTemp3)
        and     #$0007
        sta     a:ABS16(wNestSt1NurseTemp0)
        ldx     a:ABS16(wNestBDoNurseArgA)
        ldy     a:ABS16(wNestBDoNurseArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestSt1NurseCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestSt1NurseTemp2)
        lda     a:ABS16(wNestSt1NurseTemp3)
        and     #$00F8
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wNestSt1NurseTemp1)
        lda     a:ABS16(wNestBDoNurseArgKind)
        cmp     #$0001
        beq     NestSt1_Nurse_Kind1
        jmp     NestSt1_Nurse_NotKind1

NestSt1_Nurse_Kind1:  lda     a:ABS16(wNestSt1NurseTemp1)
        bne     NestSt1_Nurse_Kind1Carrying
        ldx     a:ABS16(wNestBDoNurseArgA)
        ldy     a:ABS16(wNestBDoNurseArgY)
        lda     a:ABS16(wNestBDoNurseArgFlags)
        and     #$0007
        jsl     Nest_FollowGradient
        sta     a:ABS16(wNestSt1NurseArgA)
        bmi     NestSt1_Nurse_NoGradient
        jmp     NestSt1_Nurse_Step

NestSt1_Nurse_NoGradient:  ldx     a:ABS16(wSweepIndex)
        lda     a:ABS16(wNestSt1NurseTemp0)
        ora     #$0008
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestAux),x
        rep     #$20
        .a16
        jmp     NestSt1_Nurse_Step

NestSt1_Nurse_Kind1Carrying:  lda     a:ABS16(wNestSt1NurseTemp2)
        beq     NestSt1_Nurse_DropCarried
        cmp     #$0008
        beq     NestSt1_Nurse_Kind1FindDir
        bcc     NestSt1_Nurse_Kind1FindDir
NestSt1_Nurse_DropCarried:  ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        clc
        adc     #$08
        sta     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestBDoNurseArgA)
        ldy     a:ABS16(wNestBDoNurseArgY)
        lda     a:ABS16(wNestSt1NurseTemp0)
        jsl     Queen_LayEgg
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        ldx     a:ABS16(wNestSt1NurseCellIndex)
        sta     a:ABS16(wBlackNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        lda     #$08
        sta     a:ABS16(wBlackNestAux),x
        rep     #$20
        .a16
        lda     a:ABS16(wNestBDoNurseArgKind)
        jsl     PickNextState_Black
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
NestSt1_Nurse_Kind1FindDir:  .a16
        ldx     a:ABS16(wNestBDoNurseArgA)
        ldy     a:ABS16(wNestBDoNurseArgY)
        lda     a:ABS16(wNestBDoNurseArgFlags)
        and     #$0007
        jsl     Nest_FindDir
        sta     a:ABS16(wNestSt1NurseArgA)
        cmp     #$0000
        bne     NestSt1_Nurse_HaveDir
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        bra     NestSt1_Nurse_SetDir
NestSt1_Nurse_HaveDir:  dec     a
NestSt1_Nurse_SetDir:  sta     a:ABS16(wNestSt1NurseArgA)
        jmp     NestSt1_Nurse_Step

NestSt1_Nurse_NotKind1:  cmp     #$0002
        beq     NestSt1_Nurse_Kind2
        jmp     NestSt1_Nurse_OtherKind

NestSt1_Nurse_Kind2:  lda     a:ABS16(wNestSt1NurseTemp1)
        beq     NestSt1_Nurse_Kind2Empty
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        bne     NestSt1_Nurse_Kind2FindDir
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        stz     a:ABS16(wBlackNestAux),x
        rep     #$20
NestSt1_Nurse_Kind2FindDir:  .a16
        ldx     a:ABS16(wNestBDoNurseArgA)
        ldy     a:ABS16(wNestBDoNurseArgY)
        lda     a:ABS16(wNestBDoNurseArgFlags)
        and     #$0007
        jsl     Nest_FindDir
        sta     a:ABS16(wNestSt1NurseArgA)
        cmp     #$0000
        bne     NestSt1_Nurse_HaveDir2
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        bra     NestSt1_Nurse_SetDir2
NestSt1_Nurse_HaveDir2:  dec     a
NestSt1_Nurse_SetDir2:  sta     a:ABS16(wNestSt1NurseArgA)
        jmp     NestSt1_Nurse_Step

NestSt1_Nurse_Kind2Empty:  lda     a:ABS16(wNestSt1NurseTemp2)
        beq     NestSt1_Nurse_NothingToPick
        cmp     #$0008
        bcs     NestSt1_Nurse_NothingToPick
        ldx     a:ABS16(wNestBDoNurseArgA)
        ldy     a:ABS16(wNestBDoNurseArgY)
        lda     a:ABS16(wNestSt1NurseTemp2)
        jsl     NestB_FindCreatureAt
        sta     a:ABS16(wNestSt1NurseFoundSlot)
        bpl     NestSt1_Nurse_PickUpCreature
        jmp     NestSt1_Nurse_PickUpDone

NestSt1_Nurse_PickUpCreature:  tax
        sep     #$20
        .a8
        stz     a:ABS16(wBlackNestFlags),x
        ldx     a:ABS16(wSweepIndex)
        lda     a:ABS16(wBlackNestFlags),x
        sec
        sbc     #$08
        sta     a:ABS16(wBlackNestFlags),x
        lda     a:ABS16(wNestSt1NurseTemp2)
        sta     a:ABS16(wBlackNestAux),x
        rep     #$20
        .a16
        rtl
NestSt1_Nurse_NothingToPick:  lda     #$0064
        jsl     Rand
        cmp     a:ABS16(wBlackColonyEnergy)
        bcs     NestSt1_Nurse_NoEat
        ldx     a:ABS16(wNestBDoNurseArgA)
        ldy     a:ABS16(wNestBDoNurseArgY)
        jsl     NestB_EatStoredFood
        bra     NestSt1_Nurse_Kind2Done
NestSt1_Nurse_NoEat:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$000F
        bne     NestSt1_Nurse_Kind2Done
        lda     a:ABS16(wNestBDoNurseArgKind)
        jsl     PickNextState_Black
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
NestSt1_Nurse_Kind2Done:  .a16
        lda     a:ABS16(wNestBDoNurseArgFlags)
        and     #$0007
        sta     a:ABS16(wNestSt1NurseArgA)
NestSt1_Nurse_PickUpDone:  bra     NestSt1_Nurse_Step
NestSt1_Nurse_OtherKind:  lda     #$0064
        jsl     Rand
        cmp     a:ABS16(wBlackColonyEnergy)
        bcs     NestSt1_Nurse_NoEat2
        ldx     a:ABS16(wNestBDoNurseArgA)
        ldy     a:ABS16(wNestBDoNurseArgY)
        jsl     NestB_EatStoredFood
        bra     NestSt1_Nurse_Step
NestSt1_Nurse_NoEat2:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$000F
        bne     NestSt1_Nurse_Step
        lda     a:ABS16(wNestBDoNurseArgKind)
        jsl     PickNextState_Black
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
NestSt1_Nurse_Step:  .a16
        ldx     a:ABS16(wNestBDoNurseArgA)
        ldy     a:ABS16(wNestBDoNurseArgY)
        lda     a:ABS16(wNestSt1NurseArgA)
        jsl     Nest_TryStep
        cmp     #$0000
        bne     NestSt1_Nurse_Done
        ldx     a:ABS16(wNestBDoNurseArgA)
        ldy     a:ABS16(wNestBDoNurseArgY)
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        jsl     Nest_TryStep
NestSt1_Nurse_Done:  rtl
; Eats one unit from a black food store tile ($10-$13), lowering it, and feeds the colony
; energy (up to 100) every few meals.
NestB_EatStoredFood:
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0010
        bcs     NestB_EatStoredFood_MaybeStore
        rtl
NestB_EatStoredFood_MaybeStore:  cmp     #$0013
        beq     NestB_EatStoredFood_AtStore
        bcc     NestB_EatStoredFood_AtStore
        rtl
NestB_EatStoredFood_AtStore:  cmp     #$0010
        bne     NestB_EatStoredFood_HaveDir
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        bra     NestB_EatStoredFood_SetDir
NestB_EatStoredFood_HaveDir:  dec     a
NestB_EatStoredFood_SetDir:  sep     #$20
        .a8
        sta     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        lda     a:ABS16(wBlackNestFood)
        beq     NestB_EatStoredFood_NoFood
        dec     a:ABS16(wBlackNestFood)
NestB_EatStoredFood_NoFood:  lda     a:ABS16(wBlackFoodTimer)
        clc
        adc     #$0005
        sta     a:ABS16(wBlackFoodTimer)
        lda     a:ABS16(wBlackPopulation)
        clc
        adc     a:ABS16(wBlackSoldiers)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     a:ABS16(wBlackFoodTimer)
        bcs     NestB_EatStoredFood_Done
        stz     a:ABS16(wBlackFoodTimer)
        lda     a:ABS16(wBlackColonyEnergy)
        cmp     #$0064
        bcs     NestB_EatStoredFood_Done
        inc     a:ABS16(wBlackColonyEnergy)
NestB_EatStoredFood_Done:  rtl
; Same as NestB_EatStoredFood without the range check.
NestB_EatStoredFood2:
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0010
        bne     NestB_EatStoredFood2_HaveDir
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        bra     NestB_EatStoredFood2_SetDir
NestB_EatStoredFood2_HaveDir:  dec     a
NestB_EatStoredFood2_SetDir:  sep     #$20
        .a8
        sta     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        lda     a:ABS16(wBlackNestFood)
        beq     NestB_EatStoredFood2_NoFood
        dec     a:ABS16(wBlackNestFood)
NestB_EatStoredFood2_NoFood:  lda     a:ABS16(wBlackFoodTimer)
        clc
        adc     #$0005
        sta     a:ABS16(wBlackFoodTimer)
        lda     a:ABS16(wBlackPopulation)
        clc
        adc     a:ABS16(wBlackSoldiers)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     a:ABS16(wBlackFoodTimer)
        bcs     NestB_EatStoredFood2_Done
        stz     a:ABS16(wBlackFoodTimer)
        lda     a:ABS16(wBlackColonyEnergy)
        cmp     #$0064
        bcs     NestB_EatStoredFood2_Done
        inc     a:ABS16(wBlackColonyEnergy)
NestB_EatStoredFood2_Done:  rtl
; X,Y = black nest food tile: takes one unit (tile-1; an empty \$10 tile becomes random tunnel 0-7) and
; decrements wBlackNestFood. No energy change here.
Nest_TakeFood:
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0010
        bne     Nest_TakeFood_HasFood
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        bra     Nest_TakeFood_StoreTile
Nest_TakeFood_HasFood:  dec     a
Nest_TakeFood_StoreTile:  sep     #$20
        .a8
        sta     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        lda     a:ABS16(wBlackNestFood)
        beq     Nest_TakeFood_Done
        dec     a:ABS16(wBlackNestFood)
Nest_TakeFood_Done:  rtl
; Counts down $7F:EE2E; on expiry reloads it from the black population/32 and takes one point
; of colony energy (unless $7F:EB4C).
NestB_EnergyDrain:
        dec     a:ABS16(wBlackFoodTimer)
        lda     a:ABS16(wBlackFoodTimer)
        bpl     NestB_EnergyDrain_Done
        lda     a:ABS16(wBlackPopulation)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wBlackFoodTimer)
        lda     a:ABS16(wBlackColonyEnergy)
        beq     NestB_EnergyDrain_Done
        lda     a:ABS16(wBlackEnergyDrainOff)
        bne     NestB_EnergyDrain_Done
        dec     a:ABS16(wBlackColonyEnergy)
NestB_EnergyDrain_Done:  rtl
; State 3 in the nest: carries food to a storage cell and drops it (kind-1, wBlackNestTerrain,
; wBlackColonyEnergy), then PickNextState.
NestSt3_StoreFood:
        sta     a:ABS16(wNestSt3StoreFoodArgA)
        stx     a:ABS16(wNestSt3StoreFoodArgX)
        sty     a:ABS16(wNestSt3StoreFoodArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestSt3StoreFoodCellIndex)
        ldx     a:ABS16(wNestSt3StoreFoodArgX)
        ldy     a:ABS16(wNestSt3StoreFoodArgY)
        lda     a:ABS16(wNestSt3StoreFoodArgA)
        and     #$0007
        jsl     Nest_FollowGradient
        sta     a:ABS16(wNestSt3StoreFoodDir)
        bmi     NestSt3_StoreFood_Deposit
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$000F
        bne     NestSt3_StoreFood_Move
NestSt3_StoreFood_Deposit:  ldx     a:ABS16(wNestSt3StoreFoodArgX)
        ldy     a:ABS16(wNestSt3StoreFoodArgY)
        jsl     NestB_DepositFood
        lda     #$0064
        jsl     Rand
        cmp     a:ABS16(wBlackColonyEnergy)
        beq     NestSt3_StoreFood_Repick
        bcc     NestSt3_StoreFood_Repick
        ldx     a:ABS16(wNestSt3StoreFoodArgX)
        ldy     a:ABS16(wNestSt3StoreFoodArgY)
        jsl     NestB_EatStoredFood2
NestSt3_StoreFood_Repick:  lda     a:ABS16(wNestSt3StoreFoodArgA)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        jsl     PickNextState_Black
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
        .a16
        rtl
NestSt3_StoreFood_Move:  lda     a:ABS16(wNestSt3StoreFoodArgA)
        and     #$00F8
        ora     a:ABS16(wNestSt3StoreFoodDir)
        sta     a:ABS16(wNestSt3StoreFoodNewFlags)
        ldx     a:ABS16(wNestSt3StoreFoodCellIndex)
        lda     a:ABS16(wNestSt3StoreFoodNewFlags)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        sta     a:ABS16(wBlackNestFlags),x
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
        beq     NestSt3_StoreFood_XClamped
        bcc     NestSt3_StoreFood_XClamped
        rtl
NestSt3_StoreFood_XClamped:  cmp     #$0000
        bpl     NestSt3_StoreFood_XValid
        rtl
NestSt3_StoreFood_XValid:  lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestSt3StoreFoodArgY)
        sta     a:ABS16(wNestSt3StoreFoodNextY)
        cmp     #$003F
        beq     NestSt3_StoreFood_YClamped
        bcc     NestSt3_StoreFood_YClamped
        rtl
NestSt3_StoreFood_YClamped:  cmp     #$0001
        bcs     NestSt3_StoreFood_NotTopRow
        lda     a:ABS16(wNestSt3StoreFoodArgX)
        jsl     Nest_ExitToSurface
        rtl
NestSt3_StoreFood_NotTopRow:  ldx     a:ABS16(wNestSt3StoreFoodNextX)
        ldy     a:ABS16(wNestSt3StoreFoodNextY)
        jsl     MapIndex64
        stx     a:ABS16(wNestSt3StoreFoodNextCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0030
        bcc     NestSt3_StoreFood_Passable
        rtl
NestSt3_StoreFood_Passable:  ldx     a:ABS16(wNestSt3StoreFoodCellIndex)
        sep     #$20
        .a8
        stz     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestSt3StoreFoodNextCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        and     #$0080
        beq     NestSt3_StoreFood_NotBlocked
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        beq     NestSt3_StoreFood_NoYellow
        lda     z:SIMDP(wYellowColony)
        beq     NestSt3_StoreFood_NotBlocked
NestSt3_StoreFood_NoYellow:
        ldx     a:ABS16(wNestSt3StoreFoodNextX)
        ldy     a:ABS16(wNestSt3StoreFoodNextY)
        lda     a:ABS16(wNestSt3StoreFoodNewFlags)
        jsl     Nest_CheckBlocked
        cmp     #$0000
        beq     NestSt3_StoreFood_NotBlocked
        rtl
NestSt3_StoreFood_NotBlocked:  ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        and     #$00F8
        ora     a:ABS16(wNestSt3StoreFoodDir)
        sta     a:ABS16(wNestSt3StoreFoodNewFlags)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestFlags),x
        ldx     a:ABS16(wNestSt3StoreFoodNextCellIndex)
        sta     a:ABS16(wBlackNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        lda     a:ABS16(wNestSt3StoreFoodNextX)
        sta     a:ABS16(wBlackNestX),x
        lda     a:ABS16(wNestSt3StoreFoodNextY)
        sta     a:ABS16(wBlackNestY),x
        rep     #$20
        .a16
        rtl
; State 4, dig: digs soil ahead (IsSoilTile, Nest_CanDig), updates the exit gradient (Nest_MarkExit);
; may switch to state 5.
NestSt4_Dig:
        ldx     a:ABS16(wNestBDoDigArgA)
        ldy     a:ABS16(wNestBDoDigArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestDigCellIndex)
        lda     a:ABS16(wNestBDoDigArgCaste)
        cmp     #$0002
        beq     NestSt4_Dig_Digger
        cmp     #$0006
        beq     NestSt4_Dig_Digger
        jsl     PickNextState_Black
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
        .a16
        rtl
NestSt4_Dig_Digger:  ldx     a:ABS16(wNestBDoDigArgA)
        ldy     a:ABS16(wNestBDoDigArgY)
        lda     a:ABS16(wNestBDoDigArgFlags)
        and     #$0007
        jsl     Nest_FollowGradient
        bpl     NestSt4_Dig_HaveDir
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
NestSt4_Dig_HaveDir:  sta     a:ABS16(wNestDigHeading)
        lda     a:ABS16(wNestBDoDigArgFlags)
        and     #$00F8
        ora     a:ABS16(wNestDigHeading)
        sta     a:ABS16(wNestDigNewFlags)
        ldx     a:ABS16(wNestDigCellIndex)
        lda     a:ABS16(wNestDigNewFlags)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        sta     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        lda     a:ABS16(wNestBDoDigArgY)
        cmp     #$003F
        bne     NestSt4_Dig_NotRightEdge
        lda     a:ABS16(wNestBDoDigArgCaste)
        jsl     PickNextState_Black
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
        .a16
        rtl
NestSt4_Dig_NotRightEdge:  lda     a:ABS16(wNestDigHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestBDoDigArgA)
        sta     a:ABS16(wNestDigTargetX)
        cmp     #$003F
        beq     NestSt4_Dig_XClamped
        bcc     NestSt4_Dig_XClamped
        rtl
NestSt4_Dig_XClamped:  cmp     #$0000
        bpl     NestSt4_Dig_XValid
        rtl
NestSt4_Dig_XValid:  lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestBDoDigArgY)
        sta     a:ABS16(wNestDigTargetY)
        cmp     #$003F
        beq     NestSt4_Dig_YClamped
        bcc     NestSt4_Dig_YClamped
        rtl
NestSt4_Dig_YClamped:  cmp     #$0001
        bcs     NestSt4_Dig_NotTopRow
        lda     a:ABS16(wNestBDoDigArgA)
        jsl     Nest_ExitToSurface
        rtl
NestSt4_Dig_NotTopRow:  ldx     a:ABS16(wNestDigTargetX)
        ldy     a:ABS16(wNestDigTargetY)
        jsl     MapIndex64
        stx     a:ABS16(wNestDigTargetIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0030
        bcc     NestSt4_Dig_Passable
        rtl
NestSt4_Dig_Passable:  jsl     IsSoilTile
        cmp     #$0000
        beq     NestSt4_Dig_NotSoil
        ldx     a:ABS16(wNestDigTargetX)
        ldy     a:ABS16(wNestDigTargetY)
        jsl     Nest_CanDig
        cmp     #$0000
        beq     NestSt4_Dig_CantDig
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        clc
        adc     #$18
        sta     a:ABS16(wBlackNestFlags),x
        lda     #$05
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
        .a16
        bra     NestSt4_Dig_NotSoil
NestSt4_Dig_CantDig:  lda     a:ABS16(wNestBDoDigArgCaste)
        jsl     PickNextState_Black
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
        .a16
        rtl
NestSt4_Dig_NotSoil:  ldx     a:ABS16(wNestDigCellIndex)
        sep     #$20
        .a8
        stz     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        and     #$0080
        beq     NestSt4_Dig_NotBlocked
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        beq     NestSt4_Dig_NoYellow
        lda     z:SIMDP(wYellowColony)
        beq     NestSt4_Dig_NotBlocked
NestSt4_Dig_NoYellow:
        ldx     a:ABS16(wNestDigTargetX)
        ldy     a:ABS16(wNestDigTargetY)
        lda     a:ABS16(wNestDigNewFlags)
        jsl     Nest_CheckBlocked
        cmp     #$0000
        beq     NestSt4_Dig_NotBlocked
        rtl
NestSt4_Dig_NotBlocked:  ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        and     #$00F8
        ora     a:ABS16(wNestDigHeading)
        sta     a:ABS16(wNestDigNewFlags)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestFlags),x
        ldx     a:ABS16(wNestDigTargetIndex)
        sta     a:ABS16(wBlackNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        lda     a:ABS16(wNestDigTargetX)
        sta     a:ABS16(wBlackNestX),x
        lda     a:ABS16(wNestDigTargetY)
        sta     a:ABS16(wBlackNestY),x
        rep     #$20
        .a16
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$003F
        cmp     a:ABS16(wBlackColonyEnergy)
        beq     NestSt4_Dig_NoEat
        bcc     NestSt4_Dig_NoEat
        ldx     a:ABS16(wNestDigTargetX)
        ldy     a:ABS16(wNestDigTargetY)
        jsl     NestB_EatStoredFood
NestSt4_Dig_NoEat:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0003
        bne     NestSt4_Dig_Done
        ldx     a:ABS16(wNestDigTargetX)
        ldy     a:ABS16(wNestDigTargetY)
        jsl     Nest_MarkExit
NestSt4_Dig_Done:  rtl
; Default nest state (2, 5, 7, 11, 12, 15, 16): climbs the exit gradient (wBlackNestExitGradient) and
; leaves at row 0 via Nest_ExitToSurface.
NestSt_Default:
        sta     a:ABS16(wNestStDefaultArgA)
        stx     a:ABS16(wNestStDefaultArgX)
        sty     a:ABS16(wNestStDefaultArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestStDefaultCellIndex)
        ldx     a:ABS16(wNestStDefaultArgX)
        ldy     a:ABS16(wNestStDefaultArgY)
        lda     a:ABS16(wNestStDefaultArgA)
        and     #$0007
        jsl     Nest_FindDir
        beq     NestSt_Default_RandomDir
        bmi     NestSt_Default_RandomDir
        dec     a
        bra     NestSt_Default_HaveDir
NestSt_Default_RandomDir:  lda     a:ABS16(wNestStDefaultArgA)
        and     #$0007
        jsl     TurnRandom
NestSt_Default_HaveDir:  sta     a:ABS16(wNestStDefaultDir)
        lda     a:ABS16(wNestStDefaultArgA)
        and     #$00F8
        ora     a:ABS16(wNestStDefaultDir)
        sta     a:ABS16(wNestStDefaultNewFlags)
        ldx     a:ABS16(wNestStDefaultCellIndex)
        lda     a:ABS16(wNestStDefaultNewFlags)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        sta     a:ABS16(wBlackNestFlags),x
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
        beq     NestSt_Default_XClamped
        bcc     NestSt_Default_XClamped
        rtl
NestSt_Default_XClamped:  cmp     #$0000
        bpl     NestSt_Default_XValid
        rtl
NestSt_Default_XValid:  lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestStDefaultArgY)
        sta     a:ABS16(wNestStDefaultNextY)
        cmp     #$003F
        beq     NestSt_Default_YClamped
        bcc     NestSt_Default_YClamped
        rtl
NestSt_Default_YClamped:  cmp     #$0001
        bcs     NestSt_Default_NotTopRow
        lda     a:ABS16(wNestStDefaultArgX)
        jsl     Nest_ExitToSurface
        rtl
NestSt_Default_NotTopRow:  ldx     a:ABS16(wNestStDefaultNextX)
        ldy     a:ABS16(wNestStDefaultNextY)
        jsl     MapIndex64
        stx     a:ABS16(wNestStDefaultNextCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0030
        bcc     NestSt_Default_Passable
        ldx     a:ABS16(wNestStDefaultCellIndex)
        sep     #$20
        .a8
        dec     a:ABS16(wBlackNestExitGradient),x
        rep     #$20
        .a16
        lda     a:ABS16(wNestStDefaultArgA)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wNestStDefaultKind)
        cmp     #$0005
        beq     NestSt_Default_Task5or9
        cmp     #$0009
        bne     NestSt_Default_Done2
NestSt_Default_Task5or9:  ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     #NEST_ST_DIG
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
NestSt_Default_Done2:  .a16
        rtl
NestSt_Default_Passable:  jsl     IsSoilTile
        cmp     #$0000
        beq     NestSt_Default_NotSoil
        rtl
NestSt_Default_NotSoil:  ldx     a:ABS16(wNestStDefaultCellIndex)
        sep     #$20
        .a8
        stz     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestStDefaultNextCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        and     #$0080
        beq     NestSt_Default_NotBlocked
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        beq     NestSt_Default_NoYellow
        lda     z:SIMDP(wYellowColony)
        beq     NestSt_Default_NotBlocked
NestSt_Default_NoYellow:
        ldx     a:ABS16(wNestStDefaultNextX)
        ldy     a:ABS16(wNestStDefaultNextY)
        lda     a:ABS16(wNestStDefaultNewFlags)
        jsl     Nest_CheckBlocked
        cmp     #$0000
        beq     NestSt_Default_NotBlocked
        rtl
NestSt_Default_NotBlocked:  ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        and     #$00F8
        ora     a:ABS16(wNestStDefaultDir)
        sta     a:ABS16(wNestStDefaultNewFlags)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestFlags),x
        ldx     a:ABS16(wNestStDefaultNextCellIndex)
        sta     a:ABS16(wBlackNestOccupancy),x
        ldx     a:ABS16(wSweepIndex)
        lda     a:ABS16(wNestStDefaultNextX)
        sta     a:ABS16(wBlackNestX),x
        lda     a:ABS16(wNestStDefaultNextY)
        sta     a:ABS16(wBlackNestY),x
        rep     #$20
        .a16
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$003F
        cmp     a:ABS16(wBlackColonyEnergy)
        beq     NestSt_Default_Done
        bcc     NestSt_Default_Done
        ldx     a:ABS16(wNestStDefaultNextX)
        ldy     a:ABS16(wNestStDefaultNextY)
        jsl     NestB_EatStoredFood
NestSt_Default_Done:  rtl
; Moves a black-nest creature at the exit onto the surface at the entrance (wBlackEntranceXByRow) with
; aux = 120; clears its nest slot and occupancy.
Nest_ExitToSurface:
        pha
        pha
        tax
        ldy     #$0000
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0018
        beq     Nest_ExitToSurface_NearTop
        jmp     Nest_ExitToSurface_Climb

Nest_ExitToSurface_NearTop:  ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        stz     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        sta     $01,s
        lda     $03,s
        asl     a
        tax
        lda     a:ABS16(wBlackEntranceXByRow),x
        bne     Nest_ExitToSurface_HaveEntrance
        lda     $03,s
        jsl     Surf_OpenBlackEntrance
Nest_ExitToSurface_HaveEntrance:  lda     $03,s
        sta     a:ABS16(wSurfAddBesideY)
        asl     a
        tax
        lda     a:ABS16(wBlackEntranceXByRow),x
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
        lda     a:ABS16(wBlackNestState),x
        rep     #$20
        .a16
        sta     a:ABS16(wSurfAddBesideState)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestAux),x
        rep     #$20
        .a16
        sta     a:ABS16(wSurfAddBesideAux)
        jsl     Surf_AddBeside
        cmp     #$0000
        beq     Nest_ExitToSurface_NoRoom
        lda     $03,s
        tax
        ldy     #$0001
        jsl     MapIndex64
        sep     #$20
        .a8
        stz     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        lda     #$0001
        jmp     Nest_ExitToSurface_Done

Nest_ExitToSurface_NoRoom:  ldx     a:ABS16(wSweepIndex)
        lda     $01,s
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestFlags),x
        stz     a:ABS16(wBlackNestState),x
        rep     #$20
        .a16
        lda     #$0000
        jmp     Nest_ExitToSurface_Done

Nest_ExitToSurface_Climb:  lda     $03,s
        tax
        ldy     #$0000
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestExitGradient),x
        beq     Nest_ExitToSurface_HaveGradient
        dec     a:ABS16(wBlackNestExitGradient),x
Nest_ExitToSurface_HaveGradient:  rep     #$20
        .a16
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0001
        beq     Nest_ExitToSurface_DigDown
        lda     $03,s
        bmi     Nest_ExitToSurface_Step
        beq     Nest_ExitToSurface_Step
        lda     $03,s
        dec     a
        tax
        ldy     #$0001
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        jsl     IsSoilTile
        cmp     #$0000
        beq     Nest_ExitToSurface_Step
        lda     $03,s
        dec     a
        tax
        ldy     #$0001
        jsl     Nest_CanDig
        bra     Nest_ExitToSurface_Step
Nest_ExitToSurface_DigDown:  lda     $03,s
        cmp     #$003F
        bcs     Nest_ExitToSurface_Step
        lda     $03,s
        inc     a
        tax
        ldy     #$0001
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        jsl     IsSoilTile
        cmp     #$0000
        beq     Nest_ExitToSurface_Step
        lda     $03,s
        inc     a
        tax
        ldy     #$0001
        jsl     Nest_CanDig
Nest_ExitToSurface_Step:  lda     $03,s
        tax
        ldy     #$0001
        lda     #$0008
        jsl     Rand
        jsl     Nest_TryStep
        lda     #$0000
Nest_ExitToSurface_Done:  ply
        ply
        rtl
