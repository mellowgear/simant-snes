; engine/sim/surface_move.asm -- surface handlers 0-6, EnterNest

; The moving states share one skeleton: read x, y, flags; entrance -> EnterNest; steer; look at the
; cell ahead: food (workers/soldiers) -> carry; terrain > $50 -> TurnRandom; empty -> move and lay
; nest scent from aux; yellow ant -> FightYellowAnt or JoinRecruits; nestmate -> turn; enemy ->
; StartFight. Each handler keeps its own copy of the locals (w<Handler>X, NewX, Body, ...).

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
        sta     a:ABS16(wForageSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wForageX)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wForageFlags)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wForageY)
        tay
        ldx     a:ABS16(wForageX)
        jsl     MapIndex128
        stx     a:ABS16(wForageCell)
        ldx     a:ABS16(wForageX)
        ldy     a:ABS16(wForageY)
        jsl     IsNestEntrance
        cmp     #$0000
        beq     St0_Forage_NotEntrance
        ldx     a:ABS16(wForageX)
        ldy     a:ABS16(wForageY)
        lda     a:ABS16(wForageSlot)
        jsl     EnterNest
        rtl
St0_Forage_NotEntrance:  lda     a:ABS16(wForageFlags)
        and     #$00F8
        sta     a:ABS16(wForageBody)
        lda     a:ABS16(wForageFlags)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wForageKind)
        ldx     a:ABS16(wForageX)
        ldy     a:ABS16(wForageY)
        lda     a:ABS16(wForageFlags)
        and     #$0007
        jsl     Steer_Wander
        sta     a:ABS16(wForageHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wForageX)
        sta     a:ABS16(wForageNewX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wForageY)
        sta     a:ABS16(wForageNewY)
        tay
        ldx     a:ABS16(wForageNewX)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        sta     a:ABS16(wForageTerrainAhead)
        jsl     IsFoodTile
        cmp     #$0000
        beq     St0_Forage_NoFoodPickup
        lda     a:ABS16(wForageKind)
        cmp     #$0006
        beq     St0_Forage_PickUpFood
        cmp     #$0002
        bne     St0_Forage_NoFoodPickup
St0_Forage_PickUpFood:  ldx     a:ABS16(wForageSlot)
        lda     a:ABS16(wForageBody)
        ora     a:ABS16(wForageHeading)
        ora     #$0008
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wForageCell)
        sta     a:$00,x
        ldx     a:ABS16(wForageSlot)
        lda     #CRSTATE_CARRY_FOOD
        sta     a:ABS16(wSurfaceState),x
        rep     #$20
        .a16
        ldx     a:ABS16(wForageNewX)
        ldy     a:ABS16(wForageNewY)
        jsl     TakeFood
        ldx     a:ABS16(wForageSlot)
        sep     #$20
        .a8
        lda     #$C8
        sta     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        rtl
St0_Forage_NoFoodPickup:  lda     a:ABS16(wForageTerrainAhead)
        cmp     #TERRAIN_ENTRANCE
        beq     St0_Forage_Passable
        bcc     St0_Forage_Passable
        lda     a:ABS16(wForageFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wForageBody)
        ldx     a:ABS16(wForageSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wForageSlot)
        lda     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wForageCell)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
St0_Forage_Passable:  ldx     a:ABS16(wForageNewX)
        ldy     a:ABS16(wForageNewY)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wForageOccAhead)
        beq     St0_Forage_CellEmpty
        jmp     St0_Forage_CellOccupied

St0_Forage_CellEmpty:  lda     a:ABS16(wForageHeading)
        ora     a:ABS16(wForageBody)
        ldy     a:ABS16(wForageSlot)
        sep     #$20
        .a8
        sta     a:$00,x
        tyx
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wForageCell)
        stz     a:$00,x
        ldx     a:ABS16(wForageSlot)
        lda     a:ABS16(wForageNewX)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wForageNewY)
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
        lda     a:ABS16(wForageFlags)
        and     #$0080
        beq     St0_Forage_BlackScent
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wForageNewX)
        ldy     a:ABS16(wForageNewY)
        jsl     ::Bank03::DepositNestScentR
        bra     St0_Forage_DecayTrail
St0_Forage_BlackScent:  lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wForageNewX)
        ldy     a:ABS16(wForageNewY)
        jsl     ::Bank03::DepositNestScentB
St0_Forage_DecayTrail:  ldx     a:ABS16(wForageNewX)
        ldy     a:ABS16(wForageNewY)
        lda     a:ABS16(wForageFlags)
        and     #$0080
        jsl     ::Bank03::DecayFoodTrail
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        bne     St0_Forage_MoveDone
        lda     a:ABS16(wForageKind)
        cmp     #$0006
        beq     St0_Forage_StartFollowTrail
        cmp     #$0002
        bne     St0_Forage_MoveDone
St0_Forage_StartFollowTrail:  ldx     a:ABS16(wForageSlot)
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

St0_Forage_YellowAnt:  lda     a:ABS16(wForageFlags)
        and     #$0080
        sta     a:ABS16(wForageColony)
        lda     z:SIMDP(wYellowColony)
        and     #$0080
        cmp     a:ABS16(wForageColony)
        beq     St0_Forage_YellowIsAlly
        ldx     a:ABS16(wForageSlot)
        lda     #$0001
        jsl     ::Bank03::FightYellowAnt
        bra     St0_Forage_YellowDone
St0_Forage_YellowIsAlly:  lda     a:ABS16(wYellowHungry)
        beq     St0_Forage_NotHungry
        ldx     a:ABS16(wForageSlot)
        lda     a:ABS16(wForageHeading)
        ora     a:ABS16(wForageBody)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        ldy     a:ABS16(wForageCell)
        ldx     a:ABS16(wForageSlot)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        tyx
        sta     a:$00,x
        rep     #$20
        .a16
        ldx     a:ABS16(wForageX)
        ldy     a:ABS16(wForageY)
        lda     a:ABS16(wForageHeading)
        jsl     ::Bank03::JoinRecruits
St0_Forage_NotHungry:  lda     a:ABS16(wForageFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wForageBody)
        ldx     a:ABS16(wForageSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wForageSlot)
        lda     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wForageCell)
        sta     a:$00,x
        rep     #$20
St0_Forage_YellowDone:  .a16
        bra     St0_Forage_Done
St0_Forage_NotYellow:  lda     a:ABS16(wForageOccAhead)
        and     #$0080
        sta     a:ABS16(wForageColony)
        lda     a:ABS16(wForageFlags)
        and     #$0080
        cmp     a:ABS16(wForageColony)
        bne     St0_Forage_Enemy
        lda     a:ABS16(wForageFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wForageBody)
        ldx     a:ABS16(wForageSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wForageSlot)
        lda     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wForageCell)
        sta     a:$00,x
        rep     #$20
        .a16
        ldx     a:ABS16(wForageFlags)
        lda     a:ABS16(wForageKind)
        jsl     PickNextState
        ldx     a:ABS16(wForageSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceState),x
        rep     #$20
        .a16
        bra     St0_Forage_Done
St0_Forage_Enemy:  lda     a:ABS16(wForageSlot)
        sta     a:ABS16(wStartFightArgSlot)
        lda     a:ABS16(wForageX)
        sta     a:ABS16(wStartFightArgX)
        lda     a:ABS16(wForageY)
        sta     a:ABS16(wStartFightArgY)
        lda     a:ABS16(wForageNewX)
        sta     a:ABS16(wStartFightArgTargetX)
        lda     a:ABS16(wForageNewY)
        sta     a:ABS16(wStartFightArgTargetY)
        jsl     StartFight
St0_Forage_Done:  rtl
; Plain wander step used by states 12, 14, 15: Steer_Wander and the common move/collision skeleton
; (blocked -> TurnRandom, enemy -> StartFight, yellow ant -> FightYellowAnt).
Move_WanderPlain:
        sta     a:ABS16(wWanderSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wWanderX)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wWanderFlags)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wWanderY)
        tay
        ldx     a:ABS16(wWanderX)
        jsl     MapIndex128
        stx     a:ABS16(wWanderCell)
        ldx     a:ABS16(wWanderX)
        ldy     a:ABS16(wWanderY)
        jsl     IsNestEntrance
        cmp     #$0000
        beq     Move_WanderPlain_NotEntrance
        ldx     a:ABS16(wWanderX)
        ldy     a:ABS16(wWanderY)
        lda     a:ABS16(wWanderSlot)
        jsl     EnterNest
        rtl
Move_WanderPlain_NotEntrance:  lda     a:ABS16(wWanderFlags)
        and     #$00F8
        sta     a:ABS16(wWanderBody)
        ldx     a:ABS16(wWanderX)
        ldy     a:ABS16(wWanderY)
        lda     a:ABS16(wWanderFlags)
        and     #$0007
        jsl     Steer_Wander
        sta     a:ABS16(wWanderHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wWanderX)
        sta     a:ABS16(wWanderNewX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wWanderY)
        sta     a:ABS16(wWanderNewY)
        tay
        ldx     a:ABS16(wWanderNewX)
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
        lda     a:ABS16(wWanderFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wWanderBody)
        ldx     a:ABS16(wWanderSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wWanderCell)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
Move_WanderPlain_Passable:  ldx     a:ABS16(wWanderNewX)
        ldy     a:ABS16(wWanderNewY)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wWanderOccAhead)
        bne     Move_WanderPlain_CellOccupied
        lda     a:ABS16(wWanderHeading)
        ora     a:ABS16(wWanderBody)
        sep     #$20
        .a8
        sta     a:$00,x
        ldx     a:ABS16(wWanderSlot)
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wWanderCell)
        stz     a:$00,x
        ldx     a:ABS16(wWanderSlot)
        lda     a:ABS16(wWanderNewX)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wWanderNewY)
        sta     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        jmp     Move_WanderPlain_Done

Move_WanderPlain_CellOccupied:  jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        beq     Move_WanderPlain_NotYellow
        lda     a:ABS16(wWanderFlags)
        and     #$0080
        sta     a:ABS16(wWanderColony)
        lda     z:SIMDP(wYellowColony)
        and     #$0080
        cmp     a:ABS16(wWanderColony)
        beq     Move_WanderPlain_YellowIsAlly
        ldx     a:ABS16(wWanderSlot)
        lda     #$0001
        jsl     ::Bank03::FightYellowAnt
        bra     Move_WanderPlain_YellowDone
Move_WanderPlain_YellowIsAlly:  lda     a:ABS16(wWanderFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wWanderBody)
        ldx     a:ABS16(wWanderSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wWanderCell)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
Move_WanderPlain_YellowDone:  bra     Move_WanderPlain_Done
Move_WanderPlain_NotYellow:  lda     a:ABS16(wWanderOccAhead)
        and     #$0080
        sta     a:ABS16(wWanderColony)
        lda     a:ABS16(wWanderFlags)
        and     #$0080
        cmp     a:ABS16(wWanderColony)
        bne     Move_WanderPlain_Enemy
        lda     a:ABS16(wWanderFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wWanderBody)
        ldx     a:ABS16(wWanderSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wWanderCell)
        sta     a:$00,x
        rep     #$20
        .a16
        bra     Move_WanderPlain_Done
Move_WanderPlain_Enemy:  lda     a:ABS16(wWanderSlot)
        sta     a:ABS16(wStartFightArgSlot)
        lda     a:ABS16(wWanderX)
        sta     a:ABS16(wStartFightArgX)
        lda     a:ABS16(wWanderY)
        sta     a:ABS16(wStartFightArgY)
        lda     a:ABS16(wWanderNewX)
        sta     a:ABS16(wStartFightArgTargetX)
        lda     a:ABS16(wWanderNewY)
        sta     a:ABS16(wStartFightArgTargetY)
        jsl     StartFight
Move_WanderPlain_Done:  rtl
; State 5, scatter: random heading with EdgeBounce, lays nest scent; k5/k9 revert (kind-3) with 1/8 per
; tick then PickNextState; other kinds PickNextState at once. No collision checks.
St5_Scatter:
        sta     a:ABS16(wScatterSlot)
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
        sta     a:ABS16(wScatterFlags)
        and     #$00F8
        sta     a:ABS16(wScatterBody)
        lda     a:ABS16(wScatterFlags)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wNestStDefaultKind)
        ldx     a:ABS16(wNestStDefaultArgX)
        ldy     a:ABS16(wNestStDefaultArgY)
        jsl     MapIndex128
        stx     a:ABS16(wNestStDefaultCellIndex)
        lda     a:ABS16(wScatterFlags)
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
        sta     a:ABS16(wScatterHeading)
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
        ldx     a:ABS16(wScatterSlot)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        sec
        sbc     #$18
        sta     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        ldx     a:ABS16(wScatterFlags)
        lda     a:ABS16(wNestStDefaultKind)
        jsl     PickNextState
        ldx     a:ABS16(wScatterSlot)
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
St5_Scatter_RepickNow:  ldx     a:ABS16(wScatterFlags)
        lda     a:ABS16(wNestStDefaultKind)
        jsl     PickNextState
        ldx     a:ABS16(wScatterSlot)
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
        lda     a:ABS16(wScatterFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wScatterBody)
        ldx     a:ABS16(wScatterSlot)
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
        ora     a:ABS16(wScatterBody)
        sep     #$20
        .a8
        sta     a:$00,x
        ldx     a:ABS16(wScatterSlot)
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wNestStDefaultCellIndex)
        stz     a:$00,x
        lda     a:ABS16(wNestStDefaultNextX)
        ldx     a:ABS16(wScatterSlot)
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
        lda     a:ABS16(wScatterFlags)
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
St5_Scatter_CellOccupied:  lda     a:ABS16(wScatterFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wScatterBody)
        ldx     a:ABS16(wScatterSlot)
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
        sta     a:ABS16(wGoHomeSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wGoHomeX)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wGoHomeFlags)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wGoHomeY)
        tay
        ldx     a:ABS16(wGoHomeX)
        jsl     MapIndex128
        stx     a:ABS16(wGoHomeCell)
        ldx     a:ABS16(wGoHomeX)
        ldy     a:ABS16(wGoHomeY)
        jsl     IsNestEntrance
        cmp     #$0000
        beq     St1_GoHome_NotEntrance
        ldx     a:ABS16(wGoHomeX)
        ldy     a:ABS16(wGoHomeY)
        lda     a:ABS16(wGoHomeSlot)
        jsl     EnterNest
        rtl
St1_GoHome_NotEntrance:  lda     a:ABS16(wGoHomeFlags)
        and     #$00F8
        sta     a:ABS16(wGoHomeBody)
        lda     a:ABS16(wGoHomeFlags)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wGoHomeKind)
        lda     a:ABS16(wGoHomeX)
        sta     a:ABS16(wSteerAntX)
        lda     a:ABS16(wGoHomeY)
        sta     a:ABS16(wSteerAntY)
        lda     a:ABS16(wGoHomeFlags)
        sta     a:ABS16(wSteerAntFlags)
        and     #$0007
        sta     a:ABS16(wSteerAntHeading)
        jsl     Steer_Home
        sta     a:ABS16(wGoHomeHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wGoHomeX)
        sta     a:ABS16(wGoHomeNewX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wGoHomeY)
        sta     a:ABS16(wGoHomeNewY)
        tay
        ldx     a:ABS16(wGoHomeNewX)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        sta     a:ABS16(wGoHomeTerrainAhead)
        jsl     IsFoodTile
        cmp     #$0000
        beq     St1_GoHome_NoFoodPickup
        lda     a:ABS16(wGoHomeKind)
        cmp     #$0006
        beq     St1_GoHome_PickUpFood
        cmp     #$0002
        bne     St1_GoHome_NoFoodPickup
St1_GoHome_PickUpFood:  ldx     a:ABS16(wGoHomeSlot)
        lda     a:ABS16(wGoHomeBody)
        ora     a:ABS16(wGoHomeHeading)
        ora     #$0008
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wGoHomeCell)
        sta     a:$00,x
        ldx     a:ABS16(wGoHomeSlot)
        lda     #CRSTATE_CARRY_FOOD
        sta     a:ABS16(wSurfaceState),x
        rep     #$20
        .a16
        ldx     a:ABS16(wGoHomeNewX)
        ldy     a:ABS16(wGoHomeNewY)
        jsl     TakeFood
        ldx     a:ABS16(wGoHomeSlot)
        lda     #$00C8
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        rtl
St1_GoHome_NoFoodPickup:  lda     a:ABS16(wGoHomeTerrainAhead)
        cmp     #TERRAIN_ENTRANCE
        beq     St1_GoHome_Passable
        bcc     St1_GoHome_Passable
        lda     a:ABS16(wGoHomeFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wGoHomeBody)
        ldx     a:ABS16(wGoHomeSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        ldy     a:ABS16(wGoHomeCell)
        ldx     a:ABS16(wGoHomeSlot)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        tyx
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
St1_GoHome_Passable:  ldx     a:ABS16(wGoHomeNewX)
        ldy     a:ABS16(wGoHomeNewY)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wGoHomeOccAhead)
        beq     St1_GoHome_CellEmpty
        jmp     St1_GoHome_CellOccupied

St1_GoHome_CellEmpty:  lda     a:ABS16(wGoHomeHeading)
        ora     a:ABS16(wGoHomeBody)
        sep     #$20
        .a8
        sta     a:$00,x
        ldx     a:ABS16(wGoHomeSlot)
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wGoHomeCell)
        stz     a:$00,x
        ldx     a:ABS16(wGoHomeSlot)
        lda     a:ABS16(wGoHomeNewX)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wGoHomeNewY)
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
        lda     a:ABS16(wGoHomeFlags)
        and     #$0080
        beq     St1_GoHome_BlackScent
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wGoHomeNewX)
        ldy     a:ABS16(wGoHomeNewY)
        jsl     ::Bank03::DepositNestScentR
        bra     St1_GoHome_MoveDone
St1_GoHome_BlackScent:  lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wGoHomeNewX)
        ldy     a:ABS16(wGoHomeNewY)
        jsl     ::Bank03::DepositNestScentB
St1_GoHome_MoveDone:  jmp     St1_GoHome_Done

St1_GoHome_CellOccupied:  jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        bne     St1_GoHome_YellowAnt
        jmp     St1_GoHome_NotYellow

St1_GoHome_YellowAnt:  lda     a:ABS16(wGoHomeFlags)
        and     #$0080
        sta     a:ABS16(wGoHomeColony)
        lda     z:SIMDP(wYellowColony)
        and     #$0080
        cmp     a:ABS16(wGoHomeColony)
        beq     St1_GoHome_YellowIsAlly
        ldx     a:ABS16(wGoHomeSlot)
        lda     #$0001
        jsl     ::Bank03::FightYellowAnt
        bra     St1_GoHome_YellowDone
St1_GoHome_YellowIsAlly:  lda     a:ABS16(wYellowHungry)
        beq     St1_GoHome_NotHungry
        ldx     a:ABS16(wGoHomeSlot)
        lda     a:ABS16(wGoHomeHeading)
        ora     a:ABS16(wGoHomeBody)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        ldy     a:ABS16(wGoHomeCell)
        ldx     a:ABS16(wGoHomeSlot)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        tyx
        sta     a:$00,x
        rep     #$20
        .a16
        ldx     a:ABS16(wGoHomeX)
        ldy     a:ABS16(wGoHomeY)
        lda     a:ABS16(wGoHomeHeading)
        jsl     ::Bank03::JoinRecruits
St1_GoHome_NotHungry:  lda     a:ABS16(wGoHomeFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wGoHomeBody)
        ldx     a:ABS16(wGoHomeSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        ldy     a:ABS16(wGoHomeCell)
        ldx     a:ABS16(wGoHomeSlot)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        tyx
        sta     a:$00,x
        rep     #$20
St1_GoHome_YellowDone:  .a16
        bra     St1_GoHome_Done
St1_GoHome_NotYellow:  lda     a:ABS16(wGoHomeOccAhead)
        and     #$0080
        sta     a:ABS16(wGoHomeColony)
        lda     a:ABS16(wGoHomeFlags)
        and     #$0080
        cmp     a:ABS16(wGoHomeColony)
        bne     St1_GoHome_Enemy
        lda     a:ABS16(wGoHomeFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wGoHomeBody)
        ldx     a:ABS16(wGoHomeSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wGoHomeSlot)
        lda     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wGoHomeCell)
        sta     a:$00,x
        rep     #$20
        .a16
        bra     St1_GoHome_Done
St1_GoHome_Enemy:  lda     a:ABS16(wGoHomeSlot)
        sta     a:ABS16(wStartFightArgSlot)
        lda     a:ABS16(wGoHomeX)
        sta     a:ABS16(wStartFightArgX)
        lda     a:ABS16(wGoHomeY)
        sta     a:ABS16(wStartFightArgY)
        lda     a:ABS16(wGoHomeNewX)
        sta     a:ABS16(wStartFightArgTargetX)
        lda     a:ABS16(wGoHomeNewY)
        sta     a:ABS16(wStartFightArgTargetY)
        jsl     StartFight
St1_GoHome_Done:  rtl
; State 3, carry food home: Steer_Home, lays food trail (DepositFoodTrailB/R) with aux (aux--);
; entrance -> EnterNest. Bug: moves without the occupancy test (docs/bugs_and_glitches.md)
St3_CarryFood:
        sta     a:ABS16(wCarryFoodSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wCarryFoodX)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wCarryFoodFlags)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wCarryFoodY)
        tay
        ldx     a:ABS16(wCarryFoodX)
        jsl     MapIndex128
        stx     a:ABS16(wCarryFoodCell)
        ldx     a:ABS16(wCarryFoodX)
        ldy     a:ABS16(wCarryFoodY)
        jsl     IsNestEntrance
        cmp     #$0000
        beq     St3_CarryFood_NotEntrance
        ldx     a:ABS16(wCarryFoodX)
        ldy     a:ABS16(wCarryFoodY)
        lda     a:ABS16(wCarryFoodSlot)
        jsl     EnterNest
        rtl
St3_CarryFood_NotEntrance:  lda     a:ABS16(wCarryFoodFlags)
        and     #$00F8
        sta     a:ABS16(wCarryFoodBody)
        lda     a:ABS16(wCarryFoodFlags)
        sta     a:ABS16(wSteerAntFlags)
        and     #$0007
        sta     a:ABS16(wSteerAntHeading)
        lda     a:ABS16(wCarryFoodX)
        sta     a:ABS16(wSteerAntX)
        lda     a:ABS16(wCarryFoodY)
        sta     a:ABS16(wSteerAntY)
        jsl     Steer_Home
        sta     a:ABS16(wCarryFoodHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wCarryFoodX)
        sta     a:ABS16(wCarryFoodNewX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wCarryFoodY)
        sta     a:ABS16(wCarryFoodNewY)
        tay
        ldx     a:ABS16(wCarryFoodNewX)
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
        lda     a:ABS16(wCarryFoodFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wCarryFoodBody)
        ldx     a:ABS16(wCarryFoodSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wCarryFoodSlot)
        lda     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wCarryFoodCell)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
St3_CarryFood_Passable:  lda     a:ABS16(wCarryFoodHeading)
        ora     a:ABS16(wCarryFoodBody)
        sep     #$20
        .a8
        sta     a:$00,x
        ldx     a:ABS16(wCarryFoodSlot)
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wCarryFoodCell)
        stz     a:$00,x
        ldx     a:ABS16(wCarryFoodSlot)
        lda     a:ABS16(wCarryFoodNewX)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wCarryFoodNewY)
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
        lda     a:ABS16(wCarryFoodFlags)
        and     #$0080
        beq     St3_CarryFood_BlackTrail
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wCarryFoodNewX)
        ldy     a:ABS16(wCarryFoodNewY)
        jsl     ::Bank03::DepositFoodTrailR
        bra     St3_CarryFood_Done
St3_CarryFood_BlackTrail:  lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wCarryFoodNewX)
        ldy     a:ABS16(wCarryFoodNewY)
        jsl     ::Bank03::DepositFoodTrailB
St3_CarryFood_Done:  rtl
; State 2, follow food trail (Steer_FollowFoodTrail), lays nest scent, wears own trail. Every 32 ticks
; -> 13; trail lost: 1/8 -> 0 else PickNextState; food -> 3; enemy -> 10.
; Bug: clears slot 0's aux; erodes trail cell (x/4,y/4) (docs/bugs_and_glitches.md)
St2_FollowTrail:
        sta     a:ABS16(wFollowTrailSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wFollowTrailX)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wFollowTrailFlags)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wFollowTrailY)
        tay
        ldx     a:ABS16(wFollowTrailX)
        jsl     MapIndex128
        stx     a:ABS16(wFollowTrailCell)
        ldx     a:ABS16(wFollowTrailX)
        ldy     a:ABS16(wFollowTrailY)
        jsl     IsNestEntrance
        cmp     #$0000
        beq     St2_FollowTrail_NotEntrance
        ldx     a:ABS16(wFollowTrailX)
        ldy     a:ABS16(wFollowTrailY)
        lda     a:ABS16(wFollowTrailSlot)
        jsl     EnterNest
        rtl
St2_FollowTrail_NotEntrance:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$FFFF
        adc     a:ABS16(wSweepIndex)
        and     #$001F
        bne     St2_FollowTrail_NoPause
        ldx     a:ABS16(wFollowTrailSlot)
        sep     #$20
        .a8
        lda     #CRSTATE_PAUSE
        sta     a:ABS16(wSurfaceState),x
        rep     #$20
        .a16
        rtl
St2_FollowTrail_NoPause:  lda     a:ABS16(wFollowTrailFlags)
        and     #$00F8
        sta     a:ABS16(wFollowTrailBody)
        lda     a:ABS16(wFollowTrailFlags)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wFollowTrailKind)
        lda     a:ABS16(wFollowTrailKind)
        cmp     #$0006
        beq     St2_FollowTrail_FoodTask
        cmp     #$0002
        beq     St2_FollowTrail_FoodTask
        lda     a:ABS16(wFollowTrailKind)
        ldx     a:ABS16(wFollowTrailFlags)
        jsl     PickNextState
        ldx     a:ABS16(wFollowTrailSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceState),x
        stz     a:ABS16(wSurfaceAux)
        rep     #$20
        .a16
        rtl
St2_FollowTrail_FoodTask:  lda     a:ABS16(wFollowTrailX)
        sta     a:ABS16(wSteerAntX)
        lda     a:ABS16(wFollowTrailY)
        sta     a:ABS16(wSteerAntY)
        lda     a:ABS16(wFollowTrailFlags)
        sta     a:ABS16(wSteerAntFlags)
        and     #$0007
        sta     a:ABS16(wSteerAntHeading)
        jsl     Steer_FollowFoodTrail
        sta     a:ABS16(wFollowTrailHeading)
        cmp     #$0000
        bpl     St2_FollowTrail_HasHeading
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        beq     St2_FollowTrail_LostTrailRepick
        lda     #$0000
        bra     St2_FollowTrail_SetLostState
St2_FollowTrail_LostTrailRepick:  lda     a:ABS16(wFollowTrailKind)
        ldx     a:ABS16(wFollowTrailFlags)
        jsl     PickNextState
St2_FollowTrail_SetLostState:  ldx     a:ABS16(wFollowTrailSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceState),x
        stz     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        lda     a:ABS16(wFollowTrailX)
        lsr     a
        tax
        lda     a:ABS16(wFollowTrailY)
        lsr     a
        tay
        lda     a:ABS16(wFollowTrailFlags)
        and     #$0080
        jsl     ::Bank03::DecayFoodTrail
        rtl
St2_FollowTrail_HasHeading:  lda     a:ABS16(wFollowTrailHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wFollowTrailX)
        sta     a:ABS16(wFollowTrailNewX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wFollowTrailY)
        sta     a:ABS16(wFollowTrailNewY)
        tay
        ldx     a:ABS16(wFollowTrailNewX)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        sta     a:ABS16(wFollowTrailTerrainAhead)
        jsl     IsFoodTile
        cmp     #$0000
        beq     St2_FollowTrail_NotFood
        lda     a:ABS16(wFollowTrailBody)
        ora     a:ABS16(wFollowTrailHeading)
        ora     #$0008
        ldx     a:ABS16(wFollowTrailSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wFollowTrailSlot)
        lda     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wFollowTrailCell)
        sta     a:$00,x
        ldx     a:ABS16(wFollowTrailSlot)
        lda     #CRSTATE_CARRY_FOOD
        sta     a:ABS16(wSurfaceState),x
        rep     #$20
        .a16
        ldx     a:ABS16(wFollowTrailNewX)
        ldy     a:ABS16(wFollowTrailNewY)
        jsl     TakeFood
        ldx     a:ABS16(wFollowTrailSlot)
        sep     #$20
        .a8
        lda     #$C8
        sta     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        rtl
St2_FollowTrail_NotFood:  lda     a:ABS16(wFollowTrailTerrainAhead)
        cmp     #TERRAIN_ENTRANCE
        beq     St2_FollowTrail_Passable
        bcc     St2_FollowTrail_Passable
        lda     a:ABS16(wFollowTrailFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wFollowTrailBody)
        ldx     a:ABS16(wFollowTrailSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wFollowTrailCell)
        sta     a:$00,x
        rep     #$20
        .a16
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$000F
        bne     St2_FollowTrail_NoRepick
        ldx     a:ABS16(wFollowTrailFlags)
        lda     a:ABS16(wFollowTrailKind)
        jsl     PickNextState
        ldx     a:ABS16(wFollowTrailSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceState),x
        stz     a:ABS16(wSurfaceAux),x
        rep     #$20
St2_FollowTrail_NoRepick:  .a16
        rtl
St2_FollowTrail_Passable:  ldx     a:ABS16(wFollowTrailNewX)
        ldy     a:ABS16(wFollowTrailNewY)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wFollowTrailOccAhead)
        beq     St2_FollowTrail_CellEmpty
        jmp     St2_FollowTrail_CellOccupied

St2_FollowTrail_CellEmpty:  lda     a:ABS16(wFollowTrailHeading)
        ora     a:ABS16(wFollowTrailBody)
        sep     #$20
        .a8
        sta     a:$00,x
        ldx     a:ABS16(wFollowTrailSlot)
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wFollowTrailCell)
        stz     a:$00,x
        ldx     a:ABS16(wFollowTrailSlot)
        lda     a:ABS16(wFollowTrailNewX)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wFollowTrailNewY)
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
        lda     a:ABS16(wFollowTrailFlags)
        and     #$0080
        beq     St2_FollowTrail_BlackScent
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wFollowTrailNewX)
        ldy     a:ABS16(wFollowTrailNewY)
        jsl     ::Bank03::DepositNestScentR
        bra     St2_FollowTrail_DecayTrail
St2_FollowTrail_BlackScent:  lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        ldx     a:ABS16(wFollowTrailNewX)
        ldy     a:ABS16(wFollowTrailNewY)
        jsl     ::Bank03::DepositNestScentB
St2_FollowTrail_DecayTrail:  ldx     a:ABS16(wFollowTrailNewX)
        ldy     a:ABS16(wFollowTrailNewY)
        lda     a:ABS16(wFollowTrailFlags)
        and     #$0080
        jsl     ::Bank03::DecayFoodTrail
        jmp     St2_FollowTrail_Done

St2_FollowTrail_CellOccupied:  jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        bne     St2_FollowTrail_YellowAnt
        jmp     St2_FollowTrail_NotYellow

St2_FollowTrail_YellowAnt:  lda     a:ABS16(wFollowTrailFlags)
        and     #$0080
        sta     a:ABS16(wFollowTrailColony)
        lda     z:SIMDP(wYellowColony)
        and     #$0080
        cmp     a:ABS16(wFollowTrailColony)
        beq     St2_FollowTrail_YellowIsAlly
        ldx     a:ABS16(wFollowTrailSlot)
        lda     #$0001
        jsl     ::Bank03::FightYellowAnt
        bra     St2_FollowTrail_YellowDone
St2_FollowTrail_YellowIsAlly:  lda     a:ABS16(wYellowHungry)
        beq     St2_FollowTrail_NotHungry
        lda     a:ABS16(wFollowTrailHeading)
        ora     a:ABS16(wFollowTrailBody)
        ldx     a:ABS16(wFollowTrailSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wFollowTrailSlot)
        lda     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wFollowTrailCell)
        sta     a:$00,x
        rep     #$20
        .a16
        ldx     a:ABS16(wFollowTrailX)
        ldy     a:ABS16(wFollowTrailY)
        lda     a:ABS16(wFollowTrailHeading)
        jsl     ::Bank03::JoinRecruits
St2_FollowTrail_NotHungry:  lda     a:ABS16(wFollowTrailFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wFollowTrailBody)
        ldx     a:ABS16(wFollowTrailSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wFollowTrailCell)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
St2_FollowTrail_YellowDone:  bra     St2_FollowTrail_Done
St2_FollowTrail_NotYellow:  lda     a:ABS16(wFollowTrailOccAhead)
        and     #$0080
        sta     a:ABS16(wFollowTrailColony)
        lda     a:ABS16(wFollowTrailFlags)
        and     #$0080
        cmp     a:ABS16(wFollowTrailColony)
        bne     St2_FollowTrail_Enemy
        lda     a:ABS16(wFollowTrailFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wFollowTrailBody)
        ldx     a:ABS16(wFollowTrailSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wFollowTrailCell)
        sta     a:$00,x
        rep     #$20
        .a16
        bra     St2_FollowTrail_Done
St2_FollowTrail_Enemy:  lda     a:ABS16(wFollowTrailSlot)
        sta     a:ABS16(wStartFightArgSlot)
        lda     a:ABS16(wFollowTrailX)
        sta     a:ABS16(wStartFightArgX)
        lda     a:ABS16(wFollowTrailY)
        sta     a:ABS16(wStartFightArgY)
        lda     a:ABS16(wFollowTrailNewX)
        sta     a:ABS16(wStartFightArgTargetX)
        lda     a:ABS16(wFollowTrailNewY)
        sta     a:ABS16(wStartFightArgTargetY)
        jsl     StartFight
St2_FollowTrail_Done:  rtl
; State 6, commanded (recruits): Steer_Command_Black / Steer_Command_Red; blocked -> random heading;
; enemy -> fight, nestmate -> PickNextState, entrance -> nest, hungry yellow ant -> JoinRecruits.
St6_Commanded:
        sta     a:ABS16(wCommandedSlot)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wCommandedX)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wCommandedFlags)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wCommandedY)
        tay
        ldx     a:ABS16(wCommandedX)
        jsl     MapIndex128
        stx     a:ABS16(wCommandedCell)
        ldx     a:ABS16(wCommandedX)
        ldy     a:ABS16(wCommandedY)
        jsl     IsNestEntrance
        cmp     #$0000
        beq     St6_Commanded_NotEntrance
        ldx     a:ABS16(wCommandedX)
        ldy     a:ABS16(wCommandedY)
        lda     a:ABS16(wCommandedSlot)
        jsl     EnterNest
        rtl
St6_Commanded_NotEntrance:  lda     a:ABS16(wCommandedFlags)
        and     #$00F8
        sta     a:ABS16(wCommandedBody)
        lda     a:ABS16(wCommandedFlags)
        cmp     #$007F
        beq     St6_Commanded_BlackColony
        bcc     St6_Commanded_BlackColony
        ldx     a:ABS16(wCommandedX)
        ldy     a:ABS16(wCommandedY)
        lda     a:ABS16(wCommandedFlags)
        and     #$0007
        jsl     Steer_Command_Red
        bra     St6_Commanded_HaveHeading
St6_Commanded_BlackColony:  ldx     a:ABS16(wCommandedX)
        ldy     a:ABS16(wCommandedY)
        lda     a:ABS16(wCommandedFlags)
        and     #$0007
        jsl     Steer_Command_Black
St6_Commanded_HaveHeading:  sta     a:ABS16(wCommandedHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wCommandedX)
        sta     a:ABS16(wCommandedNewX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wCommandedY)
        sta     a:ABS16(wCommandedNewY)
        tay
        ldx     a:ABS16(wCommandedNewX)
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
        ldx     a:ABS16(wCommandedSlot)
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        ora     a:ABS16(wCommandedBody)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wCommandedCell)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
St6_Commanded_Passable:  ldx     a:ABS16(wCommandedNewX)
        ldy     a:ABS16(wCommandedNewY)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wCommandedOccAhead)
        bne     St6_Commanded_CellOccupied
        lda     a:ABS16(wCommandedHeading)
        ora     a:ABS16(wCommandedBody)
        sep     #$20
        .a8
        sta     a:$00,x
        ldx     a:ABS16(wCommandedSlot)
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wCommandedCell)
        stz     a:$00,x
        ldx     a:ABS16(wCommandedSlot)
        lda     a:ABS16(wCommandedNewX)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wCommandedNewY)
        sta     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        jmp     St6_Commanded_Done

St6_Commanded_CellOccupied:  jsl     ::Bank03::IsYellowAntCell
        cmp     #$0000
        bne     St6_Commanded_YellowAnt
        jmp     St6_Commanded_NotYellow

St6_Commanded_YellowAnt:  lda     a:ABS16(wCommandedFlags)
        and     #$0080
        sta     a:ABS16(wCommandedColony)
        lda     z:SIMDP(wYellowColony)
        and     #$0080
        cmp     a:ABS16(wCommandedColony)
        beq     St6_Commanded_YellowIsAlly
        ldx     a:ABS16(wCommandedSlot)
        lda     #$0001
        jsl     ::Bank03::FightYellowAnt
        bra     St6_Commanded_YellowDone
St6_Commanded_YellowIsAlly:  lda     a:ABS16(wYellowHungry)
        beq     St6_Commanded_NotHungry
        lda     a:ABS16(wCommandedHeading)
        ora     a:ABS16(wCommandedBody)
        ldx     a:ABS16(wCommandedSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wCommandedCell)
        sta     a:$00,x
        rep     #$20
        .a16
        ldx     a:ABS16(wCommandedX)
        ldy     a:ABS16(wCommandedY)
        lda     a:ABS16(wCommandedHeading)
        jsl     ::Bank03::JoinRecruits
St6_Commanded_NotHungry:  lda     a:ABS16(wCommandedFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wCommandedBody)
        ldx     a:ABS16(wCommandedSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wCommandedCell)
        sta     a:$00,x
        rep     #$20
        .a16
        rtl
St6_Commanded_YellowDone:  bra     St6_Commanded_Done
St6_Commanded_NotYellow:  lda     a:ABS16(wCommandedOccAhead)
        and     #$0080
        sta     a:ABS16(wCommandedColony)
        lda     a:ABS16(wCommandedFlags)
        and     #$0080
        cmp     a:ABS16(wCommandedColony)
        bne     St6_Commanded_Enemy
        lda     a:ABS16(wCommandedFlags)
        and     #$0007
        jsl     TurnRandom
        ora     a:ABS16(wCommandedBody)
        ldx     a:ABS16(wCommandedSlot)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceFlags),x
        ldx     a:ABS16(wCommandedCell)
        sta     a:$00,x
        rep     #$20
        .a16
        bra     St6_Commanded_Done
St6_Commanded_Enemy:  lda     a:ABS16(wCommandedSlot)
        sta     a:ABS16(wStartFightArgSlot)
        lda     a:ABS16(wCommandedX)
        sta     a:ABS16(wStartFightArgX)
        lda     a:ABS16(wCommandedY)
        sta     a:ABS16(wStartFightArgY)
        lda     a:ABS16(wCommandedNewX)
        sta     a:ABS16(wStartFightArgTargetX)
        lda     a:ABS16(wCommandedNewY)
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
