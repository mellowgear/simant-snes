; engine/sim/surface.asm -- surface creature loop and state handlers 8-16, 19

; Sweeps the surface table from wSurfaceCount-1 down to 0 (index in wSweepIndex): counts each live
; slot's state into wSurfaceStateCountBlack/Red and dispatches it (states >= 20 -> St_BadState).
Surf_RunAll:
        pha
        pha
        lda     a:ABS16(wSurfaceCount)
        sta     a:ABS16(wSweepIndex)
Surf_RunAll_Loop:  lda     a:ABS16(wSweepIndex)
        bne     Surf_RunAll_NextSlot
        jmp     Surf_RunAll_Done

Surf_RunAll_NextSlot:  dec     a:ABS16(wSweepIndex)
        ldx     a:ABS16(wSweepIndex)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     $03,s
        beq     Surf_RunAll_NextCreature
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceState),x
        rep     #$20
        .a16
        asl     a
        tax
        lda     $03,s
        and     #$0080
        beq     Surf_RunAll_CountBlack
        inc     a:ABS16(wSurfaceStateCountRed),x
        bra     Surf_RunAll_Dispatch
Surf_RunAll_CountBlack:  inc     a:ABS16(wSurfaceStateCountBlack),x
Surf_RunAll_Dispatch:  lda     a:ABS16(wSweepIndex)
        cpx     #$0028
        bcs     Surf_RunAll_BadState
        jsl     Surf_Dispatch
        bra     Surf_RunAll_NextCreature
Surf_RunAll_BadState:  jsl     St_BadState
Surf_RunAll_NextCreature:  jmp     Surf_RunAll_Loop

Surf_RunAll_Done:  ply
        ply
        rtl
; jmp (Surf_StateTable,x) with X = state*2; A = slot.
Surf_Dispatch:
        jmp     (Surf_StateTable,x)
; 20 surface state handlers (0 forage, 1/4 go home, 2 trail, 3 carry, 5 scatter, 6 commanded, 7 raid,
; 8 egg, 9 queen, 10 fight, 11 forage, 12 scent wander, 13 pause, 14-16 breeder, 17/18 bad, 19 red leader).
Surf_StateTable:
        .addr   St0_Forage               ; 0
        .addr   St1_GoHome               ; 1
        .addr   St2_FollowTrail          ; 2
        .addr   St3_CarryFood            ; 3
        .addr   St1_GoHome               ; 4
        .addr   St5_Scatter              ; 5
        .addr   St6_Commanded            ; 6
        .addr   St7_Raid                 ; 7
        .addr   St8_SurfEgg              ; 8
        .addr   St9_SurfQueen            ; 9
        .addr   St10_Fight               ; 10
        .addr   St0_Forage               ; 11
        .addr   St12_NestScentWander     ; 12
        .addr   St13_Pause               ; 13
        .addr   St14_Breeder             ; 14
        .addr   St15_BreederReady        ; 15
        .addr   St16_MatingFlight        ; 16
        .addr   St_BadState              ; 17
        .addr   St_BadState              ; 18
        .addr   St19_RedLeader           ; 19
; Invalid surface state (17, 18, >= 20): fatal-error trap, jsl $00:8000 with X=$1B0E.
St_BadState:
        txa
        lsr     a
        sep     #$20
        .a8
        ldx     #$1B0E
        jsl     JmpFatalError
        rep     #$20
        .a16
        rtl
; State 19: the red colony's leader ant; jumps to RedLeaderAI in bank 3.
St19_RedLeader:
        jsl     ::Bank03::RedLeaderAI
        rtl
; State 8, egg on the surface: stamps its flags into the occupancy cell; Rand(200)==0 deletes it.
St8_SurfEgg:
        sta     a:ABS16(wSt8SurfEggArgA)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestSt8EggArgX)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestSt8EggFlags)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestSt8EggArgY)
        tay
        ldx     a:ABS16(wNestSt8EggArgX)
        jsl     MapIndex128
        sep     #$20
        .a8
        lda     a:ABS16(wNestSt8EggFlags)
        sta     a:$00,x
        rep     #$20
        .a16
        lda     #$00C8
        jsl     Rand
        bne     St8_SurfEgg_Done
        txy
        ldx     a:ABS16(wSt8SurfEggArgA)
        sep     #$20
        .a8
        stz     a:ABS16(wSurfaceFlags),x
        tyx
        stz     a:$00,x
        rep     #$20
St8_SurfEgg_Done:  .a16
        rtl
; State 9, queen on the surface: stamps the cell; the tail half (kind > 12) checks for its head
; (Queen_PartnerGone).
St9_SurfQueen:
        sta     a:ABS16(wSt9SurfQueenArgA)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestBDoQueenArgA)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestSt9QueenFlags)
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestBDoQueenArgY)
        tay
        ldx     a:ABS16(wNestBDoQueenArgA)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wNestSt9QueenFlags)
        sta     a:$00,x
        rep     #$20
        .a16
        and     #$007F
        cmp     #$0067
        beq     St9_SurfQueen_Done
        bcc     St9_SurfQueen_Done
        ldx     a:ABS16(wNestBDoQueenArgA)
        ldy     a:ABS16(wNestBDoQueenArgY)
        lda     a:ABS16(wNestSt9QueenFlags)
        jsl     Queen_PartnerGone
        cmp     #$0000
        beq     St9_SurfQueen_Done
        ldx     a:ABS16(wNestBDoQueenArgA)
        ldy     a:ABS16(wNestBDoQueenArgY)
        jsl     MapIndex128
        tay
        ldx     a:ABS16(wSt9SurfQueenArgA)
        sep     #$20
        .a8
        stz     a:ABS16(wSurfaceFlags),x
        tyx
        stz     a:$00,x
        rep     #$20
St9_SurfQueen_Done:  .a16
        rtl
; Queen tail: looks up the head at the adjacent cell (FindSurfCreatureAt); if missing, deletes the tail.
Queen_PartnerGone:
        sta     a:ABS16(wQueenPartnerGoneArgA)
        txa
        sta     a:ABS16(wNestBCheckAheadArgX)
        tya
        sta     a:ABS16(wNestBCheckAheadArgY)
        lda     a:ABS16(wQueenPartnerGoneArgA)
        and     #$0007
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestBCheckAheadArgX)
        sta     a:ABS16(wNestBCheckAheadX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestBCheckAheadArgY)
        sta     a:ABS16(wNestBCheckAheadY)
        tay
        ldx     a:ABS16(wNestBCheckAheadX)
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        clc
        adc     #$0008
        cmp     a:ABS16(wQueenPartnerGoneArgA)
        bne     Queen_PartnerGone_CheckCreature
        rtl
Queen_PartnerGone_CheckCreature:  ldx     a:ABS16(wNestBCheckAheadX)
        ldy     a:ABS16(wNestBCheckAheadY)
        jsl     FindSurfCreatureAt
        cmp     #$0000
        bmi     Queen_PartnerGone_Gone
        lda     #$0000
        rtl
Queen_PartnerGone_Gone:  lda     #$0001
        rtl
; State 13, pause: doesn't move; at a nest entrance -> EnterNest; Rand(4)==0 -> state 2.
St13_Pause:
        pha
        pha
        pha
        sta     $05,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        rep     #$20
        .a16
        sta     $03,s
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        rep     #$20
        .a16
        sta     $01,s
        tay
        lda     $03,s
        tax
        jsl     IsNestEntrance
        cmp     #$0000
        beq     St13_Pause_NotEntrance
        lda     $01,s
        tay
        lda     $03,s
        tax
        lda     $05,s
        jsl     EnterNest
        bra     St13_Pause_Done
St13_Pause_NotEntrance:  lda     #$0004
        jsl     Rand
        bne     St13_Pause_Done
        lda     $05,s
        tax
        sep     #$20
        .a8
        lda     #CRSTATE_FOLLOW_TRAIL
        sta     a:ABS16(wSurfaceState),x
        rep     #$20
        .a16
        bra     St13_Pause_Done
St13_Pause_Done:  ply
        ply
        ply
        rtl
; State 14, breeder (k4/k8): alternates plain wander and a GoHome step on frame bit 1; goes to state 15
; when wBreedSeasonRed / wBreedSeasonBlack > 100.
St14_Breeder:
        pha
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0001
        beq     St14_Breeder_GoHome
        lda     $01,s
        jsl     Move_WanderPlain
        bra     St14_Breeder_CheckSeason
St14_Breeder_GoHome:  lda     $01,s
        jsl     St1_GoHome
St14_Breeder_CheckSeason:  lda     $01,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        and     #$0080
        beq     St14_Breeder_Black
        lda     a:ABS16(wBreedSeasonRed)
        cmp     #$0064
        beq     St14_Breeder_Done
        bcc     St14_Breeder_Done
        sep     #$20
        .a8
        lda     #CRSTATE_BREEDER_READY
        sta     a:ABS16(wSurfaceState),x
        rep     #$20
        .a16
        bra     St14_Breeder_Done
St14_Breeder_Black:  lda     a:ABS16(wBreedSeasonBlack)
        cmp     #$0064
        beq     St14_Breeder_Done
        bcc     St14_Breeder_Done
        sep     #$20
        .a8
        lda     #CRSTATE_BREEDER_READY
        sta     a:ABS16(wSurfaceState),x
        rep     #$20
St14_Breeder_Done:  .a16
        ply
        rtl
; State 15: nest scent < 100 -> GoHome step, else wander; season == 1 or Rand(season)==0 -> state 16.
; Bug: always reads the red nest scent layer (docs/bugs_and_glitches.md)
St15_BreederReady:
        pha
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        beq     St15_BreederReady_Black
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
        bra     St15_BreederReady_HaveScent
St15_BreederReady_Black:  sep     #$20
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
St15_BreederReady_HaveScent:  .a16
        cmp     #$0064
        bcs     St15_BreederReady_WeakScent
        lda     $01,s
        jsl     St1_GoHome
        bra     St15_BreederReady_CheckSeason
St15_BreederReady_WeakScent:  lda     $01,s
        jsl     Move_WanderPlain
St15_BreederReady_CheckSeason:  lda     $01,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        and     #$0080
        beq     St15_BreederReady_BlackColony
        lda     a:ABS16(wBreedSeasonRed)
        beq     St15_BreederReady_Done
        cmp     #$0001
        beq     St15_BreederReady_RedTakeOff
        jsl     Rand
        bne     St15_BreederReady_Done
St15_BreederReady_RedTakeOff:  ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     #CRSTATE_MATING_FLIGHT
        sta     a:ABS16(wSurfaceState),x
        rep     #$20
        .a16
        bra     St15_BreederReady_Done
St15_BreederReady_BlackColony:  lda     a:ABS16(wBreedSeasonBlack)
        beq     St15_BreederReady_Done
        cmp     #$0001
        beq     St15_BreederReady_BlackTakeOff
        jsl     Rand
        bne     St15_BreederReady_Done
St15_BreederReady_BlackTakeOff:  ldx     a:ABS16(wSweepIndex)
        sep     #$20
        .a8
        lda     #CRSTATE_MATING_FLIGHT
        sta     a:ABS16(wSurfaceState),x
        rep     #$20
St15_BreederReady_Done:  .a16
        ply
        rtl
; State 16: stamps the cell; Rand(32)==0 and Flown < 50 -> fly-away sprite and delete. Full game:
; wFlownBlack/Red++, and 15/16 of the time wNewColoniesBlack/Red++.
St16_MatingFlight:
        pha
        pha
        sta     $03,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        sta     $01,s
        lda     a:ABS16(wSurfaceY),x
        tay
        lda     a:ABS16(wSurfaceX),x
        tax
        rep     #$20
        .a16
        jsl     MapIndex128
        sep     #$20
        .a8
        lda     $01,s
        sta     a:$00,x
        rep     #$20
        .a16
        lda     $03,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        and     #$0080
        sta     $01,s
        lda     #$0020
        jsl     Rand
        bne     St16_MatingFlight_Done
        lda     $01,s
        bne     St16_MatingFlight_Red
        lda     a:ABS16(wFlownBlack)
        cmp     #$0032
        bcs     St16_MatingFlight_Done
        bra     St16_MatingFlight_FlyAway
St16_MatingFlight_Red:  lda     $01,s
        beq     St16_MatingFlight_Done
        lda     a:ABS16(wFlownRed)
        cmp     #$0032
        bcs     St16_MatingFlight_Done
St16_MatingFlight_FlyAway:  lda     $03,s
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        pha
        lda     a:ABS16(wSurfaceY),x
        tay
        lda     a:ABS16(wSurfaceX),x
        tax
        pla
        rep     #$20
        .a16
        jsl     FlyAwaySprite
        jsl     MapIndex128
        sep     #$20
        .a8
        stz     a:$00,x
        rep     #$20
        .a16
        lda     $03,s
        tax
        sep     #$20
        .a8
        lda     #$00
        sta     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        lda     z:SIMDP(wGameMode)
        cmp     #GAMEMODE_FULL
        bne     St16_MatingFlight_Done
        lda     $01,s
        bne     St16_MatingFlight_CountRed
        inc     a:ABS16(wFlownBlack)
        bra     St16_MatingFlight_MaybeNewColony
St16_MatingFlight_CountRed:  inc     a:ABS16(wFlownRed)
St16_MatingFlight_MaybeNewColony:  lda     #$0010
        jsl     Rand
        beq     St16_MatingFlight_Done
        lda     $01,s
        bne     St16_MatingFlight_NewColonyRed
        inc     a:ABS16(wNewColoniesBlack)
        bra     St16_MatingFlight_Done
St16_MatingFlight_NewColonyRed:  inc     a:ABS16(wNewColoniesRed)
St16_MatingFlight_Done:  ply
        ply
        rtl
