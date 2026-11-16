; engine/yellow_ant/death.asm -- yellow ant death causes and rebirth

; A = cause: drops anything carried, causes 7-9 also draw a fight cloud, then jmp (YA_DeathCauseTab,x).
YA_Die: sta     a:ABS16(wYADeathCause)
        lda     z:SIMDP(wYellowPossessMode)
        bne     @carry_done
        lda     z:SIMDP(wYellowKind)
        and     #$0008
        beq     @carry_done
        lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYACarryLayer)
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wYACarryX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wYACarryY)
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wYACarryTargetX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wYACarryTargetY)
        jsl     YA_DropCarried
        cmp     #$0000
        bne     @carry_done
        lda     z:SIMDP(wYellowKind)
        and     #$007F
        lsr     a
        lsr     a
        lsr     a
        asl     a
        tax
        lda     f:::Bank02::RaidDropKind,x
        asl     a
        asl     a
        asl     a
        ldx     z:SIMDP(wYellowKind)
        sta     z:SIMDP(wYellowKind)
        txa
        and     #$0080
        ora     z:SIMDP(wYellowKind)
        sta     z:SIMDP(wYellowKind)
@carry_done:  lda     #$0001
        sta     f:LOWRAM(wFollowYellowPending)
@fight_cloud_check:  lda     a:ABS16(wYADeathCause)
        cmp     #$0007
        bcc     @dispatch
        cmp     #$000A
        bcs     @dispatch
        lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYAWanderAnimArgLayer)
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wYAWanderAnimArgX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wYAWanderAnimArgY)
        lda     z:SIMDP(wYellowHeading)
        sta     a:ABS16(wYAWanderAnimArgHeading)
        lda     z:SIMDP(wYellowKind)
        sta     a:ABS16(wYAWanderAnimArgSprite)
        lda     a:ABS16(wYADeathCause)
        sta     a:ABS16(wYAWanderAnimArgCloud)
        jsl     YA_PlayWanderAnim
@dispatch:  lda     a:ABS16(wYADeathCause)
        asl     a
        tax
        jmp     (YA_DeathCauseTab,x)
; Death cause handlers 0-10 (battle, spider, antlion, 3/4 possess, stepped on, mower, drowned, starved,
; 9, outlet).
YA_DeathCauseTab:
        .addr   YA_Die_Battle
        .addr   YA_Die_Spider
        .addr   YA_Die_Antlion
        .addr   YA_Die_Cause3_SpiderPossessed
        .addr   YA_Die_Cause4_SpiderLeftMap
        .addr   YA_Die_SteppedOn
        .addr   YA_Die_Mower
        .addr   YA_Die_Drowned
        .addr   YA_Die_Starved
        .addr   YA_Die_Cause9_Unused
        .addr   YA_Die_Outlet
; Cause 0: popup $40 (defeated in battle).
YA_Die_Battle:
        lda     #EVENT_BATTLE
        jsl     ::Bank02::PostMessage
        jmp     YA_Die_Finish

; ----------------------------------------------------------------------------
; Cause 1: popup $43, wStatBlackEaten++.
YA_Die_Spider:
        inc     a:ABS16(wStatBlackEaten)
        bne     @no_carry
        inc     a:ABS16(wStatBlackEatenHi)
@no_carry:  lda     #$001E
        jsl     JmpPlaySfx3Long
        lda     #$0006
        sta     $E3
@wait_e3:  lda     $E3
        bne     @wait_e3
        lda     #EVENT_SPIDER_ATE_YA
        jsl     ::Bank02::PostMessage
        jmp     YA_Die_Finish

; ----------------------------------------------------------------------------
; Cause 2: popup $42 "chomped up by an antlion", wStatBlackEaten++.
YA_Die_Antlion:
        inc     a:ABS16(wStatBlackEaten)
        bne     @no_carry
        inc     a:ABS16(wStatBlackEatenHi)
@no_carry:  lda     #$001E
        jsl     JmpPlaySfx3Long
        lda     #$0006
        sta     $E3
@wait_e3:  lda     $E3
        bne     @wait_e3
        lda     #EVENT_ANTLION
        jsl     ::Bank02::PostMessage
        jmp     YA_Die_Finish

; ----------------------------------------------------------------------------
; Cause 3 (unreachable possess mode): no popup, wStatBlackKilled++.
YA_Die_Cause3_SpiderPossessed:
        inc     a:ABS16(wStatBlackKilled)
        bne     @no_carry
        inc     a:ABS16(wStatBlackKilled+2)
@no_carry:  jmp     YA_Die_Finish

; ----------------------------------------------------------------------------
; Cause 4 (unreachable possess mode): no popup, wStatBlackKilled++.
YA_Die_Cause4_SpiderLeftMap:
        inc     a:ABS16(wStatBlackKilled)
        bne     @no_carry
        inc     a:ABS16(wStatBlackKilled+2)
@no_carry:  jmp     YA_Die_Finish

; ----------------------------------------------------------------------------
; Cause 5 (Hazard_SquashRect): popup $46 "stepped on", wStatBlackKilled++.
YA_Die_SteppedOn:
        lda     #$0005
        sta     $E3
@wait_e3:  lda     $E3
        bne     @wait_e3
        lda     #EVENT_STEPPED_ON
        jsl     ::Bank02::PostMessage
        inc     a:ABS16(wStatBlackKilled)
        bne     @no_carry
        inc     a:ABS16(wStatBlackKilled+2)
@no_carry:  jmp     YA_Die_Finish

; ----------------------------------------------------------------------------
; Cause 6 (Mower_EnterYASection): popup $45, wStatBlackKilled++.
YA_Die_Mower:
        lda     #EVENT_MOWER
        jsl     ::Bank02::PostMessage
        inc     a:ABS16(wStatBlackKilled)
        bne     @no_carry
        inc     a:ABS16(wStatBlackKilled+2)
@no_carry:  jmp     YA_Die_Finish

; ----------------------------------------------------------------------------
; Cause 7: popup $44 drowned, wStatBlackKilled++.
YA_Die_Drowned:
        lda     #EVENT_DROWNED
        jsl     ::Bank02::PostMessage
        inc     a:ABS16(wStatBlackKilled)
        bne     @no_carry
        inc     a:ABS16(wStatBlackKilled+2)
@no_carry:  jmp     YA_Die_Finish

; ----------------------------------------------------------------------------
; Cause 8: popup $4D starved, wStatBlackStarvedDrowned++.
YA_Die_Starved:
        lda     #EVENT_STARVED
        jsl     ::Bank02::PostMessage
        inc     a:ABS16(wStatBlackStarvedDrowned)
        bne     @no_carry
        inc     a:ABS16(wStatBlackStarvedDrownedHi)
@no_carry:  jmp     YA_Die_Finish

; ----------------------------------------------------------------------------
; Cause 9: no popup, wStatBlackKilled++.
YA_Die_Cause9_Unused:
        inc     a:ABS16(wStatBlackKilled)
        bne     @no_carry
        inc     a:ABS16(wStatBlackKilled+2)
@no_carry:  jmp     YA_Die_Finish

; ----------------------------------------------------------------------------
; Cause 10: popup $47 + sound $3E, wStatBlackKilled++. Death tail follows: wYellowLives--, end check
; (wEndFlags), rebirth caste menu and popup $41.
YA_Die_Outlet:
        lda     #$003E
        jsl     JmpPlaySfx3Long
        lda     #$0004
        sta     $E3
@wait_e3:  lda     $E3
        bne     @wait_e3
        lda     #EVENT_OUTLET
        jsl     ::Bank02::PostMessage
        inc     a:ABS16(wStatBlackKilled)
        bne     YA_Die_Finish
        inc     a:ABS16(wStatBlackKilled+2)

; common death tail: removes the yellow ant, releases recruits, wYellowLives--, game over if 0, else picks a creature to be reborn as (black-nest larva, black adult, surface adult, red adult) and respawns (hatch animation or takeover)
YA_Die_Finish:  lda     a:ABS16(wYADeathCause)
        cmp     #$0001
        beq     @remove_yellow
        cmp     #$0002
        bne     @remove_yellow
@remove_yellow:  lda     z:SIMDP(wYellowPossessMode)
        bne     @lives
        lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYAClearOccLayer)
        lda     z:SIMDP(wYellowX)
        sta     a:ABS16(wYAClearOccX)
        lda     z:SIMDP(wYellowY)
        sta     a:ABS16(wYAClearOccY)
        lda     z:SIMDP(wYellowKind)
        sta     a:ABS16(wYAClearOccKind)
        lda     z:SIMDP(wYellowHeading)
        sta     a:ABS16(wYAClearOccHeading)
        jsl     YA_ClearOccupancy
@lives:  lda     #$0001
        jsl     ::Bank02::Black_ReleaseRecruits
        dec     z:SIMDP(wYellowLives)
        bne     @find_larva
        lda     z:SIMDP(wEndFlags)
        ora     #END_F_NO_LIVES
        sta     z:SIMDP(wEndFlags)
        lda     #$0002
@spin_game_over:  sta     z:SIMDP(wSimTaskState)
        bra     @spin_game_over
        rtl
@find_larva:  stz     a:ABS16(wYARebirthFound)
        lda     a:ABS16(wBlackNestCount)
        dec     a
        sta     a:ABS16(wYADieSearchIndex)
@larva_loop:  lda     a:ABS16(wYADieSearchIndex)
        bmi     @find_black_adult
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        beq     @larva_next
        cmp     #$0008
        bcs     @larva_next
        lda     #$0000
        sep     #$20
        .a8
        stz     a:ABS16(wBlackNestFlags),x
        lda     a:ABS16(wBlackNestY),x
        tay
        lda     a:ABS16(wBlackNestX),x
        tax
        rep     #$20
        .a16
        stx     a:ABS16(wYAPlaceX)
        sty     a:ABS16(wYAPlaceY)
        jsl     ::Bank02::MapIndex64
        sep     #$20
        .a8
        stz     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        lda     #$0001
        sta     a:ABS16(wYARebirthFound)
        lda     #LAYER_BLACK_NEST
        sta     z:SIMDP(wYellowLayer)
        bra     @find_black_adult
@larva_next:  dec     a:ABS16(wYADieSearchIndex)
        bra     @larva_loop
@find_black_adult:  lda     a:ABS16(wYARebirthFound)
        bne     @find_surface_adult
        lda     a:ABS16(wBlackNestCount)
        dec     a
        sta     a:ABS16(wYADieSearchIndex)
@black_adult_loop:  lda     a:ABS16(wYADieSearchIndex)
        bmi     @find_surface_adult
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        beq     @black_adult_next
        cmp     #$0007
        beq     @black_adult_next
        bcc     @black_adult_next
        cmp     #$0068
        bcs     @black_adult_next
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wYARebirthFlags)
        lda     #$0000
        sep     #$20
        .a8
        stz     a:ABS16(wBlackNestFlags),x
        lda     a:ABS16(wBlackNestY),x
        tay
        lda     a:ABS16(wBlackNestX),x
        tax
        rep     #$20
        .a16
        stx     a:ABS16(wYAPlaceX)
        sty     a:ABS16(wYAPlaceY)
        jsl     ::Bank02::MapIndex64
        sep     #$20
        .a8
        stz     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        lda     #$0002
        sta     a:ABS16(wYARebirthFound)
        lda     #LAYER_BLACK_NEST
        sta     z:SIMDP(wYellowLayer)
        bra     @find_surface_adult
@black_adult_next:  dec     a:ABS16(wYADieSearchIndex)
        jmp     @black_adult_loop

; ----------------------------------------------------------------------------
@find_surface_adult:  lda     a:ABS16(wYARebirthFound)
        bne     @find_red_adult
        lda     a:ABS16(wSurfaceCount)
        dec     a
        sta     a:ABS16(wYADieSearchIndex)
@surface_loop:  lda     a:ABS16(wYADieSearchIndex)
        bmi     @find_red_adult
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        beq     @surface_next
        cmp     #$0007
        beq     @surface_next
        bcc     @surface_next
        cmp     #$0068
        bcs     @surface_next
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wYARebirthFlags)
        sep     #$20
        .a8
        stz     a:ABS16(wSurfaceFlags),x
        lda     a:ABS16(wSurfaceY),x
        tay
        lda     a:ABS16(wSurfaceX),x
        tax
        rep     #$20
        .a16
        stx     a:ABS16(wYAPlaceX)
        sty     a:ABS16(wYAPlaceY)
        jsl     ::Bank02::MapIndex128
        sep     #$20
        .a8
        stz     a:$00,x
        rep     #$20
        .a16
        lda     #$0002
        sta     a:ABS16(wYARebirthFound)
        lda     #LAYER_SURFACE
        sta     z:SIMDP(wYellowLayer)
        bra     @find_red_adult
@surface_next:  dec     a:ABS16(wYADieSearchIndex)
        jmp     @surface_loop

; ----------------------------------------------------------------------------
@find_red_adult:  lda     a:ABS16(wYARebirthFound)
        bne     @check_found
        lda     a:ABS16(wRedNestCount)
        dec     a
        sta     a:ABS16(wYADieSearchIndex)
@red_loop:  lda     a:ABS16(wYADieSearchIndex)
        bmi     @check_found
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        beq     @red_next
        cmp     #$0007
        beq     @red_next
        bcc     @red_next
        cmp     #$0068
        bcs     @red_next
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        sta     a:ABS16(wYARebirthFlags)
        sep     #$20
        .a8
        stz     a:ABS16(wRedNestFlags),x
        lda     a:ABS16(wRedNestY),x
        tay
        lda     a:ABS16(wRedNestX),x
        tax
        rep     #$20
        .a16
        stx     a:ABS16(wYAPlaceX)
        sty     a:ABS16(wYAPlaceY)
        jsl     ::Bank02::MapIndex128
        sep     #$20
        .a8
        stz     a:$00,x
        rep     #$20
        .a16
        lda     #$0002
        sta     a:ABS16(wYARebirthFound)
        lda     #LAYER_SURFACE
        sta     z:SIMDP(wYellowLayer)
        bra     @check_found
@red_next:  dec     a:ABS16(wYADieSearchIndex)
        jmp     @red_loop

; ----------------------------------------------------------------------------
@check_found:  lda     a:ABS16(wYARebirthFound)
        bne     @found_larva
        lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_FEMALE
        bne     @game_over_not_female
        lda     z:SIMDP(wEndFlags)
        ora     #$0010
        sta     z:SIMDP(wEndFlags)
        lda     #$0002
@spin_female:  sta     z:SIMDP(wSimTaskState)
        bra     @spin_female
        rtl
@game_over_not_female:  lda     z:SIMDP(wEndFlags)
        ora     #$0010
        sta     z:SIMDP(wEndFlags)
        lda     #$0002
@spin_other:  sta     z:SIMDP(wSimTaskState)
        bra     @spin_other
        rtl
        rtl
@found_larva:  lda     a:ABS16(wYARebirthFound)
        cmp     #$0001
        bne     @take_over_adult
        lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_QUEEN
        bne     @kind_ok
        lda     #YA_KIND_WORKER
        sta     z:SIMDP(wYellowKind)
@kind_ok:  lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYAEnterNestArgLayer)
        lda     a:ABS16(wYAPlaceX)
        sta     a:ABS16(wYAEnterNestArgX)
        lda     a:ABS16(wYAPlaceY)
        sta     a:ABS16(wYAEnterNestArgY)
        lda     z:SIMDP(wYellowKind)
        sta     a:ABS16(wYAEnterNestArgKind)
        stz     a:ABS16(wYAEnterNestArgLayEggs)
        jsl     YA_EnterNewNest
        rtl
@take_over_adult:  lda     #MSG_CHANGE
        jsl     ::Bank02::PostMessage
        stz     z:SIMDP(wYellowPossessMode)
        lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYASetOccLayer)
        lda     a:ABS16(wYAPlaceX)
        sta     a:ABS16(wYASetOccX)
        lda     a:ABS16(wYAPlaceY)
        sta     a:ABS16(wYASetOccY)
        lda     a:ABS16(wYARebirthFlags)
        and     #$00F8
        sta     a:ABS16(wYASetOccKind)
        lda     z:SIMDP(wYellowHeading)
        sta     a:ABS16(wYASetOccHeading)
        lda     a:ABS16(wYARebirthFlags)
        and     #$00F8
        clc
        adc     z:SIMDP(wYellowHeading)
        sta     a:ABS16(wYASetOccMarker)
        jsl     YA_SetOccupancyAndPos
        lda     z:SIMDP(wYellowLayer)
        ldx     a:ABS16(wYAPlaceX)
        ldy     a:ABS16(wYAPlaceY)
        jsl     YA_SetPos
        lda     #$0064
        jsl     YA_SetEnergy
        lda     #$0001
        sta     f:LOWRAM(wFollowYellowPending)
        rtl
