; engine/sim/tick.asm -- one sim tick and the scheduler

; One sim tick: bump the tick counter wSimTick ($7FE788), run the periodic jobs on tick&$3F and
; tick&$1F (SimScheduler), then every surface, black-nest and red-nest creature.
; tick counter wraps after $1000
SimTick:
        inc     a:ABS16(wSimTick)
        lda     a:ABS16(wSimTick)
        cmp     #$1000
        beq     SimTick_NoWrap
        bcc     SimTick_NoWrap
        stz     a:ABS16(wSimTick)
; 32-bit total tick count
SimTick_NoWrap:  inc     a:ABS16(wTotalTicks)
        bne     SimTick_NoCarry
        inc     a:ABS16(wTotalTicks+2)
; clear the per-tick $FFFF slots (never read)
SimTick_NoCarry:  lda     #$FFFF
        sta     a:ABS16(wTickResetE912)
        sta     a:ABS16(wTickResetE914)
        sta     a:ABS16(wTickResetE922)
        sta     a:ABS16(wTickResetE924)
        sta     a:ABS16(wTickResetE91A)
        sta     a:ABS16(wTickResetE91C)
        sta     a:ABS16(wTickResetE90A)
        sta     a:ABS16(wTickResetE90C)
        ; every 64 ticks: colony energy drain, food refill
        lda     a:ABS16(wSimTick)
        and     #$003F
        bne     SimTick_NoEnergyTick
        jsl     ColonyEnergyTick
; every 32 ticks: compaction, censuses, scent upkeep
SimTick_NoEnergyTick:  lda     a:ABS16(wSimTick)
        and     #$001F
        bne     SimTick_NoSchedule
        jsl     SimScheduler
; every-tick hazards (yard, rain, antlions, spider); caterpillar on even ticks
SimTick_NoSchedule:  jsl     ::Bank03::Hazards_YardTick
        jsl     Rain_Tick
        jsl     ::Bank03::Antlion_TickAll
        jsl     ::Bank03::Spider_Tick
        lda     a:ABS16(wSimTick)
        and     #$0001
        bne     SimTick_NoCaterpillar
        jsl     ::Bank03::Caterpillar_Tick
; then every creature: colonies, surface, both nests, yellow ant
SimTick_NoCaterpillar:  jsl     ColonyTick_All
        jsl     ResetStateCounts
        jsl     Surf_RunAll
        jsl     NestB_RunAll
        jsl     NestC_RunAll
        jsl     ::Bank03::YA_Tick
        jsl     TallyStateGroups
        jsl     ::Bank03::YA_CommandStep
        ; tutorial (GameMode 0) only
        lda     z:SIMDP(wGameMode)
        cmp     #$0000
        bne     SimTick_NotTutorial
        jsl     ::Bank04::TutorialTimerTick
SimTick_NotTutorial:  jsl     ::Bank04::TutorialSimTick
        rtl
; Called every 32 ticks. 4-phase cycle on (tick>>5)&3: compaction (CompactSurface/Nest), population
; census (CountPopulations), and the black/red nest-scent and trail upkeep in bank $03.
; In: wSimTick. Changes: creature tables (compacted), scent layers, census RAM.
SimScheduler:
        ; phase = (tick >> 5) & 3
        lda     a:ABS16(wSimTick)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        and     #$0003
        bne     SimScheduler_NotPhase0
        ; phase 0: compact surface, census
        jsl     CompactSurface
        jsl     CountPopulations
        jsl     ::Bank03::Yard_RecordHistory
        bra     SimScheduler_Done
SimScheduler_NotPhase0:  cmp     #$0001
        bne     SimScheduler_NotPhase1
        ; phase 1: black nest compaction and scent upkeep
        jsl     CompactNestB
        jsl     ::Bank03::Scent_SeedBlackNestEntrances
        jsl     ::Bank03::Scent_DecayBlackNest
        jsl     ::Bank03::Scent_HalveBlackTrail
        bra     SimScheduler_Done
SimScheduler_NotPhase1:  cmp     #$0002
        bne     SimScheduler_Phase3
        ; phase 2: census only
        jsl     CountPopulations
        jsl     ::Bank03::Yard_RecordHistory
        bra     SimScheduler_Done
; phase 3: red nest compaction and scent upkeep
SimScheduler_Phase3:  jsl     CompactNestC
        jsl     ::Bank03::Scent_SeedRedNestEntrances
        jsl     ::Bank03::Scent_DecayRedNest
        jsl     ::Bank03::Scent_HalveRedTrail
SimScheduler_Done:  rtl
; Clears the per-state surface counters (black and red) and counts down both breeding seasons.
ResetStateCounts:
        ; 20 states x 2 colonies
        ldx     #$0000
ResetStateCounts_Loop:  cpx     #$0028
        beq     ResetStateCounts_CountsCleared
        stz     a:ABS16(wSurfaceStateCountBlack),x
        stz     a:ABS16(wSurfaceStateCountRed),x
        inx
        inx
        bra     ResetStateCounts_Loop
; breeding seasons count down to 0
ResetStateCounts_CountsCleared:  lda     a:ABS16(wBreedSeasonBlack)
        beq     ResetStateCounts_BlackSeasonOver
        dec     a:ABS16(wBreedSeasonBlack)
ResetStateCounts_BlackSeasonOver:  lda     a:ABS16(wBreedSeasonRed)
        beq     ResetStateCounts_Done
        dec     a:ABS16(wBreedSeasonRed)
ResetStateCounts_Done:  rtl
; Folds the per-state surface counts into the group totals at $7F:E7AE.. (wBlackGroupForage...).
; In: wSurfaceStateCount* (filled by Surf_RunAll). Out: wBlackGroup*, wRedGroup*, recruit tallies.
TallyStateGroups:
        ; forage = states 2+3, dig = states 4+5, nurse = state 1
        lda     a:ABS16(wSurfaceStateCountBlack+4)
        clc
        adc     a:ABS16(wSurfaceStateCountBlack+6)
        sta     a:ABS16(wBlackGroupForage)
        lda     a:ABS16(wSurfaceStateCountBlack+8)
        clc
        adc     a:ABS16(wBlackState5Count)
        sta     a:ABS16(wBlackGroupDig)
        lda     a:ABS16(wSurfaceStateCountBlack+2)
        sta     a:ABS16(wBlackGroupNurse)
        lda     a:ABS16(wSurfaceStateCountBlack+$E)
        sta     a:ABS16(wBlackGroupRaid)
        lda     a:ABS16(wSurfaceStateCountBlack+$18)
        sta     a:ABS16(wBlackGroupState12)
        lda     a:ABS16(wBlackRecruitCount)
        sta     a:ABS16(wBlackRecruitTally)
        ; red twins of the above
        lda     a:ABS16(wSurfaceStateCountRed+4)
        clc
        adc     a:ABS16(wSurfaceStateCountRed+6)
        sta     a:ABS16(wRedGroupForage)
        lda     a:ABS16(wSurfaceStateCountRed+8)
        clc
        adc     a:ABS16(wSurfaceStateCountRed+$A)
        sta     a:ABS16(wRedGroupDig)
        lda     a:ABS16(wSurfaceStateCountRed+2)
        sta     a:ABS16(wRedGroupNurse)
        lda     a:ABS16(wSurfaceStateCountRed+$E)
        sta     a:ABS16(wRedGroupRaid)
        lda     a:ABS16(wSurfaceStateCountRed+$18)
        sta     a:ABS16(wRedGroupState12)
        lda     a:ABS16(wSurfaceStateCountRed+$C)
        sta     a:ABS16(wRedRecruitTally)
        ; no black kind-4 creatures -> spawn the red leader (?)
        lda     a:ABS16(wKindCounts+8)
        cmp     #$0001
        bcs     TallyStateGroups_Done
        jsl     ::Bank03::RedLeader_Spawn
TallyStateGroups_Done:  rtl
; Drains both colony energies by one (black only while $7F:EB4C is 0) and checks the surface food.
; Then refills food: if wSurfaceFood < wFoodRefillFloor, scatter a food cluster (Sim_ScatterAntsCluster).
ColonyEnergyTick:
        ; energy floors at 0
        lda     a:ABS16(wBlackEnergyDrainOff)
        bne     ColonyEnergyTick_BlackDone
        dec     a:ABS16(wBlackColonyEnergy)
        bpl     ColonyEnergyTick_BlackDone
        stz     a:ABS16(wBlackColonyEnergy)
ColonyEnergyTick_BlackDone:  dec     a:ABS16(wRedColonyEnergy)
        bpl     ColonyEnergyTick_RedDone
        stz     a:ABS16(wRedColonyEnergy)
; surface food short (or negative): scatter $96-sized cluster, reset the floor
ColonyEnergyTick_RedDone:  lda     a:ABS16(wSurfaceFood)
        bmi     ColonyEnergyTick_ScatterFood
        cmp     a:ABS16(wFoodRefillFloor)
        bcs     ColonyEnergyTick_Done
ColonyEnergyTick_ScatterFood:  lda     #$0096
        ldx     #$0001
        jsl     ::Bank03::Sim_ScatterAntsCluster
        lda     a:ABS16(wLevelFoodRefillFloor)
        sta     a:ABS16(wFoodRefillFloor)
ColonyEnergyTick_Done:  rtl
