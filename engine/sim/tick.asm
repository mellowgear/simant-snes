; engine/sim/tick.asm -- one sim tick and the scheduler

; One sim tick: bump the tick counter wSimTick ($7FE788), run the periodic jobs on tick&$3F and
; tick&$1F (SimScheduler), then every surface, black-nest and red-nest creature.
SimTick:
        inc     a:ABS16(wSimTick)
        lda     a:ABS16(wSimTick)
        cmp     #$1000
        beq     SimTick_NoWrap
        bcc     SimTick_NoWrap
        stz     a:ABS16(wSimTick)
SimTick_NoWrap:  inc     a:ABS16(wSimTickTemp0)
        bne     SimTick_NoCarry
        inc     a:ABS16(wSimTickTemp0+2)
SimTick_NoCarry:  lda     #$FFFF
        sta     a:ABS16(wSimTickTemp3)
        sta     a:ABS16(wSimTickTemp4)
        sta     a:ABS16(wSimTickTemp7)
        sta     a:ABS16(wSimTickTemp8)
        sta     a:ABS16(wSimTickTemp5)
        sta     a:ABS16(wSimTickTemp6)
        sta     a:ABS16(wSimTickTemp1)
        sta     a:ABS16(wSimTickTemp2)
        lda     a:ABS16(wSimTick)
        and     #$003F
        bne     SimTick_NoEnergyTick
        jsl     ColonyEnergyTick
SimTick_NoEnergyTick:  lda     a:ABS16(wSimTick)
        and     #$001F
        bne     SimTick_NoSchedule
        jsl     SimScheduler
SimTick_NoSchedule:  jsl     ::Bank03::Hazards_YardTick
        jsl     Rain_Tick
        jsl     ::Bank03::Antlion_TickAll
        jsl     ::Bank03::Spider_Tick
        lda     a:ABS16(wSimTick)
        and     #$0001
        bne     SimTick_NoCaterpillar
        jsl     ::Bank03::Caterpillar_Tick
SimTick_NoCaterpillar:  jsl     ColonyTick_All
        jsl     ResetStateCounts
        jsl     Surf_RunAll
        jsl     NestB_RunAll
        jsl     NestC_RunAll
        jsl     ::Bank03::YA_Tick
        jsl     TallyStateGroups
        jsl     ::Bank03::YA_CommandStep
        lda     z:SIMDP(wGameMode)
        cmp     #$0000
        bne     SimTick_NotTutorial
        jsl     ::Bank04::TutorialTimerTick
SimTick_NotTutorial:  jsl     ::Bank04::TutorialSimTick
        rtl
; Called when tick&31 == 0. 4-phase cycle on (tick>>5)&3: compaction (CompactSurface/Nest),
; population counts and colony upkeep.
SimScheduler:
        lda     a:ABS16(wSimTick)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        and     #$0003
        bne     SimScheduler_NotPhase0
        jsl     CompactSurface
        jsl     CountPopulations
        jsl     ::Bank03::Yard_RecordHistory
        bra     SimScheduler_Done
SimScheduler_NotPhase0:  cmp     #$0001
        bne     SimScheduler_NotPhase1
        jsl     CompactNestB
        jsl     ::Bank03::Scent_SeedBlackNestEntrances
        jsl     ::Bank03::Scent_DecayBlackNest
        jsl     ::Bank03::Scent_HalveBlackTrail
        bra     SimScheduler_Done
SimScheduler_NotPhase1:  cmp     #$0002
        bne     SimScheduler_Phase3
        jsl     CountPopulations
        jsl     ::Bank03::Yard_RecordHistory
        bra     SimScheduler_Done
SimScheduler_Phase3:  jsl     CompactNestC
        jsl     ::Bank03::Scent_SeedRedNestEntrances
        jsl     ::Bank03::Scent_DecayRedNest
        jsl     ::Bank03::Scent_HalveRedTrail
SimScheduler_Done:  rtl
; Clears the per-state surface counters (black and red) and counts down both breeding seasons.
ResetStateCounts:
        ldx     #$0000
ResetStateCounts_Loop:  cpx     #$0028
        beq     ResetStateCounts_CountsCleared
        stz     a:ABS16(wSurfaceStateCountBlack),x
        stz     a:ABS16(wSurfaceStateCountRed),x
        inx
        inx
        bra     ResetStateCounts_Loop
ResetStateCounts_CountsCleared:  lda     a:ABS16(wBreedSeasonBlack)
        beq     ResetStateCounts_BlackSeasonOver
        dec     a:ABS16(wBreedSeasonBlack)
ResetStateCounts_BlackSeasonOver:  lda     a:ABS16(wBreedSeasonRed)
        beq     ResetStateCounts_Done
        dec     a:ABS16(wBreedSeasonRed)
ResetStateCounts_Done:  rtl
; Folds the per-state surface counts into the group totals at $7F:E7AE.. (wBlackGroupForage...).
TallyStateGroups:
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
        sta     a:ABS16(wTallyStateGroupsTemp0)
        lda     a:ABS16(wSurfaceStateCountBlack+$18)
        sta     a:ABS16(wTallyStateGroupsTemp1)
        lda     a:ABS16(wBlackRecruitCount)
        sta     a:ABS16(wBlackRecruitTally)
        lda     a:ABS16(wSurfaceStateCountRed+4)
        clc
        adc     a:ABS16(wSurfaceStateCountRed+6)
        sta     a:ABS16(wTallyStateGroupsTemp2)
        lda     a:ABS16(wSurfaceStateCountRed+8)
        clc
        adc     a:ABS16(wSurfaceStateCountRed+$A)
        sta     a:ABS16(wTallyStateGroupsTemp3)
        lda     a:ABS16(wSurfaceStateCountRed+2)
        sta     a:ABS16(wTallyStateGroupsTemp4)
        lda     a:ABS16(wSurfaceStateCountRed+$E)
        sta     a:ABS16(wTallyStateGroupsTemp5)
        lda     a:ABS16(wSurfaceStateCountRed+$18)
        sta     a:ABS16(wTallyStateGroupsTemp6)
        lda     a:ABS16(wSurfaceStateCountRed+$C)
        sta     a:ABS16(wRedRecruitTally)
        lda     a:ABS16(wKindCounts+8)
        cmp     #$0001
        bcs     TallyStateGroups_Done
        jsl     ::Bank03::RedLeader_Spawn
TallyStateGroups_Done:  rtl
; Drains both colony energies by one (black only while $7F:EB4C is 0) and checks the surface food.
ColonyEnergyTick:
        lda     a:ABS16(wBlackEnergyDrainOff)
        bne     ColonyEnergyTick_BlackDone
        dec     a:ABS16(wBlackColonyEnergy)
        bpl     ColonyEnergyTick_BlackDone
        stz     a:ABS16(wBlackColonyEnergy)
ColonyEnergyTick_BlackDone:  dec     a:ABS16(wRedColonyEnergy)
        bpl     ColonyEnergyTick_RedDone
        stz     a:ABS16(wRedColonyEnergy)
ColonyEnergyTick_RedDone:  lda     a:ABS16(wSurfaceFood)
        bmi     ColonyEnergyTick_ScatterFood
        cmp     a:ABS16(wColonyEnergyTickTemp0)
        bcs     ColonyEnergyTick_Done
ColonyEnergyTick_ScatterFood:  lda     #$0096
        ldx     #$0001
        jsl     ::Bank03::Sim_ScatterFoodCluster
        lda     a:ABS16(wColonyEnergyTickTemp1)
        sta     a:ABS16(wColonyEnergyTickTemp0)
ColonyEnergyTick_Done:  rtl
