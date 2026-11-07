; engine/sim/nest_black.asm -- black nest creature loop and handlers

; Sweeps the black nest table from wBlackNestCount-1 down to 0 (wSweepIndex), calling NestB_Creature.
NestB_RunAll:
        lda     a:ABS16(wBlackNestCount)
        sta     a:ABS16(wSweepIndex)
NestB_RunAll_Loop:  lda     a:ABS16(wSweepIndex)
        beq     NestB_RunAll_Done
        dec     a:ABS16(wSweepIndex)
        ldx     a:ABS16(wSweepIndex)
        ; Y = nest y, A = flags, X = nest x; empty slots (flags 0) skipped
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
        ; bit 7 of flags = red colony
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
        ; state >= 18 is invalid -> fatal error $1B00
        lda     a:ABS16(wNestCreatureState)
        cmp     #$0012
        bcc     NestB_Creature_Dispatch
        jmp     NestB_DoWander_BadState

NestB_Creature_Dispatch:  asl     a
        tax
        jmp     (NestB_StateTable,x)
        ; red ant in the black nest: count it (bug: state used as byte offset, not *2)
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
        ; flags > $EF: a fight cloud owned by the red side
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
        ; yellow ant here and the player is black: fight it
        jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        beq     NestB_Creature_NoYellowFight
        lda     z:SIMDP(wYellowColony)
        bne     NestB_Creature_NoYellowFight
        ldx     a:ABS16(wSweepIndex)
        lda     #$0002
        jsl     ::Bank03::FightYellowAnt
        rtl
        ; occupant $01-$67 (anything but a queen tail) is a target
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

        ; occupant > $5F (queen head kinds): remove it from the table first
NestB_Creature_TargetFound:  lda     a:ABS16(wNestCreatureAheadOccupant)
        cmp     #$005F
        beq     NestB_Creature_GrabOrFight
        bcc     NestB_Creature_GrabOrFight
        lda     a:ABS16(wNestCreatureTargetSlot)
        jsl     NestB_Remove
        ; kind < 1 (egg): grab it, become a food carrier, count the egg lost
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
        ; otherwise fight: the winner's flags go into our aux, we become a fight cloud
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
        ; (this load is dead; overwritten next)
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
        ; no target: raider (state 7) steals food, others wander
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
        sta     a:ABS16(wNestDoWanderArgX)
        lda     a:ABS16(wNestCreatureY)
        sta     a:ABS16(wNestDoWanderArgY)
        lda     a:ABS16(wNestCreatureFlags)
        sta     a:ABS16(wNestDoWanderArgFlags)
        lda     a:ABS16(wNestCreatureKind)
        sta     a:ABS16(wNestDoWanderArgCaste)
        jsl     NestSt0_Wander
        rtl
        ; unreachable duplicate of the code above
        lda     a:ABS16(wNestCreatureX)
        sta     a:ABS16(wNestDoWanderArgX)
        lda     a:ABS16(wNestCreatureY)
        sta     a:ABS16(wNestDoWanderArgY)
        lda     a:ABS16(wNestCreatureFlags)
        sta     a:ABS16(wNestDoWanderArgFlags)
        lda     a:ABS16(wNestCreatureKind)
        sta     a:ABS16(wNestDoWanderArgCaste)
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
        sta     a:ABS16(wNestDoNurseArgX)
        lda     a:ABS16(wNestCreatureY)
        sta     a:ABS16(wNestDoNurseArgY)
        lda     a:ABS16(wNestCreatureFlags)
        sta     a:ABS16(wNestDoNurseArgFlags)
        lda     a:ABS16(wNestCreatureKind)
        sta     a:ABS16(wNestDoNurseArgKind)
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
        sta     a:ABS16(wNestDoDigArgX)
        lda     a:ABS16(wNestCreatureY)
        sta     a:ABS16(wNestDoDigArgY)
        lda     a:ABS16(wNestCreatureFlags)
        sta     a:ABS16(wNestDoDigArgFlags)
        lda     a:ABS16(wNestCreatureKind)
        sta     a:ABS16(wNestDoDigArgCaste)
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
        sta     a:ABS16(wNestDoQueenArgX)
        lda     a:ABS16(wNestCreatureY)
        sta     a:ABS16(wNestDoQueenArgY)
        lda     a:ABS16(wNestCreatureKind)
        sta     a:ABS16(wNestDoQueenArgKind)
        lda     a:ABS16(wNestCreatureFlags)
        sta     a:ABS16(wNestDoQueenArgFlags)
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
        sta     a:ABS16(wNestDoWanderArgX)
        lda     a:ABS16(wNestCreatureY)
        sta     a:ABS16(wNestDoWanderArgY)
        lda     a:ABS16(wNestCreatureFlags)
        sta     a:ABS16(wNestDoWanderArgFlags)
        lda     a:ABS16(wNestCreatureKind)
        sta     a:ABS16(wNestDoWanderArgCaste)
        jsl     NestSt0_Wander
        ; breeder (14): once the black breeding season passes 100 -> state 15 (fly out)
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
        ; only acts on a food-store tile ($10-$13)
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
        ; take one unit, become a carrier (state 3, kind+1)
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
        ; not on food: turn up to +-1 from the heading and try a step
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
        ; blocked: follow the exit gradient down (random if none)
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
        ; still stuck: become state 1 and re-mark its own cell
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
        ; climb the exit gradient (A=8: no back heading to skip); random if none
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
        ; every 16 frames: pick a new state for its kind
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
        ; dry tile (< $14): out of the water, pick a new state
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
        ; flooded: heading jitters by -1..+1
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
        ; 1 in 100: it drowns; count by colony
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
        ; every 32 frames: pick a new state for its kind
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$001F
        bne     NestSt0_Wander_NoRepick
        lda     a:ABS16(wNestDoWanderArgCaste)
        jsl     PickNextState_Black
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
NestSt0_Wander_NoRepick:  .a16
        ldx     a:ABS16(wNestDoWanderArgX)
        ldy     a:ABS16(wNestDoWanderArgY)
        lda     a:ABS16(wNestDoWanderArgFlags)
        jsl     Nest_CheckBlocked
        cmp     #$0000
        beq     NestSt0_Wander_NotBlocked
        rtl
NestSt0_Wander_NotBlocked:  lda     a:ABS16(wNestDoWanderArgFlags)
        and     #$0007
        ldx     a:ABS16(wNestDoWanderArgX)
        ldy     a:ABS16(wNestDoWanderArgY)
        jsl     Nest_TryStep
        cmp     #$0000
        bne     NestSt0_Wander_Done
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        ldx     a:ABS16(wNestDoWanderArgX)
        ldy     a:ABS16(wNestDoWanderArgY)
        jsl     Nest_TryStep
NestSt0_Wander_Done:  rtl
; State 6 (commanded): while the yellow ant is in the black nest (layer 2) it steps along its heading
; (random if blocked) after Nest_CheckBlocked; otherwise NestSt_Default.
NestSt6_Commanded:
        sta     a:ABS16(wNestSt6CommandedArgA)
        stx     a:ABS16(wNestSt6CommandedArgX)
        sty     a:ABS16(wNestSt6CommandedArgY)
        ; only active while the yellow ant is in the black nest (layer 2)
        lda     z:SIMDP(wYellowLayer)
        cmp     #$0002
        beq     NestSt6_Commanded_YellowInBlackNest
        lda     a:ABS16(wNestSt6CommandedArgA)
        jsl     NestSt_Default
        rtl
        ; fight first, then step along the heading or at random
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
        ; spin the cloud: random heading in the low 3 bits
        stx     a:ABS16(wNestIntruderArgX)
        sty     a:ABS16(wNestIntruderArgY)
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
        ; every 16 frames the cloud resolves
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$000F
        cmp     #$0000
        beq     NestB_Intruder_Resolve
        jmp     NestB_Intruder_Done

        ; the winner (saved in aux) takes the cell and the slot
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
        ; a queen head (kind 12) winner also respawns its tail (bug: reads stale args)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        cmp     #$000C
        bne     NestB_Intruder_NotQueenKind
        lda     a:ABS16(wSweepIndex)
        jsl     NestB_SpawnOffspring
        ; red winner -> raider (state 7); black winner -> PickNextState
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
        ; yellow ant there and the player is red: fight it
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
        ; a red ant ($88-$E7) there: fight it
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
        sta     a:ABS16(wNestCheckBlockedTargetSlot)
        cmp     #$0000
        bmi     Nest_CheckBlocked_NotBlocked
        ; resolve: the target slot becomes a fight cloud holding the winner
        ldx     a:ABS16(wNestCheckBlockedArgA)
        lda     a:ABS16(wNestCheckBlockedOccupant)
        jsl     FightWinner
        sta     a:ABS16(wNestCheckBlockedWinner)
        ldx     a:ABS16(wNestCheckBlockedTargetSlot)
        lda     a:ABS16(wNestCheckBlockedWinner)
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
        ; $01,s = result (0 = not stored)
        pha
        lda     #$0000
        sta     $01,s
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        ; not a store yet (< $10): start a pile at $10
        lda     a:ABS16(wBlackNestTerrain),x
        cmp     #$10
        bcs     NestB_DepositFood_NotStore
        lda     #$10
        sta     a:ABS16(wBlackNestTerrain),x
        lda     #$01
        sta     $01,s
        bra     NestB_DepositFood_CheckCarrying
        ; a pile below $13: grow it
NestB_DepositFood_NotStore:  cmp     #$13
        bcs     NestB_DepositFood_CheckCarrying
        inc     a:ABS16(wBlackNestTerrain),x
        lda     #$01
        sta     $01,s
        ; count the food and clear the carry bit (kind 3 -> 2)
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
        ; age step: every 32 ticks while the colony is tiny, else every 128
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
        ; default: no caste (stays an egg)
        lda     #$FFFF
        sta     a:ABS16(wNestSt8EggCaste)
        lda     a:ABS16(wSimTick)
        and     a:ABS16(wNestSt8EggRateMask)
        bne     NestSt8_Egg_Done
        ; age++; hatch at 8
        inc     a:ABS16(wNestSt8EggFlags)
        lda     a:ABS16(wNestSt8EggFlags)
        and     #$000F
        cmp     #$0008
        bne     NestSt8_Egg_Done
        ; automatic caste mix: Rand(2..50) > wNurseRatio -> egg dies (counted lost)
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
        ; hatch: kind = wEggCaste, state 1 for workers, else PickNextState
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
        ; the queen's tail (kind 13) only follows the head
        ldx     a:ABS16(wNestDoQueenArgX)
        ldy     a:ABS16(wNestDoQueenArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestSt9QueenCellIndex)
        lda     a:ABS16(wNestDoQueenArgKind)
        cmp     #$000C
        beq     NestSt9_Queen_QueenHead
        jmp     NestSt9_Queen_NotHead

        ; head: acts once every 64 frames
NestSt9_Queen_QueenHead:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$003F
        bne     NestSt9_Queen_NoMove
        ; no colony energy: the queen dies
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
NestSt9_Queen_HaveEnergy:  ldx     a:ABS16(wNestDoQueenArgX)
        ldy     a:ABS16(wNestDoQueenArgY)
        lda     a:ABS16(wNestDoQueenArgFlags)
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
        ldx     a:ABS16(wNestDoQueenArgX)
        ldy     a:ABS16(wNestDoQueenArgY)
        jsl     NestB_CheckBehind
        cmp     #$0000
        beq     NestSt9_Queen_NotBehind
        ; tail lost: the head goes too (wBlackQueenInNest--)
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
        ; head gone: the tail vanishes as well
        lda     a:ABS16(wBlackQueenInNest)
        beq     NestSt9_Queen_MaybeLay
        ldx     a:ABS16(wNestDoQueenArgX)
        ldy     a:ABS16(wNestDoQueenArgY)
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
        ; the lay cell is one step behind the tail
NestSt9_Queen_MaybeLay:  lda     a:ABS16(wNestDoQueenArgFlags)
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
        beq     NestSt9_Queen_Done
        lda     a:ABS16(wNestSt9QueenLayX)
        sta     a:ABS16(wBlackQueenLayX)
        lda     a:ABS16(wNestSt9QueenLayY)
        sta     a:ABS16(wBlackQueenLayY)
        ; every 16 ticks, Rand(128) < energy: lay an egg and pay for it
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
        ; result -1 = already there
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
        ; start distance; 0 -> done
        jsl     DistSq
        sta     a:ABS16(wNestStepTowardBestDist)
        cmp     #$0000
        bne     Nest_StepToward_NotThere
        jmp     Nest_StepToward_Done

Nest_StepToward_NotThere:  bpl     Nest_StepToward_Scan
        ; jmp Nest_StepToward_Done, kept as raw bytes (never taken: DistSq is never negative)
        .byte   $4C
        .byte   $1C
        .byte   $D1
        ; fallback heading -2 = none
Nest_StepToward_Scan:  lda     #$FFFE
        sta     a:ABS16(wNestStepTowardFallback)
        lda     #$0000
        sta     a:ABS16(wNestStepTowardHeading)
        ; try all 8 headings
Nest_StepToward_Loop:  lda     a:ABS16(wNestStepTowardHeading)
        cmp     #$0008
        bne     Nest_StepToward_TryHeading
        jmp     Nest_StepToward_ScanDone

Nest_StepToward_TryHeading:  asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestStepTowardArgY)
        sta     a:ABS16(wNestStepTowardNextY)
        tay
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestStepTowardArgX)
        sta     a:ABS16(wNestStepTowardNextX)
        ; skip impassable and pebble cells
        tax
        lda     a:ABS16(wNestStepTowardArgLayer)
        jsl     ::Bank03::Cell_GetTerrain
        sta     a:ABS16(wNestStepTowardTerrain)
        ldx     a:ABS16(wNestStepTowardNextX)
        ldy     a:ABS16(wNestStepTowardNextY)
        lda     a:ABS16(wNestStepTowardArgLayer)
        jsl     ::Bank03::Cell_IsPassable
        cmp     #$0000
        beq     Nest_StepToward_NextHeading
        ldx     a:ABS16(wNestStepTowardTerrain)
        lda     a:ABS16(wNestStepTowardArgLayer)
        jsl     ::Bank03::Tile_IsPebble
        cmp     #$0000
        bne     Nest_StepToward_NextHeading
        ; keep only headings that get closer
        lda     a:ABS16(wNestStepTowardNextX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wNestStepTowardNextY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wNestStepTowardArgTargetX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wNestStepTowardArgTargetY)
        sta     a:ABS16(wDirToY)
        jsl     DistSq
        sta     a:ABS16(wNestStepTowardDist)
        cmp     a:ABS16(wNestStepTowardBestDist)
        bcs     Nest_StepToward_NextHeading
        ; free and open cell: best heading; occupied: remember as the fallback
        ldx     a:ABS16(wNestStepTowardNextX)
        ldy     a:ABS16(wNestStepTowardNextY)
        lda     a:ABS16(wNestStepTowardArgLayer)
        jsl     ::Bank03::Cell_GetOccupant
        cmp     #$0000
        beq     Nest_StepToward_CellFree
        bpl     Nest_StepToward_Fallback
Nest_StepToward_CellFree:  ldx     a:ABS16(wNestStepTowardNextX)
        ldy     a:ABS16(wNestStepTowardNextY)
        lda     a:ABS16(wNestStepTowardArgLayer)
        jsl     ::Bank03::Cell_IsOpen
        cmp     #$0000
        beq     Nest_StepToward_Fallback
        lda     a:ABS16(wNestStepTowardHeading)
        sta     a:ABS16(wNestStepTowardArgA)
        bra     Nest_StepToward_SaveDist
Nest_StepToward_Fallback:  lda     a:ABS16(wNestStepTowardHeading)
        sta     a:ABS16(wNestStepTowardFallback)
Nest_StepToward_SaveDist:  lda     a:ABS16(wNestStepTowardDist)
        sta     a:ABS16(wNestStepTowardBestDist)
Nest_StepToward_NextHeading:  inc     a:ABS16(wNestStepTowardHeading)
        jmp     Nest_StepToward_Loop

        ; no free heading: return the fallback (-2 if none)
Nest_StepToward_ScanDone:  lda     a:ABS16(wNestStepTowardArgA)
        bpl     Nest_StepToward_Done
        lda     a:ABS16(wNestStepTowardFallback)
        sta     a:ABS16(wNestStepTowardArgA)
Nest_StepToward_Done:  lda     a:ABS16(wNestStepTowardArgA)
        rtl
; Black queen head: steps toward the dug-cell centroid (wBlackDugCentroidX/Y) via Nest_StepToward and
; drags its tail along. A = flags, X,Y = cell. Returns A = 1 if it moved, 0 if arrived or blocked.
NestB_MoveToTarget:
        ; set up Nest_StepToward on layer 2 (black nest), target = dug centroid
        sta     a:ABS16(wNestBMoveToTargetArgA)
        stx     a:ABS16(wNestBMoveToTargetArgX)
        stx     a:ABS16(wNestStepTowardArgX)
        sty     a:ABS16(wNestBMoveToTargetArgY)
        sty     a:ABS16(wNestStepTowardArgY)
        lda     #$0002
        sta     a:ABS16(wNestStepTowardArgLayer)
        lda     a:ABS16(wBlackDugCentroidX)
        sta     a:ABS16(wNestStepTowardArgTargetX)
        lda     a:ABS16(wBlackDugCentroidY)
        sta     a:ABS16(wNestStepTowardArgTargetY)
        jsl     Nest_StepToward
        sta     a:ABS16(wNestBMoveToTargetDir)
        cmp     #$0000
        bpl     NestB_MoveToTarget_Stepping
        ; -1: arrived; -2: random heading
        cmp     #$FFFF
        bne     NestB_MoveToTarget_HaveDir
        lda     #$0000
        rtl
NestB_MoveToTarget_HaveDir:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        sta     a:ABS16(wNestBMoveToTargetDir)
        ; near the top (y < 3) only headings 3-5 (downward) are taken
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

        ; moved: clear the cell behind it (where the tail was)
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
        ; find the tail (kind 13, $68+heading) there and pull it into the head's old cell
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
        ; child flags = parent flags + 8 (next kind)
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
        lda     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        cmp     a:ABS16(wNestCheckAheadMarker)
        bne     NestB_CheckAhead_CheckCreature
        lda     #$0000
        rtl
NestB_CheckAhead_CheckCreature:  ldx     a:ABS16(wNestCheckAheadX)
        ldy     a:ABS16(wNestCheckAheadY)
        lda     a:ABS16(wNestCheckAheadMarker)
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
        lda     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        cmp     a:ABS16(wNestCheckBehindMarker)
        bne     NestB_CheckBehind_CheckCreature
        lda     #$0000
        rtl
NestB_CheckBehind_CheckCreature:
        ldx     a:ABS16(wNestCheckBehindX)
        ldy     a:ABS16(wNestCheckBehindY)
        lda     a:ABS16(wNestCheckBehindMarker)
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
        ; off the map (x > 63 or < 0, y > 63) -> 0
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
        ; terrain >= $1C (dirt, walls) blocks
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
        ; the yellow ant ($FF) there while it is hungry: join its recruits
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
        ; (only creatures with nest x < $80; always true)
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
        ; move: mark the new cell with flags+heading, clear the old one, update x/y/flags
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
; State 1, nurse. Kind 2 picks up an egg on its cell (becoming kind 1, egg kept in aux) and carries it
; down the exit gradient; then puts it back (Queen_LayEgg) and repicks. Idle nurses eat from the store
; (Rand(100) < energy) or repick every 16 frames. Steps via Nest_TryStep. (?) on the aux age bits.
NestSt1_Nurse:
        ; A-slot = current heading; aux = carried item (bits 3-7 kind, 0-2 heading)
        lda     a:ABS16(wNestDoNurseArgFlags)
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
        ldx     a:ABS16(wNestDoNurseArgX)
        ldy     a:ABS16(wNestDoNurseArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestSt1NurseCellIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        ; Temp2 = occupant of its own cell
        sta     a:ABS16(wNestSt1NurseTemp2)
        lda     a:ABS16(wNestSt1NurseTemp3)
        and     #$00F8
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wNestSt1NurseTemp1)
        ; kind 1 = a worker carrying an egg; kind 2 = an empty worker
        lda     a:ABS16(wNestDoNurseArgKind)
        cmp     #$0001
        beq     NestSt1_Nurse_Kind1
        jmp     NestSt1_Nurse_NotKind1

        ; kind 1 with an egg: carry it down the exit gradient to the deep nest
NestSt1_Nurse_Kind1:  lda     a:ABS16(wNestSt1NurseTemp1)
        bne     NestSt1_Nurse_Kind1Carrying
        ldx     a:ABS16(wNestDoNurseArgX)
        ldy     a:ABS16(wNestDoNurseArgY)
        lda     a:ABS16(wNestDoNurseArgFlags)
        and     #$0007
        jsl     Nest_FollowGradient
        sta     a:ABS16(wNestSt1NurseArgA)
        bmi     NestSt1_Nurse_NoGradient
        jmp     NestSt1_Nurse_Step

        ; bottom reached: mark the egg as hatching-age 1 (aux kind 1)
NestSt1_Nurse_NoGradient:  ldx     a:ABS16(wSweepIndex)
        lda     a:ABS16(wNestSt1NurseTemp0)
        ora     #$0008
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestAux),x
        rep     #$20
        .a16
        jmp     NestSt1_Nurse_Step

        ; kind 1 with an older brood item: put it down on a free cell
NestSt1_Nurse_Kind1Carrying:  lda     a:ABS16(wNestSt1NurseTemp2)
        beq     NestSt1_Nurse_DropCarried
        cmp     #$0008
        beq     NestSt1_Nurse_Kind1FindDir
        bcc     NestSt1_Nurse_Kind1FindDir
        ; drop: kind back to 2, egg re-laid on its cell, aux = 8, new state
NestSt1_Nurse_DropCarried:  ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        clc
        adc     #$08
        sta     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestDoNurseArgX)
        ldy     a:ABS16(wNestDoNurseArgY)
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
        lda     a:ABS16(wNestDoNurseArgKind)
        jsl     PickNextState_Black
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
NestSt1_Nurse_Kind1FindDir:  .a16
        ldx     a:ABS16(wNestDoNurseArgX)
        ldy     a:ABS16(wNestDoNurseArgY)
        lda     a:ABS16(wNestDoNurseArgFlags)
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

        ; still has an aux item: forget it every 8 frames, climb the gradient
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
        ldx     a:ABS16(wNestDoNurseArgX)
        ldy     a:ABS16(wNestDoNurseArgY)
        lda     a:ABS16(wNestDoNurseArgFlags)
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

        ; empty: an egg (occupant < 8) on its cell -> pick it up
NestSt1_Nurse_Kind2Empty:  lda     a:ABS16(wNestSt1NurseTemp2)
        beq     NestSt1_Nurse_NothingToPick
        cmp     #$0008
        bcs     NestSt1_Nurse_NothingToPick
        ldx     a:ABS16(wNestDoNurseArgX)
        ldy     a:ABS16(wNestDoNurseArgY)
        lda     a:ABS16(wNestSt1NurseTemp2)
        jsl     NestB_FindCreatureAt
        sta     a:ABS16(wNestSt1NurseFoundSlot)
        bpl     NestSt1_Nurse_PickUpCreature
        jmp     NestSt1_Nurse_PickUpDone

        ; remove the egg's slot, become kind 1 and keep the egg in aux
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
        ; nothing to pick: Rand(100) < energy -> eat from the store
NestSt1_Nurse_NothingToPick:  lda     #$0064
        jsl     Rand
        cmp     a:ABS16(wBlackColonyEnergy)
        bcs     NestSt1_Nurse_NoEat
        ldx     a:ABS16(wNestDoNurseArgX)
        ldy     a:ABS16(wNestDoNurseArgY)
        jsl     NestB_EatStoredFood
        bra     NestSt1_Nurse_Kind2Done
        ; else every 16 frames pick a new state
NestSt1_Nurse_NoEat:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$000F
        bne     NestSt1_Nurse_Kind2Done
        lda     a:ABS16(wNestDoNurseArgKind)
        jsl     PickNextState_Black
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
NestSt1_Nurse_Kind2Done:  .a16
        lda     a:ABS16(wNestDoNurseArgFlags)
        and     #$0007
        sta     a:ABS16(wNestSt1NurseArgA)
NestSt1_Nurse_PickUpDone:  bra     NestSt1_Nurse_Step
        ; other kinds: eat or repick the same way
NestSt1_Nurse_OtherKind:  lda     #$0064
        jsl     Rand
        cmp     a:ABS16(wBlackColonyEnergy)
        bcs     NestSt1_Nurse_NoEat2
        ldx     a:ABS16(wNestDoNurseArgX)
        ldy     a:ABS16(wNestDoNurseArgY)
        jsl     NestB_EatStoredFood
        bra     NestSt1_Nurse_Step
NestSt1_Nurse_NoEat2:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$000F
        bne     NestSt1_Nurse_Step
        lda     a:ABS16(wNestDoNurseArgKind)
        jsl     PickNextState_Black
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
NestSt1_Nurse_Step:  .a16
        ldx     a:ABS16(wNestDoNurseArgX)
        ldy     a:ABS16(wNestDoNurseArgY)
        lda     a:ABS16(wNestSt1NurseArgA)
        jsl     Nest_TryStep
        cmp     #$0000
        bne     NestSt1_Nurse_Done
        ldx     a:ABS16(wNestDoNurseArgX)
        ldy     a:ABS16(wNestDoNurseArgY)
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        jsl     Nest_TryStep
NestSt1_Nurse_Done:  rtl
; Eats one unit from a black food store tile ($10-$13), lowering it, and feeds the colony
; energy (up to 100) every few meals.
NestB_EatStoredFood:
        ; only on a food-store tile ($10-$13)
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
        ; one unit less; the last unit ($10) leaves a random tunnel tile 0-7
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
        ; every (population+soldiers)/16 meals (in steps of 5) -> energy +1, max 100
NestB_EatStoredFood_NoFood:  lda     a:ABS16(wBlackMealCounter)
        clc
        adc     #$0005
        sta     a:ABS16(wBlackMealCounter)
        lda     a:ABS16(wBlackPopulation)
        clc
        adc     a:ABS16(wBlackSoldiers)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     a:ABS16(wBlackMealCounter)
        bcs     NestB_EatStoredFood_Done
        stz     a:ABS16(wBlackMealCounter)
        lda     a:ABS16(wBlackColonyEnergy)
        cmp     #$0064
        bcs     NestB_EatStoredFood_Done
        inc     a:ABS16(wBlackColonyEnergy)
NestB_EatStoredFood_Done:  rtl
; Same as NestB_EatStoredFood without the range check.
NestB_EatStoredFood2:
        ; no tile-range check: callers are on a store already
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
NestB_EatStoredFood2_NoFood:  lda     a:ABS16(wBlackMealCounter)
        clc
        adc     #$0005
        sta     a:ABS16(wBlackMealCounter)
        lda     a:ABS16(wBlackPopulation)
        clc
        adc     a:ABS16(wBlackSoldiers)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     a:ABS16(wBlackMealCounter)
        bcs     NestB_EatStoredFood2_Done
        stz     a:ABS16(wBlackMealCounter)
        lda     a:ABS16(wBlackColonyEnergy)
        cmp     #$0064
        bcs     NestB_EatStoredFood2_Done
        inc     a:ABS16(wBlackColonyEnergy)
NestB_EatStoredFood2_Done:  rtl
; X,Y = black nest food tile: takes one unit (tile-1; an empty \$10 tile becomes random tunnel 0-7) and
; decrements wBlackNestFood. No energy change here.
Nest_TakeFood:
        ; one unit off the tile; $10 (last) becomes random tunnel 0-7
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
; Counts down wBlackMealCounter; on expiry reloads it with wBlackPopulation/32 and takes one point
; of wBlackColonyEnergy (unless wBlackEnergyDrainOff). Called per egg laid.
NestB_EnergyDrain:
        ; timer runs out: reload with population/32 and drain one energy
        dec     a:ABS16(wBlackMealCounter)
        lda     a:ABS16(wBlackMealCounter)
        bpl     NestB_EnergyDrain_Done
        lda     a:ABS16(wBlackPopulation)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wBlackMealCounter)
        lda     a:ABS16(wBlackColonyEnergy)
        ; unless energy draining is off (wBlackEnergyDrainOff)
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
        ; carry food down the exit gradient
        ldx     a:ABS16(wNestSt3StoreFoodArgX)
        ldy     a:ABS16(wNestSt3StoreFoodArgY)
        lda     a:ABS16(wNestSt3StoreFoodArgA)
        and     #$0007
        jsl     Nest_FollowGradient
        sta     a:ABS16(wNestSt3StoreFoodDir)
        bmi     NestSt3_StoreFood_Deposit
        ; at the bottom, or every 16 frames: drop it here
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$000F
        bne     NestSt3_StoreFood_Move
NestSt3_StoreFood_Deposit:  ldx     a:ABS16(wNestSt3StoreFoodArgX)
        ldy     a:ABS16(wNestSt3StoreFoodArgY)
        jsl     NestB_DepositFood
        ; Rand(100) > energy: eat one unit on the spot
        lda     #$0064
        jsl     Rand
        cmp     a:ABS16(wBlackColonyEnergy)
        beq     NestSt3_StoreFood_Repick
        bcc     NestSt3_StoreFood_Repick
        ldx     a:ABS16(wNestSt3StoreFoodArgX)
        ldy     a:ABS16(wNestSt3StoreFoodArgY)
        jsl     NestB_EatStoredFood2
        ; stored: pick a new state for its (now empty) kind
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
        ; not yet: turn to the gradient heading and step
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
        ; vacate its cell; a red ant or a hostile yellow ant ahead -> fight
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
        ; only workers (2) and soldiers (6) dig; others pick a new state
        ldx     a:ABS16(wNestDoDigArgX)
        ldy     a:ABS16(wNestDoDigArgY)
        jsl     MapIndex64
        stx     a:ABS16(wNestDigCellIndex)
        lda     a:ABS16(wNestDoDigArgCaste)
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
        ; head down the exit gradient (random heading at the bottom)
NestSt4_Dig_Digger:  ldx     a:ABS16(wNestDoDigArgX)
        ldy     a:ABS16(wNestDoDigArgY)
        lda     a:ABS16(wNestDoDigArgFlags)
        and     #$0007
        jsl     Nest_FollowGradient
        bpl     NestSt4_Dig_HaveDir
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
NestSt4_Dig_HaveDir:  sta     a:ABS16(wNestDigHeading)
        lda     a:ABS16(wNestDoDigArgFlags)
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
        ; bottom row (y = 63): give up, new state
        lda     a:ABS16(wNestDoDigArgY)
        cmp     #$003F
        bne     NestSt4_Dig_NotBottomRow
        lda     a:ABS16(wNestDoDigArgCaste)
        jsl     PickNextState_Black
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
        .a16
        rtl
NestSt4_Dig_NotBottomRow:  lda     a:ABS16(wNestDigHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestDoDigArgX)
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
        adc     a:ABS16(wNestDoDigArgY)
        sta     a:ABS16(wNestDigTargetY)
        cmp     #$003F
        beq     NestSt4_Dig_YClamped
        bcc     NestSt4_Dig_YClamped
        rtl
NestSt4_Dig_YClamped:  cmp     #$0001
        bcs     NestSt4_Dig_NotTopRow
        lda     a:ABS16(wNestDoDigArgX)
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
        ; soil ahead: dig it; dug -> kind+3 (excited, 2 -> 5) and state 5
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
        ; soil it can't dig: new state
NestSt4_Dig_CantDig:  lda     a:ABS16(wNestDoDigArgCaste)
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
        ; bug: re-reads its own (just cleared) cell instead of the target, so the fight check never fires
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
        ; (dead) fight a red or hostile yellow ant ahead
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
        ; frame/2 & 63 > energy: eat from the store there
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$003F
        cmp     a:ABS16(wBlackColonyEnergy)
        beq     NestSt4_Dig_NoEat
        bcc     NestSt4_Dig_NoEat
        ldx     a:ABS16(wNestDigTargetX)
        ldy     a:ABS16(wNestDigTargetY)
        jsl     NestB_EatStoredFood
        ; every 4 frames: raise the exit gradient here (Nest_MarkExit)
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
        ; tile >= $30: a dead end; lower the gradient here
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
        ; excited workers/soldiers (5/9) start digging instead
        lda     a:ABS16(wNestStDefaultArgA)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wNestStDefaultKind)
        cmp     #$0005
        beq     NestSt_Default_Excited
        cmp     #$0009
        bne     NestSt_Default_Done2
NestSt_Default_Excited:  ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     #NEST_ST_DIG
        sta     a:ABS16(wBlackNestState),x
        rep     #$20
NestSt_Default_Done2:  .a16
        rtl
        ; soil < $30 also blocks
NestSt_Default_Passable:  jsl     IsSoilTile
        cmp     #$0000
        beq     NestSt_Default_NotSoil
        rtl
        ; vacate its cell; fight a red or hostile yellow ant ahead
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
        ; frame/2 & 63 > energy: eat from the store there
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
        ; $03,s = nest x (= surface row), $01,s = flags
        pha
        pha
        tax
        ldy     #$0000
        ; row-0 tile in this column is the exit ($18)?
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0018
        beq     Nest_ExitToSurface_AtExit
        jmp     Nest_ExitToSurface_NoExit

Nest_ExitToSurface_AtExit:  ldx     a:ABS16(wSweepIndex)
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
        ; this surface row has no black entrance yet: open one
        lda     $03,s
        jsl     Surf_OpenBlackEntrance
        ; surface creature at (entrance x, row) with random heading, same state and aux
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
        ; placed: clear its row-1 nest cell; A = 1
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

        ; no room on the surface: restore it in the nest, state 0; A = 0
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

        ; no exit here: lower the row-0 gradient
Nest_ExitToSurface_NoExit:  lda     $03,s
        tax
        ldy     #$0000
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestExitGradient),x
        beq     Nest_ExitToSurface_HaveGradient
        dec     a:ABS16(wBlackNestExitGradient),x
        ; odd frames: dig the soil to the left at row 1
Nest_ExitToSurface_HaveGradient:  rep     #$20
        .a16
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0001
        beq     Nest_ExitToSurface_DigRight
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
        ; even frames: dig the soil to the right at row 1
Nest_ExitToSurface_DigRight:  lda     $03,s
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
        ; then a random step from row 1 (?)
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
