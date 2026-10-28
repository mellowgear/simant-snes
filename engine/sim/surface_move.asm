; engine/sim/surface_move.asm -- surface handlers 0-6, EnterNest

; State 12: nest scent under the creature < 110 -> GoHome step, else plain wander.
; Bug: always reads the red nest scent layer (docs/bugs_and_glitches.md)
St12_NestScentWander:
        pha
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        beq     St12_NestScentWander_Black
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        lsr     a
        tay
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        lsr     a
        tax
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestScent),x
        rep     #$20
        .a16
        bra     St12_NestScentWander_HaveScent
St12_NestScentWander_Black:  sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        lsr     a
        tay
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        lsr     a
        tax
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestScent),x
        rep     #$20
St12_NestScentWander_HaveScent:  .a16
        cmp     #$006E
        bcs     St12_NestScentWander_WeakScent
        lda     $01,s
        jsl     St1_GoHome
        bra     St12_NestScentWander_Done
St12_NestScentWander_WeakScent:  lda     $01,s
        jsl     Move_WanderPlain
St12_NestScentWander_Done:  ply
        rtl
; States 0/11, forage/wander: Steer_Wander, lays nest scent from wSurfaceAux, erodes own trail. Food ahead
; -> state 3, kind+1, TakeFood, aux=200; entrance -> EnterNest; enemy -> StartFight; yellow ant cell ->
; FightYellowAnt or JoinRecruits (wYellowColony, wYellowHungry); 1/8 -> state 2.
St0_Forage:
        sta     a:ABS16(wSt0ForageArgA)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt0ForageTemp0)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt0ForageTemp6)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt0ForageTemp1)
        tay
        ldx     a:ABS16(wSt0ForageTemp0)
        jsl     MapIndex128
        stx     a:ABS16(wSt0ForageTemp10)
        ldx     a:ABS16(wSt0ForageTemp0)
        ldy     a:ABS16(wSt0ForageTemp1)
        jsl     IsNestEntrance
        cmp     #$0000
        beq     St0_Forage_NotEntrance
        ldx     a:ABS16(wSt0ForageTemp0)
        ldy     a:ABS16(wSt0ForageTemp1)
        lda     a:ABS16(wSt0ForageArgA)
        jsl     EnterNest
        rtl
St0_Forage_NotEntrance:  lda     a:ABS16(wSt0ForageTemp6)
        and     #$00F8
        sta     a:ABS16(wSt0ForageTemp4)
        lda     a:ABS16(wSt0ForageTemp6)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wSt0ForageTemp7)
        ldx     a:ABS16(wSt0ForageTemp0)
        ldy     a:ABS16(wSt0ForageTemp1)
        lda     a:ABS16(wSt0ForageTemp6)
        and     #$0007
        jsl     Steer_Wander
        sta     a:ABS16(wSt0ForageTemp5)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wSt0ForageTemp0)
        sta     a:ABS16(wSt0ForageTemp2)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wSt0ForageTemp1)
        sta     a:ABS16(wSt0ForageTemp3)
        tay
        ldx     a:ABS16(wSt0ForageTemp2)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt0ForageTemp8)
        jsl     IsFoodTile
        cmp     #$0000
        beq     St0_Forage_NoFoodPickup
        lda     a:ABS16(wSt0ForageTemp7)
        cmp     #$0006
        beq     St0_Forage_PickUpFood
        cmp     #$0002
        bne     St0_Forage_NoFoodPickup
St0_Forage_PickUpFood:  ldx     a:ABS16(wSt0ForageArgA)
        lda     a:ABS16(wSt0ForageTemp4)
        ora     a:ABS16(wSt0ForageTemp5)
        ora     #$0008
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt0ForageTemp10)
        sta     a:$00,x
        ldx     a:ABS16(wSt0ForageArgA)
        lda     #CRSTATE_CARRY_FOOD
        sta     a:ABS16(wSurfaceState),x
        rep     #$20
        .a16
        ldx     a:ABS16(wSt0ForageTemp2)
        ldy     a:ABS16(wSt0ForageTemp3)
        jsl     TakeFood
        ldx     a:ABS16(wSt0ForageArgA)
        sep     #$20
        .a8
        lda     #$C8
        sta     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        rtl
St0_Forage_NoFoodPickup:  lda     a:ABS16(wSt0ForageTemp8)
        cmp     #TERRAIN_ENTRANCE
        beq     St0_Forage_Passable
        bcc     St0_Forage_Passable
        lda     a:ABS16(wSt0ForageTemp6)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wSt0ForageTemp4)
        ldx     a:ABS16(wSt0ForageArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt0ForageArgA)
        lda     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt0ForageTemp10)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
St0_Forage_Passable:  ldx     a:ABS16(wSt0ForageTemp2)
        ldy     a:ABS16(wSt0ForageTemp3)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wSt0ForageTemp9)
        beq     St0_Forage_CellEmpty
        jmp     St0_Forage_CellOccupied

St0_Forage_CellEmpty:  lda     a:ABS16(wSt0ForageTemp5)
        ora     a:ABS16(wSt0ForageTemp4)
        ldy     a:ABS16(wSt0ForageArgA)
        sep     #$20
        .a8
        sta     a:$00,x
        tyx
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt0ForageTemp10)
        stz     a:$00,x
        ldx     a:ABS16(wSt0ForageArgA)
        lda     a:ABS16(wSt0ForageTemp2)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wSt0ForageTemp3)
        sta     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        beq     St0_Forage_DecayTrail
        sep     #$20
        .a8
        dec     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        lda     a:ABS16(wSt0ForageTemp6)
        and     #$0080
        beq     St0_Forage_BlackScent
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wSt0ForageTemp2)
        ldy     a:ABS16(wSt0ForageTemp3)
        jsl     ::Bank03::DepositNestScentR
        bra     St0_Forage_DecayTrail
St0_Forage_BlackScent:  lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wSt0ForageTemp2)
        ldy     a:ABS16(wSt0ForageTemp3)
        jsl     ::Bank03::DepositNestScentB
St0_Forage_DecayTrail:  ldx     a:ABS16(wSt0ForageTemp2)
        ldy     a:ABS16(wSt0ForageTemp3)
        lda     a:ABS16(wSt0ForageTemp6)
        and     #$0080
        jsl     ::Bank03::DecayFoodTrail
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        bne     St0_Forage_MoveDone
        lda     a:ABS16(wSt0ForageTemp7)
        cmp     #$0006
        beq     St0_Forage_StartFollowTrail
        cmp     #$0002
        bne     St0_Forage_MoveDone
St0_Forage_StartFollowTrail:  ldx     a:ABS16(wSt0ForageArgA)
        sep     #$20
        .a8
        lda     #CRSTATE_FOLLOW_TRAIL
        sta     a:ABS16(wSurfaceState),x
        rep     #$20
St0_Forage_MoveDone:  .a16
        jmp     St0_Forage_Done

St0_Forage_CellOccupied:  jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        bne     St0_Forage_YellowAnt
        jmp     St0_Forage_NotYellow

St0_Forage_YellowAnt:  lda     a:ABS16(wSt0ForageTemp6)
        and     #$0080
        sta     a:ABS16(wSt0ForageTemp11)
        lda     z:SIMDP(wYellowColony)
        and     #$0080
        cmp     a:ABS16(wSt0ForageTemp11)
        beq     St0_Forage_YellowIsAlly
        ldx     a:ABS16(wSt0ForageArgA)
        lda     #$0001
        jsl     ::Bank03::FightYellowAnt
        bra     St0_Forage_YellowDone
St0_Forage_YellowIsAlly:  lda     a:ABS16(wYellowHungry)
        beq     St0_Forage_NotHungry
        ldx     a:ABS16(wSt0ForageArgA)
        lda     a:ABS16(wSt0ForageTemp5)
        ora     a:ABS16(wSt0ForageTemp4)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        ldy     a:ABS16(wSt0ForageTemp10)
        ldx     a:ABS16(wSt0ForageArgA)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        tyx
        sta     a:$00,x
        rep     #$20
        .a16
        ldx     a:ABS16(wSt0ForageTemp0)
        ldy     a:ABS16(wSt0ForageTemp1)
        lda     a:ABS16(wSt0ForageTemp5)
        jsl     ::Bank03::JoinRecruits
St0_Forage_NotHungry:  lda     a:ABS16(wSt0ForageTemp6)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wSt0ForageTemp4)
        ldx     a:ABS16(wSt0ForageArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt0ForageArgA)
        lda     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt0ForageTemp10)
        sta     a:$00,x
        rep     #$20
St0_Forage_YellowDone:  .a16
        bra     St0_Forage_Done
St0_Forage_NotYellow:  lda     a:ABS16(wSt0ForageTemp9)
        and     #$0080
        sta     a:ABS16(wSt0ForageTemp11)
        lda     a:ABS16(wSt0ForageTemp6)
        and     #$0080
        cmp     a:ABS16(wSt0ForageTemp11)
        bne     St0_Forage_Enemy
        lda     a:ABS16(wSt0ForageTemp6)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wSt0ForageTemp4)
        ldx     a:ABS16(wSt0ForageArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt0ForageArgA)
        lda     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt0ForageTemp10)
        sta     a:$00,x
        rep     #$20
        .a16
        ldx     a:ABS16(wSt0ForageTemp6)
        lda     a:ABS16(wSt0ForageTemp7)
        jsl     PickNextState
        ldx     a:ABS16(wSt0ForageArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceState),x
        rep     #$20
        .a16
        bra     St0_Forage_Done
St0_Forage_Enemy:  lda     a:ABS16(wSt0ForageArgA)
        sta     a:ABS16(wStartFightArgSlot)
        lda     a:ABS16(wSt0ForageTemp0)
        sta     a:ABS16(wStartFightArgX)
        lda     a:ABS16(wSt0ForageTemp1)
        sta     a:ABS16(wStartFightArgY)
        lda     a:ABS16(wSt0ForageTemp2)
        sta     a:ABS16(wStartFightArgTargetX)
        lda     a:ABS16(wSt0ForageTemp3)
        sta     a:ABS16(wStartFightArgTargetY)
        jsl     StartFight
St0_Forage_Done:  rtl
; Plain wander step used by states 12, 14, 15: Steer_Wander and the common move/collision skeleton
; (blocked -> TurnRandom, enemy -> StartFight, yellow ant -> FightYellowAnt).
Move_WanderPlain:
        sta     a:ABS16(wMoveWanderPlainArgA)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wMoveWanderPlainTemp0)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wMoveWanderPlainTemp6)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wMoveWanderPlainTemp1)
        tay
        ldx     a:ABS16(wMoveWanderPlainTemp0)
        jsl     MapIndex128
        stx     a:ABS16(wMoveWanderPlainTemp8)
        ldx     a:ABS16(wMoveWanderPlainTemp0)
        ldy     a:ABS16(wMoveWanderPlainTemp1)
        jsl     IsNestEntrance
        cmp     #$0000
        beq     Move_WanderPlain_NotEntrance
        ldx     a:ABS16(wMoveWanderPlainTemp0)
        ldy     a:ABS16(wMoveWanderPlainTemp1)
        lda     a:ABS16(wMoveWanderPlainArgA)
        jsl     EnterNest
        rtl
Move_WanderPlain_NotEntrance:  lda     a:ABS16(wMoveWanderPlainTemp6)
        and     #$00F8
        sta     a:ABS16(wMoveWanderPlainTemp4)
        ldx     a:ABS16(wMoveWanderPlainTemp0)
        ldy     a:ABS16(wMoveWanderPlainTemp1)
        lda     a:ABS16(wMoveWanderPlainTemp6)
        and     #$0007
        jsl     Steer_Wander
        sta     a:ABS16(wMoveWanderPlainTemp5)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wMoveWanderPlainTemp0)
        sta     a:ABS16(wMoveWanderPlainTemp2)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wMoveWanderPlainTemp1)
        sta     a:ABS16(wMoveWanderPlainTemp3)
        tay
        ldx     a:ABS16(wMoveWanderPlainTemp2)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        cmp     #TERRAIN_ENTRANCE
        beq     Move_WanderPlain_Passable
        bcc     Move_WanderPlain_Passable
        lda     a:ABS16(wMoveWanderPlainTemp6)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wMoveWanderPlainTemp4)
        ldx     a:ABS16(wMoveWanderPlainArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wMoveWanderPlainTemp8)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
Move_WanderPlain_Passable:  ldx     a:ABS16(wMoveWanderPlainTemp2)
        ldy     a:ABS16(wMoveWanderPlainTemp3)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wMoveWanderPlainTemp7)
        bne     Move_WanderPlain_CellOccupied
        lda     a:ABS16(wMoveWanderPlainTemp5)
        ora     a:ABS16(wMoveWanderPlainTemp4)
        sep     #$20
        .a8
        sta     a:$00,x
        ldx     a:ABS16(wMoveWanderPlainArgA)
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wMoveWanderPlainTemp8)
        stz     a:$00,x
        ldx     a:ABS16(wMoveWanderPlainArgA)
        lda     a:ABS16(wMoveWanderPlainTemp2)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wMoveWanderPlainTemp3)
        sta     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        jmp     Move_WanderPlain_Done

Move_WanderPlain_CellOccupied:  jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        beq     Move_WanderPlain_NotYellow
        lda     a:ABS16(wMoveWanderPlainTemp6)
        and     #$0080
        sta     a:ABS16(wMoveWanderPlainTemp9)
        lda     z:SIMDP(wYellowColony)
        and     #$0080
        cmp     a:ABS16(wMoveWanderPlainTemp9)
        beq     Move_WanderPlain_YellowIsAlly
        ldx     a:ABS16(wMoveWanderPlainArgA)
        lda     #$0001
        jsl     ::Bank03::FightYellowAnt
        bra     Move_WanderPlain_YellowDone
Move_WanderPlain_YellowIsAlly:  lda     a:ABS16(wMoveWanderPlainTemp6)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wMoveWanderPlainTemp4)
        ldx     a:ABS16(wMoveWanderPlainArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wMoveWanderPlainTemp8)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
Move_WanderPlain_YellowDone:  bra     Move_WanderPlain_Done
Move_WanderPlain_NotYellow:  lda     a:ABS16(wMoveWanderPlainTemp7)
        and     #$0080
        sta     a:ABS16(wMoveWanderPlainTemp9)
        lda     a:ABS16(wMoveWanderPlainTemp6)
        and     #$0080
        cmp     a:ABS16(wMoveWanderPlainTemp9)
        bne     Move_WanderPlain_Enemy
        lda     a:ABS16(wMoveWanderPlainTemp6)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wMoveWanderPlainTemp4)
        ldx     a:ABS16(wMoveWanderPlainArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wMoveWanderPlainTemp8)
        sta     a:$00,x
        rep     #$20
        .a16
        bra     Move_WanderPlain_Done
Move_WanderPlain_Enemy:  lda     a:ABS16(wMoveWanderPlainArgA)
        sta     a:ABS16(wStartFightArgSlot)
        lda     a:ABS16(wMoveWanderPlainTemp0)
        sta     a:ABS16(wStartFightArgX)
        lda     a:ABS16(wMoveWanderPlainTemp1)
        sta     a:ABS16(wStartFightArgY)
        lda     a:ABS16(wMoveWanderPlainTemp2)
        sta     a:ABS16(wStartFightArgTargetX)
        lda     a:ABS16(wMoveWanderPlainTemp3)
        sta     a:ABS16(wStartFightArgTargetY)
        jsl     StartFight
Move_WanderPlain_Done:  rtl
; State 5, scatter: random heading with EdgeBounce, lays nest scent; k5/k9 revert (kind-3) with 1/8 per
; tick then PickNextState; other kinds PickNextState at once. No collision checks.
St5_Scatter:
        sta     a:ABS16(wSt5ScatterArgA)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestStDefaultArgX)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestStDefaultArgY)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt5ScatterTemp1)
        and     #$00F8
        sta     a:ABS16(wSt5ScatterTemp0)
        lda     a:ABS16(wSt5ScatterTemp1)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wNestStDefaultKind)
        ldx     a:ABS16(wNestStDefaultArgX)
        ldy     a:ABS16(wNestStDefaultArgY)
        jsl     MapIndex128
        stx     a:ABS16(wNestStDefaultCellIndex)
        lda     a:ABS16(wSt5ScatterTemp1)
        and     #$0007
        tax
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        tay
        jsl     TurnToward
        sta     a:ABS16(wNestStDefaultArgA)
        ldx     a:ABS16(wNestStDefaultArgX)
        ldy     a:ABS16(wNestStDefaultArgY)
        jsl     EdgeBounce
        sta     a:ABS16(wSt5ScatterTemp2)
        beq     St5_Scatter_NoBounce
        dec     a
        and     #$0007
        sta     a:ABS16(wNestStDefaultArgA)
St5_Scatter_NoBounce:  lda     a:ABS16(wNestStDefaultArgA)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestStDefaultArgX)
        sta     a:ABS16(wNestStDefaultNextX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestStDefaultArgY)
        sta     a:ABS16(wNestStDefaultNextY)
        lda     a:ABS16(wNestStDefaultKind)
        cmp     #$0005
        beq     St5_Scatter_MaybeRepick
        cmp     #$0009
        bne     St5_Scatter_RepickNow
St5_Scatter_MaybeRepick:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        bne     St5_Scatter_NoRepick
        ldx     a:ABS16(wSt5ScatterArgA)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        sec
        sbc     #$18
        sta     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        ldx     a:ABS16(wSt5ScatterTemp1)
        lda     a:ABS16(wNestStDefaultKind)
        jsl     PickNextState
        ldx     a:ABS16(wSt5ScatterArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceState),x
        stz     a:ABS16(wSurfaceAux),x
        lda     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wNestStDefaultCellIndex)
        lda     a:$00,x
        rep     #$20
        .a16
        rtl
St5_Scatter_RepickNow:  ldx     a:ABS16(wSt5ScatterTemp1)
        lda     a:ABS16(wNestStDefaultKind)
        jsl     PickNextState
        ldx     a:ABS16(wSt5ScatterArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceState),x
        stz     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        rtl
St5_Scatter_NoRepick:  ldx     a:ABS16(wNestStDefaultNextX)
        ldy     a:ABS16(wNestStDefaultNextY)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        cmp     #TERRAIN_ENTRANCE
        beq     St5_Scatter_Passable
        bcc     St5_Scatter_Passable
        lda     a:ABS16(wSt5ScatterTemp1)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wSt5ScatterTemp0)
        ldx     a:ABS16(wSt5ScatterArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wNestStDefaultCellIndex)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
St5_Scatter_Passable:  lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        bne     St5_Scatter_CellOccupied
        lda     a:ABS16(wNestStDefaultArgA)
        ora     a:ABS16(wSt5ScatterTemp0)
        sep     #$20
        .a8
        sta     a:$00,x
        ldx     a:ABS16(wSt5ScatterArgA)
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wNestStDefaultCellIndex)
        stz     a:$00,x
        lda     a:ABS16(wNestStDefaultNextX)
        ldx     a:ABS16(wSt5ScatterArgA)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wNestStDefaultNextY)
        sta     a:ABS16(wSurfaceY),x
        lda     #$00
        xba
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        beq     St5_Scatter_Done
        sep     #$20
        .a8
        dec     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        lda     a:ABS16(wSt5ScatterTemp1)
        and     #$0080
        beq     St5_Scatter_BlackScent
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestStDefaultNextX)
        ldy     a:ABS16(wNestStDefaultNextY)
        jsl     ::Bank03::DepositNestScentR
        bra     St5_Scatter_Done
St5_Scatter_BlackScent:  lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wNestStDefaultNextX)
        ldy     a:ABS16(wNestStDefaultNextY)
        jsl     ::Bank03::DepositNestScentB
St5_Scatter_Done:  rtl
St5_Scatter_CellOccupied:  lda     a:ABS16(wSt5ScatterTemp1)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wSt5ScatterTemp0)
        ldx     a:ABS16(wSt5ScatterArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        lda     a:ABS16(wNestStDefaultCellIndex)
        tay
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        tyx
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
; States 1/4, go home: Steer_Home, lays nest scent from wSurfaceAux. Food -> state 3, enemy -> StartFight,
; entrance -> EnterNest.
St1_GoHome:
        sta     a:ABS16(wSt1GoHomeArgA)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt1GoHomeTemp0)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt1GoHomeTemp6)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt1GoHomeTemp1)
        tay
        ldx     a:ABS16(wSt1GoHomeTemp0)
        jsl     MapIndex128
        stx     a:ABS16(wSt1GoHomeTemp10)
        ldx     a:ABS16(wSt1GoHomeTemp0)
        ldy     a:ABS16(wSt1GoHomeTemp1)
        jsl     IsNestEntrance
        cmp     #$0000
        beq     St1_GoHome_NotEntrance
        ldx     a:ABS16(wSt1GoHomeTemp0)
        ldy     a:ABS16(wSt1GoHomeTemp1)
        lda     a:ABS16(wSt1GoHomeArgA)
        jsl     EnterNest
        rtl
St1_GoHome_NotEntrance:  lda     a:ABS16(wSt1GoHomeTemp6)
        and     #$00F8
        sta     a:ABS16(wSt1GoHomeTemp4)
        lda     a:ABS16(wSt1GoHomeTemp6)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wSt1GoHomeTemp7)
        lda     a:ABS16(wSt1GoHomeTemp0)
        sta     a:ABS16(wSteerAntX)
        lda     a:ABS16(wSt1GoHomeTemp1)
        sta     a:ABS16(wSteerAntY)
        lda     a:ABS16(wSt1GoHomeTemp6)
        sta     a:ABS16(wSteerAntFlags)
        and     #$0007
        sta     a:ABS16(wSteerAntHeading)
        jsl     Steer_Home
        sta     a:ABS16(wSt1GoHomeTemp5)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wSt1GoHomeTemp0)
        sta     a:ABS16(wSt1GoHomeTemp2)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wSt1GoHomeTemp1)
        sta     a:ABS16(wSt1GoHomeTemp3)
        tay
        ldx     a:ABS16(wSt1GoHomeTemp2)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt1GoHomeTemp8)
        jsl     IsFoodTile
        cmp     #$0000
        beq     St1_GoHome_NoFoodPickup
        lda     a:ABS16(wSt1GoHomeTemp7)
        cmp     #$0006
        beq     St1_GoHome_PickUpFood
        cmp     #$0002
        bne     St1_GoHome_NoFoodPickup
St1_GoHome_PickUpFood:  ldx     a:ABS16(wSt1GoHomeArgA)
        lda     a:ABS16(wSt1GoHomeTemp4)
        ora     a:ABS16(wSt1GoHomeTemp5)
        ora     #$0008
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt1GoHomeTemp10)
        sta     a:$00,x
        ldx     a:ABS16(wSt1GoHomeArgA)
        lda     #CRSTATE_CARRY_FOOD
        sta     a:ABS16(wSurfaceState),x
        rep     #$20
        .a16
        ldx     a:ABS16(wSt1GoHomeTemp2)
        ldy     a:ABS16(wSt1GoHomeTemp3)
        jsl     TakeFood
        ldx     a:ABS16(wSt1GoHomeArgA)
        lda     #$00C8
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        rtl
St1_GoHome_NoFoodPickup:  lda     a:ABS16(wSt1GoHomeTemp8)
        cmp     #TERRAIN_ENTRANCE
        beq     St1_GoHome_Passable
        bcc     St1_GoHome_Passable
        lda     a:ABS16(wSt1GoHomeTemp6)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wSt1GoHomeTemp4)
        ldx     a:ABS16(wSt1GoHomeArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        ldy     a:ABS16(wSt1GoHomeTemp10)
        ldx     a:ABS16(wSt1GoHomeArgA)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        tyx
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
St1_GoHome_Passable:  ldx     a:ABS16(wSt1GoHomeTemp2)
        ldy     a:ABS16(wSt1GoHomeTemp3)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wSt1GoHomeTemp9)
        beq     St1_GoHome_CellEmpty
        jmp     St1_GoHome_CellOccupied

St1_GoHome_CellEmpty:  lda     a:ABS16(wSt1GoHomeTemp5)
        ora     a:ABS16(wSt1GoHomeTemp4)
        sep     #$20
        .a8
        sta     a:$00,x
        ldx     a:ABS16(wSt1GoHomeArgA)
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt1GoHomeTemp10)
        stz     a:$00,x
        ldx     a:ABS16(wSt1GoHomeArgA)
        lda     a:ABS16(wSt1GoHomeTemp2)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wSt1GoHomeTemp3)
        sta     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        beq     St1_GoHome_MoveDone
        sep     #$20
        .a8
        dec     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        lda     a:ABS16(wSt1GoHomeTemp6)
        and     #$0080
        beq     St1_GoHome_BlackScent
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wSt1GoHomeTemp2)
        ldy     a:ABS16(wSt1GoHomeTemp3)
        jsl     ::Bank03::DepositNestScentR
        bra     St1_GoHome_MoveDone
St1_GoHome_BlackScent:  lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wSt1GoHomeTemp2)
        ldy     a:ABS16(wSt1GoHomeTemp3)
        jsl     ::Bank03::DepositNestScentB
St1_GoHome_MoveDone:  jmp     St1_GoHome_Done

St1_GoHome_CellOccupied:  jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        bne     St1_GoHome_YellowAnt
        jmp     St1_GoHome_NotYellow

St1_GoHome_YellowAnt:  lda     a:ABS16(wSt1GoHomeTemp6)
        and     #$0080
        sta     a:ABS16(wSt1GoHomeTemp11)
        lda     z:SIMDP(wYellowColony)
        and     #$0080
        cmp     a:ABS16(wSt1GoHomeTemp11)
        beq     St1_GoHome_YellowIsAlly
        ldx     a:ABS16(wSt1GoHomeArgA)
        lda     #$0001
        jsl     ::Bank03::FightYellowAnt
        bra     St1_GoHome_YellowDone
St1_GoHome_YellowIsAlly:  lda     a:ABS16(wYellowHungry)
        beq     St1_GoHome_NotHungry
        ldx     a:ABS16(wSt1GoHomeArgA)
        lda     a:ABS16(wSt1GoHomeTemp5)
        ora     a:ABS16(wSt1GoHomeTemp4)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        ldy     a:ABS16(wSt1GoHomeTemp10)
        ldx     a:ABS16(wSt1GoHomeArgA)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        tyx
        sta     a:$00,x
        rep     #$20
        .a16
        ldx     a:ABS16(wSt1GoHomeTemp0)
        ldy     a:ABS16(wSt1GoHomeTemp1)
        lda     a:ABS16(wSt1GoHomeTemp5)
        jsl     ::Bank03::JoinRecruits
St1_GoHome_NotHungry:  lda     a:ABS16(wSt1GoHomeTemp6)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wSt1GoHomeTemp4)
        ldx     a:ABS16(wSt1GoHomeArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        ldy     a:ABS16(wSt1GoHomeTemp10)
        ldx     a:ABS16(wSt1GoHomeArgA)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        tyx
        sta     a:$00,x
        rep     #$20
St1_GoHome_YellowDone:  .a16
        bra     St1_GoHome_Done
St1_GoHome_NotYellow:  lda     a:ABS16(wSt1GoHomeTemp9)
        and     #$0080
        sta     a:ABS16(wSt1GoHomeTemp11)
        lda     a:ABS16(wSt1GoHomeTemp6)
        and     #$0080
        cmp     a:ABS16(wSt1GoHomeTemp11)
        bne     St1_GoHome_Enemy
        lda     a:ABS16(wSt1GoHomeTemp6)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wSt1GoHomeTemp4)
        ldx     a:ABS16(wSt1GoHomeArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt1GoHomeArgA)
        lda     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt1GoHomeTemp10)
        sta     a:$00,x
        rep     #$20
        .a16
        bra     St1_GoHome_Done
St1_GoHome_Enemy:  lda     a:ABS16(wSt1GoHomeArgA)
        sta     a:ABS16(wStartFightArgSlot)
        lda     a:ABS16(wSt1GoHomeTemp0)
        sta     a:ABS16(wStartFightArgX)
        lda     a:ABS16(wSt1GoHomeTemp1)
        sta     a:ABS16(wStartFightArgY)
        lda     a:ABS16(wSt1GoHomeTemp2)
        sta     a:ABS16(wStartFightArgTargetX)
        lda     a:ABS16(wSt1GoHomeTemp3)
        sta     a:ABS16(wStartFightArgTargetY)
        jsl     StartFight
St1_GoHome_Done:  rtl
; State 3, carry food home: Steer_Home, lays food trail (DepositFoodTrailB/R) with aux (aux--);
; entrance -> EnterNest. Bug: moves without the occupancy test (docs/bugs_and_glitches.md)
St3_CarryFood:
        sta     a:ABS16(wSt3CarryFoodArgA)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt3CarryFoodTemp0)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt3CarryFoodTemp6)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt3CarryFoodTemp1)
        tay
        ldx     a:ABS16(wSt3CarryFoodTemp0)
        jsl     MapIndex128
        stx     a:ABS16(wSt3CarryFoodTemp7)
        ldx     a:ABS16(wSt3CarryFoodTemp0)
        ldy     a:ABS16(wSt3CarryFoodTemp1)
        jsl     IsNestEntrance
        cmp     #$0000
        beq     St3_CarryFood_NotEntrance
        ldx     a:ABS16(wSt3CarryFoodTemp0)
        ldy     a:ABS16(wSt3CarryFoodTemp1)
        lda     a:ABS16(wSt3CarryFoodArgA)
        jsl     EnterNest
        rtl
St3_CarryFood_NotEntrance:  lda     a:ABS16(wSt3CarryFoodTemp6)
        and     #$00F8
        sta     a:ABS16(wSt3CarryFoodTemp4)
        lda     a:ABS16(wSt3CarryFoodTemp6)
        sta     a:ABS16(wSteerAntFlags)
        and     #$0007
        sta     a:ABS16(wSteerAntHeading)
        lda     a:ABS16(wSt3CarryFoodTemp0)
        sta     a:ABS16(wSteerAntX)
        lda     a:ABS16(wSt3CarryFoodTemp1)
        sta     a:ABS16(wSteerAntY)
        jsl     Steer_Home
        sta     a:ABS16(wSt3CarryFoodTemp5)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wSt3CarryFoodTemp0)
        sta     a:ABS16(wSt3CarryFoodTemp2)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wSt3CarryFoodTemp1)
        sta     a:ABS16(wSt3CarryFoodTemp3)
        tay
        ldx     a:ABS16(wSt3CarryFoodTemp2)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        cmp     #TERRAIN_ENTRANCE
        beq     St3_CarryFood_Passable
        bcc     St3_CarryFood_Passable
        lda     a:ABS16(wSt3CarryFoodTemp6)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wSt3CarryFoodTemp4)
        ldx     a:ABS16(wSt3CarryFoodArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt3CarryFoodArgA)
        lda     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt3CarryFoodTemp7)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
St3_CarryFood_Passable:  lda     a:ABS16(wSt3CarryFoodTemp5)
        ora     a:ABS16(wSt3CarryFoodTemp4)
        sep     #$20
        .a8
        sta     a:$00,x
        ldx     a:ABS16(wSt3CarryFoodArgA)
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt3CarryFoodTemp7)
        stz     a:$00,x
        ldx     a:ABS16(wSt3CarryFoodArgA)
        lda     a:ABS16(wSt3CarryFoodTemp2)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wSt3CarryFoodTemp3)
        sta     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        beq     St3_CarryFood_Done
        sep     #$20
        .a8
        dec     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        lda     a:ABS16(wSt3CarryFoodTemp6)
        and     #$0080
        beq     St3_CarryFood_BlackTrail
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wSt3CarryFoodTemp2)
        ldy     a:ABS16(wSt3CarryFoodTemp3)
        jsl     ::Bank03::DepositFoodTrailR
        bra     St3_CarryFood_Done
St3_CarryFood_BlackTrail:  lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wSt3CarryFoodTemp2)
        ldy     a:ABS16(wSt3CarryFoodTemp3)
        jsl     ::Bank03::DepositFoodTrailB
St3_CarryFood_Done:  rtl
; State 2, follow food trail (Steer_FollowFoodTrail), lays nest scent, wears own trail. Every 32 ticks
; -> 13; trail lost: 1/8 -> 0 else PickNextState; food -> 3; enemy -> 10.
; Bug: clears slot 0's aux; erodes trail cell (x/4,y/4) (docs/bugs_and_glitches.md)
St2_FollowTrail:
        sta     a:ABS16(wSt2FollowTrailArgA)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt2FollowTrailTemp0)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt2FollowTrailTemp6)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt2FollowTrailTemp1)
        tay
        ldx     a:ABS16(wSt2FollowTrailTemp0)
        jsl     MapIndex128
        stx     a:ABS16(wSt2FollowTrailTemp10)
        ldx     a:ABS16(wSt2FollowTrailTemp0)
        ldy     a:ABS16(wSt2FollowTrailTemp1)
        jsl     IsNestEntrance
        cmp     #$0000
        beq     St2_FollowTrail_NotEntrance
        ldx     a:ABS16(wSt2FollowTrailTemp0)
        ldy     a:ABS16(wSt2FollowTrailTemp1)
        lda     a:ABS16(wSt2FollowTrailArgA)
        jsl     EnterNest
        rtl
St2_FollowTrail_NotEntrance:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$FFFF
        adc     a:ABS16(wSweepIndex)
        and     #$001F
        bne     St2_FollowTrail_NoPause
        ldx     a:ABS16(wSt2FollowTrailArgA)
        sep     #$20
        .a8
        lda     #CRSTATE_PAUSE
        sta     a:ABS16(wSurfaceState),x
        rep     #$20
        .a16
        rtl
St2_FollowTrail_NoPause:  lda     a:ABS16(wSt2FollowTrailTemp6)
        and     #$00F8
        sta     a:ABS16(wSt2FollowTrailTemp4)
        lda     a:ABS16(wSt2FollowTrailTemp6)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wSt2FollowTrailTemp7)
        lda     a:ABS16(wSt2FollowTrailTemp7)
        cmp     #$0006
        beq     St2_FollowTrail_FoodTask
        cmp     #$0002
        beq     St2_FollowTrail_FoodTask
        lda     a:ABS16(wSt2FollowTrailTemp7)
        ldx     a:ABS16(wSt2FollowTrailTemp6)
        jsl     PickNextState
        ldx     a:ABS16(wSt2FollowTrailArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceState),x
        stz     a:ABS16(wSurfaceAux)
        rep     #$20
        .a16
        rtl
St2_FollowTrail_FoodTask:  lda     a:ABS16(wSt2FollowTrailTemp0)
        sta     a:ABS16(wSteerAntX)
        lda     a:ABS16(wSt2FollowTrailTemp1)
        sta     a:ABS16(wSteerAntY)
        lda     a:ABS16(wSt2FollowTrailTemp6)
        sta     a:ABS16(wSteerAntFlags)
        and     #$0007
        sta     a:ABS16(wSteerAntHeading)
        jsl     Steer_FollowFoodTrail
        sta     a:ABS16(wSt2FollowTrailTemp5)
        cmp     #$0000
        bpl     St2_FollowTrail_HasHeading
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        beq     St2_FollowTrail_LostTrailRepick
        lda     #$0000
        bra     St2_FollowTrail_SetLostState
St2_FollowTrail_LostTrailRepick:  lda     a:ABS16(wSt2FollowTrailTemp7)
        ldx     a:ABS16(wSt2FollowTrailTemp6)
        jsl     PickNextState
St2_FollowTrail_SetLostState:  ldx     a:ABS16(wSt2FollowTrailArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceState),x
        stz     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        lda     a:ABS16(wSt2FollowTrailTemp0)
        lsr     a
        tax
        lda     a:ABS16(wSt2FollowTrailTemp1)
        lsr     a
        tay
        lda     a:ABS16(wSt2FollowTrailTemp6)
        and     #$0080
        jsl     ::Bank03::DecayFoodTrail
        rtl
St2_FollowTrail_HasHeading:  lda     a:ABS16(wSt2FollowTrailTemp5)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wSt2FollowTrailTemp0)
        sta     a:ABS16(wSt2FollowTrailTemp2)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wSt2FollowTrailTemp1)
        sta     a:ABS16(wSt2FollowTrailTemp3)
        tay
        ldx     a:ABS16(wSt2FollowTrailTemp2)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt2FollowTrailTemp8)
        jsl     IsFoodTile
        cmp     #$0000
        beq     St2_FollowTrail_NotFood
        lda     a:ABS16(wSt2FollowTrailTemp4)
        ora     a:ABS16(wSt2FollowTrailTemp5)
        ora     #$0008
        ldx     a:ABS16(wSt2FollowTrailArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt2FollowTrailArgA)
        lda     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt2FollowTrailTemp10)
        sta     a:$00,x
        ldx     a:ABS16(wSt2FollowTrailArgA)
        lda     #CRSTATE_CARRY_FOOD
        sta     a:ABS16(wSurfaceState),x
        rep     #$20
        .a16
        ldx     a:ABS16(wSt2FollowTrailTemp2)
        ldy     a:ABS16(wSt2FollowTrailTemp3)
        jsl     TakeFood
        ldx     a:ABS16(wSt2FollowTrailArgA)
        sep     #$20
        .a8
        lda     #$C8
        sta     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        rtl
St2_FollowTrail_NotFood:  lda     a:ABS16(wSt2FollowTrailTemp8)
        cmp     #TERRAIN_ENTRANCE
        beq     St2_FollowTrail_Passable
        bcc     St2_FollowTrail_Passable
        lda     a:ABS16(wSt2FollowTrailTemp6)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wSt2FollowTrailTemp4)
        ldx     a:ABS16(wSt2FollowTrailArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt2FollowTrailTemp10)
        sta     a:$00,x
        rep     #$20
        .a16
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$000F
        bne     St2_FollowTrail_NoRepick
        ldx     a:ABS16(wSt2FollowTrailTemp6)
        lda     a:ABS16(wSt2FollowTrailTemp7)
        jsl     PickNextState
        ldx     a:ABS16(wSt2FollowTrailArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceState),x
        stz     a:ABS16(wSurfaceAux),x
        rep     #$20
St2_FollowTrail_NoRepick:  .a16
        rtl
St2_FollowTrail_Passable:  ldx     a:ABS16(wSt2FollowTrailTemp2)
        ldy     a:ABS16(wSt2FollowTrailTemp3)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wSt2FollowTrailTemp9)
        beq     St2_FollowTrail_CellEmpty
        jmp     St2_FollowTrail_CellOccupied

St2_FollowTrail_CellEmpty:  lda     a:ABS16(wSt2FollowTrailTemp5)
        ora     a:ABS16(wSt2FollowTrailTemp4)
        sep     #$20
        .a8
        sta     a:$00,x
        ldx     a:ABS16(wSt2FollowTrailArgA)
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt2FollowTrailTemp10)
        stz     a:$00,x
        ldx     a:ABS16(wSt2FollowTrailArgA)
        lda     a:ABS16(wSt2FollowTrailTemp2)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wSt2FollowTrailTemp3)
        sta     a:ABS16(wSurfaceY),x
        lda     #$00
        xba
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        beq     St2_FollowTrail_DecayTrail
        sep     #$20
        .a8
        dec     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        lda     a:ABS16(wSt2FollowTrailTemp6)
        and     #$0080
        beq     St2_FollowTrail_BlackScent
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wSt2FollowTrailTemp2)
        ldy     a:ABS16(wSt2FollowTrailTemp3)
        jsl     ::Bank03::DepositNestScentR
        bra     St2_FollowTrail_DecayTrail
St2_FollowTrail_BlackScent:  lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wSt2FollowTrailTemp2)
        ldy     a:ABS16(wSt2FollowTrailTemp3)
        jsl     ::Bank03::DepositNestScentB
St2_FollowTrail_DecayTrail:  ldx     a:ABS16(wSt2FollowTrailTemp2)
        ldy     a:ABS16(wSt2FollowTrailTemp3)
        lda     a:ABS16(wSt2FollowTrailTemp6)
        and     #$0080
        jsl     ::Bank03::DecayFoodTrail
        jmp     St2_FollowTrail_Done

St2_FollowTrail_CellOccupied:  jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        bne     St2_FollowTrail_YellowAnt
        jmp     St2_FollowTrail_NotYellow

St2_FollowTrail_YellowAnt:  lda     a:ABS16(wSt2FollowTrailTemp6)
        and     #$0080
        sta     a:ABS16(wSt2FollowTrailTemp11)
        lda     z:SIMDP(wYellowColony)
        and     #$0080
        cmp     a:ABS16(wSt2FollowTrailTemp11)
        beq     St2_FollowTrail_YellowIsAlly
        ldx     a:ABS16(wSt2FollowTrailArgA)
        lda     #$0001
        jsl     ::Bank03::FightYellowAnt
        bra     St2_FollowTrail_YellowDone
St2_FollowTrail_YellowIsAlly:  lda     a:ABS16(wYellowHungry)
        beq     St2_FollowTrail_NotHungry
        lda     a:ABS16(wSt2FollowTrailTemp5)
        ora     a:ABS16(wSt2FollowTrailTemp4)
        ldx     a:ABS16(wSt2FollowTrailArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt2FollowTrailArgA)
        lda     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt2FollowTrailTemp10)
        sta     a:$00,x
        rep     #$20
        .a16
        ldx     a:ABS16(wSt2FollowTrailTemp0)
        ldy     a:ABS16(wSt2FollowTrailTemp1)
        lda     a:ABS16(wSt2FollowTrailTemp5)
        jsl     ::Bank03::JoinRecruits
St2_FollowTrail_NotHungry:  lda     a:ABS16(wSt2FollowTrailTemp6)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wSt2FollowTrailTemp4)
        ldx     a:ABS16(wSt2FollowTrailArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt2FollowTrailTemp10)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
St2_FollowTrail_YellowDone:  bra     St2_FollowTrail_Done
St2_FollowTrail_NotYellow:  lda     a:ABS16(wSt2FollowTrailTemp9)
        and     #$0080
        sta     a:ABS16(wSt2FollowTrailTemp11)
        lda     a:ABS16(wSt2FollowTrailTemp6)
        and     #$0080
        cmp     a:ABS16(wSt2FollowTrailTemp11)
        bne     St2_FollowTrail_Enemy
        lda     a:ABS16(wSt2FollowTrailTemp6)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wSt2FollowTrailTemp4)
        ldx     a:ABS16(wSt2FollowTrailArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt2FollowTrailTemp10)
        sta     a:$00,x
        rep     #$20
        .a16
        bra     St2_FollowTrail_Done
St2_FollowTrail_Enemy:  lda     a:ABS16(wSt2FollowTrailArgA)
        sta     a:ABS16(wStartFightArgSlot)
        lda     a:ABS16(wSt2FollowTrailTemp0)
        sta     a:ABS16(wStartFightArgX)
        lda     a:ABS16(wSt2FollowTrailTemp1)
        sta     a:ABS16(wStartFightArgY)
        lda     a:ABS16(wSt2FollowTrailTemp2)
        sta     a:ABS16(wStartFightArgTargetX)
        lda     a:ABS16(wSt2FollowTrailTemp3)
        sta     a:ABS16(wStartFightArgTargetY)
        jsl     StartFight
St2_FollowTrail_Done:  rtl
; State 6, commanded (recruits): Steer_Command_Black / Steer_Command_Red; blocked -> random heading;
; enemy -> fight, nestmate -> PickNextState, entrance -> nest, hungry yellow ant -> JoinRecruits.
St6_Commanded:
        sta     a:ABS16(wSt6CommandedArgA)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt6CommandedTemp0)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt6CommandedTemp6)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wSt6CommandedTemp1)
        tay
        ldx     a:ABS16(wSt6CommandedTemp0)
        jsl     MapIndex128
        stx     a:ABS16(wSt6CommandedTemp8)
        ldx     a:ABS16(wSt6CommandedTemp0)
        ldy     a:ABS16(wSt6CommandedTemp1)
        jsl     IsNestEntrance
        cmp     #$0000
        beq     St6_Commanded_NotEntrance
        ldx     a:ABS16(wSt6CommandedTemp0)
        ldy     a:ABS16(wSt6CommandedTemp1)
        lda     a:ABS16(wSt6CommandedArgA)
        jsl     EnterNest
        rtl
St6_Commanded_NotEntrance:  lda     a:ABS16(wSt6CommandedTemp6)
        and     #$00F8
        sta     a:ABS16(wSt6CommandedTemp4)
        lda     a:ABS16(wSt6CommandedTemp6)
        cmp     #$007F
        beq     St6_Commanded_BlackColony
        bcc     St6_Commanded_BlackColony
        ldx     a:ABS16(wSt6CommandedTemp0)
        ldy     a:ABS16(wSt6CommandedTemp1)
        lda     a:ABS16(wSt6CommandedTemp6)
        and     #$0007
        jsl     Steer_Command_Red
        bra     St6_Commanded_HaveHeading
St6_Commanded_BlackColony:  ldx     a:ABS16(wSt6CommandedTemp0)
        ldy     a:ABS16(wSt6CommandedTemp1)
        lda     a:ABS16(wSt6CommandedTemp6)
        and     #$0007
        jsl     Steer_Command_Black
St6_Commanded_HaveHeading:  sta     a:ABS16(wSt6CommandedTemp5)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wSt6CommandedTemp0)
        sta     a:ABS16(wSt6CommandedTemp2)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wSt6CommandedTemp1)
        sta     a:ABS16(wSt6CommandedTemp3)
        tay
        ldx     a:ABS16(wSt6CommandedTemp2)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        cmp     #TERRAIN_ENTRANCE
        beq     St6_Commanded_Passable
        bcc     St6_Commanded_Passable
        ldx     a:ABS16(wSt6CommandedArgA)
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        ora     a:ABS16(wSt6CommandedTemp4)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt6CommandedTemp8)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
St6_Commanded_Passable:  ldx     a:ABS16(wSt6CommandedTemp2)
        ldy     a:ABS16(wSt6CommandedTemp3)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wSt6CommandedTemp7)
        bne     St6_Commanded_CellOccupied
        lda     a:ABS16(wSt6CommandedTemp5)
        ora     a:ABS16(wSt6CommandedTemp4)
        sep     #$20
        .a8
        sta     a:$00,x
        ldx     a:ABS16(wSt6CommandedArgA)
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt6CommandedTemp8)
        stz     a:$00,x
        ldx     a:ABS16(wSt6CommandedArgA)
        lda     a:ABS16(wSt6CommandedTemp2)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wSt6CommandedTemp3)
        sta     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        jmp     St6_Commanded_Done

St6_Commanded_CellOccupied:  jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        bne     St6_Commanded_YellowAnt
        jmp     St6_Commanded_NotYellow

St6_Commanded_YellowAnt:  lda     a:ABS16(wSt6CommandedTemp6)
        and     #$0080
        sta     a:ABS16(wSt6CommandedTemp9)
        lda     z:SIMDP(wYellowColony)
        and     #$0080
        cmp     a:ABS16(wSt6CommandedTemp9)
        beq     St6_Commanded_YellowIsAlly
        ldx     a:ABS16(wSt6CommandedArgA)
        lda     #$0001
        jsl     ::Bank03::FightYellowAnt
        bra     St6_Commanded_YellowDone
St6_Commanded_YellowIsAlly:  lda     a:ABS16(wYellowHungry)
        beq     St6_Commanded_NotHungry
        lda     a:ABS16(wSt6CommandedTemp5)
        ora     a:ABS16(wSt6CommandedTemp4)
        ldx     a:ABS16(wSt6CommandedArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt6CommandedTemp8)
        sta     a:$00,x
        rep     #$20
        .a16
        ldx     a:ABS16(wSt6CommandedTemp0)
        ldy     a:ABS16(wSt6CommandedTemp1)
        lda     a:ABS16(wSt6CommandedTemp5)
        jsl     ::Bank03::JoinRecruits
St6_Commanded_NotHungry:  lda     a:ABS16(wSt6CommandedTemp6)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wSt6CommandedTemp4)
        ldx     a:ABS16(wSt6CommandedArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt6CommandedTemp8)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
St6_Commanded_YellowDone:  bra     St6_Commanded_Done
St6_Commanded_NotYellow:  lda     a:ABS16(wSt6CommandedTemp7)
        and     #$0080
        sta     a:ABS16(wSt6CommandedTemp9)
        lda     a:ABS16(wSt6CommandedTemp6)
        and     #$0080
        cmp     a:ABS16(wSt6CommandedTemp9)
        bne     St6_Commanded_Enemy
        lda     a:ABS16(wSt6CommandedTemp6)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wSt6CommandedTemp4)
        ldx     a:ABS16(wSt6CommandedArgA)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wSt6CommandedTemp8)
        sta     a:$00,x
        rep     #$20
        .a16
        bra     St6_Commanded_Done
St6_Commanded_Enemy:  lda     a:ABS16(wSt6CommandedArgA)
        sta     a:ABS16(wStartFightArgSlot)
        lda     a:ABS16(wSt6CommandedTemp0)
        sta     a:ABS16(wStartFightArgX)
        lda     a:ABS16(wSt6CommandedTemp1)
        sta     a:ABS16(wStartFightArgY)
        lda     a:ABS16(wSt6CommandedTemp2)
        sta     a:ABS16(wStartFightArgTargetX)
        lda     a:ABS16(wSt6CommandedTemp3)
        sta     a:ABS16(wStartFightArgTargetY)
        jsl     StartFight
St6_Commanded_Done:  rtl
; A = slot, X = x, Y = y. Moves a surface creature into nest B (x < 64) or C, compacting if full; nest
; pos = (surface y, 1), heading 4; clears the surface slot and cell. Writes wSpawnAux/Red.
; Bug: surface y used as nest x; black path stores aux to the wrong slot (docs/bugs_and_glitches.md)
EnterNest:
        pha
        phx
        phy
        cpx     #$0040
        bcs     EnterNest_Red
        lda     a:ABS16(wBlackNestCount)
        cmp     #NUM_NEST_SLOTS
        bcc     EnterNest_BlackHasRoom
        jsl     CompactNestB
EnterNest_BlackHasRoom:  lda     a:ABS16(wBlackNestCount)
        cmp     #NUM_NEST_SLOTS
        bcc     EnterNest_BlackAdd
        jmp     EnterNest_Done

EnterNest_BlackAdd:  lda     $01,s
        sta     a:ABS16(wNestAddX)
        lda     #$0001
        sta     a:ABS16(wNestAddY)
        lda     $05,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        and     #$00F8
        clc
        adc     #$0004
        sta     a:ABS16(wNestAddFlags)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceState),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestAddState)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        sta     a:ABS16(wSpawnAux)
        jsl     NestB_Add
        lda     $01,s
        asl     a
        tax
        lda     a:ABS16(wBlackEntranceXByRow),x
        beq     EnterNest_BlackDone
        lda     $01,s
        tax
        ldy     #$0001
        jsl     NestB_DigCell
EnterNest_BlackDone:  bra     EnterNest_ClearSurface
EnterNest_Red:  lda     a:ABS16(wRedNestCount)
        cmp     #NUM_NEST_SLOTS
        bcc     EnterNest_RedHasRoom
        jsl     CompactNestC
EnterNest_RedHasRoom:  lda     a:ABS16(wRedNestCount)
        cmp     #NUM_NEST_SLOTS
        bcc     EnterNest_RedAdd
        jmp     EnterNest_Done

EnterNest_RedAdd:  lda     $01,s
        sta     a:ABS16(wNestAddX)
        lda     #$0001
        sta     a:ABS16(wNestAddY)
        lda     $05,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        and     #$00F8
        clc
        adc     #$0004
        sta     a:ABS16(wNestAddFlags)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceState),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestAddState)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestAddAux)
        jsl     NestC_Add
        lda     $01,s
        asl     a
        tax
        lda     a:ABS16(wRedEntranceXByRow),x
        beq     EnterNest_ClearSurface
        lda     $01,s
        tax
        ldy     #$0001
        jsl     NestC_DigCell
EnterNest_ClearSurface:  lda     $03,s
        tax
        lda     $01,s
        tay
        jsl     MapIndex128
        txy
        lda     $05,s
        tax
        sep     #$20
        .a8
        stz     a:ABS16(wSurfaceFlags),x
        tyx
        stz     a:$00,x
        rep     #$20
EnterNest_Done:  .a16
        ply
        ply
        ply
        rtl
