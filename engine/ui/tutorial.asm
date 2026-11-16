; Tutorial script ($04:8000-$8656): per-tick step checks and step messages, run from the sim thread (D=$0200, DBR=$7F).
; ----------------------------------------------------------------------------
; Hint tickers, once per sim tick (jsl from $02:ABEA and from bank $03). Posts at most one message:
;   $66 the mower's next section (MowerDirDX/DY) is the one on screen (Full Game, wGameMode 2)
;   $64 raid alert (while wRaidAlertTicks counts down)   $61 yellow ant low on energy (< 25)
;   $65 black colony energy < 13   $68 yellow is a winged female, no nest yet, black ants have dug
;   $67/$63 fewer dug cells than black ants (no nest and nothing dug yet: $67)
;   $62 food < half the black population
; Every 4th tick with low energy it first raises yellow status event 8 and waits for the UI to take it.
TutorialSimTick:
        .a16
        .i16
        lda     z:SIMDP(wYellowPossessMode)
        bne     @Skip
        lda     a:ABS16(wYellowEnergy)
        cmp     #$0019
        bcs     @Skip
        lda     a:ABS16(wSimTick)
        and     #$0003
        bne     @Skip
        lda     #$0008
        sta     z:SIMDP(wYellowStatusEvent)
@Loop:  lda     z:SIMDP(wYellowStatusEvent)
        bne     @Loop
@Skip:  lda     z:SIMDP(wGameMode)
        cmp     #$0002
        bne     @Skip2
        lda     z:SIMDP(wMowerDir)
        asl     a
        tax
        lda     $3EBB4,x
        clc
        adc     z:SIMDP(wMowerSectionX)
        cmp     a:ABS16(wCurSectionX)
        bne     @Skip2
        lda     $3EBBC,x
        clc
        adc     z:SIMDP(wMowerSectionY)
        cmp     a:ABS16(wCurSectionY)
        bne     @Skip2
        lda     #$0066
        jsl     ::Bank02::PostMessage
        rtl
@Skip2:  lda     a:ABS16(wRaidAlertTicks)
        beq     @Skip3
        dec     a:ABS16(wRaidAlertTicks)
        lda     #$0064
        jsl     ::Bank02::PostMessage
        rtl
@Skip3:  lda     z:SIMDP(wYellowPossessMode)
        bne     @Skip4
        lda     a:ABS16(wYellowEnergy)
        cmp     #$0019
        bcs     @Skip4
        lda     #$0061
        jsl     ::Bank02::PostMessage
        rtl
@Skip4:  lda     a:ABS16(wBlackColonyEnergy)
        cmp     #$000D
        bcs     @Skip5
        lda     #$0065
        jsl     ::Bank02::PostMessage
        rtl
@Skip5:  lda     a:ABS16(wYellowFoundedNest)
        bne     @Skip6
        lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_FEMALE
        bne     @Skip6
        lda     a:ABS16(wBlackDugCells)
        beq     @Skip6
        lda     #$0068
        jsl     ::Bank02::PostMessage
        rtl
@Skip6:  lda     a:ABS16(wBlackDugCells)
        cmp     a:ABS16(wBlackPopulation)
        bcs     @Skip8
        lda     a:ABS16(wYellowFoundedNest)
        bne     @Skip7
        lda     a:ABS16(wBlackDugCells)
        bne     @Skip7
        lda     #$0067
        jsl     ::Bank02::PostMessage
        rtl
@Skip7:  lda     #$0063
        jsl     ::Bank02::PostMessage
        rtl
@Skip8:  lda     a:ABS16(wBlackPopulation)
        lsr     a
        cmp     a:ABS16(wBlackNestFood)
        beq     @Return
        bcc     @Return
        lda     #$0062
        jsl     ::Bank02::PostMessage
@Return:  rtl
; Tutorial driver (jsl from $02:ABE6), every sim tick. Every 4th tick: post the current step's message
; once (TutorialPostStepMessage), then poll its TutorialCheckStep; when it passes go to the next step.
; If the check still fails 20+ polls later and wTutorialTimer is 0, the message is posted again.
TutorialTimerTick:
        lda     a:ABS16(wTutorialTimer)
        beq     @Skip
        dec     a:ABS16(wTutorialTimer)
@Skip:  lda     a:ABS16(wSimTick)
        and     #$0003
        bne     @Return
        inc     a:ABS16(wTutorialStepTicks)
        lda     a:ABS16(wTutorialStepShown)
        bne     @Skip2
        lda     a:ABS16(wTutorialStep)
        jsl     TutorialPostStepMessage
        lda     #$0001
        sta     a:ABS16(wTutorialStepShown)
        stz     a:ABS16(wTutorialStepTicks)
        bra     @Return
@Skip2:  lda     a:ABS16(wTutorialStep)
        jsl     TutorialCheckStep
        cmp     #$0000
        beq     @Skip3
        inc     a:ABS16(wTutorialStep)
        stz     a:ABS16(wTutorialStepShown)
        bra     @Return
@Skip3:  lda     a:ABS16(wTutorialStepTicks)
        cmp     #$0014
        beq     @Return
        bcc     @Return
        lda     a:ABS16(wTutorialTimer)
        bne     @Return
        stz     a:ABS16(wTutorialStepShown)
@Return:  rtl
; A = step: post tutorial text $80+step (step $33 picks $B3/$B4 by wTutorialMark, $34 posts $B5);
; some steps also set up their check (wTutorialDigTarget, wTutorialMark, wTutorialTimer) or act.
TutorialPostStepMessage:  asl     a
        tax
        jmp     (TutorialStepMsgTable,x)
TutorialStepMsg_00:  lda     #$0080
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_01:  lda     #$0081
        jsl     ::Bank02::PostMessage
        rtl
; dig 2 cells
TutorialStepMsg_02:  lda     #$0082
        jsl     ::Bank02::PostMessage
        lda     a:ABS16(wBlackDugCells)
        inc     a
        inc     a
        sta     a:ABS16(wTutorialDigTarget)
        rtl
; dig 10 more
TutorialStepMsg_03:  lda     #$0083
        jsl     ::Bank02::PostMessage
        lda     a:ABS16(wBlackDugCells)
        clc
        adc     #$000A
        sta     a:ABS16(wTutorialDigTarget)
        rtl
TutorialStepMsg_04:  lda     #$0084
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_05:  lda     #$0085
        jsl     ::Bank02::PostMessage
        rtl
; remember where the yellow ant is; wait 40 ticks
TutorialStepMsg_06:  lda     #$0086
        jsl     ::Bank02::PostMessage
        lda     z:SIMDP(wYellowX)
        clc
        adc     z:SIMDP(wYellowY)
        sta     a:ABS16(wTutorialMark)
        lda     #$0028
        sta     a:ABS16(wTutorialTimer)
        rtl
TutorialStepMsg_07:  lda     #$0087
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_08:  lda     #$0088
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_09:  lda     #$0089
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_0A:  lda     #$008A
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_0B:  lda     #$008B
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_0C:  lda     #$008C
        jsl     ::Bank02::PostMessage
        rtl
; drain the yellow ant to 8 energy so it has to eat
TutorialStepMsg_0D:  lda     #$008D
        jsl     ::Bank02::PostMessage
        lda     #$0008
        jsl     ::Bank03::YA_SetEnergy
        rtl
TutorialStepMsg_0E:  lda     #$008E
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_0F:  lda     #$008F
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_10:  lda     #$0090
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_11:  lda     #$0091
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_12:  lda     #$0092
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_13:  lda     #$0093
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_14:  lda     #$0094
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_15:  lda     #$0095
        jsl     ::Bank02::PostMessage
        rtl
; A = $2C here (the doubled step left by the dispatch): Sim_ScatterAnts drops 44 surface ants
TutorialStepMsg_16:  jsl     ::Bank03::Sim_ScatterAnts
        lda     #$0096
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_17:  lda     #$0097
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_18:  lda     #$0098
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_19:  lda     #$0099
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_1A:  lda     #$009A
        jsl     ::Bank02::PostMessage
        lda     z:SIMDP(wYellowX)
        clc
        adc     z:SIMDP(wYellowY)
        sta     a:ABS16(wTutorialMark)
        lda     #$0010
        sta     a:ABS16(wTutorialTimer)
        rtl
TutorialStepMsg_1B:  lda     #$009B
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_1C:  lda     #$009C
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_1D:  lda     #$009D
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_1E:  lda     #$009E
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_1F:  lda     #$009F
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_20:  lda     #$00A0
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_21:  lda     #$00A1
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_22:  lda     #$00A2
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_23:  lda     #$00A3
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_24:  lda     #$00A4
        jsl     ::Bank02::PostMessage
        rtl
; snapshot the behaviour ratios; no later check reads it (step $24 compared against the stale
; step-$1A yellow-position mark instead, so it passes at once unless the sums happen to match)
TutorialStepMsg_25:  lda     #$00A5
        jsl     ::Bank02::PostMessage
        lda     z:SIMDP(wForagerRatio)
        clc
        adc     z:SIMDP(wDiggerRatio)
        sta     a:ABS16(wTutorialMark)
        rtl
TutorialStepMsg_26:  lda     #$00A6
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_27:  lda     #$00A7
        jsl     ::Bank02::PostMessage
        stz     a:ABS16(wTutorialMark)
        rtl
TutorialStepMsg_28:  lda     #$00A8
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_29:  lda     #$00A9
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_2A:  lda     #$00AA
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_2B:  lda     #$00AB
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_2C:  lda     #$00AC
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_2D:  lda     #$00AD
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_2E:  lda     #$00AE
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_2F:  lda     #$00AF
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_30:  lda     #$00B0
        jsl     ::Bank02::PostMessage
        lda     #$0050
        jsl     ::Bank03::Sim_ScatterAnts
        rtl
TutorialStepMsg_31:  lda     #$00B1
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_32:  lda     #$00B2
        jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_33:  lda     a:ABS16(wTutorialMark)
        bne     @Skip
        lda     #$00B3
        bra     @Skip2
@Skip:  lda     #$00B4
@Skip2:  jsl     ::Bank02::PostMessage
        rtl
TutorialStepMsg_34:  lda     #$00B5
        jsl     ::Bank02::PostMessage
        rtl
; one handler per tutorial step ($00-$34)
TutorialStepMsgTable:  .addr   TutorialStepMsg_00
        .addr   TutorialStepMsg_01
        .addr   TutorialStepMsg_02
        .addr   TutorialStepMsg_03
        .addr   TutorialStepMsg_04
        .addr   TutorialStepMsg_05
        .addr   TutorialStepMsg_06
        .addr   TutorialStepMsg_07
        .addr   TutorialStepMsg_08
        .addr   TutorialStepMsg_09
        .addr   TutorialStepMsg_0A
        .addr   TutorialStepMsg_0B
        .addr   TutorialStepMsg_0C
        .addr   TutorialStepMsg_0D
        .addr   TutorialStepMsg_0E
        .addr   TutorialStepMsg_0F
        .addr   TutorialStepMsg_10
        .addr   TutorialStepMsg_11
        .addr   TutorialStepMsg_12
        .addr   TutorialStepMsg_13
        .addr   TutorialStepMsg_14
        .addr   TutorialStepMsg_15
        .addr   TutorialStepMsg_16
        .addr   TutorialStepMsg_17
        .addr   TutorialStepMsg_18
        .addr   TutorialStepMsg_19
        .addr   TutorialStepMsg_1A
        .addr   TutorialStepMsg_1B
        .addr   TutorialStepMsg_1C
        .addr   TutorialStepMsg_1D
        .addr   TutorialStepMsg_1E
        .addr   TutorialStepMsg_1F
        .addr   TutorialStepMsg_20
        .addr   TutorialStepMsg_21
        .addr   TutorialStepMsg_22
        .addr   TutorialStepMsg_23
        .addr   TutorialStepMsg_24
        .addr   TutorialStepMsg_25
        .addr   TutorialStepMsg_26
        .addr   TutorialStepMsg_27
        .addr   TutorialStepMsg_28
        .addr   TutorialStepMsg_29
        .addr   TutorialStepMsg_2A
        .addr   TutorialStepMsg_2B
        .addr   TutorialStepMsg_2C
        .addr   TutorialStepMsg_2D
        .addr   TutorialStepMsg_2E
        .addr   TutorialStepMsg_2F
        .addr   TutorialStepMsg_30
        .addr   TutorialStepMsg_31
        .addr   TutorialStepMsg_32
        .addr   TutorialStepMsg_33
        .addr   TutorialStepMsg_34
; ----------------------------------------------------------------------------
; A = step; out A = 1 when the step is done. Main modes tested: $1C map view, $1E close-up, $25/$27
; control panel (caste/behaviour (?)), $29 house. Steps 0, 1, $22, $23, $27, $2F, $33 pass at once.
TutorialCheckStep:  asl     a
        tax
        jmp     (TutorialCheckTable,x)
TutorialCheck_00:  lda     #$0001
        rtl
; dug past wTutorialDigTarget and no tool action pending
TutorialCheck_02:  lda     a:ABS16(wTutorialDigTarget)
        cmp     a:ABS16(wBlackDugCells)
        bcs     @Skip
        lda     z:SIMDP(wToolPending)
        bne     @Skip
        lda     #$0001
        rtl
@Skip:  lda     #$0000
        rtl
; yellow ant on the surface
TutorialCheck_04:  lda     z:SIMDP(wYellowLayer)
        cmp     #$0001
        bne     TutorialCheck_05_False
TutorialCheck_05:  lda     #$0001
        rtl
TutorialCheck_05_False:  lda     #$0000
        rtl
; yellow ant moved, $7E:0276 clear (?), timer run out
TutorialCheck_06:  lda     z:SIMDP(wYellowX)
        clc
        adc     z:SIMDP(wYellowY)
        cmp     a:ABS16(wTutorialMark)
        beq     TutorialCheck_0B_False
        lda     $76 ; $7E0276 (sim DP), no other reader found: left raw
        bne     TutorialCheck_0B_False
        lda     a:ABS16(wTutorialTimer)
        bne     TutorialCheck_0B_False
TutorialCheck_07:  lda     #$0001
        rtl
TutorialCheck_08:  lda     f:LOWRAM(wMainMode)
        and     #$00FF
        cmp     #$001C
        bne     TutorialCheck_0B_False
TutorialCheck_09:  lda     #$0001
        rtl
TutorialCheck_0B:  lda     f:LOWRAM(wMainMode)
        and     #$00FF
        cmp     #$001E
        bne     TutorialCheck_0B_False
        lda     #$0001
        rtl
TutorialCheck_0B_False:  lda     #$0000
        rtl
; yellow ant on the surface standing on terrain > $47 (?)
TutorialCheck_0C:  lda     z:SIMDP(wYellowLayer)
        cmp     #$0001
        bne     @Skip
        ldx     z:SIMDP(wYellowX)
        ldy     z:SIMDP(wYellowY)
        jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        cmp     #$0047
        beq     @Skip
        bcc     @Skip
        lda     #$0001
        rtl
@Skip:  lda     #$0000
        rtl
; yellow energy > 90
TutorialCheck_0D:  lda     a:ABS16(wYellowEnergy)
        cmp     #$005A
        beq     TutorialCheck_0E_False
        bcc     TutorialCheck_0E_False
TutorialCheck_0E:  lda     #$0001
        rtl
TutorialCheck_0E_False:  lda     #$0000
        rtl
; carrying food or a pebble
TutorialCheck_0F:  lda     z:SIMDP(wYellowKind)
        cmp     #YA_KIND_WORKER_FOOD
        beq     TutorialCheck_10
        cmp     #YA_KIND_SOLDIER_FOOD
        beq     TutorialCheck_10
        cmp     #YA_KIND_WORKER_PEBBLE
        bne     TutorialCheck_10_False
TutorialCheck_10:  lda     #$0001
        rtl
TutorialCheck_10_False:  lda     #$0000
        rtl
TutorialCheck_12:  lda     z:SIMDP(wYellowLayer)
        cmp     #$0002
        bne     @Skip
        lda     #$0001
        rtl
@Skip:  lda     #$0000
        rtl
; hands empty again (worker, soldier or $20)
TutorialCheck_13:  lda     z:SIMDP(wYellowKind)
        cmp     #$0010
        beq     @Skip
        cmp     #$0030
        beq     @Skip
        cmp     #$0020
        bne     @Skip2
@Skip:  lda     #$0001
        rtl
@Skip2:  lda     #$0000
        rtl
TutorialCheck_14:  lda     z:SIMDP(wYellowLayer)
        cmp     #$0001
        bne     @Skip
        lda     #$0001
        rtl
@Skip:  lda     #$0000
        rtl
TutorialCheck_15:  lda     z:SIMDP(wYellowKind)
        cmp     #$0028
        beq     @Skip
        cmp     #$0048
        beq     @Skip
        cmp     #$0038
        bne     @Skip2
@Skip:  lda     #$0001
        rtl
@Skip2:  lda     #$0000
        rtl
TutorialCheck_16:  lda     z:SIMDP(wYellowKind)
        cmp     #$0010
        beq     TutorialCheck_17
        cmp     #$0030
        beq     TutorialCheck_17
        cmp     #$0020
        bne     TutorialCheck_17_False
TutorialCheck_17:  lda     #$0001
        rtl
TutorialCheck_17_False:  lda     #$0000
        rtl
; recruited 2+ ants
TutorialCheck_18:  lda     a:ABS16(wBlackRecruitTally)
        cmp     #$0001
        beq     TutorialCheck_19_False
        bcc     TutorialCheck_19_False
TutorialCheck_19:  lda     #$0001
        rtl
TutorialCheck_19_False:  lda     #$0000
        rtl
TutorialCheck_1A:  lda     z:SIMDP(wYellowX)
        clc
        adc     z:SIMDP(wYellowY)
        cmp     a:ABS16(wTutorialMark)
        beq     @Skip
        lda     $76 ; $7E0276 (sim DP), no other reader found: left raw
        bne     @Skip
        lda     a:ABS16(wTutorialTimer)
        bne     @Skip
        lda     #$0001
        rtl
@Skip:  lda     #$0000
        rtl
TutorialCheck_1B:  lda     f:LOWRAM(wMainMode)
        and     #$00FF
        cmp     #$001C
        bne     @Skip
        lda     #$0001
        rtl
@Skip:  lda     #$0000
        rtl
TutorialCheck_1C:  lda     f:LOWRAM(wMainMode)
        and     #$00FF
        cmp     #$0029
        bne     TutorialCheck_1D_False
TutorialCheck_1D:  lda     #$0001
        rtl
TutorialCheck_1D_False:  lda     #$0000
        rtl
TutorialCheck_1F:  lda     f:LOWRAM(wHouseViewMode)
        and     #$00FF
        cmp     #$0001
        bne     TutorialCheck_20_False
TutorialCheck_20:  lda     #$0001
        rtl
TutorialCheck_20_False:  lda     #$0000
        rtl
TutorialCheck_21:  lda     f:LOWRAM(wMainMode)
        and     #$00FF
        cmp     #$001C
        bne     TutorialCheck_22_False
TutorialCheck_22:  lda     #$0001
        rtl
TutorialCheck_22_False:  lda     #$0000
        rtl
; Unreachable: the mode-$25 test meant for step $23 lost its lda, so step $23 always passes.
        and     #$00FF
        cmp     #$0025
        bne     TutorialCheck_23_False
TutorialCheck_23:  lda     #$0001
        rtl
TutorialCheck_23_False:  lda     #$0000
        rtl
; black ants on manual behaviour and the ratios changed
TutorialCheck_24:  lda     z:SIMDP(wBlackUseBehaviorTable)
        and     #$00FF
        bne     TutorialCheck_25_False
        lda     z:SIMDP(wForagerRatio)
        clc
        adc     z:SIMDP(wDiggerRatio)
        cmp     a:ABS16(wTutorialMark)
        beq     TutorialCheck_25_False
TutorialCheck_25:  lda     #$0001
        rtl
TutorialCheck_25_False:  lda     #$0000
        rtl
TutorialCheck_27:  lda     #$0001
        rtl
TutorialCheck_28:  lda     f:LOWRAM(wMainMode)
        and     #$00FF
        cmp     #$001C
        bne     TutorialCheck_29_False
TutorialCheck_29:  lda     #$0001
        rtl
TutorialCheck_29_False:  lda     #$0000
        rtl
TutorialCheck_2A:  lda     f:LOWRAM(wMainMode)
        and     #$00FF
        cmp     #$0027
        bne     TutorialCheck_2B_False
TutorialCheck_2B:  lda     #$0001
        rtl
TutorialCheck_2B_False:  lda     #$0000
        rtl
TutorialCheck_2D:  lda     f:LOWRAM(wMainMode)
        and     #$00FF
        cmp     #$001C
        bne     TutorialCheck_2D_False
        lda     #$0001
        rtl
TutorialCheck_2D_False:  lda     #$0000
        rtl
TutorialCheck_2E:  lda     f:LOWRAM(wMainMode)
        and     #$00FF
        cmp     #$001E
        bne     TutorialCheck_2D_False
TutorialCheck_2F:  lda     #$0001
        rtl
        lda     #$0000
        rtl
; recruited 41+ ants
TutorialCheck_30:  lda     a:ABS16(wBlackRecruitTally)
        cmp     #$0028
        beq     TutorialCheck_31_False
        bcc     TutorialCheck_31_False
TutorialCheck_31:  lda     #$0001
        rtl
TutorialCheck_31_False:  lda     #$0000
        rtl
; yellow ant reached a nest: red sets wTutorialMark 0, black 1 (picks the step $33 text)
TutorialCheck_32:  lda     z:SIMDP(wYellowLayer)
        cmp     #$0003
        bne     @Skip
        stz     a:ABS16(wTutorialMark)
        lda     #$0001
        rtl
@Skip:  cmp     #$0002
        bne     @Skip2
        lda     #$0001
        sta     a:ABS16(wTutorialMark)
        lda     #$0001
        rtl
@Skip2:  lda     #$0000
        rtl
TutorialCheck_33:  lda     #$0001
        rtl
; last step: set END_F_TUTORIAL_DONE and park the sim thread (wSimTaskState 2) forever
TutorialCheck_34:  lda     z:SIMDP(wEndFlags)
        ora     #END_F_TUTORIAL_DONE
        sta     z:SIMDP(wEndFlags)
        lda     #$0002
@Loop:  sta     z:SIMDP(wSimTaskState)
        bra     @Loop
        lda     #$0000
        rtl
; one check per tutorial step ($00-$34)
TutorialCheckTable:  .addr   TutorialCheck_00
        .addr   TutorialCheck_00
        .addr   TutorialCheck_02
        .addr   TutorialCheck_02
        .addr   TutorialCheck_04
        .addr   TutorialCheck_05
        .addr   TutorialCheck_06
        .addr   TutorialCheck_07
        .addr   TutorialCheck_08
        .addr   TutorialCheck_09
        .addr   TutorialCheck_09
        .addr   TutorialCheck_0B
        .addr   TutorialCheck_0C
        .addr   TutorialCheck_0D
        .addr   TutorialCheck_0E
        .addr   TutorialCheck_0F
        .addr   TutorialCheck_10
        .addr   TutorialCheck_10
        .addr   TutorialCheck_12
        .addr   TutorialCheck_13
        .addr   TutorialCheck_14
        .addr   TutorialCheck_15
        .addr   TutorialCheck_16
        .addr   TutorialCheck_17
        .addr   TutorialCheck_18
        .addr   TutorialCheck_19
        .addr   TutorialCheck_1A
        .addr   TutorialCheck_1B
        .addr   TutorialCheck_1C
        .addr   TutorialCheck_1D
        .addr   TutorialCheck_1D
        .addr   TutorialCheck_1F
        .addr   TutorialCheck_20
        .addr   TutorialCheck_21
        .addr   TutorialCheck_22
        .addr   TutorialCheck_23
        .addr   TutorialCheck_24
        .addr   TutorialCheck_25
        .addr   TutorialCheck_25
        .addr   TutorialCheck_27
        .addr   TutorialCheck_28
        .addr   TutorialCheck_29
        .addr   TutorialCheck_2A
        .addr   TutorialCheck_2B
        .addr   TutorialCheck_2B
        .addr   TutorialCheck_2D
        .addr   TutorialCheck_2E
        .addr   TutorialCheck_2F
        .addr   TutorialCheck_30
        .addr   TutorialCheck_31
        .addr   TutorialCheck_32
        .addr   TutorialCheck_33
        .addr   TutorialCheck_34
