; engine/sim/fight.asm -- fights, corpses, raids

; Attacker at slot A bumps an enemy: removes the attacker and its cell, finds the defender, runs
; FightWinner; defender becomes a fight cloud (k14, state 10, aux = winner flags).
StartFight:
        ldx     a:ABS16(wStartFightArgSlot)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        stz     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wStartFightTemp0)
        ldx     a:ABS16(wStartFightArgX)
        ldy     a:ABS16(wStartFightArgY)
        jsl     MapIndex128
        sep     #$20
        .a8
        stz     a:$00,x
        rep     #$20
        .a16
        ldx     a:ABS16(wStartFightArgTargetX)
        ldy     a:ABS16(wStartFightArgTargetY)
        jsl     FindSurfCreatureAt
        sta     a:ABS16(wStartFightTemp1)
        lda     a:ABS16(wStartFightTemp1)
        cmp     #$0000
        bmi     StartFight_Done
        ldx     a:ABS16(wStartFightTemp1)
        lda     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wStartFightTemp0)
        jsl     FightWinner
        sta     a:ABS16(wStartFightTemp2)
        and     #$0080
        clc
        adc     #$0070
        ldx     a:ABS16(wStartFightTemp1)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        pha
        ldx     a:ABS16(wStartFightArgTargetX)
        ldy     a:ABS16(wStartFightArgTargetY)
        jsl     MapIndex128
        pla
        sep     #$20
        .a8
        sta     a:$00,x
        ldx     a:ABS16(wStartFightTemp1)
        lda     #CRSTATE_FIGHT
        sta     a:ABS16(wSurfaceState),x
        lda     a:ABS16(wStartFightTemp2)
        sta     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wStartFightArgTargetX)
        ldy     a:ABS16(wStartFightArgTargetY)
        lda     #$0028
StartFight_Done:  rtl
; Attacker wins if Rand(10) < FightOdds[class(att)*4+class(def)]; if wBlackAlwaysWins, the black creature wins.
; The loser's colony gets wBlackKilled/wRedKilled and wStatBlackKilled/wStatRedKilled.
FightWinner:
        sta     a:ABS16(wFightWinnerArgA)
        stx     a:ABS16(wFightWinnerArgX)
        lda     a:ABS16(wBlackAlwaysWins)
        beq     FightWinner_Random
        inc     a:ABS16(wStatRedKilled)
        bne     FightWinner_BlackWins
        inc     a:ABS16(wStatRedKilled+2)
FightWinner_BlackWins:  lda     a:ABS16(wFightWinnerArgA)
        and     #$0080
        beq     FightWinner_AttackerBlack
        lda     a:ABS16(wFightWinnerArgX)
        rtl
FightWinner_AttackerBlack:  lda     a:ABS16(wFightWinnerArgA)
        rtl
FightWinner_Random:  lda     a:ABS16(wFightWinnerArgA)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wFightWinnerTempKindA)
        asl     a
        tax
        lda     f:FightKindClass,x
        sta     a:ABS16(wFightWinnerTempClassA)
        lda     a:ABS16(wFightWinnerArgX)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wFightWinnerTempKindX)
        asl     a
        tax
        lda     f:FightKindClass,x
        sta     a:ABS16(wFightWinnerTempClassX)
        lda     a:ABS16(wFightWinnerTempClassA)
        asl     a
        asl     a
        clc
        adc     a:ABS16(wFightWinnerTempClassX)
        asl     a
        tax
        lda     f:FightOdds,x
        sta     a:ABS16(wFightWinnerTemp0)
        lda     #$000A
        jsl     Rand
        cmp     a:ABS16(wFightWinnerTemp0)
        bcs     FightWinner_DefenderWinsRoll
        lda     a:ABS16(wFightWinnerArgA)
        and     #$0080
        beq     FightWinner_RedDied
        inc     a:ABS16(wBlackKilled)
        inc     a:ABS16(wStatBlackKilled)
        bne     FightWinner_AttackerWinsCounted
        inc     a:ABS16(wStatBlackKilled+2)
FightWinner_AttackerWinsCounted:  bra     FightWinner_AttackerWins
FightWinner_RedDied:  inc     a:ABS16(wRedKilled)
        inc     a:ABS16(wStatRedKilled)
        bne     FightWinner_AttackerWins
        inc     a:ABS16(wStatRedKilled+2)
FightWinner_AttackerWins:  lda     a:ABS16(wFightWinnerArgA)
        rtl
FightWinner_DefenderWinsRoll:  lda     a:ABS16(wFightWinnerArgX)
        and     #$0080
        beq     FightWinner_RedDied2
        inc     a:ABS16(wBlackKilled)
        inc     a:ABS16(wStatBlackKilled)
        bne     FightWinner_DefenderWinsCounted
        inc     a:ABS16(wStatBlackKilled+2)
FightWinner_DefenderWinsCounted:  bra     FightWinner_DefenderWon
FightWinner_RedDied2:  inc     a:ABS16(wRedKilled)
        inc     a:ABS16(wStatRedKilled)
        bne     FightWinner_DefenderWon
        inc     a:ABS16(wStatRedKilled+2)
FightWinner_DefenderWon:  lda     a:ABS16(wFightWinnerArgX)
        rtl
; Builds the FightOdds index from the two ants' kinds via FightKindClass.
FightOddsIndex:
        sta     a:ABS16(wFightWinnerArgA)
        stx     a:ABS16(wFightWinnerArgX)
        lda     a:ABS16(wFightWinnerArgA)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wFightWinnerTempKindA)
        asl     a
        tax
        lda     f:FightKindClass,x
        sta     a:ABS16(wFightWinnerTempClassA)
        lda     a:ABS16(wFightWinnerArgX)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wFightWinnerTempKindX)
        asl     a
        tax
        lda     f:FightKindClass,x
        sta     a:ABS16(wFightWinnerTempClassX)
        lda     a:ABS16(wFightWinnerTempClassA)
        asl     a
        asl     a
        clc
        adc     a:ABS16(wFightWinnerTempClassX)
        asl     a
        sta     $C5
        rtl
; Fight class per kind (0-15), used by FightOddsIndex.
FightKindClass:
        .word   $0000, $0000, $0000, $0000, $0002, $0000, $0001, $0001
        .word   $0002, $0001, $0000, $0000, $0003, $0003, $0000, $0000
; Attacker-wins odds out of 10, indexed class_attacker*4 + class_defender.
FightOdds:
        .word   $0005, $0002, $0007, $0003
        .word   $0008, $0005, $0009, $0004
        .word   $0003, $0001, $0005, $0002
        .word   $0007, $0006, $0008, $0005
; State 10, fight cloud: random heading Rand(7) each tick; Rand(16)==0 resolves: flags = aux (winner),
; state = PickNextState, aux = 0, PlaceCorpse for the loser.
; Bug: heading 7 never chosen (docs/bugs_and_glitches.md)
St10_Fight:
        sta     a:ABS16(wSt10FightArgA)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt10FightTemp0)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt10FightTemp1)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        and     #$00F8
        sta     a:ABS16(wSt10FightTemp2)
        lda     #$0007
        jsl     Rand
        adc     a:ABS16(wSt10FightTemp2)
        sta     a:ABS16(wSt10FightTemp2)
        ldx     a:ABS16(wSt10FightTemp0)
        ldy     a:ABS16(wSt10FightTemp1)
        jsl     MapIndex128
        txy
        ldx     a:ABS16(wSt10FightArgA)
        lda     a:ABS16(wSt10FightTemp2)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        tyx
        sta     a:$00,x
        rep     #$20
        .a16
        lda     #$0010
        jsl     Rand
        bne     St10_Fight_Done
        ldx     a:ABS16(wSt10FightTemp0)
        ldy     a:ABS16(wSt10FightTemp1)
        jsl     MapIndex128
        txy
        ldx     a:ABS16(wSt10FightArgA)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        tyx
        sta     a:$00,x
        ldx     a:ABS16(wSt10FightArgA)
        sta     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        tax
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        jsl     PickNextState
        ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceState),x
        ldx     a:ABS16(wSt10FightArgA)
        stz     a:ABS16(wSurfaceAux),x
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        and     #$0080
        eor     #$0080
        ldx     a:ABS16(wSt10FightTemp0)
        ldy     a:ABS16(wSt10FightTemp1)
        jsl     PlaceCorpse
        bra     St10_Fight_Done
St10_Fight_Done:  rtl
; Puts a corpse tile at (X,Y): 100-entry ring wCorpseX/wCorpseY (index wCorpseIndex) clears the oldest
; corpse ($10-$17), then writes $10-$13 black / $14-$17 red into wSurfaceTerrain unless the cell is $50.
PlaceCorpse:
        sta     a:ABS16(wPlaceCorpseArgA)
        stx     a:ABS16(wPlaceCorpseArgX)
        sty     a:ABS16(wPlaceCorpseArgY)
        jsl     MapIndex128
        stx     a:ABS16(wPlaceCorpseTemp3)
        inc     a:ABS16(wCorpseIndex)
        lda     a:ABS16(wCorpseIndex)
        cmp     #$0064
        bcc     PlaceCorpse_HaveIndex
        stz     a:ABS16(wCorpseIndex)
PlaceCorpse_HaveIndex:  lda     a:ABS16(wCorpseIndex)
        asl     a
        tax
        lda     a:ABS16(wCorpseY),x
        sta     a:ABS16(wPlaceCorpseTemp1)
        tay
        lda     a:ABS16(wCorpseX),x
        sta     a:ABS16(wPlaceCorpseTemp0)
        tax
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        sta     a:ABS16(wPlaceCorpseTemp2)
        lda     a:ABS16(wPlaceCorpseTemp2)
        cmp     #TERRAIN_CORPSE_BLACK
        bcc     PlaceCorpse_OldCorpseGone
        cmp     #TERRAIN_MOUND
        bcs     PlaceCorpse_OldCorpseGone
        sep     #$20
        .a8
        stz     a:ABS16(wSurfaceTerrain),x
        rep     #$20
PlaceCorpse_OldCorpseGone:  .a16
        lda     a:ABS16(wCorpseIndex)
        asl     a
        tax
        lda     a:ABS16(wPlaceCorpseArgX)
        sta     a:ABS16(wCorpseX),x
        lda     a:ABS16(wPlaceCorpseArgY)
        sta     a:ABS16(wCorpseY),x
        ldx     a:ABS16(wPlaceCorpseTemp3)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        cmp     #TERRAIN_ENTRANCE
        beq     PlaceCorpse_Done
        lda     a:ABS16(wPlaceCorpseArgA)
        beq     PlaceCorpse_BlackCorpse
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0003
        clc
        adc     #TERRAIN_CORPSE_RED
        bra     PlaceCorpse_SetCorpse
PlaceCorpse_BlackCorpse:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0003
        clc
        adc     #TERRAIN_CORPSE_BLACK
PlaceCorpse_SetCorpse:  sep     #$20
        .a8
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
PlaceCorpse_Done:  .a16
        ldx     a:ABS16(wPlaceCorpseTemp3)
        sep     #$20
        .a8
        stz     a:$00,x
        rep     #$20
        .a16
        rtl
; Turns the heading toward a random heading (TurnToward); used when the step is blocked.
TurnRandom:
        tax
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        tay
        jsl     TurnToward
        rtl
; State 7, raid enemy nest: drops any carried item (RaidDropKind), Steer_Home with the colony bit flipped
; (climbs the enemy nest scent); nestmate -> PickNextState, enemy -> fight, entrance -> enters that nest.
St7_Raid:
        sta     a:ABS16(wSt7RaidArgA)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt7RaidTemp0)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt7RaidTemp6)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt7RaidTemp1)
        tay
        ldx     a:ABS16(wSt7RaidTemp0)
        jsl     MapIndex128
        stx     a:ABS16(wSt7RaidTemp9)
        ldx     a:ABS16(wSt7RaidTemp0)
        ldy     a:ABS16(wSt7RaidTemp1)
        jsl     IsNestEntrance
        cmp     #$0000
        beq     St7_Raid_NotEntrance
        ldx     a:ABS16(wSt7RaidTemp0)
        ldy     a:ABS16(wSt7RaidTemp1)
        lda     a:ABS16(wSt7RaidArgA)
        jsl     EnterNest
        rtl
St7_Raid_NotEntrance:  lda     a:ABS16(wSt7RaidTemp6)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wSt7RaidTemp7)
        asl     a
        tax
        lda     f:RaidIsCarrier,x
        beq     St7_Raid_NotCarrier
        lda     a:ABS16(wSt7RaidTemp6)
        and     #$0087
        sta     a:ABS16(wSt7RaidTemp10)
        lda     f:RaidDropKind,x
        asl     a
        asl     a
        asl     a
        ora     a:ABS16(wSt7RaidTemp10)
        sta     a:ABS16(wSt7RaidTemp6)
St7_Raid_NotCarrier:  lda     a:ABS16(wSt7RaidTemp6)
        and     #$00F8
        sta     a:ABS16(wSt7RaidTemp4)
        lda     a:ABS16(wSt7RaidTemp0)
        sta     a:ABS16(wSteerAntX)
        lda     a:ABS16(wSt7RaidTemp1)
        sta     a:ABS16(wSteerAntY)
        lda     a:ABS16(wSt7RaidTemp6)
        and     #$0007
        sta     a:ABS16(wSteerAntHeading)
        lda     a:ABS16(wSt7RaidTemp6)
        eor     #$0080
        sta     a:ABS16(wSteerAntFlags)
        jsl     Steer_Home
        sta     a:ABS16(wSt7RaidTemp5)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wSt7RaidTemp0)
        sta     a:ABS16(wSt7RaidTemp2)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wSt7RaidTemp1)
        sta     a:ABS16(wSt7RaidTemp3)
        tay
        ldx     a:ABS16(wSt7RaidTemp2)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        cmp     #TERRAIN_ENTRANCE
        beq     St7_Raid_Passable
        bcc     St7_Raid_Passable
        lda     a:ABS16(wSt7RaidTemp6)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wSt7RaidTemp4)
        ldx     a:ABS16(wSt7RaidArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt7RaidTemp9)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
St7_Raid_Passable:  ldx     a:ABS16(wSt7RaidTemp2)
        ldy     a:ABS16(wSt7RaidTemp3)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wSt7RaidTemp8)
        bne     St7_Raid_CellOccupied
        lda     a:ABS16(wSt7RaidTemp5)
        ora     a:ABS16(wSt7RaidTemp4)
        sep     #$20
        .a8
        sta     a:$00,x
        ldx     a:ABS16(wSt7RaidArgA)
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt7RaidTemp9)
        stz     a:$00,x
        ldx     a:ABS16(wSt7RaidArgA)
        lda     a:ABS16(wSt7RaidTemp2)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wSt7RaidTemp3)
        sta     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        jmp     St7_Raid_Done

St7_Raid_CellOccupied:  jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        beq     St7_Raid_NotYellow
        lda     a:ABS16(wSt7RaidTemp6)
        and     #$0080
        sta     a:ABS16(wSt7RaidTemp10)
        lda     z:SIMDP(wYellowColony)
        and     #$0080
        cmp     a:ABS16(wSt7RaidTemp10)
        beq     St7_Raid_YellowIsAlly
        ldx     a:ABS16(wSt7RaidArgA)
        lda     #$0001
        jsl     ::Bank03::FightYellowAnt
        bra     St7_Raid_YellowDone
St7_Raid_YellowIsAlly:  lda     a:ABS16(wSt7RaidTemp6)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wSt7RaidTemp4)
        ldx     a:ABS16(wSt7RaidArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt7RaidTemp9)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
St7_Raid_YellowDone:  bra     St7_Raid_Done
St7_Raid_NotYellow:  lda     a:ABS16(wSt7RaidTemp8)
        and     #$0080
        sta     a:ABS16(wSt7RaidTemp10)
        lda     a:ABS16(wSt7RaidTemp6)
        and     #$0080
        cmp     a:ABS16(wSt7RaidTemp10)
        bne     St7_Raid_Enemy
        lda     a:ABS16(wSt7RaidTemp6)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wSt7RaidTemp4)
        ldx     a:ABS16(wSt7RaidArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt7RaidTemp9)
        sta     a:$00,x
        rep     #$20
        .a16
        ldx     a:ABS16(wSt7RaidTemp6)
        lda     a:ABS16(wSt7RaidTemp7)
        jsl     PickNextState
        ldx     a:ABS16(wSt7RaidArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceState),x
        rep     #$20
        .a16
        bra     St7_Raid_Done
St7_Raid_Enemy:  lda     a:ABS16(wSt7RaidArgA)
        sta     a:ABS16(wStartFightArgSlot)
        lda     a:ABS16(wSt7RaidTemp0)
        sta     a:ABS16(wStartFightArgX)
        lda     a:ABS16(wSt7RaidTemp1)
        sta     a:ABS16(wStartFightArgY)
        lda     a:ABS16(wSt7RaidTemp2)
        sta     a:ABS16(wStartFightArgTargetX)
        lda     a:ABS16(wSt7RaidTemp3)
        sta     a:ABS16(wStartFightArgTargetY)
        jsl     StartFight
St7_Raid_Done:  rtl
; Kind after dropping a carried item (odd kind -> even), indexed by kind.
RaidDropKind:
        .word   $0000, $0002, $0002, $0002, $0004, $0002, $0006, $0006
        .word   $0008, $0006, $000A, $000B, $000C, $000D, $000E, $000F
; Per-kind flag: 1 for the odd kinds 1-9 (carry bit set), else 0.
RaidIsCarrier:
        .word   $0000, $0001, $0000, $0001, $0000, $0001, $0000, $0001
        .word   $0000, $0001, $0000, $0000, $0000, $0000, $0000, $0000
; X,Y = tile: returns 1 if in bounds and wSurfaceTerrain is $50 (nest entrance).
IsNestEntrance:
        phx
        phy
        jsl     ::Bank03::InMapBounds
        cmp     #$0000
        bne     IsNestEntrance_InBounds
        lda     #$0000
        bra     IsNestEntrance_Done
IsNestEntrance_InBounds:  lda     $03,s
        tax
        lda     $01,s
        tay
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        cmp     #TERRAIN_ENTRANCE
        bne     IsNestEntrance_NotEntrance
        lda     #$0001
        bra     IsNestEntrance_Done
IsNestEntrance_NotEntrance:  lda     #$0000
IsNestEntrance_Done:  ply
        ply
        rtl
; Returns 1 if A is a food pile tile ($48-$4B).
IsFoodTile:
        pha
        lda     $01,s
        cmp     #TERRAIN_FOOD
        bcc     IsFoodTile_NotFood
        cmp     #TERRAIN_FOOD_FULL
        beq     IsFoodTile_Food
        bcc     IsFoodTile_Food
IsFoodTile_NotFood:  lda     #$0000
        bra     IsFoodTile_Done
IsFoodTile_Food:  lda     #$0001
IsFoodTile_Done:  ply
        rtl
