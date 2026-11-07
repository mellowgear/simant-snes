; engine/sim/fight.asm -- fights, corpses, raids

; StartFight: in wStartFightArgSlot/X/Y (attacker) and wStartFightArgTargetX/Y (the bumped cell).
; The attacker is deleted outright (flags 0, cell cleared); the defender slot becomes the fight
; cloud (k14, state 10, aux = winner flags), which later turns back into the winner (St10_Fight).
; Note FightWinner gets A = defender, so the FightOdds row is the defender's class.
StartFight:
        ldx     a:ABS16(wStartFightArgSlot)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        stz     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wStartFightAttackerFlags)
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
        sta     a:ABS16(wStartFightDefender)
        lda     a:ABS16(wStartFightDefender)
        cmp     #$0000
        bmi     StartFight_Done
        ldx     a:ABS16(wStartFightDefender)
        lda     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wStartFightAttackerFlags)
        jsl     FightWinner
        sta     a:ABS16(wStartFightWinner)
        and     #$0080
        clc
        adc     #$0070
        ldx     a:ABS16(wStartFightDefender)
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
        ldx     a:ABS16(wStartFightDefender)
        lda     #CRSTATE_FIGHT
        sta     a:ABS16(wSurfaceState),x
        lda     a:ABS16(wStartFightWinner)
        sta     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wStartFightArgTargetX)
        ; X/Y/A =  set up for a call that is not made
        ldy     a:ABS16(wStartFightArgTargetY)
        lda     #$0028
StartFight_Done:  rtl
; FightWinner: A, X = the two ants' flags. Returns A = the winner's flags. A wins if
; Rand(10) < FightOdds[class(A)*4 + class(X)]; if wBlackAlwaysWins, the black one wins.
; The loser's colony gets wBlackKilled/wRedKilled and wStatBlackKilled/wStatRedKilled.
FightWinner:
        sta     a:ABS16(wFightFlagsA)
        stx     a:ABS16(wFightFlagsX)
        lda     a:ABS16(wBlackAlwaysWins)
        beq     FightWinner_Random
        inc     a:ABS16(wStatRedKilled)
        bne     FightWinner_BlackWins
        inc     a:ABS16(wStatRedKilled+2)
FightWinner_BlackWins:  lda     a:ABS16(wFightFlagsA)
        and     #$0080
        beq     FightWinner_AttackerBlack
        lda     a:ABS16(wFightFlagsX)
        rtl
FightWinner_AttackerBlack:  lda     a:ABS16(wFightFlagsA)
        rtl
FightWinner_Random:  lda     a:ABS16(wFightFlagsA)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wFightKindA)
        asl     a
        tax
        lda     f:FightKindClass,x
        sta     a:ABS16(wFightClassA)
        lda     a:ABS16(wFightFlagsX)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wFightKindX)
        asl     a
        tax
        lda     f:FightKindClass,x
        sta     a:ABS16(wFightClassX)
        lda     a:ABS16(wFightClassA)
        asl     a
        asl     a
        clc
        adc     a:ABS16(wFightClassX)
        asl     a
        tax
        lda     f:FightOdds,x
        sta     a:ABS16(wFightOddsValue)
        lda     #$000A
        jsl     Rand
        cmp     a:ABS16(wFightOddsValue)
        bcs     FightWinner_DefenderWinsRoll
        lda     a:ABS16(wFightFlagsA)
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
FightWinner_AttackerWins:  lda     a:ABS16(wFightFlagsA)
        rtl
FightWinner_DefenderWinsRoll:  lda     a:ABS16(wFightFlagsX)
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
FightWinner_DefenderWon:  lda     a:ABS16(wFightFlagsX)
        rtl
; FightOddsIndex: A, X = flags: stores the FightOdds byte index class(A)*4+class(X) (times 2) in $C5.
FightOddsIndex:
        sta     a:ABS16(wFightFlagsA)
        stx     a:ABS16(wFightFlagsX)
        lda     a:ABS16(wFightFlagsA)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wFightKindA)
        asl     a
        tax
        lda     f:FightKindClass,x
        sta     a:ABS16(wFightClassA)
        lda     a:ABS16(wFightFlagsX)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wFightKindX)
        asl     a
        tax
        lda     f:FightKindClass,x
        sta     a:ABS16(wFightClassX)
        lda     a:ABS16(wFightClassA)
        asl     a
        asl     a
        clc
        adc     a:ABS16(wFightClassX)
        asl     a
        sta     $C5
        rtl
; Fight class per kind: 0 workers/eggs, 1 soldiers (k6, k7, k9), 2 breeders (k4, k8), 3 queen (k12/13).
FightKindClass:
        .word   $0000, $0000, $0000, $0000, $0002, $0000, $0001, $0001
        .word   $0002, $0001, $0000, $0000, $0003, $0003, $0000, $0000
; Odds out of 10 that A wins, row = class(A), column = class(X). Soldier vs worker 8, queen vs soldier 6.
FightOdds:
        .word   $0005, $0002, $0007, $0003
        .word   $0008, $0005, $0009, $0004
        .word   $0003, $0001, $0005, $0002
        .word   $0007, $0006, $0008, $0005
; State 10, fight cloud: random heading Rand(7) each tick; Rand(16)==0 resolves: flags = aux (winner),
; state = PickNextState, aux = 0, PlaceCorpse for the loser.
; Bug: heading 7 never chosen (docs/bugs_and_glitches.md)
St10_Fight:
        sta     a:ABS16(wFightCloudSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wFightCloudX)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wFightCloudY)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        and     #$00F8
        sta     a:ABS16(wFightCloudBody)
        lda     #$0007
        jsl     Rand
        adc     a:ABS16(wFightCloudBody)
        sta     a:ABS16(wFightCloudBody)
        ldx     a:ABS16(wFightCloudX)
        ldy     a:ABS16(wFightCloudY)
        jsl     MapIndex128
        txy
        ldx     a:ABS16(wFightCloudSlot)
        lda     a:ABS16(wFightCloudBody)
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
        ldx     a:ABS16(wFightCloudX)
        ldy     a:ABS16(wFightCloudY)
        jsl     MapIndex128
        txy
        ldx     a:ABS16(wFightCloudSlot)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        tyx
        sta     a:$00,x
        ldx     a:ABS16(wFightCloudSlot)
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
        ldx     a:ABS16(wFightCloudSlot)
        stz     a:ABS16(wSurfaceAux),x
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        and     #$0080
        eor     #$0080
        ldx     a:ABS16(wFightCloudX)
        ldy     a:ABS16(wFightCloudY)
        jsl     PlaceCorpse
        bra     St10_Fight_Done
St10_Fight_Done:  rtl
; Puts a corpse tile at (X,Y): 100-entry ring wCorpseX/wCorpseY (index wCorpseIndex) clears the oldest
; corpse ($10-$17), then writes $10-$13 black / $14-$17 red into wSurfaceTerrain unless the cell is $50.
; A corpse replaces any terrain but an entrance (food included, without touching wSurfaceFood);
; the recycled oldest corpse becomes plain ground 0, not the map's original tile.
PlaceCorpse:
        sta     a:ABS16(wCorpseColony)
        stx     a:ABS16(wCorpseNewX)
        sty     a:ABS16(wCorpseNewY)
        jsl     MapIndex128
        stx     a:ABS16(wCorpseCell)
        inc     a:ABS16(wCorpseIndex)
        lda     a:ABS16(wCorpseIndex)
        cmp     #$0064
        bcc     PlaceCorpse_HaveIndex
        stz     a:ABS16(wCorpseIndex)
PlaceCorpse_HaveIndex:  lda     a:ABS16(wCorpseIndex)
        asl     a
        tax
        lda     a:ABS16(wCorpseY),x
        sta     a:ABS16(wCorpseOldY)
        tay
        lda     a:ABS16(wCorpseX),x
        sta     a:ABS16(wCorpseOldX)
        tax
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        sta     a:ABS16(wCorpseOldTile)
        lda     a:ABS16(wCorpseOldTile)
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
        lda     a:ABS16(wCorpseNewX)
        sta     a:ABS16(wCorpseX),x
        lda     a:ABS16(wCorpseNewY)
        sta     a:ABS16(wCorpseY),x
        ldx     a:ABS16(wCorpseCell)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        cmp     #TERRAIN_ENTRANCE
        beq     PlaceCorpse_Done
        lda     a:ABS16(wCorpseColony)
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
        ldx     a:ABS16(wCorpseCell)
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
        sta     a:ABS16(wRaidSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wRaidX)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wRaidFlags)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wRaidY)
        tay
        ldx     a:ABS16(wRaidX)
        jsl     MapIndex128
        stx     a:ABS16(wRaidCell)
        ldx     a:ABS16(wRaidX)
        ldy     a:ABS16(wRaidY)
        jsl     IsNestEntrance
        cmp     #$0000
        beq     St7_Raid_NotEntrance
        ldx     a:ABS16(wRaidX)
        ldy     a:ABS16(wRaidY)
        lda     a:ABS16(wRaidSlot)
        jsl     EnterNest
        rtl
St7_Raid_NotEntrance:  lda     a:ABS16(wRaidFlags)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wRaidKind)
        asl     a
        tax
        lda     f:RaidIsCarrier,x
        beq     St7_Raid_NotCarrier
        lda     a:ABS16(wRaidFlags)
        and     #$0087
        sta     a:ABS16(wRaidColonyHeading)
        lda     f:RaidDropKind,x
        asl     a
        asl     a
        asl     a
        ora     a:ABS16(wRaidColonyHeading)
        sta     a:ABS16(wRaidFlags)
St7_Raid_NotCarrier:  lda     a:ABS16(wRaidFlags)
        and     #$00F8
        sta     a:ABS16(wRaidBody)
        lda     a:ABS16(wRaidX)
        sta     a:ABS16(wSteerAntX)
        lda     a:ABS16(wRaidY)
        sta     a:ABS16(wSteerAntY)
        lda     a:ABS16(wRaidFlags)
        and     #$0007
        sta     a:ABS16(wSteerAntHeading)
        lda     a:ABS16(wRaidFlags)
        eor     #$0080
        sta     a:ABS16(wSteerAntFlags)
        jsl     Steer_Home
        sta     a:ABS16(wRaidHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wRaidX)
        sta     a:ABS16(wRaidNewX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wRaidY)
        sta     a:ABS16(wRaidNewY)
        tay
        ldx     a:ABS16(wRaidNewX)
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
        lda     a:ABS16(wRaidFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wRaidBody)
        ldx     a:ABS16(wRaidSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wRaidCell)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
St7_Raid_Passable:  ldx     a:ABS16(wRaidNewX)
        ldy     a:ABS16(wRaidNewY)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wRaidOccAhead)
        bne     St7_Raid_CellOccupied
        lda     a:ABS16(wRaidHeading)
        ora     a:ABS16(wRaidBody)
        sep     #$20
        .a8
        sta     a:$00,x
        ldx     a:ABS16(wRaidSlot)
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wRaidCell)
        stz     a:$00,x
        ldx     a:ABS16(wRaidSlot)
        lda     a:ABS16(wRaidNewX)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wRaidNewY)
        sta     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        jmp     St7_Raid_Done

St7_Raid_CellOccupied:  jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        beq     St7_Raid_NotYellow
        lda     a:ABS16(wRaidFlags)
        and     #$0080
        sta     a:ABS16(wRaidColonyHeading)
        lda     z:SIMDP(wYellowColony)
        and     #$0080
        cmp     a:ABS16(wRaidColonyHeading)
        beq     St7_Raid_YellowIsAlly
        ldx     a:ABS16(wRaidSlot)
        lda     #$0001
        jsl     ::Bank03::FightYellowAnt
        bra     St7_Raid_YellowDone
St7_Raid_YellowIsAlly:  lda     a:ABS16(wRaidFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wRaidBody)
        ldx     a:ABS16(wRaidSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wRaidCell)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
St7_Raid_YellowDone:  bra     St7_Raid_Done
St7_Raid_NotYellow:  lda     a:ABS16(wRaidOccAhead)
        and     #$0080
        sta     a:ABS16(wRaidColonyHeading)
        lda     a:ABS16(wRaidFlags)
        and     #$0080
        cmp     a:ABS16(wRaidColonyHeading)
        bne     St7_Raid_Enemy
        lda     a:ABS16(wRaidFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wRaidBody)
        ldx     a:ABS16(wRaidSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wRaidCell)
        sta     a:$00,x
        rep     #$20
        .a16
        ldx     a:ABS16(wRaidFlags)
        lda     a:ABS16(wRaidKind)
        jsl     PickNextState
        ldx     a:ABS16(wRaidSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceState),x
        rep     #$20
        .a16
        bra     St7_Raid_Done
St7_Raid_Enemy:  lda     a:ABS16(wRaidSlot)
        sta     a:ABS16(wStartFightArgSlot)
        lda     a:ABS16(wRaidX)
        sta     a:ABS16(wStartFightArgX)
        lda     a:ABS16(wRaidY)
        sta     a:ABS16(wStartFightArgY)
        lda     a:ABS16(wRaidNewX)
        sta     a:ABS16(wStartFightArgTargetX)
        lda     a:ABS16(wRaidNewY)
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
