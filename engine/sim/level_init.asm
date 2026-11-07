; engine/sim/level_init.asm -- level and Full Game reset: nests, yellow ant, food, hazards


; Starts a level: zeroes counters/stats, clears the nest maps and scent, scatters the initial black and red ants on the surface, digs both nests, spawns the yellow ant, hazards and food; resets the sim tick
Sim_ResetLevelState:
        stz     a:ABS16(wBlackAlwaysWins)
        stz     a:ABS16(wLevelResetEB58)
        stz     a:ABS16(wBlackEnergyDrainOff)
        stz     a:ABS16(wBreedSeasonBlack)
        stz     a:ABS16(wBreedSeasonRed)
        stz     a:ABS16(wTutorialTimer)
        stz     a:ABS16(wTutorialStepTicks)
        stz     a:ABS16(wTutorialStep)
        stz     a:ABS16(wTutorialStepShown)
        stz     a:ABS16(wRaidAlertTicks)
        stz     a:ABS16(wFlownBlack)
        stz     a:ABS16(wFlownRed)
        stz     a:ABS16(wNewColoniesBlack)
        stz     a:ABS16(wNewColoniesRed)
        stz     a:ABS16(wBlackQueens)
        lda     #$FFFF
        sta     $5A
        stz     a:ABS16(wBlackEnergyDrainOff)
        stz     a:ABS16(wBlackMealCounter)
        stz     a:ABS16(wRedMealCounter)
        lda     a:ABS16(wLevelFoodRefillFloor)
        sta     a:ABS16(wFoodRefillFloor)
        stz     a:ABS16(wRainActive)
        lda     a:ABS16(wRainInterval)
        sta     a:ABS16(wRainTimer)
        lda     #$0001
        jsl     Yard_ResetStats
        jsl     Spider_Init
        ldx     a:ABS16(wLevelHazardArgX)
        ldy     a:ABS16(wLevelHazardArgY)
        jsl     Sim_InitHazards
        lda     a:ABS16(wLevelBlackAnts)
        lsr     a
        lsr     a
        clc
        adc     a:ABS16(wLevelBlackAnts)
        sta     a:ABS16(wLevelBlackAnts)
        lda     a:ABS16(wLevelRedAnts)
        lsr     a
        lsr     a
        clc
        adc     a:ABS16(wLevelRedAnts)
        sta     a:ABS16(wLevelRedAnts)
        sep     #$20
        .a8
        ldx     #$0000
@rain_loop:  cpx     #$0064
        beq     @nest_init
        stz     a:ABS16(wRainDrops),x
        inx
        bra     @rain_loop
@nest_init:  ldx     #$0000
@nest_loop:  cpx     #$1000
        beq     @entry_strip
        lda     #NEST_SOLID
        sta     a:ABS16(wBlackNestTerrain),x
        sta     a:ABS16(wRedNestTerrain),x
        stz     a:ABS16(wBlackNestExitGradient),x
        stz     a:ABS16(wRedNestExitGradient),x
        stz     a:ABS16(wBlackNestOccupancy),x
        stz     a:ABS16(wRedNestOccupancy),x
        stz     a:$00,x
        stz     a:ABS16(wSurfaceOccupancy+$1000),x
        inx
        bra     @nest_loop
@entry_strip:  rep     #$20
        .a16
        ldx     #$0000
@strip_loop:  cpx     #$0040
        beq     @scent_init
        txa
        and     #$0003
        clc
        adc     #$001C
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestTerrain),x
        sta     a:ABS16(wRedNestTerrain),x
        lda     #$FF
        sta     a:ABS16(wBlackNestExitGradient),x
        sta     a:ABS16(wRedNestExitGradient),x
        rep     #$20
        .a16
        inx
        bra     @strip_loop
@scent_init:  ldx     #$0000
@scent_loop:  cpx     #$0800
        beq     @place_black_ants
        stz     a:ABS16(wBlackNestScent),x
        stz     a:ABS16(wRedNestScent),x
        stz     a:ABS16(wBlackTrailScent),x
        stz     a:ABS16(wRedTrailScent),x
        inx
        inx
        bra     @scent_loop
; Ants are first written straight into SurfOcc; Surface_RebuildFromMap turns them into creatures.
; x = Rand_Min2(128) (biased to the black left side), y = Rand(64). Kind by Rand(16): below 7-12
; worker $10, below 14-15 soldier $30, else breeder $20 or $40; heading Rand(8). A pick on
; terrain >= $50 is simply lost; an occupied cell is retried (up to 50 retries in all).
@place_black_ants:  lda     #$0000
        sta     a:ABS16(wLevelInitCollisions)
        lda     #$0006
        jsl     ::Bank02::Rand
        adc     #$0007
        sta     a:ABS16(wLevelInitKind1Max)
        lda     #$0002
        jsl     ::Bank02::Rand
        adc     #$000E
        sta     a:ABS16(wLevelInitKind2Max)
        lda     a:ABS16(wLevelBlackAnts)
        sta     a:ABS16(wLevelInitAntsLeft)
@black_loop:  lda     a:ABS16(wLevelInitAntsLeft)
        beq     @place_red_ants
        dec     a
        sta     a:ABS16(wLevelInitAntsLeft)
        lda     #$0080
        jsl     ::Bank02::Rand_Min2
        tax
        lda     #$0040
        jsl     ::Bank02::Rand
        tay
        jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        cmp     #$0050
        bcs     @black_try_again
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        beq     @black_cell_free
        inc     a:ABS16(wLevelInitCollisions)
        lda     a:ABS16(wLevelInitCollisions)
        cmp     #$0032
        bcs     @black_next
        inc     a:ABS16(wLevelInitAntsLeft)
@black_next:  bra     @black_try_again
@black_cell_free:  lda     #$0010
        jsl     ::Bank02::Rand
        cmp     a:ABS16(wLevelInitKind1Max)
        bcs     @black_kind2
        lda     #$0010
        bra     @black_store
@black_kind2:  cmp     a:ABS16(wLevelInitKind2Max)
        bcs     @black_kind3
        lda     #$0030
        bra     @black_store
@black_kind3:  and     #$0001
        beq     @black_kind4
        lda     #$0020
        bra     @black_store
@black_kind4:  lda     #$0040
@black_store:  sep     #$20
        .a8
        sta     a:$00,x
        lda     #$08
        jsl     ::Bank02::Rand_HW
        adc     a:$00,x
        sta     a:$00,x
        rep     #$20
@black_try_again:  .a16
        jmp     @black_loop

; ----------------------------------------------------------------------------
@place_red_ants:  lda     #$0000
        sta     a:ABS16(wLevelInitCollisions)
        lda     #$0006
        jsl     ::Bank02::Rand
        adc     #$0007
        sta     a:ABS16(wLevelInitKind1Max)
        lda     #$0002
        jsl     ::Bank02::Rand
        adc     #$000E
        sta     a:ABS16(wLevelInitKind2Max)
        lda     a:ABS16(wLevelRedAnts)
        sta     a:ABS16(wLevelInitAntsLeft)
@red_loop:  lda     a:ABS16(wLevelInitAntsLeft)
        bne     @red_try
        jmp     @clear_entrances

; ----------------------------------------------------------------------------
@red_try:  dec     a
        sta     a:ABS16(wLevelInitAntsLeft)
        lda     #$0080
        jsl     ::Bank02::Rand_Min2
        sta     a:ABS16(wLevelInitRedX)
        lda     #$007F
        sec
        sbc     a:ABS16(wLevelInitRedX)
        tax
        lda     #$0040
        jsl     ::Bank02::Rand
        tay
        jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        cmp     #$0050
        bcs     @red_try_again
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        beq     @red_cell_free
        inc     a:ABS16(wLevelInitCollisions)
        lda     a:ABS16(wLevelInitCollisions)
        cmp     #$0032
        bcs     @red_next
        inc     a:ABS16(wLevelInitAntsLeft)
@red_next:  bra     @red_try_again
@red_cell_free:  lda     #$0010
        jsl     ::Bank02::Rand
        cmp     a:ABS16(wLevelInitKind1Max)
        bcs     @red_kind2
        lda     #$0090
        bra     @red_store
@red_kind2:  cmp     a:ABS16(wLevelInitKind2Max)
        bcs     @red_kind3
        lda     #$00B0
        bra     @red_store
@red_kind3:  and     #$0001
        beq     @red_kind4
        lda     #$00A0
        bra     @red_store
@red_kind4:  lda     #$00C0
@red_store:  sep     #$20
        .a8
        sta     a:$00,x
        lda     #$08
        jsl     ::Bank02::Rand_HW
        adc     a:$00,x
        sta     a:$00,x
        rep     #$20
@red_try_again:  .a16
        jmp     @red_loop

; ----------------------------------------------------------------------------
@clear_entrances:  ldx     #$0000
@entrance_loop:  cpx     #$0080
        beq     @black_entrance
        stz     a:ABS16(wBlackEntranceXByRow),x
        stz     a:ABS16(wRedEntranceXByRow),x
        inx
        inx
        bra     @entrance_loop
@black_entrance:  lda     z:SIMDP(wGameMode)
        cmp     #GAMEMODE_FULL
        bne     @black_entrance_do
        lda     a:ABS16(wLevelBlackAnts)
        cmp     #$0001
        bcc     @red_entrance
@black_entrance_do:  lda     #$0020
        jsl     ::Bank02::Surf_OpenBlackEntrance
@red_entrance:  lda     a:ABS16(wLevelRedAnts)
        cmp     #$0001
        bcc     @after_entrances
        lda     #$0020
        jsl     ::Bank02::Surf_OpenRedEntrance
@after_entrances:  stz     a:ABS16(wBlackDugCells)
        stz     a:ABS16(wRedDugCells)
        stz     a:ABS16(wBlackDugSumX)
        stz     a:ABS16(wBlackDugSumXHi)
        stz     a:ABS16(wBlackDugSumY)
        stz     a:ABS16(wBlackDugSumYHi)
        stz     a:ABS16(wRedDugSumX)
        stz     a:ABS16(wRedDugSumXHi)
        stz     a:ABS16(wRedDugSumY)
        stz     a:ABS16(wRedDugSumYHi)
        stz     a:ABS16(wBlackDugCentroidX)
        stz     a:ABS16(wBlackDugCentroidY)
        stz     a:ABS16(wRedDugCentroidX)
        stz     a:ABS16(wRedDugCentroidY)
        lda     #$0040
        sta     a:ABS16(wFloodRow)
        lda     a:ABS16(wLevelBlackAnts)
        cmp     #$0001
        beq     @grow_red
        bcc     @grow_red
        asl     a
        asl     a
        asl     a
        asl     a
        jsl     Sim_GrowBlackNestTunnels
@grow_red:  lda     a:ABS16(wLevelRedAnts)
        cmp     #$0001
        beq     @init_misc
        bcc     @init_misc
        asl     a
        asl     a
        asl     a
        asl     a
        jsl     Sim_GrowRedNestTunnels
; the SurfOcc ants become surface creatures (state 2)
@init_misc:  jsl     ::Bank02::Surface_RebuildFromMap
        jsl     ::Bank02::NestB_ClearList
        jsl     ::Bank02::NestC_ClearList
        stz     a:ABS16(wBlackQueenInNest)
        stz     a:ABS16(wRedQueenInNest)
        lda     #$FFFF
        sta     a:ABS16(wBlackQueenLayX)
        sta     a:ABS16(wBlackQueenLayY)
        sta     a:ABS16(wRedQueenLayX)
        sta     a:ABS16(wRedQueenLayY)
        lda     a:ABS16(wLevelRedAnts)
        beq     @red_tunnel
        bmi     @red_tunnel
        jsl     Sim_DigRedQueenShaft
@red_tunnel:  lda     a:ABS16(wLevelBlackAnts)
        beq     @yellow_ant
        bmi     @yellow_ant
        jsl     Sim_DigBlackQueenShaft
@yellow_ant:  jsl     Sim_InitYellowAnt
        stz     a:ABS16(wBlackNestFood)
        stz     a:ABS16(wRedNestFood)
        stz     a:ABS16(wSurfaceFood)
        lda     a:ABS16(wLevelFoodClusters)
@food_loop:  cmp     #$0000
        beq     @init_energy
        pha
        lda     #$FFFF
        ldx     #$0000
        jsl     Sim_ScatterFoodCluster
        pla
        dec     a
        bra     @food_loop
@init_energy:  lda     #$0064
        sta     a:ABS16(wBlackColonyEnergy)
        sta     a:ABS16(wRedColonyEnergy)
        stz     a:ABS16(wBlackKilled)
        stz     a:ABS16(wRedKilled)
        stz     a:ABS16(wSimTick)
        lda     #$0000
        jsl     Yard_ResetStats
        jsl     ::Bank02::CountKinds
        rtl

; Clears the strength grids and Full Game bookkeeping (house cell count, flags); calls Sim_ClearStrengthGrids and Yard_InitHazards
Sim_ResetFullGameState:
        lda     #$0000
        jsl     Sim_ClearStrengthGrids
        jsl     Yard_InitHazards
        stz     a:ABS16(wFullGameResetE73A)
        stz     a:ABS16(wHouseCellCount)
        stz     a:ABS16(wHouseCellCount)
        stz     a:ABS16(wFullGameFlagEB4E)
        stz     a:ABS16(wTotalTicks)
        stz     a:ABS16(wFullGameResetE740)
        rtl

; A = number of random-walk steps; from (32,1) digs black nest tunnel cells (headings from HeadingDX/DY), adds a surface entrance where it touches row 1
Sim_GrowBlackNestTunnels:
        sta     a:ABS16(wGrowBlackTunnelsStepsLeft)
        ldx     #$0020
        stx     a:ABS16(wGrowBlackTunnelsX)
        ldy     #$0001
        sty     a:ABS16(wGrowBlackTunnelsY)
        lda     #$0004
        sta     a:ABS16(wGrowBlackTunnelsHeading)
        jsl     ::Bank02::NestB_DigCell
@loop:  lda     a:ABS16(wGrowBlackTunnelsStepsLeft)
        bne     @step
        jmp     @done

; ----------------------------------------------------------------------------
@step:  lda     #$0005
        jsl     ::Bank02::Rand
        adc     #$0005
        adc     a:ABS16(wGrowBlackTunnelsHeading)
        and     #$0007
        sta     a:ABS16(wGrowBlackTunnelsHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wGrowBlackTunnelsX)
        sta     a:ABS16(wGrowBlackTunnelsNextX)
        cmp     #$0001
        bcs     @clamp_x_hi
        lda     #$0001
        sta     a:ABS16(wGrowBlackTunnelsNextX)
        lda     #$0002
        sta     a:ABS16(wGrowBlackTunnelsHeading)
        bra     @next_y
@clamp_x_hi:  cmp     #$003E
        beq     @next_y
        bcc     @next_y
        lda     #$003E
        sta     a:ABS16(wGrowBlackTunnelsNextX)
        lda     #$0006
        sta     a:ABS16(wGrowBlackTunnelsHeading)
@next_y:  lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wGrowBlackTunnelsY)
        sta     a:ABS16(wGrowBlackTunnelsNextY)
        cmp     #$0002
        bcs     @clamp_y_hi
        lda     #$0001
        sta     a:ABS16(wGrowBlackTunnelsNextY)
        lda     #$0004
        sta     a:ABS16(wGrowBlackTunnelsHeading)
        bra     @try_dig
@clamp_y_hi:  cmp     #$003E
        beq     @try_dig
        bcc     @try_dig
        lda     #$003E
        sta     a:ABS16(wGrowBlackTunnelsNextY)
        lda     #$0000
        sta     a:ABS16(wGrowBlackTunnelsHeading)
@try_dig:  ldx     a:ABS16(wGrowBlackTunnelsNextX)
        ldy     a:ABS16(wGrowBlackTunnelsNextY)
        jsl     ::Bank02::Nest_CanDig
        cmp     #$0000
        beq     @next_step
        lda     a:ABS16(wGrowBlackTunnelsNextX)
        sta     a:ABS16(wGrowBlackTunnelsX)
        lda     a:ABS16(wGrowBlackTunnelsNextY)
        sta     a:ABS16(wGrowBlackTunnelsY)
        cmp     #$0001
        bne     @next_step
        lda     a:ABS16(wGrowBlackTunnelsX)
        asl     a
        tax
        lda     a:ABS16(wBlackEntranceXByRow),x
        bne     @next_step
        lda     a:ABS16(wGrowBlackTunnelsNextX)
        jsl     ::Bank02::Surf_OpenBlackEntrance
@next_step:  dec     a:ABS16(wGrowBlackTunnelsStepsLeft)
        jmp     @loop

; ----------------------------------------------------------------------------
@done:  rtl

; Red-colony twin of Sim_GrowBlackNestTunnels (random-walk digging, red entrance table)
Sim_GrowRedNestTunnels:
        sta     a:ABS16(wGrowRedTunnelsStepsLeft)
        lda     #$0020
        sta     a:ABS16(wGrowRedTunnelsX)
        tax
        lda     #$0001
        sta     a:ABS16(wGrowRedTunnelsY)
        tay
        lda     #$0004
        sta     a:ABS16(wGrowRedTunnelsHeading)
        jsl     ::Bank02::NestC_DigCell
@loop:  lda     a:ABS16(wGrowRedTunnelsStepsLeft)
        bne     @step
        jmp     @done

; ----------------------------------------------------------------------------
@step:  lda     #$0005
        jsl     ::Bank02::Rand
        adc     #$0005
        adc     a:ABS16(wGrowRedTunnelsHeading)
        and     #$0007
        sta     a:ABS16(wGrowRedTunnelsHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wGrowRedTunnelsX)
        sta     a:ABS16(wGrowRedTunnelsNextX)
        cmp     #$0001
        bcs     @clamp_x_hi
        lda     #$0001
        sta     a:ABS16(wGrowRedTunnelsNextX)
        lda     #$0002
        sta     a:ABS16(wGrowRedTunnelsHeading)
        bra     @next_y
@clamp_x_hi:  cmp     #$003E
        beq     @next_y
        bcc     @next_y
        lda     #$003E
        sta     a:ABS16(wGrowRedTunnelsNextX)
        lda     #$0006
        sta     a:ABS16(wGrowRedTunnelsHeading)
@next_y:  lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wGrowRedTunnelsY)
        sta     a:ABS16(wGrowRedTunnelsNextY)
        cmp     #$0002
        bcs     @clamp_y_hi
        lda     #$0001
        sta     a:ABS16(wGrowRedTunnelsNextY)
        lda     #$0004
        sta     a:ABS16(wGrowRedTunnelsHeading)
        bra     @try_dig
@clamp_y_hi:  cmp     #$003E
        beq     @try_dig
        bcc     @try_dig
        lda     #$003E
        sta     a:ABS16(wGrowRedTunnelsNextY)
        lda     #$0000
        sta     a:ABS16(wGrowRedTunnelsHeading)
@try_dig:  ldx     a:ABS16(wGrowRedTunnelsNextX)
        ldy     a:ABS16(wGrowRedTunnelsNextY)
        jsl     ::Bank02::NestC_CanDig
        cmp     #$0000
        beq     @next_step
        lda     a:ABS16(wGrowRedTunnelsNextX)
        sta     a:ABS16(wGrowRedTunnelsX)
        lda     a:ABS16(wGrowRedTunnelsNextY)
        sta     a:ABS16(wGrowRedTunnelsY)
        cmp     #$0001
        bne     @next_step
        lda     a:ABS16(wGrowRedTunnelsX)
        asl     a
        tax
        lda     a:ABS16(wRedEntranceXByRow),x
        bne     @next_step
        lda     a:ABS16(wGrowRedTunnelsNextX)
        jsl     ::Bank02::Surf_OpenRedEntrance
@next_step:  dec     a:ABS16(wGrowRedTunnelsStepsLeft)
        jmp     @loop

; ----------------------------------------------------------------------------
@done:  rtl

; Resets the yellow ant (energy 100, colony 0, no possess); Full Game picks a free spot in the yard section near (32..47,32..39), other modes use the entrance; then YA_SetPos
Sim_InitYellowAnt:
        stz     $4E
        lda     #$00FD
        sta     z:SIMDP(wYellowCarriedFlags)
        lda     a:ABS16(wYellowPossessActive)
        beq     @not_possessing
        stz     a:ABS16(wYellowPossessActive)
@not_possessing:  lda     #$0064
        jsl     YA_SetEnergy
        stz     z:SIMDP(wYellowColony)
        stz     z:SIMDP(wYellowPossessMode)
        lda     z:SIMDP(wGameMode)
        cmp     #GAMEMODE_FULL
        beq     @fullgame_check
        jmp     @place_at_entrance

; ----------------------------------------------------------------------------
@fullgame_check:  lda     a:ABS16(wYellowFoundedNest)
        beq     @fullgame_random_spot
        jmp     @place_at_entrance

; ----------------------------------------------------------------------------
@fullgame_random_spot:  lda     #$0040
        sta     a:ABS16(wInitYellowAntX)
        lda     #$0020
        sta     a:ABS16(wInitYellowAntY)
        lda     #$0000
        sta     a:ABS16(wInitYellowAntTries)
@try_spot:  lda     a:ABS16(wInitYellowAntTries)
        cmp     #$0064
        beq     @place_surface
        lda     #$0010
        jsl     ::Bank02::Rand
        adc     #$0020
        sta     a:ABS16(wInitYellowAntTryX)
        lda     #$0008
        jsl     ::Bank02::Rand
        adc     #$0020
        sta     a:ABS16(wInitYellowAntTryY)
        tay
        ldx     a:ABS16(wInitYellowAntTryX)
        jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        cmp     #$0010
        bcs     @next_try
        lda     a:ABS16(wInitYellowAntTryX)
        sta     a:ABS16(wInitYellowAntX)
        lda     a:ABS16(wInitYellowAntTryY)
        sta     a:ABS16(wInitYellowAntY)
        bra     @place_surface
@next_try:  inc     a:ABS16(wInitYellowAntTries)
        bra     @try_spot
@place_surface:  lda     #$0001
        sta     a:ABS16(wYASetOccLayer)
        lda     a:ABS16(wInitYellowAntX)
        sta     a:ABS16(wYASetOccX)
        lda     a:ABS16(wInitYellowAntY)
        sta     a:ABS16(wYASetOccY)
        lda     #$0040
        sta     a:ABS16(wYASetOccKind)
        lda     #$0002
        sta     a:ABS16(wYASetOccHeading)
        lda     #$00FF
        sta     a:ABS16(wYASetOccMarker)
        jsl     YA_SetOccupancyAndPos
        bra     @set_pos
@place_at_entrance:  lda     #$0002
        sta     a:ABS16(wYASetOccLayer)
        lda     a:ABS16(wYAPlaceX)
        sta     a:ABS16(wYASetOccX)
        lda     a:ABS16(wYAPlaceY)
        sta     a:ABS16(wYASetOccY)
        lda     #$0010
        sta     a:ABS16(wYASetOccKind)
        lda     #$0002
        sta     a:ABS16(wYASetOccHeading)
        lda     #$00FF
        sta     a:ABS16(wYASetOccMarker)
        jsl     YA_SetOccupancyAndPos
        bra     @set_pos
        lda     #$0001
        sta     z:SIMDP(wYellowLayer)
        stz     z:SIMDP(wYellowColony)
        lda     #$0002
        sta     z:SIMDP(wYellowPossessMode)
        lda     #$0040
        sta     z:SIMDP(wYellowX)
        lda     #$0020
        sta     z:SIMDP(wYellowY)
        lda     #$0010
        sta     z:SIMDP(wYellowKind)
@set_pos:  lda     z:SIMDP(wYellowLayer)
        ldx     z:SIMDP(wYellowX)
        ldy     z:SIMDP(wYellowY)
        jsl     YA_SetPos
        lda     a:ABS16(wYellowDrainPeriod)
        sta     a:ABS16(wYellowDrainCounter)
        rtl

; Digs the black colony's starting shaft: ~7-10 rows down from (32,1) with random sideways drift, then a 2-cell tail and the queen room (Sim_PlaceBlackQueenRoom)
Sim_DigBlackQueenShaft:
        lda     #$0004
        jsl     ::Bank02::Rand
        adc     #$0007
        sta     a:ABS16(wQueenShaftDepth)
        lda     #$0000
        sta     a:ABS16(wQueenShaftDrift)
        lda     #$0020
        sta     a:ABS16(wQueenShaftX)
        lda     #$0001
        sta     a:ABS16(wQueenShaftY)
@down_loop:  lda     a:ABS16(wQueenShaftY)
        cmp     a:ABS16(wQueenShaftDepth)
        bcs     @tail
        tay
        ldx     a:ABS16(wQueenShaftX)
        jsl     ::Bank02::NestB_DigCell
        lda     #$0002
        jsl     ::Bank02::Rand
        cmp     #$0000
        bne     @apply_drift
        lda     #$0003
        jsl     ::Bank02::Rand
        dec     a
        sta     a:ABS16(wQueenShaftDrift)
@apply_drift:  lda     a:ABS16(wQueenShaftDrift)
        clc
        adc     a:ABS16(wQueenShaftX)
        cmp     #$0008
        bcc     @next_row
        cmp     #$0038
        beq     @accept_x
        bcs     @next_row
@accept_x:  sta     a:ABS16(wQueenShaftX)
@next_row:  inc     a:ABS16(wQueenShaftY)
        bra     @down_loop
@tail:  lda     #$0000
        sta     a:ABS16(wQueenShaftDepth)
@tail_loop:  lda     a:ABS16(wQueenShaftDepth)
        cmp     #$0002
        bcs     @room
        ldx     a:ABS16(wQueenShaftX)
        ldy     a:ABS16(wQueenShaftY)
        jsl     ::Bank02::NestB_DigCell
        inc     a:ABS16(wQueenShaftX)
        inc     a:ABS16(wQueenShaftY)
        inc     a:ABS16(wQueenShaftDepth)
        bra     @tail_loop
@room:  ldx     a:ABS16(wQueenShaftX)
        ldy     a:ABS16(wQueenShaftY)
        jsl     ::Bank02::NestB_DigCell
        lda     a:ABS16(wQueenShaftX)
        sta     a:ABS16(wBlackQueenLayX)
        sta     a:ABS16(wYAPlaceX)
        inc     a
        inc     a
        tax
        lda     a:ABS16(wQueenShaftY)
        sta     a:ABS16(wBlackQueenLayX)
        sta     a:ABS16(wYAPlaceY)
        tay
        lda     #$0002
        jsl     Sim_PlaceBlackQueenRoom
        rtl

; A = heading (2), X,Y = cell; digs 3 nest cells (cell, next, +2 along heading), adds two NestB creatures (type $60+A and $68+A, aux 9) and sets wBlackQueenInNest
Sim_PlaceBlackQueenRoom:
        sta     a:ABS16(wQueenRoomHeading)
        eor     #$0004
        sta     a:ABS16(wQueenRoomBackHeading)
        stx     a:ABS16(wQueenRoomX)
        sty     a:ABS16(wQueenRoomY)
        jsl     ::Bank02::NestB_DigCell
        lda     a:ABS16(wQueenRoomBackHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wQueenRoomY)
        tay
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wQueenRoomX)
        tax
        jsl     ::Bank02::NestB_DigCell
        lda     a:ABS16(wQueenRoomBackHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wQueenRoomY)
        tay
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wQueenRoomX)
        tax
        jsl     ::Bank02::NestB_DigCell
        lda     a:ABS16(wQueenRoomX)
        sta     a:ABS16(wNestAddX)
        lda     a:ABS16(wQueenRoomY)
        sta     a:ABS16(wNestAddY)
        lda     a:ABS16(wQueenRoomHeading)
        clc
        adc     #$0060
        sta     a:ABS16(wNestAddFlags)
        lda     #$0009
        sta     a:ABS16(wNestAddState)
        stz     a:ABS16(wNestAddAux)
        jsl     ::Bank02::NestB_Add
        lda     a:ABS16(wQueenRoomBackHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wQueenRoomX)
        sta     a:ABS16(wNestAddX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wQueenRoomY)
        sta     a:ABS16(wNestAddY)
        lda     a:ABS16(wQueenRoomHeading)
        clc
        adc     #$0068
        sta     a:ABS16(wNestAddFlags)
        lda     #$0009
        sta     a:ABS16(wNestAddState)
        stz     a:ABS16(wNestAddAux)
        jsl     ::Bank02::NestB_Add
        inc     a:ABS16(wBlackQueenInNest)
        rtl

; Red-colony twin of Sim_DigBlackQueenShaft (always re-rolls the drift)
Sim_DigRedQueenShaft:
        lda     #$0004
        jsl     ::Bank02::Rand
        adc     #$0007
        sta     a:ABS16(wQueenShaftDepth)
        lda     #$0000
        sta     a:ABS16(wQueenShaftDrift)
        lda     #$0020
        sta     a:ABS16(wQueenShaftX)
        lda     #$0001
        sta     a:ABS16(wQueenShaftY)
@down_loop:  lda     a:ABS16(wQueenShaftY)
        cmp     a:ABS16(wQueenShaftDepth)
        bcs     @tail
        tay
        ldx     a:ABS16(wQueenShaftX)
        jsl     ::Bank02::NestC_DigCell
        lda     #$0003
        jsl     ::Bank02::Rand
        dec     a
        sta     a:ABS16(wQueenShaftDrift)
        clc
        adc     a:ABS16(wQueenShaftX)
        cmp     #$0008
        bcc     @next_row
        cmp     #$0038
        beq     @accept_x
        bcs     @next_row
@accept_x:  sta     a:ABS16(wQueenShaftX)
@next_row:  inc     a:ABS16(wQueenShaftY)
        bra     @down_loop
@tail:  lda     #$0000
        sta     a:ABS16(wQueenShaftDepth)
@tail_loop:  lda     a:ABS16(wQueenShaftDepth)
        cmp     #$0002
        bcs     @room
        ldx     a:ABS16(wQueenShaftX)
        ldy     a:ABS16(wQueenShaftY)
        jsl     ::Bank02::NestC_DigCell
        inc     a:ABS16(wQueenShaftX)
        inc     a:ABS16(wQueenShaftY)
        inc     a:ABS16(wQueenShaftDepth)
        bra     @tail_loop
@room:  ldx     a:ABS16(wQueenShaftX)
        ldy     a:ABS16(wQueenShaftY)
        jsl     ::Bank02::NestC_DigCell
        lda     a:ABS16(wQueenShaftX)
        sta     a:ABS16(wRedQueenLayX)
        inc     a
        inc     a
        tax
        lda     a:ABS16(wQueenShaftY)
        sta     a:ABS16(wRedQueenLayX)
        tay
        lda     #$0002
        jsl     Sim_PlaceRedQueenRoom
        rtl

; Red twin of Sim_PlaceBlackQueenRoom (NestC creatures $E0/$E8+A, counts wRedQueenInNest)
Sim_PlaceRedQueenRoom:
        sta     a:ABS16(wQueenRoomHeading)
        eor     #$0004
        sta     a:ABS16(wQueenRoomBackHeading)
        stx     a:ABS16(wQueenRoomX)
        sty     a:ABS16(wQueenRoomY)
        jsl     ::Bank02::NestC_DigCell
        lda     a:ABS16(wQueenRoomBackHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wQueenRoomY)
        tay
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wQueenRoomX)
        tax
        jsl     ::Bank02::NestC_DigCell
        lda     a:ABS16(wQueenRoomBackHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wQueenRoomY)
        tay
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wQueenRoomX)
        tax
        jsl     ::Bank02::NestC_DigCell
        lda     a:ABS16(wQueenRoomX)
        sta     a:ABS16(wNestAddX)
        lda     a:ABS16(wQueenRoomY)
        sta     a:ABS16(wNestAddY)
        lda     a:ABS16(wQueenRoomHeading)
        clc
        adc     #$00E0
        sta     a:ABS16(wNestAddFlags)
        lda     #$0009
        sta     a:ABS16(wNestAddState)
        stz     a:ABS16(wNestAddAux)
        jsl     ::Bank02::NestC_Add
        lda     a:ABS16(wQueenRoomBackHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wQueenRoomX)
        sta     a:ABS16(wNestAddX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wQueenRoomY)
        sta     a:ABS16(wNestAddY)
        lda     a:ABS16(wQueenRoomHeading)
        clc
        adc     #$00E8
        sta     a:ABS16(wNestAddFlags)
        lda     #$0009
        sta     a:ABS16(wNestAddState)
        stz     a:ABS16(wNestAddAux)
        jsl     ::Bank02::NestC_Add
        inc     a:ABS16(wRedQueenInNest)
        rtl

; A = angle: Q15 sine of (A & $7F) from SineTable (64 = $7FFF). Suspected bugs: the negate step is
; `eor #$0000` and only runs for A & $FF == $7F, so it never returns a negative; and 63 folds to 65 -> sin(1).
Sim_Sin:
        pha
        pha
        sta     $03,s
        and     #$007F
        sta     $01,s
        cmp     #$003F
        beq     @fold
        bcc     @peak_check
@fold:  lda     #$0080
        sec
        sbc     $01,s
        sta     $01,s
@peak_check:  cmp     #$0040
        bne     @lookup
        ldy     #$7FFF
        bra     @sign
@lookup:  lda     $01,s
        and     #$003F
        tax
        lda     f:SineTable,x
        tay
@sign:  lda     $03,s
        and     #$00FF
        cmp     #$007F
        beq     @negate
        bne     @done
@negate:  tya
        eor     #$0000
        inc     a
        tay
@done:  tya
        ply
        ply
        rtl

; A = angle; returns Sim_Sin(A+$40)
Sim_Cos:
        clc
        adc     #$0040
        jsl     Sim_Sin
        rtl

; Drops wFoodClusterCount food items in a random disc (centre = random point in the EEA8/EEAA/EEAC/EEAE rectangle, radius Rand(8)+5) onto free surface cells; terrain <$22 becomes food $48, piles $40-$4A grow by 1; counts wSurfaceFood. Arguments ignored
Sim_ScatterFoodCluster:
        lda     a:ABS16(wFoodClusterCount)
        sta     a:ABS16(wScatterFoodCount)
        lda     a:ABS16(wFoodClusterRectW)
        jsl     ::Bank02::Rand
        clc
        adc     a:ABS16(wFoodClusterRectX)
        tax
        lda     a:ABS16(wFoodClusterRectH)
        jsl     ::Bank02::Rand
        clc
        adc     a:ABS16(wFoodClusterRectY)
        tay
        stx     a:ABS16(wScatterFoodCenterX)
        stx     a:ABS16(wFoodClusterX)
        sty     a:ABS16(wScatterFoodCenterY)
        sty     a:ABS16(wFoodClusterY)
        lda     #$0008
        jsl     ::Bank02::Rand
        adc     #$0005
        sta     a:ABS16(wScatterFoodRadius)
        lda     #$0000
        sta     a:ABS16(wScatterFoodIndex)
@drop_loop:  lda     a:ABS16(wScatterFoodIndex)
        cmp     a:ABS16(wScatterFoodCount)
        bne     @drop_body
        jmp     @done

; ----------------------------------------------------------------------------
@drop_body:  lda     #$0100
        jsl     ::Bank02::Rand
        sta     a:ABS16(wScatterFoodAngle)
        jsl     Sim_Cos
        sta     a:ABS16(wMathB)
        lda     a:ABS16(wScatterFoodRadius)
        jsl     ::Bank02::Rand
        sta     a:ABS16(wScatterFoodDist)
        sta     a:ABS16(wMathA)
        jsl     ::Bank02::Mul16x16Signed
        lda     a:ABS16(wMathProduct)
        asl     a
        lda     a:ABS16(wMathProductHi)
        rol     a
        clc
        adc     a:ABS16(wScatterFoodCenterX)
        sta     a:ABS16(wScatterFoodX)
        lda     a:ABS16(wScatterFoodDist)
        sta     a:ABS16(wMathA)
        lda     a:ABS16(wScatterFoodAngle)
        jsl     Sim_Sin
        sta     a:ABS16(wMathB)
        jsl     ::Bank02::Mul16x16Signed
        lda     a:ABS16(wMathProduct)
        asl     a
        lda     a:ABS16(wMathProductHi)
        rol     a
        clc
        adc     a:ABS16(wScatterFoodCenterY)
        sta     a:ABS16(wScatterFoodY)
        cmp     #$0000
        bpl     @y_nonneg
        jmp     @next_drop

; ----------------------------------------------------------------------------
@y_nonneg:  cmp     #$003F
        beq     @y_ok
        bcc     @y_ok
        jmp     @next_drop

; ----------------------------------------------------------------------------
@y_ok:  tay
        lda     a:ABS16(wScatterFoodX)
        bpl     @x_nonneg
        jmp     @next_drop

; ----------------------------------------------------------------------------
@x_nonneg:  cmp     #$007F
        beq     @x_ok
        bcc     @x_ok
        jmp     @next_drop

; ----------------------------------------------------------------------------
@x_ok:  tax
        jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        beq     @cell_free
        jmp     @next_drop

; ----------------------------------------------------------------------------
@cell_free:  lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        sta     a:ABS16(wScatterFoodAngle)
        lda     a:ABS16(wScatterFoodAngle)
        cmp     #$0022
        bcs     @check_pile
        sep     #$20
        .a8
        lda     #TERRAIN_FOOD
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        inc     a:ABS16(wSurfaceFood)
        bra     @next_drop
@check_pile:  cmp     #$0040
        bcc     @next_drop
        cmp     #$004B
        bcs     @next_drop
        sep     #$20
        .a8
        inc     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        inc     a:ABS16(wSurfaceFood)
@next_drop:  inc     a:ABS16(wScatterFoodIndex)
        jmp     @drop_loop

; ----------------------------------------------------------------------------
@done:  rtl
; A = count: scans columns 0-$3F, rows $10-$4F and drops a surface creature on each empty cell with terrain
; < $50 (40%: kind 6 soldier, state 2; else kind 2 worker, state 4) until count runs out or the table is full.
Sim_ScatterFood:
        sta     a:$F085
        stz     a:$F087
@columnLoop:
        lda     a:$F087
        cmp     #$0040
        bne     @startColumn
        jmp     @done
@startColumn:
        lda     #$0010
        sta     a:$F089
@rowLoop:
        lda     a:$F089
        cmp     #$0050
        bne     @tryCell
        jmp     @columnDone
@tryCell:
        tay
        ldx     a:$F087
        jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        cmp     #$0050
        bcs     @nextRow
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceOccupancy),x
        rep     #$20
        .a16
        bne     @nextRow
        lda     #$000A
        jsl     ::Bank02::Rand
        cmp     #$0004
        bcs     @worker
        lda     #$0030
        sta     a:$F08D
        lda     #$0002
        sta     a:$F08F
        bra     @haveKind
@worker:
        lda     #$0010
        sta     a:$F08D
        lda     #$0004
        sta     a:$F08F
@haveKind:
        lda     #$0008
        jsl     ::Bank02::Rand
        adc     a:$F08D
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceOccupancy),x
        rep     #$20
        .a16
        sta     a:$F08B
        lda     a:$F087
        sta     a:ABS16(wNestAddX)
        lda     a:$F089
        sta     a:ABS16(wNestAddY)
        lda     a:$F08B
        sta     a:ABS16(wNestAddFlags)
        lda     a:$F08F
        sta     a:ABS16(wNestAddState)
        stz     a:ABS16(wNestAddAux)
        jsl     ::Bank02::Surface_Add
        dec     a:$F085
        lda     a:$F085
        bne     @checkFull
        rtl
@checkFull:
        lda     a:ABS16(wSurfaceCount)
        cmp     #NUM_SURFACE_SLOTS
        bcc     @nextRow
        rtl
@nextRow:
        inc     a:$F089
        jmp     @rowLoop
@columnDone:
        inc     a:$F087
        jmp     @columnLoop
@done:
        rtl

; Zeroes wBlackStrengthGrid and wRedStrengthGrid ($40 words each)
Sim_ClearStrengthGrids:
        ldx     #$0000
@loop:  cpx     #$0080
        beq     @done
        stz     a:ABS16(wBlackStrengthGrid),x
        stz     a:ABS16(wRedStrengthGrid),x
        inx
        inx
        bra     @loop
@done:  rtl

; 256 signed words, full sine period, peak $7FFF at word 64 (used by Sim_Sin)
SineTable:
        .word   $0000, $0324, $0647, $096A, $0C8B, $0FAB, $12C8, $15E2
        .word   $18F8, $1C0B, $1F19, $2223, $2528, $2826, $2B1F, $2E11
        .word   $30FB, $33DE, $36BA, $398C, $3C56, $3F17, $41CE, $447A
        .word   $471C, $49B4, $4C3F, $4EBF, $5133, $539B, $55F5, $5842
        .word   $5A82, $5CB4, $5ED7, $60EC, $62F2, $64E8, $66CF, $68A6
        .word   $6A6D, $6C24, $6DCA, $6F5F, $70E2, $7255, $73B5, $7504
        .word   $7641, $776C, $7884, $798A, $7A7D, $7B5D, $7C29, $7CE3
        .word   $7D8A, $7E1D, $7E9D, $7F09, $7F62, $7FA7, $7FD8, $7FF6
        .word   $7FFF, $7FF6, $7FD8, $7FA7, $7F62, $7F09, $7E9D, $7E1D
        .word   $7D8A, $7CE3, $7C29, $7B5D, $7A7D, $798A, $7884, $776C
        .word   $7641, $7504, $73B5, $7255, $70E2, $6F5F, $6DCA, $6C24
        .word   $6A6D, $68A6, $66CF, $64E8, $62F2, $60EC, $5ED7, $5CB4
        .word   $5A82, $5842, $55F5, $539B, $5133, $4EBF, $4C3F, $49B4
        .word   $471C, $447A, $41CE, $3F17, $3C56, $398C, $36BA, $33DE
        .word   $30FB, $2E11, $2B1F, $2826, $2528, $2223, $1F19, $1C0B
        .word   $18F8, $15E2, $12C8, $0FAB, $0C8B, $096A, $0647, $0324
        .word   $0000, $FCDC, $F9B9, $F696, $F375, $F055, $ED38, $EA1E
        .word   $E708, $E3F5, $E0E7, $DDDD, $DAD8, $D7DA, $D4E1, $D1EF
        .word   $CF05, $CC22, $C946, $C674, $C3AA, $C0E9, $BE32, $BB86
        .word   $B8E4, $B64C, $B3C1, $B141, $AECD, $AC65, $AA0B, $A7BE
        .word   $A57E, $A34C, $A129, $9F14, $9D0E, $9B18, $9931, $975A
        .word   $9593, $93DC, $9236, $90A1, $8F1E, $8DAB, $8C4B, $8AFC
        .word   $89BF, $8894, $877C, $8676, $8583, $84A3, $83D7, $831D
        .word   $8276, $81E3, $8163, $80F7, $809E, $8059, $8028, $800A
        .word   $8001, $800A, $8028, $8059, $809E, $80F7, $8163, $81E3
        .word   $8276, $831D, $83D7, $84A3, $8583, $8676, $877C, $8894
        .word   $89BF, $8AFC, $8C4B, $8DAB, $8F1E, $90A1, $9236, $93DC
        .word   $9593, $975A, $9931, $9B18, $9D0E, $9F14, $A129, $A34C
        .word   $A57E, $A7BE, $AA0B, $AC65, $AECD, $B141, $B3C1, $B64C
        .word   $B8E4, $BB86, $BE32, $C0E9, $C3AA, $C674, $C946, $CC22
        .word   $CF05, $D1EF, $D4E1, $D7DA, $DAD8, $DDDD, $E0E7, $E3F5
        .word   $E708, $EA1E, $ED38, $F055, $F375, $F696, $F9B9, $FCDC

; Wrapper: calls Sim_InitHazardsBody (the cmp/arith before it is dead code)
Sim_InitHazards:
        phx
        phy
        tax
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     $01,s
        cmp     #$0025
        jsl     Sim_InitHazardsBody
        bra     @done
@done:  ply
        ply
        rtl

; Antlion_InitFromLevel, Caterpillar_Init, and (outdoors only) places pebble tiles $51 at the 16 listed cells (wPebbleCellX pairs) plus 128 random cells with terrain < $18
Sim_InitHazardsBody:
        lda     #$0004
        jsl     ::Bank02::Rand
        inc     a
        jsl     Antlion_InitFromLevel
        jsl     Caterpillar_Init
        lda     z:SIMDP(wIndoorArea)
        bne     @done
        ldx     #$0000
@pebble_loop:  cpx     #$0020
        beq     @random_pebbles
        phx
        lda     a:ABS16(wPebbleCellY),x
        and     #$00FF
        tay
        lda     a:ABS16(wPebbleCellX),x
        and     #$00FF
        tax
        jsl     InMapBounds
        cmp     #$0000
        beq     @next_pebble
        jsl     ::Bank02::MapIndex128
        sep     #$20
        .a8
        lda     #TERRAIN_PEBBLE
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
@next_pebble:  .a16
        plx
        inx
        inx
        bra     @pebble_loop
@random_pebbles:  ldy     #$0000
@random_loop:  cpy     #$0080
        beq     @done
        lda     #$2000
        jsl     ::Bank02::Rand
        tax
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        cmp     #TERRAIN_MOUND
        bcs     @next_random
        lda     #TERRAIN_PEBBLE
        sta     a:ABS16(wSurfaceTerrain),x
@next_random:  rep     #$20
        .a16
        iny
        bra     @random_loop
@done:  rtl
