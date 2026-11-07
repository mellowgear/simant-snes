; engine/sim/colony.asm -- colony upkeep (breeding season, energy)

; Starts the fly-away sprite for a breeder leaving on its mating flight (St16_MatingFlight). 
; QueueSplashSprite and YA_RefillEnergy follow.
; In: A = sprite id (?), X = x, Y = y (tiles). Queued in the 8-entry ring at $0BA0 (index $A3)
; only when within 16x12 tiles of the camera ($010C/$010D).
FlyAwaySprite:
        phy
        phx
        pha
        sep     #$20
        .a8
        txa
        sec
        sbc     f:$010C
        cmp     #$10
        bcs     FlyAwaySprite_OffScreen
        tya
        sec
        sbc     f:$010D
        cmp     #$0C
        bcs     FlyAwaySprite_OffScreen
        ldx     $A3
        lda     $01,s
        sta     f:$0BA0,x
        inx
        lda     $03,s
        sta     f:$0BA0,x
        inx
        tya
        sta     f:$0BA0,x
        inx
        inx
        rep     #$20
        .a16
        txa
        and     #$001F
        sta     $A3
FlyAwaySprite_OffScreen:  rep     #$20
        pla
        plx
        ply
        rtl
; (jsr from Rain_DropAgain) Y = raindrop index: queues a splash sprite at wRainDropX/wRainDropY if on screen.
QueueSplashSprite:  tay
        sep     #$20
        .a8
        lda     a:ABS16(wRainDropY),y
        sec
        sbc     f:$010D
        cmp     #$0C
        bcs     QueueSplashSprite_OffScreen
        lda     a:ABS16(wRainDropX),y
        sec
        sbc     f:$010C
        cmp     #$10
        bcs     QueueSplashSprite_OffScreen
        ldx     $9B
        lda     a:ABS16(wRainDropX),y
        sta     f:$0BE0,x
        inx
        lda     a:ABS16(wRainDropY),y
        sta     f:$0BE0,x
        inx
        rep     #$20
        .a16
        txa
        and     #$001F
        sta     $9B
QueueSplashSprite_OffScreen:  rep     #$20
        rts

; YA_RefillEnergy: plays sfx $20 and raises wYellowEnergy by 2 per frame up to 100
; (blocks the sim thread while it fills the status bar).
YA_RefillEnergy:
        lda     #$0020
        jsl     JmpPlaySfx3Long
YA_RefillEnergy_Loop:  lda     $B9
YA_RefillEnergy_WaitFrame:  cmp     $B9
        beq     YA_RefillEnergy_WaitFrame
        inc     a:ABS16(wYellowEnergy)
        inc     a:ABS16(wYellowEnergy)
        sep     #$20
        .a8
        lda     #$01
        sta     f:LOWRAM(wStatusBarField)
        rep     #$20
        .a16
        lda     #$0064
        cmp     a:ABS16(wYellowEnergy)
        bcs     YA_RefillEnergy_Loop
        sta     a:ABS16(wYellowEnergy)
        rtl
; Per-tick colony upkeep. Surface only: rally point wBlackRallyX/68 = yellow ant +-2 (the x is then
; overwritten with wYellowX unjittered) and wSpiderNearYellow = 1 if the spider is within 10 cells of it. Then
; Black/RedColonyTick -> behaviour rows, PickEggCaste, PickDefaultState.
ColonyTick_All:
        pha
        stz     a:ABS16(wSpiderNearYellow)
        lda     z:SIMDP(wYellowLayer)
        cmp     #$0001
        bne     ColonyTick_All_Ticks
        lda     #$0005
        jsl     Rand
        dec     a
        dec     a
        clc
        adc     z:SIMDP(wYellowX)
        sta     a:ABS16(wBlackRallyX)
        cmp     #$0000
        bpl     ColonyTick_All_XClampedLow
        stz     a:ABS16(wBlackRallyX)
ColonyTick_All_XClampedLow:  cmp     #$007F
        beq     ColonyTick_All_XClamped
        bcc     ColonyTick_All_XClamped
        lda     #$007F
        sta     a:ABS16(wBlackRallyX)
ColonyTick_All_XClamped:  lda     #$0005
        jsl     Rand
        dec     a
        dec     a
        clc
        adc     z:SIMDP(wYellowY)
        sta     a:ABS16(wBlackRallyY)
        cmp     #$0000
        bpl     ColonyTick_All_YClampedLow
        stz     a:ABS16(wBlackRallyY)
ColonyTick_All_YClampedLow:  cmp     #$003F
        beq     ColonyTick_All_YClamped
        bcc     ColonyTick_All_YClamped
        lda     #$003F
        sta     a:ABS16(wBlackRallyY)
ColonyTick_All_YClamped:  lda     z:SIMDP(wSpiderActive)
        beq     ColonyTick_All_Ticks
        lda     z:SIMDP(wSpiderPixelX)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wDirFromX)
        lda     z:SIMDP(wSpiderPixelY)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wDirFromY)
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wDirToX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wDirToY)
        jsl     DistSq
        cmp     #$0064
        bcs     ColonyTick_All_Ticks
        lda     #$0001
        sta     a:ABS16(wSpiderNearYellow)
ColonyTick_All_Ticks:  lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wBlackRallyX)
        jsl     BlackColonyTick
        sta     a:ABS16(wBlackBehaviorRow)
        jsl     RedColonyTick
        sta     a:ABS16(wRedBehaviorRow)
        jsl     PickEggCaste
        jsl     PickDefaultState
        ply
        rtl
; Black colony upkeep: in Full Game starts a breeding season (EVENT_MATING_FLIGHT) at
; population >= 100 with >= 20 breeders, and handles low colony energy.
; Returns A = black behaviour row for PickNextState (0 raid .. 5):
; 0 when starving (energy < 10) and black/2 > red, or black > 100 and black/3 > red (red queen home);
; 5 energy < 30; 4 energy < 50; 3 dug cells < population; 2 population*2 > dug cells; else 1.
BlackColonyTick:
        lda     z:SIMDP(wGameMode)
        cmp     #GAMEMODE_FULL
        bne     BlackColonyTick_NoMatingFlight
        lda     a:ABS16(wBlackPopulation)
        cmp     #$0064
        bcc     BlackColonyTick_NoMatingFlight
        lda     a:ABS16(wBlackMales)
        clc
        adc     a:ABS16(wBlackFemales)
        cmp     #$0014
        bcc     BlackColonyTick_NoMatingFlight
        lda     a:ABS16(wBreedSeasonBlack)
        bne     BlackColonyTick_SetSeason
        lda     #EVENT_MATING_FLIGHT
        jsl     PostMessage
BlackColonyTick_SetSeason:  lda     #$00C8
        sta     a:ABS16(wBreedSeasonBlack)
BlackColonyTick_NoMatingFlight:  lda     a:ABS16(wBlackColonyEnergy)
        cmp     #$000A
        bcs     BlackColonyTick_NoStarvingRaid
        lda     a:ABS16(wBlackPopulation)
        lsr     a
        cmp     a:ABS16(wRedPopulation)
        beq     BlackColonyTick_NoStarvingRaid
        bcc     BlackColonyTick_NoStarvingRaid
        lda     a:ABS16(wRedPopulation)
        beq     BlackColonyTick_NoStarvingRaid
        bmi     BlackColonyTick_NoStarvingRaid
        lda     a:ABS16(wRedQueenInNest)
        beq     BlackColonyTick_NoStarvingRaid
        bmi     BlackColonyTick_NoStarvingRaid
        lda     #$0000
        bra     BlackColonyTick_Done
BlackColonyTick_NoStarvingRaid:  lda     a:ABS16(wBlackColonyEnergy)
        cmp     #$001E
        bcs     BlackColonyTick_NotStarving
        lda     #$0005
        bra     BlackColonyTick_Done
BlackColonyTick_NotStarving:  cmp     #$0032
        bcs     BlackColonyTick_NotHungry
        lda     #$0004
        bra     BlackColonyTick_Done
BlackColonyTick_NotHungry:  lda     a:ABS16(wBlackDugCells)
        cmp     a:ABS16(wBlackPopulation)
        bcs     BlackColonyTick_NotUnderTarget
        lda     #$0003
        bra     BlackColonyTick_Done
BlackColonyTick_NotUnderTarget:  lda     a:ABS16(wBlackPopulation)
        asl     a
        cmp     a:ABS16(wBlackDugCells)
        beq     BlackColonyTick_NotOverTarget
        bcc     BlackColonyTick_NotOverTarget
        lda     #$0002
        bra     BlackColonyTick_Done
BlackColonyTick_NotOverTarget:  lda     a:ABS16(wBlackPopulation)
        cmp     #$0064
        beq     BlackColonyTick_Row1
        bcc     BlackColonyTick_Row1
        lda     a:ABS16(wRedPopulation)
        beq     BlackColonyTick_Row1
        bmi     BlackColonyTick_Row1
        lda     a:ABS16(wRedQueenInNest)
        beq     BlackColonyTick_Row1
        bmi     BlackColonyTick_Row1
        lda     a:ABS16(wBlackPopulation)
        jsl     DivBy3
        cmp     a:ABS16(wRedPopulation)
        beq     BlackColonyTick_Row1
        bcc     BlackColonyTick_Row1
        lda     #$0000
        bra     BlackColonyTick_Done
BlackColonyTick_Row1:  lda     #$0001
BlackColonyTick_Done:  rtl
; Caste balance: per group (workers, soldiers, k4, k8) actual % vs caste-panel % ($7E..; Auto: SetAutoCasteShares);
; wEggCaste = the group furthest below its share (EggCasteByGroup), workers if none is below.
; In: caste-panel shares $7E/$80/$82/$84 (workers, soldiers, males, females), census groups.
; Out: wEggCaste (2 worker, 6 soldier, 4 male, 8 female).
PickEggCaste:
        stz     a:ABS16(wCasteTotal)
        stz     a:ABS16(wCastePanelTotal)
        stz     a:ABS16(wCasteIndex)
PickEggCaste_TotalLoop:  lda     a:ABS16(wCasteIndex)
        cmp     #$0004
        beq     PickEggCaste_TotalsDone
        asl     a
        tax
        lda     $7E,x
        clc
        adc     a:ABS16(wCastePanelTotal)
        sta     a:ABS16(wCastePanelTotal)
        inx
        inx
        lda     a:ABS16(wBlackEggs),x
        clc
        adc     a:ABS16(wCasteTotal)
        sta     a:ABS16(wCasteTotal)
        inc     a:ABS16(wCasteIndex)
        bra     PickEggCaste_TotalLoop
PickEggCaste_TotalsDone:  stz     a:ABS16(wCasteIndex)
PickEggCaste_ShareLoop:  lda     a:ABS16(wCasteIndex)
        cmp     #$0004
        bne     PickEggCaste_ComputeShare
        jmp     PickEggCaste_SharesDone

PickEggCaste_ComputeShare:  asl     a
        tax
        lda     a:ABS16(wCasteTotal)
        beq     PickEggCaste_NoTotal
        bpl     PickEggCaste_FirstShare
PickEggCaste_NoTotal:  stz     a:ABS16(wCasteActualPct),x
        bra     PickEggCaste_SecondShare
PickEggCaste_FirstShare:  inx
        inx
        lda     a:ABS16(wBlackEggs),x
        sta     a:ABS16(wMathA)
        lda     #$0064
        sta     a:ABS16(wMathB)
        jsl     Mul16x16
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wMathProductHi)
        sta     a:ABS16(wMathAHi)
        lda     a:ABS16(wCasteTotal)
        sta     a:ABS16(wMathB)
        jsl     Div32by16
        lda     a:ABS16(wCasteIndex)
        asl     a
        tax
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wCasteActualPct),x
PickEggCaste_SecondShare:  lda     a:ABS16(wCastePanelTotal)
        beq     PickEggCaste_NoTotal2
        bpl     PickEggCaste_StoreSecond
PickEggCaste_NoTotal2:  stz     a:ABS16(wCasteTargetPct),x
        bra     PickEggCaste_NextGroup
PickEggCaste_StoreSecond:  lda     $7E,x
        sta     a:ABS16(wMathA)
        lda     #$0064
        sta     a:ABS16(wMathB)
        jsl     Mul16x16
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wMathProductHi)
        sta     a:ABS16(wMathAHi)
        lda     a:ABS16(wCastePanelTotal)
        sta     a:ABS16(wMathB)
        jsl     Div32by16
        lda     a:ABS16(wCasteIndex)
        asl     a
        tax
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wCasteTargetPct),x
PickEggCaste_NextGroup:  inc     a:ABS16(wCasteIndex)
        jmp     PickEggCaste_ShareLoop

PickEggCaste_SharesDone:  lda     $88
        beq     PickEggCaste_NoLimits
        jsl     SetAutoCasteShares
; pick the most negative actual-target; the "sign" test uses bit 7, fine for +-100
PickEggCaste_NoLimits:  stz     a:ABS16(wCasteMinDiff)
        stz     a:ABS16(wCasteMinGroup)
        stz     a:ABS16(wCasteIndex)
PickEggCaste_MaxLoop:  lda     a:ABS16(wCasteIndex)
        cmp     #$0004
        beq     PickEggCaste_Done
        asl     a
        tax
        lda     a:ABS16(wCasteActualPct),x
        sec
        sbc     a:ABS16(wCasteTargetPct),x
        tay
        eor     a:ABS16(wCasteMinDiff)
        and     #$0080
        beq     PickEggCaste_CompareMax
        tya
        bpl     PickEggCaste_NextMax
        bra     PickEggCaste_NewMax
PickEggCaste_CompareMax:  tya
        cmp     a:ABS16(wCasteMinDiff)
        bcs     PickEggCaste_NextMax
PickEggCaste_NewMax:  sta     a:ABS16(wCasteMinDiff)
        lda     a:ABS16(wCasteIndex)
        sta     a:ABS16(wCasteMinGroup)
PickEggCaste_NextMax:  inc     a:ABS16(wCasteIndex)
        bra     PickEggCaste_MaxLoop
PickEggCaste_Done:  lda     a:ABS16(wCasteMinGroup)
        asl     a
        tax
        lda     f:EggCasteByGroup,x
        sta     a:ABS16(wEggCaste)
        rtl
; Egg caste per group, indexed by PickEggCaste' largest group.
EggCasteByGroup:
        .word   $0002, $0006, $0004, $0008
; Caste Auto ($0288): target shares 60/40/0/0 (workers/soldiers/k4/k8); Full Game with black pop >= 80: 0/0/50/50.
SetAutoCasteShares:
        lda     #$003C
        sta     a:ABS16(wCasteTargetPct)
        lda     #$0028
        sta     a:ABS16(wCasteTargetSoldiers)
        stz     a:ABS16(wCasteTargetMales)
        stz     a:ABS16(wCasteTargetFemales)
        lda     z:SIMDP(wGameMode)
        cmp     #GAMEMODE_FULL
        bne     SetAutoCasteShares_Done
        lda     a:ABS16(wBlackPopulation)
        cmp     #$0050
        bcc     SetAutoCasteShares_Done
        stz     a:ABS16(wCasteTargetPct)
        stz     a:ABS16(wCasteTargetSoldiers)
        lda     #$0032
        sta     a:ABS16(wCasteTargetMales)
        sta     a:ABS16(wCasteTargetFemales)
SetAutoCasteShares_Done:  rtl
; In: wBlackGroupForage/Dig/Nurse, behaviour shares $8A/$8C/$8E. Out: wBlackDefaultState.
; Behaviour balance: target count per group (forage/dig/nurse = total * \$8A.. / 100) minus the actual
; group count (wBlackGroupForage..); wBlackDefaultState = DefaultStateByGroup[largest shortfall], group 0 if none.
PickDefaultState:
        stz     a:ABS16(wBehaviorTotal)
        stz     a:ABS16(wBehaviorIndex)
PickDefaultState_ClearLoop:  lda     a:ABS16(wBehaviorIndex)
        cmp     #$0003
        beq     PickDefaultState_Cleared
        asl     a
        tax
        lda     a:ABS16(wBlackGroupForage),x
        clc
        adc     a:ABS16(wBehaviorTotal)
        sta     a:ABS16(wBehaviorTotal)
        inc     a:ABS16(wBehaviorIndex)
        bra     PickDefaultState_ClearLoop
PickDefaultState_Cleared:  stz     a:ABS16(wBehaviorIndex)
PickDefaultState_SumLoop:  lda     a:ABS16(wBehaviorIndex)
        cmp     #$0003
        beq     PickDefaultState_Summed
        asl     a
        tax
        lda     $8A,x
        sta     a:ABS16(wMathB)
        lda     a:ABS16(wBehaviorTotal)
        sta     a:ABS16(wMathA)
        jsl     Mul16x16
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wMathProductHi)
        sta     a:ABS16(wMathAHi)
        lda     #$0064
        sta     a:ABS16(wMathB)
        stz     a:ABS16(wDivScratchE720)
        jsl     Div32by16
        lda     a:ABS16(wBehaviorIndex)
        asl     a
        tax
        lda     a:ABS16(wMathProduct)
        sta     a:ABS16(wBehaviorTarget),x
        inc     a:ABS16(wBehaviorIndex)
        bra     PickDefaultState_SumLoop
PickDefaultState_Summed:  stz     a:ABS16(wBehaviorIndex)
PickDefaultState_CopyLoop:  lda     a:ABS16(wBehaviorIndex)
        cmp     #$0003
        beq     PickDefaultState_StartMax
        asl     a
        tax
        lda     a:ABS16(wBehaviorTarget),x
        sec
        sbc     a:ABS16(wBlackGroupForage),x
        sta     a:ABS16(wBehaviorShortfall),x
        inc     a:ABS16(wBehaviorIndex)
        bra     PickDefaultState_CopyLoop
PickDefaultState_StartMax:  stz     a:ABS16(wBehaviorMaxShort)
        stz     a:ABS16(wBehaviorMaxGroup)
        stz     a:ABS16(wBehaviorIndex)
PickDefaultState_MaxLoop:  lda     a:ABS16(wBehaviorIndex)
        cmp     #$0003
        beq     PickDefaultState_Done
        asl     a
        tax
        lda     a:ABS16(wBehaviorShortfall),x
        bmi     PickDefaultState_NextGroup
        cmp     a:ABS16(wBehaviorMaxShort)
        beq     PickDefaultState_NextGroup
        bcc     PickDefaultState_NextGroup
        sta     a:ABS16(wBehaviorMaxShort)
        lda     a:ABS16(wBehaviorIndex)
        sta     a:ABS16(wBehaviorMaxGroup)
PickDefaultState_NextGroup:  inc     a:ABS16(wBehaviorIndex)
        bra     PickDefaultState_MaxLoop
PickDefaultState_Done:  lda     a:ABS16(wBehaviorMaxGroup)
        asl     a
        tax
        lda     f:DefaultStateByGroup,x
        sta     a:ABS16(wBlackDefaultState)
        rtl
; Black default state per group, indexed by PickDefaultState' winning group.
DefaultStateByGroup:
        .word   $0002, $0004, $0001, $0007, $000C, $0006
; Unlike black: no GameMode check and no popup; season starts at red pop >= 80 with > 20 breeders.
; Rows also add a random raid (1/32 * 1/128 per tick when red pop > 20 and > black) and
; row 4 when red has >= 20 breeders, else row 1. Raid rows also arm RedColony_RaidAlert.
; Red twin of BlackColonyTick.
RedColonyTick:
        lda     a:ABS16(wBreedSeasonRed)
        bne     RedColonyTick_NoMatingFlight
        lda     a:ABS16(wRedPopulation)
        cmp     #$0050
        bcc     RedColonyTick_NoMatingFlight
        lda     a:ABS16(wRedMales)
        clc
        adc     a:ABS16(wRedFemales)
        cmp     #$0014
        beq     RedColonyTick_NoMatingFlight
        bcc     RedColonyTick_NoMatingFlight
        lda     #$00C8
        sta     a:ABS16(wBreedSeasonRed)
RedColonyTick_NoMatingFlight:  lda     a:ABS16(wRedColonyEnergy)
        cmp     #$000A
        bcs     RedColonyTick_NoStarvingRaid
        lda     a:ABS16(wRedPopulation)
        lsr     a
        cmp     a:ABS16(wBlackPopulation)
        beq     RedColonyTick_NoStarvingRaid
        bcc     RedColonyTick_NoStarvingRaid
        lda     a:ABS16(wBlackPopulation)
        beq     RedColonyTick_NoStarvingRaid
        bmi     RedColonyTick_NoStarvingRaid
        lda     a:ABS16(wBlackQueenInNest)
        beq     RedColonyTick_NoStarvingRaid
        bmi     RedColonyTick_NoStarvingRaid
        jsl     RedColony_RaidAlert
        lda     #$0000
        jmp     RedColonyTick_Done

RedColonyTick_NoStarvingRaid:  lda     a:ABS16(wRedColonyEnergy)
        cmp     #$001E
        bcs     RedColonyTick_NotStarving
        lda     #$0005
        jmp     RedColonyTick_Done

RedColonyTick_NotStarving:  lda     a:ABS16(wRedColonyEnergy)
        ; bug: no cmp #$32 here; carry is still set from the cmp #$1E, so the hunger row 4 is never chosen
        bcs     RedColonyTick_NotHungry
        lda     #$0004
        jmp     RedColonyTick_Done
RedColonyTick_NotHungry:  lda     a:ABS16(wRedDugCells)
        cmp     a:ABS16(wRedPopulation)
        bcs     RedColonyTick_NotUnderTarget
        lda     #$0003
        jmp     RedColonyTick_Done

RedColonyTick_NotUnderTarget:  lda     a:ABS16(wRedPopulation)
        asl     a
        cmp     a:ABS16(wRedDugCells)
        beq     RedColonyTick_NotOverTarget
        bcc     RedColonyTick_NotOverTarget
        lda     #$0002
        bra     RedColonyTick_Done
RedColonyTick_NotOverTarget:  lda     a:ABS16(wRedPopulation)
        cmp     #$0064
        beq     RedColonyTick_NoBigRaid
        bcc     RedColonyTick_NoBigRaid
        lda     a:ABS16(wBlackPopulation)
        beq     RedColonyTick_NoBigRaid
        bmi     RedColonyTick_NoBigRaid
        lda     a:ABS16(wBlackQueenInNest)
        beq     RedColonyTick_NoBigRaid
        bmi     RedColonyTick_NoBigRaid
        lda     a:ABS16(wRedPopulation)
        jsl     DivBy3
        cmp     a:ABS16(wBlackPopulation)
        beq     RedColonyTick_NoBigRaid
        bcc     RedColonyTick_NoBigRaid
        jsl     RedColony_RaidAlert
        lda     #$0000
        bra     RedColonyTick_Done
RedColonyTick_NoBigRaid:  lda     #$0020
        jsl     Rand
        bne     RedColonyTick_NoRandomRaid
        lda     a:ABS16(wRedPopulation)
        cmp     #$0014
        beq     RedColonyTick_NoRandomRaid
        bcc     RedColonyTick_NoRandomRaid
        cmp     a:ABS16(wBlackPopulation)
        beq     RedColonyTick_NoRandomRaid
        bcc     RedColonyTick_NoRandomRaid
        lda     #$0080
        jsl     Rand
        bne     RedColonyTick_NoRandomRaid
        jsl     RedColony_RaidAlert
        lda     #$0000
        bra     RedColonyTick_Done
RedColonyTick_NoRandomRaid:  lda     a:ABS16(wRedMales)
        clc
        adc     a:ABS16(wRedFemales)
        cmp     #$0014
        bcs     RedColonyTick_Row4
        lda     #$0001
        bra     RedColonyTick_Done
        rtl
RedColonyTick_Row4:  lda     #$0004
RedColonyTick_Done:  rtl
; Arms the raid hint: wRaidAlertTicks = 10.
RedColony_RaidAlert:
        lda     #$000A
        sta     a:ABS16(wRaidAlertTicks)
        rtl
; Black_Recruit: A = how many: turns up to A black workers/soldiers (also breeders while the
; yellow ant is kind 4) on the surface, then in the black nest, into the commanded state (6),
; aux 0. Already-commanded ants don't count.
Black_Recruit:
        pha
        pha
        pha
        sta     $03,s
        lda     a:ABS16(wSurfaceCount)
        sta     $01,s
Black_Recruit_SurfaceLoop:  lda     $03,s
        beq     Black_Recruit_SurfaceDone
        bmi     Black_Recruit_SurfaceDone
        lda     $01,s
        beq     Black_Recruit_SurfaceDone
        bmi     Black_Recruit_SurfaceDone
        dec     a
        sta     $01,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        beq     Black_Recruit_NextSurface
        tay
        and     #$0080
        bne     Black_Recruit_NextSurface
        tya
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        cmp     #$0002
        beq     Black_Recruit_Recruitable
        cmp     #$0006
        beq     Black_Recruit_Recruitable
        tay
        lda     z:SIMDP(wYellowKind)
        cmp     #$0020
        bne     Black_Recruit_NextSurface
        tya
        cmp     #$0008
        beq     Black_Recruit_Recruitable
        cmp     #$0004
        bne     Black_Recruit_NextSurface
Black_Recruit_Recruitable:  sep     #$20
        .a8
        lda     a:ABS16(wSurfaceState),x
        cmp     #CRSTATE_COMMANDED
        beq     Black_Recruit_AlreadyRecruited
        lda     #CRSTATE_COMMANDED
        sta     a:ABS16(wSurfaceState),x
        lda     #$00
        sta     a:ABS16(wSurfaceAux),x
        lda     $03,s
        dec     a
        sta     $03,s
Black_Recruit_AlreadyRecruited:  rep     #$20
Black_Recruit_NextSurface:  .a16
        bra     Black_Recruit_SurfaceLoop
Black_Recruit_SurfaceDone:  lda     a:ABS16(wBlackNestCount)
        sta     $01,s
Black_Recruit_NestLoop:  lda     $03,s
        beq     Black_Recruit_Done
        bmi     Black_Recruit_Done
        lda     $01,s
        beq     Black_Recruit_Done
        bmi     Black_Recruit_Done
        dec     a
        sta     $01,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        beq     Black_Recruit_NextNest
        tay
        and     #$0080
        bne     Black_Recruit_NextNest
        tya
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        cmp     #$0002
        beq     Black_Recruit_NestRecruitable
        cmp     #$0006
        beq     Black_Recruit_NestRecruitable
        tay
        lda     z:SIMDP(wYellowKind)
        cmp     #$0020
        bne     Black_Recruit_NextNest
        tya
        cmp     #$0008
        beq     Black_Recruit_NestRecruitable
        cmp     #$0004
        bne     Black_Recruit_NextNest
Black_Recruit_NestRecruitable:  sep     #$20
        .a8
        lda     a:ABS16(wBlackNestState),x
        cmp     #NEST_ST_COMMANDED
        beq     Black_Recruit_NestAlreadyRecruited
        lda     #NEST_ST_COMMANDED
        sta     a:ABS16(wBlackNestState),x
        lda     #$00
        sta     a:ABS16(wBlackNestAux),x
        lda     $03,s
        dec     a
        sta     $03,s
Black_Recruit_NestAlreadyRecruited:  rep     #$20
Black_Recruit_NextNest:  .a16
        bra     Black_Recruit_NestLoop
Black_Recruit_Done:  ply
        ply
        ply
        rtl
; Black_ReleaseRecruits: A = 0: release wBlackRecruitCount/2 commanded black ants, else
; wBlackRecruitCount+100 (all). State 6 -> 0 on the surface, black nest and red nest (black
; invaders there). The 5 .byte lines are code: lda $01,s / lsr / bra to the sta below.
Black_ReleaseRecruits:
        pha
        pha
        pha
        lda     a:ABS16(wBlackRecruitCount)
        sta     $01,s
        lda     $05,s
        bne     Black_ReleaseRecruits_HaveCount
        .byte   $A3
        .byte   $01
        .byte   $4A
        .byte   $80
        .byte   $06
Black_ReleaseRecruits_HaveCount:  lda     $01,s
        clc
        adc     #$0064
        sta     $01,s
        lda     a:ABS16(wSurfaceCount)
        sta     $03,s
Black_ReleaseRecruits_SurfaceLoop:  lda     $01,s
        beq     Black_ReleaseRecruits_SurfaceDone
        lda     $03,s
        beq     Black_ReleaseRecruits_SurfaceDone
        dec     a
        sta     $03,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        beq     Black_ReleaseRecruits_NextSurface
        tay
        and     #$0080
        bne     Black_ReleaseRecruits_NextSurface
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceState),x
        cmp     #CRSTATE_COMMANDED
        bne     Black_ReleaseRecruits_NotRecruit
        stz     a:ABS16(wSurfaceState),x
        lda     $01,s
        dec     a
        sta     $01,s
Black_ReleaseRecruits_NotRecruit:  rep     #$20
Black_ReleaseRecruits_NextSurface:  .a16
        bra     Black_ReleaseRecruits_SurfaceLoop
Black_ReleaseRecruits_SurfaceDone:  lda     a:ABS16(wBlackNestCount)
        sta     $03,s
Black_ReleaseRecruits_BlackNestLoop:  lda     $01,s
        beq     Black_ReleaseRecruits_BlackNestDone
        lda     $03,s
        beq     Black_ReleaseRecruits_BlackNestDone
        dec     a
        sta     $03,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        beq     Black_ReleaseRecruits_NextBlackNest
        tay
        and     #$0080
        bne     Black_ReleaseRecruits_NextBlackNest
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestState),x
        cmp     #NEST_ST_COMMANDED
        bne     Black_ReleaseRecruits_BlackNestNotRecruit
        stz     a:ABS16(wBlackNestState),x
        lda     $01,s
        dec     a
        sta     $01,s
Black_ReleaseRecruits_BlackNestNotRecruit:  rep     #$20
Black_ReleaseRecruits_NextBlackNest:  .a16
        bra     Black_ReleaseRecruits_BlackNestLoop
Black_ReleaseRecruits_BlackNestDone:  lda     a:ABS16(wRedNestCount)
        sta     $03,s
Black_ReleaseRecruits_RedNestLoop:  lda     $01,s
        beq     Black_ReleaseRecruits_Done
        bmi     Black_ReleaseRecruits_Done
        lda     $03,s
        beq     Black_ReleaseRecruits_Done
        bmi     Black_ReleaseRecruits_Done
        dec     a
        sta     $03,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        beq     Black_ReleaseRecruits_NextRedNest
        tay
        and     #$0080
        bne     Black_ReleaseRecruits_NextRedNest
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestState),x
        cmp     #$06
        bne     Black_ReleaseRecruits_NotCommandedRed
        stz     a:ABS16(wRedNestState),x
        lda     $01,s
        dec     a
        sta     $01,s
Black_ReleaseRecruits_NotCommandedRed:
        rep     #$20
        .a16
Black_ReleaseRecruits_NextRedNest:  bra     Black_ReleaseRecruits_RedNestLoop
Black_ReleaseRecruits_Done:  ply
        ply
        ply
        rtl
; Red_Recruit: A = how many: turns up to A red surface workers/soldiers (not the red leader)
; into the commanded state, aux 0.
Red_Recruit:
        pha
        pha
        pha
        lda     a:ABS16(wSurfaceCount)
        sta     $01,s
Red_Recruit_Loop:  lda     $03,s
        beq     Red_Recruit_Done
        lda     $01,s
        beq     Red_Recruit_Done
        dec     a
        sta     $01,s
        tax
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        beq     Red_Recruit_Next
        cmp     #$7F
        beq     Red_Recruit_Next
        bcc     Red_Recruit_Next
        and     #$7F
        lsr     a
        lsr     a
        lsr     a
        cmp     #$02
        beq     Red_Recruit_WorkerOrSoldier
        cmp     #$06
        bne     Red_Recruit_Next
Red_Recruit_WorkerOrSoldier:  lda     a:ABS16(wSurfaceState),x
        cmp     #CRSTATE_RED_LEADER
        beq     Red_Recruit_Next
        cmp     #CRSTATE_COMMANDED
        beq     Red_Recruit_Next
        lda     #CRSTATE_COMMANDED
        sta     a:ABS16(wSurfaceState),x
        lda     #$00
        sta     a:ABS16(wSurfaceAux),x
        lda     $03,s
        dec     a
        sta     $03,s
Red_Recruit_Next:  rep     #$20
        .a16
        bra     Red_Recruit_Loop
Red_Recruit_Done:  ply
        ply
        ply
        rtl
; Red_ReleaseRecruits: every commanded red surface ant goes back to state 0.
Red_ReleaseRecruits:
        pha
        lda     a:ABS16(wSurfaceCount)
        sta     $01,s
Red_ReleaseRecruits_Loop:  lda     $01,s
        beq     Red_ReleaseRecruits_Done
        bmi     Red_ReleaseRecruits_Done
        dec     a
        sta     $01,s
        tax
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        beq     Red_ReleaseRecruits_Next
        cmp     #$7F
        beq     Red_ReleaseRecruits_Next
        bcc     Red_ReleaseRecruits_Next
        lda     a:ABS16(wSurfaceState),x
        cmp     #CRSTATE_COMMANDED
        bne     Red_ReleaseRecruits_Next
        stz     a:ABS16(wSurfaceState),x
Red_ReleaseRecruits_Next:  rep     #$20
        .a16
        bra     Red_ReleaseRecruits_Loop
Red_ReleaseRecruits_Done:  ply
        rtl
