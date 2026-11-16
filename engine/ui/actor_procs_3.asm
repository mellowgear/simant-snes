; Actor handlers ($04:C653-$D6D3).
; ----------------------------------------------------------------------------
; kind $4B: surface map 3 x2: hand that squashes ants (menu command, sfx)
ActorProc_4B_HumanHand:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_4B_HumanHand_State0
        .addr   ActorProc_4B_HumanHand_State1
        .addr   ActorProc_4B_HumanHand_State2
        .addr   ActorProc_4B_HumanHand_State3
; ----------------------------------------------------------------------------
; Remember the spawn point (ACTOR_VX/VY = home x/y).
ActorProc_4B_HumanHand_State0:  tyx
        lda     a:ACTOR_X,x
        sta     a:ACTOR_VX,x
        lda     a:ACTOR_Y,x
        sta     a:ACTOR_VY,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Wait ACTOR_TIMER frames (first time: 256), then pick a target cell near home: x +-4, y +-16
; cells; ACTOR_XFRAC/YFRAC = target cell, ACTOR_X/Y = cell*16+32 px. Hover 64 frames.
; All states only count on the UI task's frames (wCurrentTask 4).
ActorProc_4B_HumanHand_State1:  tyx
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  dec     a:ACTOR_TIMER,x
        beq     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     #$09
        jsr     Random
        sec
        sbc     #$04
        clc
        adc     a:ACTOR_VX,x
        sta     a:ACTOR_XFRAC,x
        xba
        lda     #$00
        xba
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0020
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        lda     #$21
        jsr     Random
        sec
        sbc     #$10
        clc
        adc     a:ACTOR_VY,x
        sta     a:ACTOR_YFRAC,x
        xba
        lda     #$00
        xba
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0020
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        lda     #$40
        sta     a:ACTOR_TIMER,x
        lda     #$9A
        sta     a:ACTOR_ATTR,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Hover (blinking), then slam: sfx $3E, stomp a 4x4-cell area at the target (wStompX/Y/W/H) via
; yellow menu command $0D; hold 64 frames.
ActorProc_4B_HumanHand_State2:  tyx
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     z:UIDP(wFrameCounter)
        and     #$02
        bne     @Skip2
        jsr     DrawActorByBankMode
@Skip2:  dec     a:ACTOR_TIMER,x
        beq     @Skip3
        rts

; ----------------------------------------------------------------------------
@Skip3:  lda     #$9E
        sta     a:ACTOR_ATTR,x
        lda     #$3E
        jsl     PlaySfx3
        inc     a:ACTOR_STATE,x
        lda     a:ACTOR_XFRAC,x
        sta     a:ABS16(wStompX)
        lda     a:ACTOR_YFRAC,x
        sta     a:ABS16(wStompY)
        stz     a:ABS16(wStompX+1)
        stz     a:ABS16(wStompY+1)
        rep     #$20
        .a16
        lda     #$0004
        sta     a:ABS16(wStompW)
        sta     a:ABS16(wStompH)
        sep     #$20
        .a8
        lda     #$0D
        jsr     PostYellowMenuCommand
        rts

; ----------------------------------------------------------------------------
; Hold the hand down, then back to state 1 for the next squash.
ActorProc_4B_HumanHand_State3:  tyx
        jsr     DrawActorByBankMode
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$01
        sta     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
; kind $4C: win cutscene mode $34: winged ant
ActorProc_4C_WinWingedAnt:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_4C_WinWingedAnt_State0
        .addr   ActorProc_4C_WinWingedAnt_State1
; ----------------------------------------------------------------------------
; Start rising at 2.5 px/frame.
ActorProc_4C_WinWingedAnt_State0:  tyx
        rep     #$20
        .a16
        lda     #$0280
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        stz     a:ACTOR_YFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Draw 2x2 big sprites (64 px apart), drift left 2 px and up by VY, slowing by 4/256 a frame
; until VY would go negative.
ActorProc_4C_WinWingedAnt_State1:  tyx
        jsr     DrawActor
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0040
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$08
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0040
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$80
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0040
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteTile)
        sec
        sbc     #$08
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        sec
        sbc     #$0002
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        lda     a:ACTOR_VY,x
        clc
        adc     a:ACTOR_YFRAC,x
        sta     a:ACTOR_YFRAC,x
        lda     a:ACTOR_VY+1,x
        adc     a:ACTOR_Y,x
        sta     a:ACTOR_Y,x
        lda     #$00
        adc     a:ACTOR_Y+1,x
        sta     a:ACTOR_Y+1,x
        rep     #$20
        .a16
        lda     a:ACTOR_VY,x
        sec
        sbc     #$0004
        bmi     @Skip
        sta     a:ACTOR_VY,x
@Skip:  sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; kind $60: story mode $11: the female lands
ActorProc_60_LandingQueen:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_60_LandingQueen_State0
        .addr   ActorProc_60_LandingQueen_State1
        .addr   ActorProc_60_LandingQueen_State2
; ----------------------------------------------------------------------------
; Fall speed 2.5 px/frame.
ActorProc_60_LandingQueen_State0:  tyx
        rep     #$20
        .a16
        lda     #$0280
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        stz     a:ACTOR_YFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Glide left 1 px a frame and down, braking by 8/256 until the speed turns negative.
ActorProc_60_LandingQueen_State1:  tyx
        jsr     DrawActor
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        sec
        sbc     #$0001
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        lda     a:ACTOR_VY,x
        clc
        adc     a:ACTOR_YFRAC,x
        sta     a:ACTOR_YFRAC,x
        lda     a:ACTOR_VY+1,x
        adc     a:ACTOR_Y,x
        sta     a:ACTOR_Y,x
        rep     #$20
        .a16
        lda     a:ACTOR_VY,x
        sec
        sbc     #$0008
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        lda     a:ACTOR_VY+1,x
        bpl     @Return
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
; Landed: just draw.
ActorProc_60_LandingQueen_State2:  tyx
        jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $61: story mode $14: her wings fall off
ActorProc_61_QueenShedsWings:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_61_QueenShedsWings_State0
        .addr   ActorProc_61_QueenShedsWings_State1
        .addr   ActorProc_61_QueenShedsWings_State2
        .addr   ActorProc_61_QueenShedsWings_State3
; ----------------------------------------------------------------------------
ActorProc_61_QueenShedsWings_State0:  tyx
        stz     a:ACTOR_XFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Hold for ACTOR_TIMER (spawn value) frames.
ActorProc_61_QueenShedsWings_State1:  tyx
        jsr     DrawActor
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$10
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Every 16 frames show the next of 7 wing-shedding frames (FrameTable), then stop.
ActorProc_61_QueenShedsWings_State2:  tyx
        jsr     DrawActor
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$10
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_XFRAC,x
        lda     a:ACTOR_XFRAC,x
        cmp     #$07
        bcs     @Skip2
        xba
        lda     #$00
        xba
        tay
        lda     ActorProc_61_QueenShedsWings_FrameTable,y
        sta     a:ACTOR_FRAME,x
        bra     @Return
@Skip2:  inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_61_QueenShedsWings_FrameTable:  .byte   $00
        .byte   $04
        .byte   $08
        .byte   $0C
        .byte   $40
        .byte   $44
        .byte   $48
ActorProc_61_QueenShedsWings_State3:  tyx
        jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $4D: Full Game ending mode $38: darkens the house in 8 sprite steps
ActorProc_4D_EndingHouseDarken:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_4D_EndingHouseDarken_State0
        .addr   ActorProc_4D_EndingHouseDarken_State1
        .addr   ActorProc_4D_EndingHouseDarken_State2
        .addr   ActorProc_4D_EndingHouseDarken_State3
; ----------------------------------------------------------------------------
; Wait 120 frames before the first step.
ActorProc_4D_EndingHouseDarken_State0:  tyx
        lda     #$78
        sta     a:ACTOR_TIMER,x
        stz     a:ACTOR_XFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_4D_EndingHouseDarken_State1:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$1E
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Every 30 frames switch to the next of 8 darker house tiles (OamTable, words).
ActorProc_4D_EndingHouseDarken_State2:  tyx
        jsr     DrawActor
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$00
        xba
        inc     a:ACTOR_XFRAC,x
        lda     a:ACTOR_XFRAC,x
        cmp     #$08
        bne     @Skip2
        inc     a:ACTOR_STATE,x
        bra     @Return
@Skip2:  asl     a
        tay
        rep     #$20
        .a16
        lda     ActorProc_4D_EndingHouseDarken_OamTable,y
        sta     a:ACTOR_TILE,x
        sep     #$20
        .a8
        lda     #$1E
        sta     a:ACTOR_TIMER,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_4D_EndingHouseDarken_OamTable:  .byte   $00
        .byte   $00
        .byte   $80
        .byte   $00
        .byte   $08
        .byte   $00
        .byte   $88
        .byte   $00
        .byte   $00
        .byte   $01
        .byte   $80
        .byte   $01
        .byte   $08
        .byte   $01
        .byte   $88
        .byte   $01
ActorProc_4D_EndingHouseDarken_State3:  tyx
        jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $4E: mode $3D "Ha ha ha ha": controller, draws nothing (parked at 8192,8192 in d1_gameover_red_ants_haha)
; BG1 vertical scroll toggles between two values every 16 frames (the ants' laughing shake).
ActorProc_4E_HaHaController:
        lda     z:UIDP(wFrameCounter)
        and     #$10
        bne     @Skip
        ldy     #$FFE0
        bra     @Skip2
@Skip:  ldy     #$0060
@Skip2:  sty     z:UIDP(wBG1VOfsShadow)
        rts

; ----------------------------------------------------------------------------
; kind $4F: mode $3D: giant red ant sprite crawling over the swarm
; Crawl up-left (x every other frame); 3-frame walk cycle, 4 frames each.
ActorProc_4F_HaHaGiantAntA:
        lda     z:UIDP(wFrameCounter)
        and     #$01
        bne     @Skip
        dec     a:ACTOR_X,x
@Skip:  dec     a:ACTOR_Y,x
        lda     #$00
        xba
        lda     a:ACTOR_TIMER,x
        inc     a
        cmp     #$0C
        bcc     @Skip2
        lda     #$00
@Skip2:  sta     a:ACTOR_TIMER,x
        lsr     a
        lsr     a
        tay
        lda     ActorProc_4F_HaHaAntA_Data,y
        sta     a:ACTOR_FRAME,x
        jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
ActorProc_4F_HaHaAntA_Data:  .byte   $00
        .byte   $08
        .byte   $80
; kind $50: mode $3D: second giant red ant sprite (d1_gameover_red_ants_haha)
; Same, crawling down-left.
ActorProc_50_HaHaGiantAntB:
        lda     z:UIDP(wFrameCounter)
        and     #$01
        bne     @Skip
        dec     a:ACTOR_X,x
@Skip:  inc     a:ACTOR_Y,x
        lda     #$00
        xba
        lda     a:ACTOR_TIMER,x
        inc     a
        cmp     #$0C
        bcc     @Skip2
        lda     #$00
@Skip2:  sta     a:ACTOR_TIMER,x
        lsr     a
        lsr     a
        tay
        lda     ActorProc_50_HaHaAntB_Data,y
        sta     a:ACTOR_FRAME,x
        jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
ActorProc_50_HaHaAntB_Data:  .byte   $00
        .byte   $78
        .byte   $80
; kind $51: Full Game ending mode $36: fleeing man, white shirt
ActorProc_51_EndingFleeingMan:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_51_EndingFigureA_State0
        .addr   ActorProc_51_EndingFigureA_State1
        .addr   ActorProc_51_EndingFigureA_State2
; ----------------------------------------------------------------------------
ActorProc_51_EndingFigureA_State0:  tyx
        lda     #$40
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_51_EndingFigureA_State1:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Run right 1 px a frame (4-frame cycle), gone at x >= $F0. Delay before: 64 frames.
; Woman: 32 frames, 1 px; boy: 128, 2 px; dog: 192, 3 px.
ActorProc_51_EndingFigureA_State2:  tyx
        inc     a:ACTOR_X,x
        lda     z:UIDP(wFrameCounter)
        lsr     a
        and     #$0C
        sta     a:ACTOR_FRAME,x
        jsr     DrawActor
        lda     a:ACTOR_X,x
        cmp     #$F0
        bcs     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  stz     a:ACTOR_KIND,x
        rts

; ----------------------------------------------------------------------------
; kind $52: Full Game ending mode $36: fleeing blonde woman
ActorProc_52_EndingFleeingWoman:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_52_EndingFigureB_State0
        .addr   ActorProc_52_EndingFigureB_State1
        .addr   ActorProc_52_EndingFigureB_State2
; ----------------------------------------------------------------------------
ActorProc_52_EndingFigureB_State0:  tyx
        lda     #$20
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_52_EndingFigureB_State1:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_52_EndingFigureB_State2:  tyx
        inc     a:ACTOR_X,x
        lda     z:UIDP(wFrameCounter)
        lsr     a
        and     #$0C
        sta     a:ACTOR_FRAME,x
        jsr     DrawActor
        lda     a:ACTOR_X,x
        cmp     #$F0
        bcs     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  stz     a:ACTOR_KIND,x
        rts

; ----------------------------------------------------------------------------
; kind $53: Full Game ending mode $36: fleeing boy
ActorProc_53_EndingFleeingBoy:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_53_EndingFigureC_State0
        .addr   ActorProc_53_EndingFigureC_State1
        .addr   ActorProc_53_EndingFigureC_State2
; ----------------------------------------------------------------------------
ActorProc_53_EndingFigureC_State0:  tyx
        lda     #$80
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_53_EndingFigureC_State1:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_53_EndingFigureC_State2:  tyx
        inc     a:ACTOR_X,x
        inc     a:ACTOR_X,x
        lda     z:UIDP(wFrameCounter)
        and     #$0C
        sta     a:ACTOR_FRAME,x
        jsr     DrawActor
        lda     a:ACTOR_X,x
        cmp     #$F0
        bcs     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  stz     a:ACTOR_KIND,x
        rts

; ----------------------------------------------------------------------------
; kind $54: Full Game ending mode $36: fleeing dog, enters from the left
ActorProc_54_EndingFleeingDog:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_54_EndingFigureD_State0
        .addr   ActorProc_54_EndingFigureD_State1
        .addr   ActorProc_54_EndingFigureD_State2
; ----------------------------------------------------------------------------
ActorProc_54_EndingFigureD_State0:  tyx
        lda     #$C0
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_54_EndingFigureD_State1:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_54_EndingFigureD_State2:  tyx
        inc     a:ACTOR_X,x
        inc     a:ACTOR_X,x
        inc     a:ACTOR_X,x
        lda     z:UIDP(wFrameCounter)
        and     #$0C
        sta     a:ACTOR_FRAME,x
        jsr     DrawActor
        lda     a:ACTOR_X,x
        cmp     #$F0
        bcs     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  stz     a:ACTOR_KIND,x
        rts

; ----------------------------------------------------------------------------
; kind $55: Full Game ending mode $36: foreground bushes (3 sprites from fence_yard_bushes at VRAM $5000) the family runs behind
; Three sprites at x, x+32, x+96 (tiles +4 each).
ActorProc_55_EndingBushes:
        jsr     DrawActor
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$04
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0040
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$04
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; kind $56: "Saving. Please wait" animation (seen, p1)
ActorProc_56_SaveAnim:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_56_SaveAnim_State0
        .addr   ActorProc_56_SaveAnim_State1
; ----------------------------------------------------------------------------
; Park at screen (128,144).
ActorProc_56_SaveAnim_State0:  tyx
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteScrollX)
        clc
        adc     #$0080
        sta     a:ACTOR_X,x
        lda     z:UIDP(wSpriteScrollY)
        clc
        adc     #$0090
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        stz     a:ACTOR_XFRAC,x
        lda     #$08
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Every 8 frames step a 48-entry frame script (Table) and queue yellow-ant gfx frame $76+n
; (the walking ant). Freed when the save finishes (wSimTaskState 0).
ActorProc_56_SaveAnim_State1:  tyx
        dec     a:ACTOR_TIMER,x
        bne     @Skip2
        lda     #$08
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_XFRAC,x
        lda     a:ACTOR_XFRAC,x
        cmp     #$30
        bcc     @Skip
        stz     a:ACTOR_XFRAC,x
@Skip:  lda     #$00
        xba
        lda     a:ACTOR_XFRAC,x
        tay
        lda     ActorProc_56_SaveAnim_Table,y
        clc
        adc     #$76
        sta     z:UIDP(wYellowGfxFrame)
        jsr     ActorProc_1D_YellowAnt_LoadGfxFrame
@Skip2:  jsr     DrawActor
        lda     a:ABS16(wSimTaskState)
        bne     @Return
        stz     a:ACTOR_KIND,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_56_SaveAnim_Table:  .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $01
        .byte   $00
        .byte   $01
        .byte   $00
        .byte   $02
        .byte   $02
        .byte   $03
        .byte   $04
        .byte   $05
        .byte   $04
        .byte   $03
        .byte   $04
        .byte   $05
        .byte   $04
        .byte   $03
        .byte   $04
        .byte   $05
        .byte   $04
        .byte   $03
        .byte   $04
        .byte   $05
        .byte   $04
        .byte   $03
        .byte   $04
        .byte   $04
        .byte   $04
        .byte   $04
        .byte   $04
        .byte   $04
        .byte   $04
        .byte   $04
        .byte   $04
        .byte   $05
        .byte   $04
        .byte   $03
        .byte   $04
        .byte   $02
        .byte   $02
        .byte   $01
        .byte   $01
; kind $62: Mode 7 matrix/view refresh
; Recompute the Mode 7 matrix and view every frame.
ActorProc_62_Mode7Refresh:
        jsl     Mode7_SetMatrix
        jsl     Mode7_UpdateView
        rts

; kind $57: win cutscene / yard flight: Mode 7 zoom
ActorProc_57_Mode7Zoom:
        jsl     Mode7_SetScaleMatrix
        jsl     Mode7_SetZoom
        rts

; ----------------------------------------------------------------------------
; kind $64: story mode $12: Mode 7 wing picture matrix
ActorProc_64_WingZoomMode7:
        jsl     Mode7_SetMatrix
        rts

; ----------------------------------------------------------------------------
; kind $59: save/load: the yellow "Saving. Please wait." progress bar at tile $0D09, percent = bytes done / wCompressLength
; Every 8 frames: percent = bytes written (wGfxBuffer2+$120E) * 100 / wCompressLength, drawn
; as a bar. Freed when wSimTaskState leaves 2.
ActorProc_59_SaveProgressBar:
        lda     z:UIDP(wFrameCounter)
        and     #$07
        bne     @Skip
        phx
        rep     #$20
        .a16
        lda     f:wGfxBuffer2+$120E
        sta     z:UIDP(wMulDivA)
        lda     #$0064
        sta     z:UIDP(wMulDivB)
        sep     #$20
        .a8
        jsr     ActorProc_59_SaveProgressBar_Multiply
        rep     #$20
        .a16
        lda     z:UIDP(wMulDivResult)
        sta     z:UIDP(wMulDivA)
        lda     z:UIDP(wMulDivResult+2)
        sta     z:UIDP(wMulDivA+2)
        lda     a:ABS16(wCompressLength)
        sta     z:UIDP(wMulDivB)
        stz     z:UIDP(wMulDivB+2)
        sep     #$20
        .a8
        jsr     ActorProc_59_SaveProgressBar_Divide32
        ldx     #$0D09
        lda     z:UIDP(wMulDivResult)
        jsr     ActorProc_59_SaveProgressBar_DrawPercent
        plx
@Skip:  lda     a:ABS16(wSimTaskState)
        cmp     #$02
        beq     @Return
        stz     a:ACTOR_KIND,x
@Return:  rts

; ----------------------------------------------------------------------------
; A = percent (capped at 100): one full tile ($FF) per 8%, a partial tile $F7+rest, then two
; blank tiles, queued on wVramWriteList with palette wMenuHighlightPalette.
ActorProc_59_SaveProgressBar_DrawPercent:  cmp     #$64
        bcc     @Skip
        lda     #$64
@Skip:  sta     z:UIDP(wScratch69)
        jsr     ActorProc_59_SaveProgressBar_TileAddr
@Loop:  lda     z:UIDP(wScratch69)
        sec
        sbc     #$08
        bcc     @Skip2
        sta     z:UIDP(wScratch69)
        lda     #$FF
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     a:ABS16(wMenuHighlightPalette)
        sta     a:ABS16(wVramWriteList),x
        inx
        bra     @Loop
@Skip2:  clc
        adc     #$FF
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     a:ABS16(wMenuHighlightPalette)
        sta     a:ABS16(wVramWriteList),x
        inx
        lda     #$FF
        sta     a:ABS16(wVramWriteList),x
        inx
        sta     a:ABS16(wVramWriteList),x
        inx
        stx     z:UIDP(wVramWriteListLen)
        rts

; ----------------------------------------------------------------------------
; Queue the VRAM address of the bar's first tile (row/column from X (?)) on wVramWriteList.
ActorProc_59_SaveProgressBar_TileAddr:  rep     #$20
        .a16
        txa
        sep     #$20
        .a8
        asl     a
        asl     a
        asl     a
        rep     #$20
        .a16
        lsr     a
        lsr     a
        lsr     a
        sep     #$20
        .a8
        ldx     z:UIDP(wVramWriteListLen)
        sta     a:ABS16(wVramWriteList),x
        inx
        xba
        ora     z:UIDP(wTextMapHigh)
        sta     a:ABS16(wVramWriteList),x
        inx
        rts

; ----------------------------------------------------------------------------
; wMulDivResult (32) = wMulDivA * wMulDivB (16x16, shift and add).
ActorProc_59_SaveProgressBar_Multiply:  rep     #$20
        .a16
        stz     z:UIDP(wMulDivResult)
        stz     z:UIDP(wMulDivResult+2)
        ldy     #$0010
@Loop:  asl     z:UIDP(wMulDivResult)
        rol     z:UIDP(wMulDivResult+2)
        rol     z:UIDP(wMulDivA)
        bcc     @Skip
        lda     z:UIDP(wMulDivB)
        clc
        adc     z:UIDP(wMulDivResult)
        sta     z:UIDP(wMulDivResult)
        lda     z:UIDP(wMulDivResult+2)
        adc     #$0000
        sta     z:UIDP(wMulDivResult+2)
@Skip:  dey
        bne     @Loop
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; wMulDivResult = wMulDivA / wMulDivB, remainder in wMulDivRemainder (32-bit). Divide by 0 gives 0.
ActorProc_59_SaveProgressBar_Divide32:  rep     #$20
        .a16
        stz     z:UIDP(wMulDivResult)
        stz     z:UIDP(wMulDivResult+2)
        stz     z:UIDP(wMulDivRemainder)
        stz     z:UIDP(wMulDivRemainder+2)
        lda     z:UIDP(wMulDivB)
        ora     z:UIDP(wMulDivB+2)
        beq     @Skip2
        ldy     #$0020
@Loop:  asl     z:UIDP(wMulDivA)
        rol     z:UIDP(wMulDivA+2)
        rol     z:UIDP(wMulDivRemainder)
        rol     z:UIDP(wMulDivRemainder+2)
        lda     z:UIDP(wMulDivRemainder)
        sec
        sbc     z:UIDP(wMulDivB)
        lda     z:UIDP(wMulDivRemainder+2)
        sbc     z:UIDP(wMulDivB+2)
        bcc     @Skip
        lda     z:UIDP(wMulDivRemainder)
        sec
        sbc     z:UIDP(wMulDivB)
        sta     z:UIDP(wMulDivRemainder)
        lda     z:UIDP(wMulDivRemainder+2)
        sbc     z:UIDP(wMulDivB+2)
        sta     z:UIDP(wMulDivRemainder+2)
@Skip:  rol     z:UIDP(wMulDivResult)
        rol     z:UIDP(wMulDivResult+2)
        dey
        bne     @Loop
@Skip2:  sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; kind $58: win cutscene mode $30: bobbing giant ant
ActorProc_58_WinGiantAnt:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_58_WinGiantAnt_State0
        .addr   ActorProc_58_WinGiantAnt_State1
; ----------------------------------------------------------------------------
; ACTOR_VY = resting height.
ActorProc_58_WinGiantAnt_State0:  tyx
        rep     #$20
        .a16
        lda     a:ACTOR_Y,x
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Sink to y $38 (1 px per 2 frames); flap the wings (tiles alternate every 2 frames, mirrored
; pair 64 px apart), bob the body (ActorBobSin) and draw it 3x3.
ActorProc_58_WinGiantAnt_State1:  tyx
        lda     z:UIDP(wFrameCounter)
        and     #$01
        bne     @Skip2
        rep     #$20
        .a16
        lda     a:ACTOR_VY,x
        cmp     #$0038
        bcc     @Skip
        dec     a
        sta     a:ACTOR_VY,x
@Skip:  sep     #$20
@Skip2:  .a8
        lda     z:UIDP(wFrameCounter)
        and     #$02
        bne     @Skip3
        ldy     #$0100
        sty     z:UIDP(wSpriteTile)
        bra     @Skip4
@Skip3:  ldy     #$0108
        sty     z:UIDP(wSpriteTile)
@Skip4:  lda     #$FF
        xba
        lda     #$C0
        ldy     #$FFD0
        jsr     SetSpriteAtActorOffset
        lda     #$98
        sta     z:UIDP(wSpriteAttr)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0040
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteAttr)
        eor     #$20
        sta     z:UIDP(wSpriteAttr)
        jsr     DrawActorSprite
        lda     #$04
        ldy     #$0008
        jsr     ActorBobSin
        jsr     DrawActorLarge
        rts

; ----------------------------------------------------------------------------
; kind $74: win cutscene mode $30: row of sprites at y=-8 drawing the horizon (house, trees) above the Mode 7 ground
; Eight 32 px sprites in a row.
ActorProc_74_WinHorizonBand:
        jsr     DrawActor
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; kind $5A: story mode $06: grass ant silhouette (left)
ActorProc_5A_SunburstAntA:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_5A_SunburstAntA_State0
        .addr   ActorProc_5A_SunburstAntA_State1
        .addr   ActorProc_5A_SunburstAntA_State2
; ----------------------------------------------------------------------------
; Antennae still for 40-59 frames (ACTOR_XFRAC = head tile $88).
ActorProc_5A_SunburstAntA_State0:  tyx
        lda     #$88
        sta     a:ACTOR_XFRAC,x
        lda     #$14
        jsr     Random
        clc
        adc     #$28
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_5A_SunburstAntA_State1:  tyx
        jsr     ActorProc_5A_SunburstAntA_DrawPair
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$0A
        jsr     Random
        clc
        adc     #$14
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Twitch the antennae (tiles $88/$8C every 4 frames) for 20-29 frames, then rest again.
ActorProc_5A_SunburstAntA_State2:  tyx
        lda     z:UIDP(wFrameCounter)
        and     #$04
        bne     @Skip
        lda     #$88
        bra     @Skip2
@Skip:  lda     #$8C
@Skip2:  sta     a:ACTOR_XFRAC,x
        jsr     ActorProc_5A_SunburstAntA_DrawPair
        dec     a:ACTOR_TIMER,x
        beq     @Skip3
        rts

; ----------------------------------------------------------------------------
@Skip3:  lda     #$14
        jsr     Random
        clc
        adc     #$28
        sta     a:ACTOR_TIMER,x
        lda     #$88
        sta     a:ACTOR_XFRAC,x
        dec     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Body sprite, tile $80 below, the head tile ACTOR_XFRAC to the right, tile $C8 under that.
; 5B mirrors it (h-flip attr $30).
ActorProc_5A_SunburstAntA_DrawPair:  jsr     DrawActor
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0040
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     #$80
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0040
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     #$10
        sta     z:UIDP(wSpriteAttr)
        lda     a:ACTOR_XFRAC,x
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     #$C8
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; kind $5B: story mode $06: grass ant silhouette (right)
ActorProc_5B_SunburstAntB:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_5B_SunburstAntB_State0
        .addr   ActorProc_5B_SunburstAntB_State1
        .addr   ActorProc_5B_SunburstAntB_State2
; ----------------------------------------------------------------------------
ActorProc_5B_SunburstAntB_State0:  tyx
        lda     #$88
        sta     a:ACTOR_XFRAC,x
        lda     #$14
        jsr     Random
        clc
        adc     #$28
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_5B_SunburstAntB_State1:  tyx
        jsr     ActorProc_5B_SunburstAntB_DrawPair
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$0A
        jsr     Random
        clc
        adc     #$14
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_5B_SunburstAntB_State2:  tyx
        lda     z:UIDP(wFrameCounter)
        and     #$04
        bne     @Skip
        lda     #$88
        bra     @Skip2
@Skip:  lda     #$8C
@Skip2:  sta     a:ACTOR_XFRAC,x
        jsr     ActorProc_5B_SunburstAntB_DrawPair
        dec     a:ACTOR_TIMER,x
        beq     @Skip3
        rts

; ----------------------------------------------------------------------------
@Skip3:  lda     #$14
        jsr     Random
        clc
        adc     #$28
        sta     a:ACTOR_TIMER,x
        lda     #$88
        sta     a:ACTOR_XFRAC,x
        dec     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_5B_SunburstAntB_DrawPair:  jsr     DrawActor
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0040
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     #$80
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     #$30
        sta     z:UIDP(wSpriteAttr)
        lda     a:ACTOR_XFRAC,x
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     #$C8
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; kind $5C: story mode $07: worker ant
ActorProc_5C_StoryWorkerA:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_5C_StoryWorkerA_State0
        .addr   ActorProc_5C_StoryWorkerA_State1
        .addr   ActorProc_5C_StoryWorkerA_State2
; ----------------------------------------------------------------------------
; Walk right 2 px a frame for 64 frames while BG1 pans left 1 px per 4 frames.
ActorProc_5C_StoryWorkerA_State0:  tyx
        ldy     #$0000
        sty     z:UIDP(wBG1HOfsShadow)
        lda     #$40
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_5C_StoryWorkerA_State1:  tyx
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        clc
        adc     #$0002
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        lda     z:UIDP(wFrameCounter)
        and     #$03
        bne     @Skip2
        lda     z:UIDP(wBG1HOfsShadow)
        bne     @Skip
        dec     z:UIDP(wBG1HOfsShadow+1)
@Skip:  dec     z:UIDP(wBG1HOfsShadow)
@Skip2:  jsr     ActorProc_5C_StoryWorkerA_Draw
        dec     a:ACTOR_TIMER,x
        beq     @Skip3
        rts

; ----------------------------------------------------------------------------
@Skip3:  inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_5C_StoryWorkerA_State2:  tyx
; Body from 4 sprites around the actor plus a leg tile ($08) under it.
ActorProc_5C_StoryWorkerA_Draw:  lda     #$FF
        xba
        lda     #$C0
        ldy     #$FFC0
        jsr     SetSpriteAtActorOffset
        jsr     SetSpriteTileFromActor
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0040
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     #$80
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0040
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     #$88
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        sec
        sbc     #$0040
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     #$08
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0040
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0018
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        ldy     #$0008
        sty     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; kind $5D: story mode $07: worker ant
ActorProc_5D_StoryWorkerB:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_5D_StoryWorkerB_State0
        .addr   ActorProc_5D_StoryWorkerB_State1
        .addr   ActorProc_5D_StoryWorkerB_State2
; ----------------------------------------------------------------------------
; Mirror of 5C: walk left, pan right.
ActorProc_5D_StoryWorkerB_State0:  tyx
        ldy     #$0000
        sty     z:UIDP(wBG1HOfsShadow)
        lda     #$40
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_5D_StoryWorkerB_State1:  tyx
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        sec
        sbc     #$0002
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        lda     z:UIDP(wFrameCounter)
        and     #$03
        bne     @Skip
        inc     z:UIDP(wBG1HOfsShadow)
        bne     @Skip
        inc     z:UIDP(wBG1HOfsShadow+1)
@Skip:  jsr     ActorProc_5D_StoryWorkerB_Draw
        dec     a:ACTOR_TIMER,x
        beq     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_5D_StoryWorkerB_State2:  tyx
ActorProc_5D_StoryWorkerB_Draw:  lda     #$00
        xba
        lda     #$00
        ldy     #$FFC0
        jsr     SetSpriteAtActorOffset
        jsr     SetSpriteTileFromActor
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0040
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     #$80
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0040
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     #$88
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        sec
        sbc     #$0040
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     #$08
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0040
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0018
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        ldy     #$0008
        sty     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; kind $5E: story mode $08 ("It is early summer"): white-winged ant among the workers at (136,152)
ActorProc_5E_StoryWingedAnt:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_5E_StoryWingedAnt_State0
        .addr   ActorProc_5E_StoryWingedAnt_State1
        .addr   ActorProc_5E_StoryWingedAnt_State2
; ----------------------------------------------------------------------------
ActorProc_5E_StoryWingedAnt_State0:  tyx
        rep     #$20
        .a16
        stz     a:ACTOR_VY,x
        sep     #$20
        .a8
        stz     a:ACTOR_YFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_5E_StoryWingedAnt_State1:  tyx
        jsr     DrawActor
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Take off: accelerate upward 16/256 px a frame; freed once y wraps above the screen.
ActorProc_5E_StoryWingedAnt_State2:  tyx
        rep     #$20
        .a16
        lda     a:ACTOR_VY,x
        sec
        sbc     #$0010
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        clc
        adc     a:ACTOR_YFRAC,x
        sta     a:ACTOR_YFRAC,x
        xba
        bmi     @Skip
        xba
        lda     #$00
        bra     @Skip2
@Skip:  xba
        lda     #$FF
@Skip2:  xba
        adc     a:ACTOR_Y,x
        sta     a:ACTOR_Y,x
        xba
        adc     a:ACTOR_Y+1,x
        sta     a:ACTOR_Y+1,x
        jsr     DrawActor
        lda     a:ACTOR_Y+1,x
        beq     @Return
        stz     a:ACTOR_KIND,x
@Return:  rts

; ----------------------------------------------------------------------------
; kind $5F: story mode $0B: winged males
ActorProc_5F_WingedMales:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_5F_WingedMales_State0
        .addr   ActorProc_5F_WingedMales_State1
; ----------------------------------------------------------------------------
; Fly toward (VX, VY) = ($80,$20): see ApproachTarget.
ActorProc_5F_WingedMales_State0:  tyx
        stz     a:ACTOR_XFRAC,x
        stz     a:ACTOR_YFRAC,x
        stz     a:ACTOR_XFRAC,x
        rep     #$20
        .a16
        lda     #$0080
        sta     a:ACTOR_VX,x
        lda     #$0020
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        lda     #$08
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Every 8 frames show the next of 4 frames (FlipTable), then hold the last.
ActorProc_5F_WingedMales_State1:  tyx
        jsr     ActorProc_5F_WingedMales_ApproachTarget
        jsr     DrawActor
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$08
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_XFRAC,x
        lda     a:ACTOR_XFRAC,x
        cmp     #$04
        bcs     @Return
        xba
        lda     #$00
        xba
        tay
        lda     ActorProc_5F_WingedMales_FlipTable,y
        sta     a:ACTOR_FRAME,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_5F_WingedMales_FlipTable:  .byte   $00
        .byte   $08
        .byte   $80
        .byte   $88
; Ease toward the target in ACTOR_VX/VY: move 1/32 of the remaining distance per axis
; (arithmetic shift right 5 with fraction).
ActorProc_5F_WingedMales_ApproachTarget:  stz     z:UIDP(wScratch69)
        rep     #$20
        .a16
        lda     a:ACTOR_VX,x
        sec
        sbc     a:ACTOR_X,x
        cmp     #$8000
        ror     a
        ror     z:UIDP(wScratch69)
        cmp     #$8000
        ror     a
        ror     z:UIDP(wScratch69)
        cmp     #$8000
        ror     a
        ror     z:UIDP(wScratch69)
        cmp     #$8000
        ror     a
        ror     z:UIDP(wScratch69)
        cmp     #$8000
        ror     a
        ror     z:UIDP(wScratch69)
        sep     #$20
        .a8
        pha
        lda     z:UIDP(wScratch69)
        clc
        adc     a:ACTOR_XFRAC,x
        sta     a:ACTOR_XFRAC,x
        pla
        rep     #$20
        .a16
        adc     a:ACTOR_X,x
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        stz     z:UIDP(wScratch69)
        rep     #$20
        .a16
        lda     a:ACTOR_VY,x
        sec
        sbc     a:ACTOR_Y,x
        cmp     #$8000
        ror     a
        ror     z:UIDP(wScratch69)
        cmp     #$8000
        ror     a
        ror     z:UIDP(wScratch69)
        cmp     #$8000
        ror     a
        ror     z:UIDP(wScratch69)
        cmp     #$8000
        ror     a
        ror     z:UIDP(wScratch69)
        cmp     #$8000
        ror     a
        ror     z:UIDP(wScratch69)
        sep     #$20
        .a8
        pha
        lda     z:UIDP(wScratch69)
        clc
        adc     a:ACTOR_YFRAC,x
        sta     a:ACTOR_YFRAC,x
        pla
        rep     #$20
        .a16
        adc     a:ACTOR_Y,x
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; kind $68: autumn mode $3E: smoke
; Every 4 frames spawn a smoke puff at a random x 16..239, 32 px below the sprite scroll.
ActorProc_68_SmokeSpawner:
        dec     a:ACTOR_TIMER,x
        beq     @Skip1
        rts

@Skip1:  lda     #$04
        sta     a:ACTOR_TIMER,x
        phx
        lda     #$E0
        jsr     Random
        clc
        adc     #$10
        xba
        lda     #$00
        xba
        tax
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteScrollY)
        clc
        adc     #$0020
        tay
        sep     #$20
        .a8
        lda     #ACTOR_KIND_SMOKE_PUFF
        jsl     SpawnActor
        plx
        rts

; kind $69: smoke puff
ActorProc_69_SmokePuff:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)

@StateTable:  .addr   ActorProc_69_SmokePuff_State0
        .addr   ActorProc_69_SmokePuff_State1
; Random puff look (FrameTable) and speed (FallSpeedTable); lives 192 frames.
ActorProc_69_SmokePuff_State0:  tyx
        lda     #$10
        jsr     Random
        xba
        lda     #$00
        xba
        tay
        lda     ActorProc_69_SmokePuff_FrameTable,y
        rep     #$20
        .a16
        sta     a:ACTOR_TILE,x
        tya
        asl     a
        tay
        lda     ActorProc_69_SmokePuff_FallSpeedTable,y
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        stz     a:ACTOR_YFRAC,x
        lda     #$C0
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

ActorProc_69_SmokePuff_FrameTable:
        .byte   $00, $02, $04, $06, $08, $0A, $0C, $0E
        .byte   $20, $22, $24, $26, $28, $2A, $2C, $2E
ActorProc_69_SmokePuff_FallSpeedTable:
        .byte   $00, $01, $20, $01, $40, $01, $60, $01
        .byte   $80, $01, $A0, $01, $C0, $01, $E0, $01
        .byte   $00, $02, $20, $02, $40, $02, $60, $02
        .byte   $80, $02, $A0, $02, $C0, $02, $E0, $02
; Drift by VY (8.8), then free.
ActorProc_69_SmokePuff_State1:  tyx
        lda     a:ACTOR_YFRAC,x
        clc
        adc     a:ACTOR_VY,x
        sta     a:ACTOR_YFRAC,x
        lda     #$00
        xba
        lda     a:ACTOR_VY+1,x
        rep     #$20
        .a16
        adc     a:ACTOR_Y,x
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        jsr     DrawActor
        dec     a:ACTOR_TIMER,x
        beq     @Skip2
        rts

@Skip2:  stz     a:ACTOR_KIND,x
        rts

; kind $6A: color fade
ActorProc_6A_ColorFade:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)

@StateTable:  .addr   ActorProc_6A_ColorFade_State0
        .addr   ActorProc_6A_ColorFade_State1
ActorProc_6A_ColorFade_State0:  tyx
        lda     #$E0
        sta     a:ACTOR_XFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; Ramp COLDATA from $E0 to $FF (all channels 0 -> 31), one step a frame: a fade to white.
ActorProc_6A_ColorFade_State1:  tyx
        lda     a:ACTOR_XFRAC,x
        sta     COLDATA
        inc     a
        bne     @Skip2
        stz     a:ACTOR_KIND,x
        rts

@Skip2:  sta     a:ACTOR_XFRAC,x
        rts

; kind $6B: credits mode $41 page 1: Mode 7 camera move (table LB98F)
; Credit cameras ($6B-$71), one per page, all freed when done (ShowCreditsPage waits for it):
; state 0 sets the Mode 7 view, state 1 turns the screen on (page drawn), then a move, a hold of
; 120 frames, and an exit. wRatioC is the zoom (smaller = closer; $0800 = page size (?)).
ActorProc_6B_CreditsCam1:
        jsl     Mode7_SetMatrix
        jsl     Mode7_UpdateView
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_6B_CreditsCam1_State0
        .addr   ActorProc_6B_CreditsCam1_State1
        .addr   ActorProc_6B_CreditsCam1_State2
        .addr   ActorProc_6B_CreditsCam1_State3
        .addr   ActorProc_6B_CreditsCam1_State4
; ----------------------------------------------------------------------------
ActorProc_6B_CreditsCam1_State0:  tyx
        stz     z:UIDP(wMode7Angle)
        ldy     #$4000
        sty     z:UIDP(wRatioC)
        ldy     #$0000
        sty     z:UIDP(wRatioA)
        ldy     #$0000
        sty     z:UIDP(wRatioB)
        jsl     Mode7_UpdateView
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_6B_CreditsCam1_State1:  tyx
        lda     #$0F
        sta     INIDISP
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Zoom in by $80 a frame until wRatioC < $0800; hold 120.
ActorProc_6B_CreditsCam1_State2:  tyx
        rep     #$20
        .a16
        lda     z:UIDP(wRatioC)
        sec
        sbc     #$0080
        sta     z:UIDP(wRatioC)
        cmp     #$0800
        sep     #$20
        .a8
        bcs     @Return
        lda     #$78
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_6B_CreditsCam1_State3:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Zoom on through 0 to -$0800 (the page flips through and away), then free.
ActorProc_6B_CreditsCam1_State4:  tyx
        rep     #$20
        .a16
        lda     z:UIDP(wRatioC)
        sec
        sbc     #$0080
        sta     z:UIDP(wRatioC)
        cmp     #$F800
        sep     #$20
        .a8
        bne     @Return
        stz     a:ACTOR_KIND,x
@Return:  rts

; ----------------------------------------------------------------------------
; kind $6C: credits page 2: Mode 7 camera move
ActorProc_6C_CreditsCam2:
        jsl     Mode7_SetMatrix
        jsl     Mode7_UpdateView
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_6C_CreditsCam2_State0
        .addr   ActorProc_6C_CreditsCam2_State1
        .addr   ActorProc_6C_CreditsCam2_State2
        .addr   ActorProc_6C_CreditsCam2_ZoomIn
        .addr   ActorProc_6C_CreditsCam2_ZoomOut
        .addr   ActorProc_6C_CreditsCam2_ZoomIn
        .addr   ActorProc_6C_CreditsCam2_ZoomOut
        .addr   ActorProc_6C_CreditsCam2_ZoomIn
        .addr   ActorProc_6C_CreditsCam2_ZoomOut
        .addr   ActorProc_6C_CreditsCam2_ZoomIn
        .addr   ActorProc_6C_CreditsCam2_ZoomOut
        .addr   ActorProc_6C_CreditsCam2_StateB
        .addr   ActorCountdownFree
; ----------------------------------------------------------------------------
ActorProc_6C_CreditsCam2_State0:  tyx
        stz     z:UIDP(wMode7Angle)
        ldy     #$4000
        sty     z:UIDP(wRatioC)
        ldy     #$0000
        sty     z:UIDP(wRatioA)
        ldy     #$0000
        sty     z:UIDP(wRatioB)
        jsl     Mode7_UpdateView
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_6C_CreditsCam2_State1:  tyx
        lda     #$0F
        sta     INIDISP
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_6C_CreditsCam2_State2:  tyx
        rep     #$20
        .a16
        lda     z:UIDP(wRatioC)
        sec
        sbc     #$0080
        sta     z:UIDP(wRatioC)
        cmp     #$0800
        sep     #$20
        .a8
        bcs     @Return
        lda     #$08
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
; States 3-10: four in/out pulses of 8 frames each.
ActorProc_6C_CreditsCam2_ZoomIn:  tyx
        rep     #$20
        .a16
        lda     z:UIDP(wRatioC)
        clc
        adc     #$0080
        sta     z:UIDP(wRatioC)
        sep     #$20
        .a8
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$08
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_6C_CreditsCam2_ZoomOut:  tyx
        rep     #$20
        .a16
        lda     z:UIDP(wRatioC)
        sec
        sbc     #$0080
        sta     z:UIDP(wRatioC)
        sep     #$20
        .a8
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$08
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_6C_CreditsCam2_StateB:  tyx
        ldy     #$0800
        sty     z:UIDP(wRatioC)
        lda     #$78
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; kind $6D: credits page 3: Mode 7 camera move
ActorProc_6D_CreditsCam3:
        jsl     Mode7_SetMatrix
        jsl     Mode7_UpdateView
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_6D_CreditsCam3_State0
        .addr   ActorProc_6D_CreditsCam3_State1
        .addr   ActorProc_6D_CreditsCam3_State2
        .addr   ActorCountdownFree
; ----------------------------------------------------------------------------
ActorProc_6D_CreditsCam3_State0:  tyx
        lda     #$80
        sta     z:UIDP(wMode7Angle)
        ldy     #$4000
        sty     z:UIDP(wRatioC)
        ldy     #$0000
        sty     z:UIDP(wRatioA)
        ldy     #$0000
        sty     z:UIDP(wRatioB)
        jsl     Mode7_UpdateView
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_6D_CreditsCam3_State1:  tyx
        lda     #$0F
        sta     INIDISP
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Spin in: angle +8 and zoom in each frame until wRatioC = $0800.
ActorProc_6D_CreditsCam3_State2:  tyx
        lda     z:UIDP(wMode7Angle)
        clc
        adc     #$08
        sta     z:UIDP(wMode7Angle)
        rep     #$20
        .a16
        lda     z:UIDP(wRatioC)
        sec
        sbc     #$0080
        sta     z:UIDP(wRatioC)
        cmp     #$0800
        sep     #$20
        .a8
        bne     @Return
        stz     z:UIDP(wMode7Angle)
        lda     #$78
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
; kind $6E: credits page 4: Mode 7 camera move
ActorProc_6E_CreditsCam4:
        jsl     Mode7_SetMatrix
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_6E_CreditsCam4_State0
        .addr   ActorProc_6E_CreditsCam4_State1
        .addr   ActorProc_6E_CreditsCam4_State2
        .addr   ActorProc_6E_CreditsCam4_State3
        .addr   ActorProc_6E_CreditsCam4_State4
        .addr   ActorProc_6E_CreditsCam4_State5
        .addr   ActorCountdownFree
; ----------------------------------------------------------------------------
ActorProc_6E_CreditsCam4_State0:  tyx
        stz     z:UIDP(wMode7Angle)
        rep     #$20
        .a16
        lda     #$0100
        sta     z:UIDP(wPointBackupX)
        sta     z:UIDP(wPointBackupY)
        lda     #$00D0
        sta     z:UIDP(wBG1VOfsShadow)
        sep     #$20
        .a8
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_6E_CreditsCam4_State1:  tyx
        lda     #$0F
        sta     INIDISP
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Drop the page in from below (BG1 V offset $D0 -> -$30, 8 a frame), then rock the angle
; +-4 for 5 swings.
ActorProc_6E_CreditsCam4_State2:  tyx
        rep     #$20
        .a16
        lda     z:UIDP(wBG1VOfsShadow)
        sec
        sbc     #$0008
        sta     z:UIDP(wBG1VOfsShadow)
        cmp     #$FFD0
        sep     #$20
        .a8
        bne     @Return
        lda     #$05
        sta     a:ACTOR_XFRAC,x
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_6E_CreditsCam4_State3:  tyx
        rep     #$20
        .a16
        lda     z:UIDP(wMode7Angle)
        clc
        adc     #$0004
        sta     z:UIDP(wMode7Angle)
        sep     #$20
        .a8
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     a:ACTOR_XFRAC,x
        asl     a
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_6E_CreditsCam4_State4:  tyx
        rep     #$20
        .a16
        lda     z:UIDP(wMode7Angle)
        sec
        sbc     #$0004
        sta     z:UIDP(wMode7Angle)
        sep     #$20
        .a8
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     a:ACTOR_XFRAC,x
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_6E_CreditsCam4_State5:  tyx
        rep     #$20
        .a16
        lda     z:UIDP(wMode7Angle)
        clc
        adc     #$0004
        sta     z:UIDP(wMode7Angle)
        sep     #$20
        .a8
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  dec     a:ACTOR_XFRAC,x
        bne     @Skip2
        lda     #$78
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        bra     @Return
@Skip2:  lda     a:ACTOR_XFRAC,x
        sta     a:ACTOR_TIMER,x
        dec     a:ACTOR_STATE,x
        dec     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
; kind $6F: credits page 5: Mode 7 camera move
ActorProc_6F_CreditsCam5:
        jsl     Mode7_SetMatrix
        jsl     Mode7_SetScaleY
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_6F_CreditsCam5_State0
        .addr   ActorProc_6F_CreditsCam5_State1
        .addr   ActorProc_6F_CreditsCam5_State2
        .addr   ActorProc_6F_CreditsCam5_State3
        .addr   ActorProc_6F_CreditsCam5_State4
        .addr   ActorProc_6F_CreditsCam5_State5
        .addr   ActorCountdownFree
; ----------------------------------------------------------------------------
ActorProc_6F_CreditsCam5_State0:  tyx
        stz     z:UIDP(wMode7Angle)
        rep     #$20
        .a16
        lda     #$0040
        sta     z:UIDP(wPointBackupX)
        sep     #$20
        .a8
        jsl     Mode7_SetScaleY
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_6F_CreditsCam5_State1:  tyx
        lda     #$0F
        sta     INIDISP
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Stretch Y scale (wPointBackupX $40 -> $100, 8 a frame), then wobble it for 8 swings.
ActorProc_6F_CreditsCam5_State2:  tyx
        rep     #$20
        .a16
        lda     z:UIDP(wPointBackupX)
        clc
        adc     #$0008
        sta     z:UIDP(wPointBackupX)
        cmp     #$0100
        sep     #$20
        .a8
        bne     @Return
        lda     #$08
        sta     a:ACTOR_XFRAC,x
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_6F_CreditsCam5_State3:  tyx
        rep     #$20
        .a16
        lda     z:UIDP(wPointBackupX)
        clc
        adc     #$0008
        sta     z:UIDP(wPointBackupX)
        sep     #$20
        .a8
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     a:ACTOR_XFRAC,x
        asl     a
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_6F_CreditsCam5_State4:  tyx
        rep     #$20
        .a16
        lda     z:UIDP(wPointBackupX)
        sec
        sbc     #$0008
        sta     z:UIDP(wPointBackupX)
        sep     #$20
        .a8
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     a:ACTOR_XFRAC,x
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_6F_CreditsCam5_State5:  tyx
        rep     #$20
        .a16
        lda     z:UIDP(wPointBackupX)
        clc
        adc     #$0008
        sta     z:UIDP(wPointBackupX)
        sep     #$20
        .a8
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  dec     a:ACTOR_XFRAC,x
        bne     @Skip2
        lda     #$78
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        bra     @Return
@Skip2:  lda     a:ACTOR_XFRAC,x
        sta     a:ACTOR_TIMER,x
        dec     a:ACTOR_STATE,x
        dec     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
; kind $70: credits page 6: Mode 7 camera move
ActorProc_70_CreditsCam6:
        jsl     Mode7_SetMatrix
        jsl     Mode7_UpdateView
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_70_CreditsCam6_State0
        .addr   ActorProc_70_CreditsCam6_State1
        .addr   ActorProc_70_CreditsCam6_Rise
        .addr   ActorProc_70_CreditsCam6_Wait
        .addr   ActorProc_70_CreditsCam6_Rise
        .addr   ActorProc_70_CreditsCam6_Wait
        .addr   ActorProc_70_CreditsCam6_Rise
        .addr   ActorProc_70_CreditsCam6_Wait
        .addr   ActorProc_70_CreditsCam6_State8
        .addr   ActorCountdownFree
; ----------------------------------------------------------------------------
; Start tilted far back and away; three 'rises' each ease wRatioB up with a slowing speed
; (VY 32 -> 0) while tilting forward, 30 frames apart.
ActorProc_70_CreditsCam6_State0:  tyx
        stz     z:UIDP(wMode7Angle)
        rep     #$20
        .a16
        lda     #$FD00
        sta     z:UIDP(wRatioA)
        lda     #$0000
        sta     z:UIDP(wRatioB)
        lda     #$4000
        sta     z:UIDP(wRatioC)
        lda     #$0020
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        jsl     Mode7_UpdateView
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_70_CreditsCam6_State1:  tyx
        lda     #$0F
        sta     INIDISP
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_70_CreditsCam6_Rise:  tyx
        rep     #$20
        .a16
        dec     a:ACTOR_VY,x
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     z:UIDP(wRatioA)
        clc
        adc     #$0004
        sta     z:UIDP(wRatioA)
        lda     z:UIDP(wRatioC)
        sec
        sbc     #$004C
        sta     z:UIDP(wRatioC)
        lda     z:UIDP(wRatioB)
        clc
        adc     a:ACTOR_VY,x
        sta     z:UIDP(wRatioB)
        sep     #$20
        .a8
        bpl     @Return
        rep     #$20
        .a16
        stz     z:UIDP(wRatioB)
        sep     #$20
        .a8
        lda     #$1E
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_70_CreditsCam6_Wait:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  rep     #$20
        .a16
        lda     #$0020
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_70_CreditsCam6_State8:  tyx
        ldy     #$0800
        sty     z:UIDP(wRatioC)
        lda     #$78
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; kind $71: credits page 7: Mode 7 camera move
; Tilted zoom (wRatioBackupC = tilt) for states 0-2, flat zoom after.
ActorProc_71_CreditsCam7:
        jsl     Mode7_SetMatrix
        lda     a:ACTOR_STATE,x
        cmp     #$03
        bcs     @Skip
        jsl     Mode7_SetZoomTilted
        bra     @Skip2
@Skip:  jsl     Mode7_SetZoom
@Skip2:  txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_71_CreditsCam7_State0
        .addr   ActorProc_71_CreditsCam7_State1
        .addr   ActorProc_71_CreditsCam7_State2
        .addr   ActorProc_71_CreditsCam7_State3
        .addr   ActorProc_71_CreditsCam7_State4
; ----------------------------------------------------------------------------
ActorProc_71_CreditsCam7_State0:  tyx
        stz     z:UIDP(wMode7Angle)
        lda     #$40
        sta     z:UIDP(wRatioBackupC)
        rep     #$20
        .a16
        lda     #$2800
        sta     z:UIDP(wRatioC)
        lda     #$0000
        sta     z:UIDP(wRatioA)
        lda     #$0000
        sta     z:UIDP(wRatioB)
        lda     #$FFC0
        sta     z:UIDP(wBG1HOfsShadow)
        sta     z:UIDP(wBG1VOfsShadow)
        sep     #$20
        .a8
        jsl     Mode7_SetZoomTilted
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_71_CreditsCam7_State1:  tyx
        lda     #$0F
        sta     INIDISP
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Zoom in from $2800 to $0800 while the tilt grows by 16 a frame.
ActorProc_71_CreditsCam7_State2:  tyx
        lda     z:UIDP(wRatioBackupC)
        clc
        adc     #$10
        sta     z:UIDP(wRatioBackupC)
        rep     #$20
        .a16
        lda     z:UIDP(wRatioC)
        sec
        sbc     #$0080
        sta     z:UIDP(wRatioC)
        cmp     #$0800
        sep     #$20
        .a8
        bne     @Return
        lda     #$40
        sta     z:UIDP(wRatioBackupC)
        lda     #$78
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_71_CreditsCam7_State3:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Zoom on through 0 to -$0800, then free.
ActorProc_71_CreditsCam7_State4:  tyx
        rep     #$20
        .a16
        lda     z:UIDP(wRatioC)
        sec
        sbc     #$0080
        sta     z:UIDP(wRatioC)
        cmp     #$F800
        sep     #$20
        .a8
        bne     @Return
        stz     a:ACTOR_KIND,x
@Return:  rts
