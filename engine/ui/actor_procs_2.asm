; Actor handlers ($04:B17F-$C652).
; ----------------------------------------------------------------------------
; kind $1E: close-up spider
ActorProc_1E_Spider:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_1E_Spider_State0
        .addr   ActorProc_1E_Spider_State1
        .addr   ActorProc_1E_Spider_State2
        .addr   ActorProc_1E_Spider_State3
        .addr   ActorProc_1E_Spider_State4
        .addr   ActorProc_1E_Spider_State5
; ----------------------------------------------------------------------------
ActorProc_1E_Spider_DrawIfVisible:  sta     z:UIDP(wScratch69)
        lda     a:ABS16(wEventPopupIndex)
        bmi     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     z:UIDP(wSpiderGfxChunk)
        cmp     #$04
        bcs     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     z:UIDP(wScratch69)
        cmp     z:UIDP(wSpiderGfxFrame)
        beq     @Return
        sta     z:UIDP(wSpiderGfxFrame)
        stz     z:UIDP(wSpiderGfxChunk)
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_1E_Spider_State0:  tyx
        lda     a:ABS16(wSpiderActive)
        bne     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$04
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_1E_Spider_State1:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  rep     #$20
        .a16
        lda     a:ABS16(wSpiderPixelX)
        sta     a:ACTOR_X,x
        lda     a:ABS16(wSpiderPixelY)
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        stz     a:ACTOR_XFRAC,x
        stz     a:ACTOR_YFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_1E_Spider_State2:  tyx
        lda     a:ABS16(wSpiderActive)
        bne     @Skip
        stz     a:ACTOR_STATE,x
@Skip:  rep     #$20
        .a16
        lda     a:ABS16(wSpiderPixelX)
        sta     a:ACTOR_VX,x
        lda     a:ABS16(wSpiderPixelY)
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        jsr     ActorStepTowardTarget
        jsr     ActorProc_1E_Spider_DrawAnimFrame
        lda     a:ABS16(wSpiderState)
        cmp     #$05
        beq     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     #$14
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_1E_Spider_State3:  tyx
        lda     #$0C
        jsr     ActorProc_1E_Spider_DrawIfVisible
        jsr     ActorProc_1E_Spider_DrawShadow
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$14
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_1E_Spider_State4:  tyx
        lda     #$0D
        jsr     ActorProc_1E_Spider_DrawIfVisible
        jsr     ActorProc_1E_Spider_DrawShadow
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_1E_Spider_State5:  tyx
        lda     #$0E
        jsr     ActorProc_1E_Spider_DrawIfVisible
        jsr     ActorProc_1E_Spider_DrawShadow
        lda     a:ABS16(wSpiderActive)
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  stz     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_1E_Spider_DrawShadow:  lda     z:UIDP(wSpiderGfxFrameLoaded)
        bmi     @Return
        lda     #$00
        xba
        lda     a:ABS16(wSpiderHeading)
        and     #$07
        tay
        lda     ActorProc_1E_Spider_DirFlipTable,y
        ora     #$9C
        sta     z:UIDP(wSpriteAttr)
        jsr     ActorProc_1E_Spider_SetSpritePos
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_1E_Spider_DrawAnimFrame:  lda     #$00
        xba
        lda     a:ABS16(wSpiderHeading)
        and     #$07
        tay
        lda     a:ABS16(wSpiderAnimFrame)
        and     #$03
        clc
        adc     ActorProc_1E_Spider_DirFrameTable,y
        jsr     ActorProc_1E_Spider_DrawIfVisible
        lda     z:UIDP(wSpiderGfxFrameLoaded)
        bpl     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     ActorProc_1E_Spider_DirFlipTable,y
        ora     #$9C
        sta     z:UIDP(wSpriteAttr)
        jsr     ActorProc_1E_Spider_SetSpritePos
        rts

; ----------------------------------------------------------------------------
ActorProc_1E_Spider_DirFrameTable:  .byte   $00
        .byte   $04
        .byte   $08
        .byte   $04
        .byte   $00
        .byte   $04
        .byte   $08
        .byte   $04
ActorProc_1E_Spider_DirFlipTable:  .byte   $00
        .byte   $00
        .byte   $00
        .byte   $40
        .byte   $40
        .byte   $60
        .byte   $20
        .byte   $20
ActorProc_1E_Spider_SetSpritePos:  ldy     #$0080
        sty     z:UIDP(wSpriteTile)
        lda     z:UIDP(wSpriteAttr)
        and     #$20
        bne     @Skip
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        sec
        sbc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        bra     @Skip2
@Skip:  ldy     a:ACTOR_X,x
        sty     z:UIDP(wSpriteX)
@Skip2:  lda     z:UIDP(wSpriteAttr)
        and     #$40
        bne     @Skip3
        rep     #$20
        .a16
        lda     a:ACTOR_Y,x
        sec
        sbc     #$0020
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        bra     @Skip4
@Skip3:  ldy     a:ACTOR_Y,x
        sty     z:UIDP(wSpriteY)
@Skip4:  jsr     DrawActorSprite
        lda     z:UIDP(wSpriteAttr)
        and     #$20
        bne     @Skip5
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        bra     @Skip6
@Skip5:  rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
@Skip6:  .a8
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$04
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        lda     z:UIDP(wSpriteAttr)
        and     #$40
        bne     @Skip7
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        bra     @Skip8
@Skip7:  rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        sec
        sbc     #$0020
        sta     z:UIDP(wSpriteY)
        sep     #$20
@Skip8:  .a8
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$08
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        lda     z:UIDP(wSpriteAttr)
        and     #$20
        bne     @Skip9
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        bra     @Skip10
@Skip9:  rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
@Skip10:  .a8
        lda     z:UIDP(wSpriteTile)
        sec
        sbc     #$04
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; kind $49: surface overview: lawn mower
ActorProc_49_MowerOverview:
        lda     f:wMowerLocalTimer
        bne     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  rep     #$20
        .a16
        lda     f:wMowerRectX
        asl     a
        clc
        adc     #$0008
        sta     a:ACTOR_X,x
        lda     f:wMowerRectY
        asl     a
        clc
        adc     #$0028
        sta     a:ACTOR_Y,x
        lda     a:ABS16(wMowerDir)
        and     #$0001
        bne     @Skip2
        rep     #$20
        lda     a:ACTOR_Y,x
        clc
        adc     #$0008
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        bra     @Skip3
@Skip2:  .a16
        rep     #$20
        lda     a:ACTOR_X,x
        clc
        adc     #$0008
        sta     a:ACTOR_X,x
        sep     #$20
@Skip3:  .a8
        sep     #$20
        lda     #$00
        xba
        lda     a:ABS16(wMowerDir)
        and     #$03
        tay
        lda     ActorProc_49_MowerOverview_DirFrameTable,y
        sta     a:ACTOR_FRAME,x
        lda     ActorProc_49_MowerOverview_DirFlipTable,y
        ora     #$90
        sta     a:ACTOR_BANK,x
        jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
ActorProc_49_MowerOverview_DirFrameTable:  .byte   $00
        .byte   $04
        .byte   $00
        .byte   $04
ActorProc_49_MowerOverview_DirFlipTable:  .byte   $00
        .byte   $00
        .byte   $40
        .byte   $20
; kind $4A: surface overview: mower part, drawn only while the mower is in your cell with its engine on (Full Game; never seen)
ActorProc_4A_MowerOverviewEngine:
        lda     f:wMowerLocalTimer
        bne     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     f:wMowerEngineOn
        bne     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  rep     #$20
        .a16
        lda     f:wMowerFrontX
        asl     a
        clc
        adc     #$0010
        sta     a:ACTOR_X,x
        lda     f:wMowerFrontY
        asl     a
        clc
        adc     #$0030
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        lda     #$00
        xba
        lda     a:ABS16(wMowerDir)
        and     #$03
        tay
        lda     ActorProc_4A_MowerOverviewEngine_DirFrameTable,y
        sta     a:ACTOR_FRAME,x
        lda     ActorProc_4A_MowerOverviewEngine_DirFlipTable,y
        ora     #$90
        sta     a:ACTOR_BANK,x
        jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
ActorProc_4A_MowerOverviewEngine_DirFrameTable:  .byte   $00
        .byte   $04
        .byte   $00
        .byte   $04
ActorProc_4A_MowerOverviewEngine_DirFlipTable:  .byte   $00
        .byte   $00
        .byte   $40
        .byte   $20
; kind $48: yard close-up (maps 8-10): lawn mower
ActorProc_48_MowerCloseUp:
        lda     f:wMowerLocalTimer
        bne     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  rep     #$20
        .a16
        lda     f:wMowerRectX
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0040
        sta     a:ACTOR_X,x
        lda     f:wMowerRectY
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0040
        sta     a:ACTOR_Y,x
        lda     a:ABS16(wMowerDir)
        sep     #$20
        .a8
        txy
        lda     #$00
        xba
        lda     a:ABS16(wMowerDir)
        and     #$03
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_48_MowerCloseUp_State0
        .addr   ActorProc_48_MowerCloseUp_State1
        .addr   ActorProc_48_MowerCloseUp_State2
        .addr   ActorProc_48_MowerCloseUp_State3
; ----------------------------------------------------------------------------
ActorProc_48_MowerCloseUp_State0:  tyx
        rep     #$20
        .a16
        lda     #$0100
        sta     a:ACTOR_FRAMES,x
        sep     #$20
        .a8
        lda     #$98
        sta     a:ACTOR_BANK,x
        rep     #$20
        .a16
        lda     a:ACTOR_Y,x
        clc
        adc     #$0020
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        jsr     DrawActorByBankMode
        rep     #$20
        .a16
        lda     a:ACTOR_Y,x
        clc
        adc     #$0040
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     #$0180
        sta     a:ACTOR_FRAMES,x
        sep     #$20
        .a8
        jsr     DrawActorByBankMode
        rts

; ----------------------------------------------------------------------------
ActorProc_48_MowerCloseUp_State1:  tyx
        rep     #$20
        .a16
        lda     #$0108
        sta     a:ACTOR_FRAMES,x
        sep     #$20
        .a8
        lda     #$98
        sta     a:ACTOR_BANK,x
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        clc
        adc     #$0020
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        jsr     DrawActorByBankMode
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        clc
        adc     #$0040
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     #$0188
        sta     a:ACTOR_FRAMES,x
        sep     #$20
        .a8
        jsr     DrawActorByBankMode
        rts

; ----------------------------------------------------------------------------
ActorProc_48_MowerCloseUp_State2:  tyx
        rep     #$20
        .a16
        lda     #$0180
        sta     a:ACTOR_FRAMES,x
        sep     #$20
        .a8
        lda     #$D8
        sta     a:ACTOR_BANK,x
        rep     #$20
        .a16
        lda     a:ACTOR_Y,x
        clc
        adc     #$0020
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        jsr     DrawActorByBankMode
        rep     #$20
        .a16
        lda     a:ACTOR_Y,x
        clc
        adc     #$0040
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     #$0100
        sta     a:ACTOR_FRAMES,x
        sep     #$20
        .a8
        jsr     DrawActorByBankMode
        rts

; ----------------------------------------------------------------------------
ActorProc_48_MowerCloseUp_State3:  tyx
        rep     #$20
        .a16
        lda     #$0188
        sta     a:ACTOR_FRAMES,x
        sep     #$20
        .a8
        lda     #$B8
        sta     a:ACTOR_BANK,x
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        clc
        adc     #$0020
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        jsr     DrawActorByBankMode
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        clc
        adc     #$0040
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     #$0108
        sta     a:ACTOR_FRAMES,x
        sep     #$20
        .a8
        jsr     DrawActorByBankMode
        rts

; ----------------------------------------------------------------------------
; kind $1F: surface overview: spider marker
ActorProc_1F_OverviewSpider:
        lda     a:ABS16(wSpiderActive)
        bne     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  rep     #$20
        .a16
        lda     a:ABS16(wSpiderPixelX)
        lsr     a
        lsr     a
        lsr     a
        sec
        sbc     #$0008
        sta     z:UIDP(wSpriteX)
        lda     a:ABS16(wSpiderPixelY)
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     #$0018
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     #$00
        xba
        lda     a:ABS16(wSpiderHeading)
        and     #$07
        tay
        lda     ActorProc_1F_OverviewSpider_DirFrameTable,y
        clc
        adc     #$6A
        sta     z:UIDP(wSpriteTile)
        stz     z:UIDP(wSpriteTileHigh)
        lda     ActorProc_1F_OverviewSpider_DirFlipTable,y
        ora     #$10
        sta     z:UIDP(wSpriteAttr)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
ActorProc_1F_OverviewSpider_DirFrameTable:  .byte   $00
        .byte   $02
        .byte   $04
        .byte   $02
        .byte   $00
        .byte   $02
        .byte   $04
        .byte   $02
ActorProc_1F_OverviewSpider_DirFlipTable:  .byte   $00
        .byte   $00
        .byte   $00
        .byte   $40
        .byte   $40
        .byte   $60
        .byte   $20
        .byte   $20
; kind $20: control panels: steps a 15-entry colour table ($01:F4E8 blue shades = behavior triangle, $01:F524 green shades = caste triangle; BGR555 words read from the ROM) through QueuePaletteRow while wCurrentTask == 4; parked offscreen (c3_behp, c3_castep)
ActorProc_20_PanelColourCycle:
        lda     #$00
        xba
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Skip
        inc     a:ACTOR_XFRAC,x
@Skip:  lda     a:ACTOR_XFRAC,x
        cmp     #$0F
        bcc     @Skip2
        lda     #$00
        sta     a:ACTOR_XFRAC,x
@Skip2:  phx
        lda     a:ACTOR_YFRAC,x
        bne     @Skip3
        lda     a:ACTOR_XFRAC,x
        asl     a
        rep     #$20
        .a16
        clc
        adc     #$F4E8
        sep     #$20
        .a8
        bra     @Skip4
@Skip3:  lda     a:ACTOR_XFRAC,x
        asl     a
        rep     #$20
        .a16
        clc
        adc     #$F524
        sep     #$20
@Skip4:  .a8
        tax
        lda     #$01
        ldy     #$0003
        jsl     QueuePaletteRow
        plx
        rep     #$20
        .a16
        lda     #$0080
        sec
        sbc     z:UIDP(wPointX)
        sec
        sbc     #$004E
        sta     z:UIDP(wBG2HOfsShadow)
        lda     #$0080
        clc
        adc     z:UIDP(wPointY)
        sec
        sbc     #$00A7
        sta     z:UIDP(wBG2VOfsShadow)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; kind $73: mode $42: cycling "The End" OAM text
ActorProc_73_TheEndText:
        phx
        lda     #$00
        xba
        lda     z:UIDP(wFrameCounter)
        lsr     a
        lsr     a
        lsr     a
        and     #$0E
        tay
        ldx     ActorProc_73_TheEndText_TextTable,y
        lda     #$01
        ldy     #$0005
        jsl     QueuePaletteRow
        plx
        rts

; ----------------------------------------------------------------------------
ActorProc_73_TheEndText_TextTable:  .byte   $60
        .byte   $F5
        .byte   $80
        .byte   $F5
        .byte   $A0
        .byte   $F5
        .byte   $C0
        .byte   $F5
        .byte   $C0
        .byte   $F5
        .byte   $A0
        .byte   $F5
        .byte   $80
        .byte   $F5
        .byte   $60
        .byte   $F5
; kind $65: OAM text
ActorProc_65_OamText:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)

@StateTable:  .addr   ActorProc_65_OamText_State0
        .addr   ActorProc_65_OamText_State1
ActorProc_65_OamText_State0:  tyx
        rep     #$20
        .a16
        stz     a:ACTOR_XFRAC,x
        sep     #$20
        .a8
        lda     #$40
        sta     a:ACTOR_FRAMES,x
        inc     a:ACTOR_STATE,x
        rts

ActorProc_65_OamText_State1:  tyx
        phx
        lda     #$00
        xba
        lda     a:ACTOR_XFRAC,x
        and     #$07
        inc     a
        tay
        lda     a:ACTOR_FRAMES,x
        rep     #$20
        .a16
        clc
        adc     #$F5E0
        tax
        sep     #$20
        .a8
        lda     #$01
        jsl     QueuePaletteRow
        plx
        dec     a:ACTOR_FRAMES,x
        dec     a:ACTOR_FRAMES,x
        bpl     @Skip2
        lda     #$40
        sta     a:ACTOR_FRAMES,x
        inc     a:ACTOR_XFRAC,x
@Skip2:  rts

; kind $2C: both panels: crosshair marker dragged inside the triangle (c3_castep, c3_behp)
ActorProc_2C_PanelSlider:
        lda     z:UIDP(wPointX)
        clc
        adc     #$4E
        sta     a:ACTOR_X,x
        stz     a:ACTOR_X+1,x
        lda     #$A7
        sec
        sbc     z:UIDP(wPointY)
        sta     a:ACTOR_Y,x
        stz     a:ACTOR_Y+1,x
        jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $21: caste panel: soldier ants, bottom right
ActorProc_21_CastePanelSoldiers:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_21_CastePanelAntA_State0
        .addr   ActorProc_21_CastePanelAntA_State1
; ----------------------------------------------------------------------------
ActorProc_21_CastePanelAntA_State0:  tyx
        lda     #$04
        jsr     Random
        sta     a:ACTOR_YFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_21_CastePanelAntA_State1:  tyx
        lda     z:UIDP(wRatioA)
        cmp     #$05
        bcs     @Skip
        rep     #$20
        .a16
        lda     #$0008
        sta     a:ACTOR_FRAMES,x
        sep     #$20
        .a8
        lda     #$08
        sta     a:ACTOR_DIR,x
        ldy     #$F644
        lda     #$02
        bra     @Skip2
@Skip:  jsr     ActorProc_26_BehaviorPanelBars_PercentToLength
        rep     #$20
        .a16
        lda     #$0180
        sta     a:ACTOR_FRAMES,x
        sep     #$20
        .a8
        ldy     #$F640
        lda     #$04
@Skip2:  jsr     ActorProc_26_BehaviorPanelBars_DrawPair
        rts

; ----------------------------------------------------------------------------
; kind $22: caste panel: worker ants, bottom left (c3_castep)
ActorProc_22_CastePanelWorkers:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_22_CastePanelAntB_State0
        .addr   ActorProc_22_CastePanelAntB_State1
; ----------------------------------------------------------------------------
ActorProc_22_CastePanelAntB_State0:  tyx
        lda     #$04
        jsr     Random
        sta     a:ACTOR_YFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_22_CastePanelAntB_State1:  tyx
        lda     z:UIDP(wRatioB)
        cmp     #$05
        bcs     @Skip
        rep     #$20
        .a16
        lda     #$0008
        sta     a:ACTOR_FRAMES,x
        sep     #$20
        .a8
        lda     #$08
        sta     a:ACTOR_DIR,x
        ldy     #$F64A
        lda     #$02
        bra     @Skip2
@Skip:  jsr     ActorProc_26_BehaviorPanelBars_PercentToLength
        rep     #$20
        .a16
        lda     #$0048
        sta     a:ACTOR_FRAMES,x
        sep     #$20
        .a8
        ldy     #$F646
        lda     #$04
@Skip2:  jsr     ActorProc_26_BehaviorPanelBars_DrawPair
        rts

; ----------------------------------------------------------------------------
; kind $23: caste panel: breeder eggs-on-legs, top (c3_castep)
ActorProc_23_CastePanelBreeders:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_23_CastePanelAntC_State0
        .addr   ActorProc_23_CastePanelAntC_State1
; ----------------------------------------------------------------------------
ActorProc_23_CastePanelAntC_State0:  tyx
        lda     #$04
        jsr     Random
        sta     a:ACTOR_YFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_23_CastePanelAntC_State1:  tyx
        lda     z:UIDP(wRatioC)
        cmp     #$05
        bcs     @Skip
        rep     #$20
        .a16
        lda     #$0008
        sta     a:ACTOR_FRAMES,x
        sep     #$20
        .a8
        lda     #$08
        sta     a:ACTOR_DIR,x
        ldy     #$F650
        lda     #$02
        bra     @Skip2
@Skip:  jsr     ActorProc_26_BehaviorPanelBars_PercentToLength
        rep     #$20
        .a16
        lda     #$00C8
        sta     a:ACTOR_FRAMES,x
        sep     #$20
        .a8
        ldy     #$F64C
        lda     #$04
@Skip2:  jsr     ActorProc_26_BehaviorPanelBars_DrawPair
        rts

; ----------------------------------------------------------------------------
; kind $24: behavior panel: forage ants x2, top
ActorProc_24_BehaviorPanelForagers:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_24_BehaviorPanelAntA_State0
        .addr   ActorProc_24_BehaviorPanelAntA_State1
; ----------------------------------------------------------------------------
ActorProc_24_BehaviorPanelAntA_State0:  tyx
        lda     #$03
        jsr     Random
        sta     a:ACTOR_YFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_24_BehaviorPanelAntA_State1:  tyx
        lda     z:UIDP(wRatioC)
        cmp     #$05
        bcs     @Skip
        lda     #$08
        sta     a:ACTOR_DIR,x
        ldy     #$F65A
        lda     #$03
        bra     @Skip2
@Skip:  lda     #$64
        sec
        sbc     z:UIDP(wRatioC)
        lsr     a
        lsr     a
        inc     a
        sta     a:ACTOR_DIR,x
        ldy     #$F652
        lda     #$07
@Skip2:  jsr     ActorProc_26_BehaviorPanelBars_DrawBar
        rts

; ----------------------------------------------------------------------------
; kind $25: behavior panel: dig ants x2, bottom left (c3_behp)
ActorProc_25_BehaviorPanelDiggers:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_25_BehaviorPanelAntB_State0
        .addr   ActorProc_25_BehaviorPanelAntB_State1
; ----------------------------------------------------------------------------
ActorProc_25_BehaviorPanelAntB_State0:  tyx
        lda     #$03
        jsr     Random
        sta     a:ACTOR_YFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_25_BehaviorPanelAntB_State1:  tyx
        lda     z:UIDP(wRatioB)
        cmp     #$05
        bcs     @Skip
        lda     #$08
        sta     a:ACTOR_DIR,x
        ldy     #$F665
        lda     #$03
        bra     @Skip2
@Skip:  lda     z:UIDP(wRatioB)
        jsr     ActorProc_26_BehaviorPanelBars_PercentToLength
        ldy     #$F65D
        lda     #$08
@Skip2:  jsr     ActorProc_26_BehaviorPanelBars_DrawBar
        rts

; ----------------------------------------------------------------------------
; kind $26: behavior panel: nurse ant with egg, bottom right (c3_behp)
ActorProc_26_BehaviorPanelNurse:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_26_BehaviorPanelBars_State0
        .addr   ActorProc_26_BehaviorPanelBars_State1
; ----------------------------------------------------------------------------
ActorProc_26_BehaviorPanelBars_State0:  tyx
        lda     #$03
        jsr     Random
        sta     a:ACTOR_YFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_26_BehaviorPanelBars_State1:  tyx
        lda     z:UIDP(wRatioA)
        cmp     #$05
        bcs     @Skip
        lda     #$08
        sta     a:ACTOR_DIR,x
        ldy     #$F670
        lda     #$03
        jsr     ActorProc_26_BehaviorPanelBars_DrawBar
        lda     #$1F
        sta     z:UIDP(wSpriteAttr)
        lda     #$FF
        xba
        lda     #$D0
        ldy     #$0000
        jsr     SetSpriteAtActorOffset
        ldy     #$016C
        sty     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0010
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        ldy     #$016E
        sty     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        bra     @Return
@Skip:  lda     z:UIDP(wRatioA)
        jsr     ActorProc_26_BehaviorPanelBars_PercentToLength
        ldy     #$F668
        lda     #$08
        jsr     ActorProc_26_BehaviorPanelBars_DrawBar
        lda     #$FF
        xba
        lda     #$D0
        ldy     #$FFF0
        jsr     SetSpriteAtActorOffset
        ldy     #$010C
        sty     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_26_BehaviorPanelBars_PercentToLength:  xba
        lda     #$00
        xba
        sec
        sbc     #$64
        eor     #$FF
        inc     a
        lsr     a
        lsr     a
        tay
        lda     ActorProc_26_BehaviorPanelBars_FrameTable,y
        sta     a:ACTOR_DIR,x
        rts

; ----------------------------------------------------------------------------
ActorProc_26_BehaviorPanelBars_FrameTable:  .byte   $01
        .byte   $01
        .byte   $01
        .byte   $01
        .byte   $01
        .byte   $02
        .byte   $02
        .byte   $03
        .byte   $03
        .byte   $04
        .byte   $05
        .byte   $06
        .byte   $07
        .byte   $08
        .byte   $09
        .byte   $0A
        .byte   $0B
        .byte   $0C
        .byte   $0D
        .byte   $0F
        .byte   $11
        .byte   $13
        .byte   $15
        .byte   $18
        .byte   $1B
        .byte   $1E
ActorProc_26_BehaviorPanelBars_DrawPair:  jsr     ActorProc_26_BehaviorPanelBars_DrawBar
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$0004
        sta     z:UIDP(wSpriteTile)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
ActorProc_26_BehaviorPanelBars_DrawBar:  sta     z:UIDP(wScratch69)
        sty     z:UIDP(wActorVector)
        rep     #$20
        .a16
        tya
        cmp     a:ACTOR_VX,x
        beq     @Skip
        sta     a:ACTOR_VX,x
        sep     #$20
        .a8
        stz     a:ACTOR_TIMER,x
@Skip:  .a16
        sep     #$20
        .a8
        lda     #$01
        sta     z:UIDP(wActorVector+2)
        dec     a:ACTOR_TIMER,x
        bpl     @Skip3
        lda     a:ACTOR_DIR,x
        sta     a:ACTOR_TIMER,x
        lda     #$00
        xba
        lda     a:ACTOR_YFRAC,x
        inc     a
        cmp     z:UIDP(wScratch69)
        bcc     @Skip2
        lda     #$00
@Skip2:  sta     a:ACTOR_YFRAC,x
        tay
        lda     [wActorVector-$7E0100],y
        sta     a:ACTOR_FRAME,x
@Skip3:  jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $2D: menu screens: turns A presses inside a hotspot table (ptr at ACTOR_XFRAC) into commands
ActorProc_2D_MenuHotspots:
        lda     z:UIDP(wMenuSelection)
        bmi     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     a:ABS16(wMouseConnected)
        bne     @Skip3
        lda     z:UIDP(wJoyPressed)
        ora     z:UIDP(wJoyPressed+1)
        and     #$80
        bne     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  bra     @Skip4
@Skip3:  lda     a:ABS16(wMouseButtonsPressed)
        and     #$03
        bne     @Skip4
        rts

; ----------------------------------------------------------------------------
@Skip4:  rep     #$20
        .a16
        lda     a:ACTOR_XFRAC,x
        sta     z:UIDP(wScratch69)
        sep     #$20
        .a8
        lda     a:ACTOR_DIR,x
        sta     z:UIDP(wScratch6B)
        stz     a:ACTOR_BANK,x
        ldy     #$0000
@Loop:  lda     [wScratch69-$7E0100],y
        iny
        cmp     [wScratch69-$7E0100],y
        bne     @Skip5
        rts

; ----------------------------------------------------------------------------
@Skip5:  dey
        lda     z:UIDP(wCursorX)
        cmp     [wScratch69-$7E0100],y
        iny
        bcc     @Skip10
        cmp     [wScratch69-$7E0100],y
        iny
        bcs     @Skip11
        lda     z:UIDP(wCursorY)
        cmp     [wScratch69-$7E0100],y
        iny
        bcc     @Skip12
        cmp     [wScratch69-$7E0100],y
        iny
        bcs     @Skip13
        lda     a:ABS16(wMouseConnected)
        bne     @Skip8
        lda     z:UIDP(wJoyPressed)
        and     #$80
        beq     @Skip6
        lda     a:ACTOR_BANK,x
        sta     z:UIDP(wMenuSelection)
        bra     @Skip7
@Skip6:  lda     a:ACTOR_BANK,x
        sta     z:UIDP(wMenuSelection+1)
@Skip7:  bra     @Return
@Skip8:  lda     a:ABS16(wMouseButtonsPressed)
        and     #$01
        beq     @Skip9
        lda     a:ACTOR_BANK,x
        sta     z:UIDP(wMenuSelection)
        bra     @Return
@Skip9:  lda     a:ACTOR_BANK,x
        sta     z:UIDP(wMenuSelection+1)
@Return:  rts

; ----------------------------------------------------------------------------
@Skip10:  iny
@Skip11:  iny
@Skip12:  iny
@Skip13:  inc     a:ACTOR_BANK,x
        bra     @Loop
; kind $2E: house screen: lawn mower
ActorProc_2E_MowerScene:
        lda     a:ABS16(wGameMode)
        cmp     #$00
        bne     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     a:ABS16(wHouseViewMode)
        cmp     #$02
        bne     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  rep     #$20
        .a16
        lda     a:ABS16(wMowerFrame)
        sta     a:ACTOR_FRAMES,x
        lda     a:ABS16(wMowerPixelX)
        sta     a:ACTOR_X,x
        lda     a:ABS16(wMowerPixelY)
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        lda     a:ABS16(wMower44)
        ora     #$84
        sta     a:ACTOR_BANK,x
        lda     a:ABS16(wMower44)
        ora     #$83
        sta     z:UIDP(wSpriteAttr)
        lda     a:ABS16(wMowerFrame+1)
        beq     @Skip7
        lda     a:ABS16(wMowerFrame)
        and     #$0F
        cmp     #$06
        bne     @Skip5
        lda     z:UIDP(wSpriteAttr)
        and     #$20
        bne     @Skip3
        rep     #$20
        .a16
        lda     #$FFEB
        sep     #$20
        .a8
        bra     @Skip4
@Skip3:  rep     #$20
        .a16
        lda     #$0005
        sep     #$20
@Skip4:  .a8
        ldy     #$0008
        jsr     SetSpriteAtActorOffset
        ldy     #$012E
        sty     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        bra     @Skip8
@Skip5:  cmp     #$08
        bne     @Skip6
        lda     #$FF
        xba
        lda     #$F0
        ldy     #$0001
        jsr     SetSpriteAtActorOffset
        ldy     #$014E
        sty     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0010
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        ldy     #$016E
        sty     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        bra     @Skip8
@Skip6:  cmp     #$0A
        bne     @Skip7
        lda     #$00
        xba
        lda     #$02
        ldy     #$0008
        jsr     SetSpriteAtActorOffset
        ldy     #$01AE
        sty     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        bra     @Skip8
@Skip7:  lda     #$BB
        sta     z:UIDP(wSpriteAttr)
        ldy     #$0040
        sty     z:UIDP(wSpriteX)
        ldy     #$00A0
        sty     z:UIDP(wSpriteY)
        ldy     #$014E
        sty     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0010
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        ldy     #$016E
        sty     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
@Skip8:  jsr     DrawActor
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0010
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$20
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; kind $2F: house screen: human
ActorProc_2F_HumanScene:
        lda     a:ABS16(wGameMode)
        cmp     #$00
        bne     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     a:ABS16(wHouseViewMode)
        cmp     #$02
        bne     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  rep     #$20
        .a16
        lda     a:ABS16(wHumanFrame)
        sta     a:ACTOR_FRAMES,x
        lda     a:ABS16(wHumanPixelX)
        sta     a:ACTOR_X,x
        lda     a:ABS16(wHumanPixelY)
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        lda     a:ABS16(wHuman34)
        ora     #$9C
        sta     a:ACTOR_BANK,x
        lda     a:ABS16(wMowerPixelY)
        clc
        adc     #$12
        cmp     a:ABS16(wHumanPixelY)
        bcc     @Skip3
        ldy     z:UIDP(wOamCursor)
        phy
        ldy     z:UIDP(wOamShadowCursor)
        sty     z:UIDP(wOamCursor)
        jsr     DrawActorShadowed
        ldy     z:UIDP(wOamCursor)
        sty     z:UIDP(wOamShadowCursor)
        ply
        sty     z:UIDP(wOamCursor)
        bra     @Return
@Skip3:  jsr     DrawActorShadowed
@Return:  rts

; ----------------------------------------------------------------------------
; kind $30: house screen: current section marker (wCurSectionX/Y)
ActorProc_30_HouseSectionCursor:
        lda     z:UIDP(wFrameCounter)
        and     #$04
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$00
        xba
        lda     f:wCurSectionY
        asl     a
        clc
        adc     f:wCurSectionY
        asl     a
        asl     a
        sta     z:UIDP(wScratch69)
        lda     f:wCurSectionX
        asl     a
        clc
        adc     f:wCurSectionX
        asl     a
        asl     a
        asl     a
        sec
        sbc     z:UIDP(wScratch69)
        clc
        adc     #$48
        sta     z:UIDP(wSpriteX)
        stz     z:UIDP(wSpriteX+1)
        lda     #$6A
        clc
        adc     z:UIDP(wScratch69)
        sta     z:UIDP(wSpriteY)
        stz     z:UIDP(wSpriteY+1)
        ldy     #$0026
        sty     z:UIDP(wSpriteTile)
        lda     #$88
        sta     z:UIDP(wSpriteAttr)
        jsr     DrawActorSprite
        lda     #$28
        sta     z:UIDP(wSpriteTile)
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$000C
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        lda     #$26
        sta     z:UIDP(wSpriteTile)
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0008
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0004
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     #$E8
        sta     z:UIDP(wSpriteAttr)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; kind $31: house screen: icon x3
ActorProc_31_HouseIcon:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_31_HouseIcon_State0
        .addr   ActorProc_31_HouseIcon_State1
; ----------------------------------------------------------------------------
ActorProc_31_HouseIcon_State0:  tyx
        lda     #$98
        sta     a:ACTOR_BANK,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_31_HouseIcon_State1:  tyx
        lda     #$03
        sta     z:UIDP(wSpriteShadowOffset)
        jsr     DrawActor
        stz     z:UIDP(wSpriteShadowOffset)
        rts

; ----------------------------------------------------------------------------
; kind $32: play screens: view icon x6 (column/row)
ActorProc_32_ViewIcon:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_32_ViewIcon_State0
        .addr   ActorProc_32_ViewIcon_State1
; ----------------------------------------------------------------------------
ActorProc_32_ViewIcon_State0:  tyx
        lda     #$18
        sta     a:ACTOR_BANK,x
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        sta     a:ACTOR_VX,x
        lda     a:ACTOR_Y,x
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_32_ViewIcon_State1:  tyx
        rep     #$20
        .a16
        lda     a:ACTOR_VX,x
        clc
        adc     z:UIDP(wSpriteScrollX)
        sta     a:ACTOR_X,x
        lda     a:ACTOR_VY,x
        clc
        adc     z:UIDP(wSpriteScrollY)
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $33: close-up: rain drop splash, spawned by $34
ActorProc_33_RainSplash:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_33_RainSplash_State0
        .addr   ActorProc_33_RainSplash_State1
; ----------------------------------------------------------------------------
ActorProc_33_RainSplash_State0:  tyx
        lda     #$02
        sta     a:ACTOR_TIMER,x
        lda     f:APUIO3
        bne     @Skip
        lda     #$24
        jsl     PlaySfx3
@Skip:  inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_33_RainSplash_State1:  tyx
        jsr     DrawActor
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  inc     a:ACTOR_FRAME,x
        inc     a:ACTOR_FRAME,x
        lda     a:ACTOR_FRAME,x
        cmp     #$08
        bne     @Skip2
        stz     a:ACTOR_KIND,x
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     #$02
        sta     a:ACTOR_TIMER,x
@Return:  rts

; ----------------------------------------------------------------------------
; kind $34: close-up: spawns $33 from the rain-drop queue $0BE0 (written by sim Rain_Tick)
ActorProc_34_RainSplashQueue:
        ldy     a:ABS16(wRainQueueTail)
        cpy     a:ABS16(wRainQueueHead)
        bne     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  phx
        lda     #$00
        xba
        lda     a:ABS16(wRainQueue),y
        iny
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0008
        tax
        sep     #$20
        .a8
        lda     #$00
        xba
        lda     a:ABS16(wRainQueue),y
        iny
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0008
        pha
        tya
        and     #$001F
        sta     a:ABS16(wRainQueueTail)
        ply
        sep     #$20
        .a8
        lda     #ACTOR_KIND_RAIN_SPLASH
        jsl     SpawnActor
        plx
        rts

; ----------------------------------------------------------------------------
; kind $44: close-up/nest: short 2-frame puff on a changed cell, spawned by $45
ActorProc_44_CellPuff:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_44_CellPuff_State0
        .addr   ActorProc_44_CellPuff_State1
; ----------------------------------------------------------------------------
ActorProc_44_CellPuff_State0:  tyx
        lda     #$10
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_44_CellPuff_State1:  tyx
        jsr     DrawActor
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$10
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_FRAME,x
        inc     a:ACTOR_FRAME,x
        lda     a:ACTOR_FRAME,x
        cmp     #$04
        bcc     @Return
        stz     a:ACTOR_KIND,x
@Return:  rts

; ----------------------------------------------------------------------------
; kind $45: close-up/nest: pops the x,y ring at $0BC0 (16 pairs, head $029F, tail $02A1; written by
; QueueTileRedraw for on-screen cell changes) and spawns a $44 puff there
ActorProc_45_CellPuffQueue:
        ldy     a:ABS16(wPuffQueueTail)
        cpy     a:ABS16(wPuffQueueHead)
        bne     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  phx
        lda     #$00
        xba
        lda     a:ABS16(wPuffQueue),y
        iny
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0008
        tax
        sep     #$20
        .a8
        lda     a:ABS16(wPuffQueue),y
        iny
        pha
        tya
        and     #$1F
        sta     a:ABS16(wPuffQueueTail)
        lda     #$00
        xba
        pla
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0008
        tay
        sep     #$20
        .a8
        lda     #ACTOR_KIND_CELL_PUFF
        jsl     SpawnActor
        plx
        rts

; ----------------------------------------------------------------------------
; kind $67: close-up: breeder flying off on its mating flight
ActorProc_67_FlyAwayBreeder:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_67_FlyAwayBreeder_State0
        .addr   ActorProc_67_FlyAwayBreeder_State1
; ----------------------------------------------------------------------------
ActorProc_67_FlyAwayBreeder_State0:  tyx
        lda     #$3C
        sta     a:ACTOR_TIMER,x
        lda     a:ACTOR_BANK,x
        bmi     @Skip
        lda     #$18
        bra     @Skip2
@Skip:  lda     #$1D
@Skip2:  sta     a:ACTOR_BANK,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_67_FlyAwayBreeder_State1:  tyx
        lda     z:UIDP(wFrameCounter)
        and     #$07
        sec
        sbc     #$04
        bmi     @Skip
        xba
        lda     #$00
        bra     @Skip2
@Skip:  xba
        lda     #$FF
@Skip2:  xba
        rep     #$20
        .a16
        clc
        adc     a:ACTOR_X,x
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        lda     z:UIDP(wFrameCounter)
        lsr     a
        and     #$07
        sec
        sbc     #$04
        bmi     @Skip3
        xba
        lda     #$00
        bra     @Skip4
@Skip3:  xba
        lda     #$FF
@Skip4:  xba
        rep     #$20
        .a16
        clc
        adc     a:ACTOR_Y,x
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        lda     a:ACTOR_HEIGHT,x
        sta     z:UIDP(wSpriteShadowOffset)
        jsr     DrawActor
        stz     z:UIDP(wSpriteShadowOffset)
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        inc     a:ACTOR_HEIGHT,x
        dec     a:ACTOR_TIMER,x
        bne     @Return
        stz     a:ACTOR_KIND,x
        rts

; ----------------------------------------------------------------------------
@Return:  rts

; ----------------------------------------------------------------------------
; kind $66: close-up: spawns $67 from the fly-away queue $0BA0 (FlyAwaySprite)
ActorProc_66_FlyAwayQueue:
        ldy     a:ABS16(wFlyAwayQueueTail)
        cpy     a:ABS16(wFlyAwayQueueHead)
        bne     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  phx
        lda     a:ABS16(wFlyAwayQueue),y
        iny
        pha
        lda     #$00
        xba
        lda     a:ABS16(wFlyAwayQueue),y
        iny
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0008
        pha
        sep     #$20
        .a8
        lda     #$00
        xba
        lda     a:ABS16(wFlyAwayQueue),y
        iny
        iny
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0008
        pha
        tya
        and     #$001F
        sta     a:ABS16(wFlyAwayQueueTail)
        sep     #$20
        .a8
        ply
        plx
        lda     #ACTOR_KIND_FLY_AWAY_BREEDER
        jsl     SpawnActor
        pla
        sta     a:ACTOR_BANK,x
        plx
        rts

; ----------------------------------------------------------------------------
; kind $35: close-up: antlion (wAntlion*)
ActorProc_35_Antlion:
        phx
        lda     #$15
        sta     z:UIDP(wSpriteAttr)
        stz     z:UIDP(wSpriteTileHigh)
        rep     #$20
        .a16
        lda     f:wAntlionCount
        asl     a
        tax
        jmp     @Skip2

; ----------------------------------------------------------------------------
@Loop:  lda     f:wAntlionX,x
        asl     a
        asl     a
        asl     a
        asl     a
        sta     z:UIDP(wSpriteX)
        lda     f:wAntlionY,x
        asl     a
        asl     a
        asl     a
        asl     a
        sta     z:UIDP(wSpriteY)
        lda     f:wAntlionSize,x
        tay
        sep     #$20
        .a8
        lda     ActorProc_35_Antlion_FrameTable,y
        cmp     #$42
        beq     @Skip
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
@Skip:  lda     #$42
        sta     z:UIDP(wSpriteTile)
        lda     #$95
        sta     z:UIDP(wSpriteAttr)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0010
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        sec
        sbc     #$0010
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     #$20
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        lda     #$15
        sta     z:UIDP(wSpriteAttr)
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     #$24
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
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     #$60
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
@Skip2:  .a16
        dex
        dex
        bmi     @Skip3
        jmp     @Loop

; ----------------------------------------------------------------------------
@Skip3:  sep     #$20
        .a8
        plx
        rts

; ----------------------------------------------------------------------------
ActorProc_35_Antlion_FrameTable:  .byte   $42
        .byte   $48
        .byte   $4A
        .byte   $48
        .byte   $4A
        .byte   $4C
        .byte   $4E
        .byte   $48
; kind $36: event popup icon (ShowEventPopup)
ActorProc_36_EventPopup:
        lda     a:ABS16(wEventPopupIndex)
        bpl     @Skip
        stz     a:ACTOR_KIND,x
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$99
        sta     a:ACTOR_BANK,x
        rep     #$20
        .a16
        lda     #$0080
        sta     a:ACTOR_FRAMES,x
        lda     z:UIDP(wSpriteScrollX)
        clc
        adc     #$0050
        sta     a:ACTOR_X,x
        lda     z:UIDP(wSpriteScrollY)
        clc
        adc     #$005F
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        lda     #$FF
        xba
        lda     #$E0
        ldy     #$FFE0
        jsr     SetSpriteAtActorOffset
        jsr     SetSpriteTileFromActor
        ldy     #$0000
        jsr     PutOamSpriteKeepX
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$0004
        sta     z:UIDP(wSpriteTile)
        sep     #$20
        .a8
        ldy     #$0004
        jsr     PutOamSpriteKeepX
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$0004
        sta     z:UIDP(wSpriteTile)
        sep     #$20
        .a8
        ldy     #$0008
        jsr     PutOamSpriteKeepX
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$0004
        sta     z:UIDP(wSpriteTile)
        sep     #$20
        .a8
        ldy     #$000C
        jsr     PutOamSpriteKeepX
        rts

; ----------------------------------------------------------------------------
; kind $37: surface map 0 (scenario 6): palette cycle, draws nothing: every 8 frames uploads the next 16-colour row ($01:F673 + $20*n, colours 6-8 rotate) to palette row 5
ActorProc_37_Map0PaletteCycle:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_37_Map0PaletteCycle_State0
        .addr   ActorProc_37_Map0PaletteCycle_State1
; ----------------------------------------------------------------------------
ActorProc_37_Map0PaletteCycle_State0:  tyx
        lda     #$08
        sta     a:ACTOR_TIMER,x
        stz     a:ACTOR_XFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_37_Map0PaletteCycle_State1:  tyx
        dec     a:ACTOR_TIMER,x
        bne     @Return
        lda     #$08
        sta     a:ACTOR_TIMER,x
        lda     #$00
        xba
        lda     a:ACTOR_FRAMES,x
        clc
        adc     #$20
        sta     a:ACTOR_FRAMES,x
        phx
        rep     #$20
        .a16
        clc
        adc     #$F673
        tax
        sep     #$20
        .a8
        lda     #$01
        ldy     #$0005
        jsl     QueuePaletteRow
        plx
@Return:  rts

; ----------------------------------------------------------------------------
; kind $38: house screen: rain drop, spawned by $39
ActorProc_38_HouseRainDrop:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_38_HouseRainDrop_State0
        .addr   ActorProc_38_HouseRainDrop_State1
; ----------------------------------------------------------------------------
ActorProc_38_HouseRainDrop_State0:  tyx
        phx
        lda     #$07
        jsr     Random
        sta     z:UIDP(wScratch69)
        lda     #$07
        jsr     Random
        sta     z:UIDP(wScratch6A)
        jsr     PostYellowMenuCommand_CellOffset
        rep     #$20
        .a16
        txa
        clc
        adc     #$0030
        plx
        sta     a:ACTOR_X,x
        tya
        sec
        sbc     #$0060
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        lda     #$18
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_38_HouseRainDrop_State1:  tyx
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Skip
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        sec
        sbc     #$0002
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     a:ACTOR_Y,x
        clc
        adc     #$0004
        sta     a:ACTOR_Y,x
        sep     #$20
@Skip:  .a8
        jsr     DrawActor
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  stz     a:ACTOR_KIND,x
@Return:  rts

; ----------------------------------------------------------------------------
; kind $39: house screen: spawns $38 while wRainActive
ActorProc_39_HouseRainSpawner:
        lda     f:wRainActive
        bne     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     z:UIDP(wFrameCounter)
        and     #$07
        bne     @Return
        phx
        lda     #ACTOR_KIND_HOUSE_RAIN_DROP
        jsl     SpawnActor
        plx
@Return:  rts

; ----------------------------------------------------------------------------
; kind $46: surface overview: rain drop, spawned by $47
ActorProc_46_OverviewRainDrop:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_46_OverviewRainDrop_State0
        .addr   ActorProc_46_OverviewRainDrop_State1
; ----------------------------------------------------------------------------
ActorProc_46_OverviewRainDrop_State0:  tyx
        lda     #$40
        jsr     Random
        asl     a
        clc
        adc     #$28
        sta     a:ACTOR_Y,x
        stz     a:ACTOR_Y+1,x
        lda     #$80
        jsr     Random
        asl     a
        clc
        adc     #$08
        sta     a:ACTOR_X,x
        stz     a:ACTOR_X+1,x
        lda     #$04
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_46_OverviewRainDrop_State1:  tyx
        jsr     DrawActor
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  stz     a:ACTOR_KIND,x
@Return:  rts

; ----------------------------------------------------------------------------
; kind $47: surface overview: spawns $46 while wRainActive
ActorProc_47_OverviewRainSpawner:
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     f:wRainActive
        bne     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  phx
        lda     #ACTOR_KIND_OVERVIEW_RAIN_DROP
        jsl     SpawnActor
        plx
        rts

; ----------------------------------------------------------------------------
; kind $3A: black cat walking on the fence (seen, p1)
ActorProc_3A_HouseCat:
        lda     a:ABS16(wHouseViewMode)
        cmp     #$02
        bne     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_3A_HouseCat_State0
        .addr   ActorProc_3A_HouseCat_State1
        .addr   ActorProc_3A_HouseCat_State2
        .addr   ActorProc_3A_HouseCat_State3
        .addr   ActorProc_3A_HouseCat_State4
        .addr   ActorProc_3A_HouseCat_State5
        .addr   ActorProc_3A_HouseCat_State6
        .addr   ActorProc_3A_HouseCat_State7
; ----------------------------------------------------------------------------
ActorProc_3A_HouseCat_State0:  tyx
        lda     #$C0
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_3A_HouseCat_State1:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  rep     #$20
        .a16
        lda     #$00A4
        sta     a:ACTOR_X,x
        lda     #$0050
        sta     a:ACTOR_Y,x
        lda     #$0001
        sta     a:ACTOR_VX,x
        sep     #$20
        .a8
        lda     #$94
        sta     a:ACTOR_BANK,x
        rep     #$20
        .a16
        lda     #$000A
        sta     a:ACTOR_FRAMES,x
        sep     #$20
        .a8
        jsr     ActorProc_3A_HouseCat_RandomTimer
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_3A_HouseCat_RandomTimer:  lda     #$40
        jsr     Random
        clc
        adc     #$40
        sta     a:ACTOR_TIMER,x
        rts

; ----------------------------------------------------------------------------
ActorProc_3A_HouseCat_State2:  tyx
        lda     #$00
        xba
        lda     z:UIDP(wFrameCounter)
        lsr     a
        lsr     a
        lsr     a
        and     #$03
        tay
        lda     ActorProc_3A_HouseCat_WalkFramesA,y
        sta     a:ACTOR_FRAMES,x
        lda     z:UIDP(wFrameCounter)
        and     #$01
        bne     @Skip
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        clc
        adc     a:ACTOR_VX,x
        sta     a:ACTOR_X,x
        sep     #$20
@Skip:  .a8
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        sec
        sbc     #$00A4
        cmp     #$0054
        bcc     @Skip2
        lda     a:ACTOR_VX,x
        eor     #$FFFF
        inc     a
        sta     a:ACTOR_VX,x
        clc
        adc     a:ACTOR_X,x
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        lda     a:ACTOR_BANK,x
        eor     #$20
        sta     a:ACTOR_BANK,x
        lda     #$46
        jsl     PlaySfx3
@Skip2:  .a16
        sep     #$20
        .a8
        jsr     DrawActor
        jsr     IsActorClicked
        bcc     @Skip3
        lda     #$06
        sta     a:ACTOR_STATE,x
        lda     #$40
        sta     a:ACTOR_TIMER,x
        rts

; ----------------------------------------------------------------------------
@Skip3:  dec     a:ACTOR_TIMER,x
        beq     @Skip4
        rts

; ----------------------------------------------------------------------------
@Skip4:  rep     #$20
        .a16
        lda     #$01C0
        sta     a:ACTOR_FRAMES,x
        sep     #$20
        .a8
        lda     #$08
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_3A_HouseCat_WalkFramesA:  .byte   $0A
        .byte   $0C
        .byte   $0E
        .byte   $0C
ActorProc_3A_HouseCat_State3:  tyx
        jsr     DrawActor
        jsr     IsActorClicked
        bcc     @Skip
        lda     #$06
        sta     a:ACTOR_STATE,x
        lda     #$40
        sta     a:ACTOR_TIMER,x
        rts

; ----------------------------------------------------------------------------
@Skip:  dec     a:ACTOR_TIMER,x
        beq     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     #$08
        sta     a:ACTOR_TIMER,x
        lda     a:ACTOR_FRAMES,x
        clc
        adc     #$02
        sta     a:ACTOR_FRAMES,x
        cmp     #$C6
        bne     @Return
        lda     #$80
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_3A_HouseCat_State4:  tyx
        lda     #$00
        xba
        lda     z:UIDP(wFrameCounter)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        and     #$03
        tay
        lda     ActorProc_3A_HouseCat_WalkFramesB,y
        sta     a:ACTOR_FRAMES,x
        jsr     DrawActor
        jsr     IsActorClicked
        bcc     @Skip
        lda     #$06
        sta     a:ACTOR_STATE,x
        lda     #$40
        sta     a:ACTOR_TIMER,x
        rts

; ----------------------------------------------------------------------------
@Skip:  dec     a:ACTOR_TIMER,x
        beq     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     #$C6
        sta     a:ACTOR_FRAMES,x
        lda     #$08
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_3A_HouseCat_WalkFramesB:  .byte   $C6
        .byte   $C8
        .byte   $CA
        .byte   $C8
ActorProc_3A_HouseCat_State5:  tyx
        jsr     DrawActor
        jsr     IsActorClicked
        bcc     @Skip
        lda     #$06
        sta     a:ACTOR_STATE,x
        lda     #$40
        sta     a:ACTOR_TIMER,x
        rts

; ----------------------------------------------------------------------------
@Skip:  dec     a:ACTOR_TIMER,x
        beq     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     #$08
        sta     a:ACTOR_TIMER,x
        lda     a:ACTOR_FRAMES,x
        sec
        sbc     #$02
        sta     a:ACTOR_FRAMES,x
        cmp     #$C0
        bne     @Return
        jsr     ActorProc_3A_HouseCat_RandomTimer
        stz     a:ACTOR_FRAMES+1,x
        lda     #$02
        sta     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_3A_HouseCat_State6:  tyx
        lda     z:UIDP(wFrameCounter)
        lsr     a
        lsr     a
        and     #$06
        clc
        adc     #$E0
        sta     a:ACTOR_FRAMES,x
        lda     #$01
        sta     a:ACTOR_FRAMES+1,x
        jsr     DrawActor
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$48
        jsl     PlaySfx3
        lda     #$84
        sta     a:ACTOR_BANK,x
        rep     #$20
        .a16
        lda     #$FFFC
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        lda     #$23
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_3A_HouseCat_State7:  tyx
        lda     z:UIDP(wFrameCounter)
        and     #$03
        bne     @Skip
        rep     #$20
        .a16
        inc     a:ACTOR_VY,x
        sep     #$20
@Skip:  .a8
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        clc
        adc     a:ACTOR_VX,x
        sta     a:ACTOR_X,x
        lda     a:ACTOR_Y,x
        clc
        adc     a:ACTOR_VY,x
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        lda     z:UIDP(wFrameCounter)
        lsr     a
        lsr     a
        and     #$06
        clc
        adc     #$E8
        sta     a:ACTOR_FRAMES,x
        lda     #$01
        sta     a:ACTOR_FRAMES+1,x
        jsr     DrawActor
        dec     a:ACTOR_TIMER,x
        beq     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  stz     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; kind $3B: small black bird over the fence (seen, p1)
ActorProc_3B_HouseBird:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_3B_HouseBird_State0
        .addr   ActorProc_3B_HouseBird_State1
        .addr   ActorProc_3B_HouseBird_State2
        .addr   ActorProc_3B_HouseBird_State3
; ----------------------------------------------------------------------------
ActorProc_3B_HouseBird_State0:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$8C
        sta     a:ACTOR_BANK,x
        rep     #$20
        .a16
        lda     #$0000
        sta     a:ACTOR_X,x
        lda     #$0030
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        lda     #$80
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_3B_HouseBird_State1:  tyx
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        clc
        adc     #$0002
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        jsr     ActorProc_3B_HouseBird_BlinkFrame
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$40
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_3B_HouseBird_State2:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$80
        sta     a:ACTOR_TIMER,x
        rep     #$20
        .a16
        lda     #$0060
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        lda     #$BC
        sta     a:ACTOR_BANK,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_3B_HouseBird_State3:  tyx
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        sec
        sbc     #$0002
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        jsr     ActorProc_3B_HouseBird_BlinkFrame
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  stz     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_3B_HouseBird_BlinkFrame:  lda     #$00
        xba
        lda     z:UIDP(wFrameCounter)
        lsr     a
        lsr     a
        and     #$0F
        tay
        lda     ActorProc_3B_HouseBird_BlinkTable,y
        sta     a:ACTOR_FRAME,x
        jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
ActorProc_3B_HouseBird_BlinkTable:  .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $02
        .byte   $00
        .byte   $02
; kind $3C: never spawned: HDMA wave effect
ActorProc_3C_WaveHdma:
        lda     z:UIDP(wMainMode)
        cmp     #$1E
        beq     @Skip1
        rts

@Skip1:  lda     #$00
        sta     f:HDMAEN
        lda     #$C0
        sta     a:ABS16(wWipeHdmaTable)
        sta     a:ABS16(wWipeHdmaTable+3)
        sta     a:ABS16(wWipeHdmaTable+6)
        stz     a:ABS16(wWipeHdmaTable+9)
        lda     #$00
        xba
        lda     a:ABS16(wTswShadow)
        beq     @Skip2
        lda     z:UIDP(wFrameCounter)
        asl     a
        asl     a
        bra     @Skip3

@Skip2:  lda     #$00
@Skip3:  and     #$7E
        rep     #$20
        .a16
        clc
        adc     #$F773
        sta     a:ABS16(wWipeHdmaTable+1)
        clc
        adc     #$0080
        sta     a:ABS16(wWipeHdmaTable+4)
        clc
        adc     #$0080
        sta     a:ABS16(wWipeHdmaTable+7)
        sep     #$20
        .a8
        lda     #$42
        sta     f:DMAP1
        lda     #$0D
        sta     f:BBAD1
        rep     #$20
        .a16
        lda     #$0057
        sta     f:A1TL1
        sep     #$20
        .a8
        lda     #$01
        sta     f:A1B1
        sta     f:DASB1
        lda     #$02
        sta     f:HDMAEN
        rts

; kind $3D: surface map 4: walks across the screen stamping $3E footprints that kill ants (menu command $0D)
ActorProc_3D_Footsteps:
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_3D_Footsteps_State0
        .addr   ActorProc_3D_Footsteps_State1
        .addr   ActorProc_3D_Footsteps_State2
        .addr   ActorProc_3D_Footsteps_State3
        .addr   ActorProc_3D_Footsteps_State4
; ----------------------------------------------------------------------------
ActorProc_3D_Footsteps_State0:  tyx
        rep     #$20
        .a16
        lda     #$0000
        sta     a:ACTOR_X,x
        lda     #$0002
        sta     a:ACTOR_VX,x
        sep     #$20
        .a8
        stz     a:ACTOR_Y+1,x
        stz     a:ACTOR_VY+1,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_3D_Footsteps_State1:  tyx
        lda     z:UIDP(wFrameCounter)
        and     #$02
        bne     @Return
        dec     a:ACTOR_TIMER,x
        bne     @Return
        lda     #$3C
        jsl     PlaySfx2
        inc     a:ACTOR_STATE,x
        lda     #$3C
        sta     a:ACTOR_TIMER,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_3D_Footsteps_State2:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  inc     a:ACTOR_STATE,x
        lda     #$06
        sta     a:ACTOR_TIMER,x
        lda     #$20
        jsr     Random
        clc
        adc     #$10
        sta     a:ACTOR_Y,x
        rts

; ----------------------------------------------------------------------------
ActorProc_3D_Footsteps_State3:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$FE
        jsr     ActorProc_3D_Footsteps_StampFootprint
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_3D_Footsteps_State4:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$02
        jsr     ActorProc_3D_Footsteps_StampFootprint
        lda     a:ACTOR_X,x
        bpl     @Skip2
        lda     a:ACTOR_VX,x
        eor     #$FF
        inc     a
        sta     a:ACTOR_VX,x
        clc
        adc     a:ACTOR_X,x
        sta     a:ACTOR_X,x
        lda     #$01
        sta     a:ACTOR_STATE,x
        stz     a:ACTOR_TIMER,x
        bra     @Return
@Skip2:  dec     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_3D_Footsteps_StampFootprint:  clc
        adc     a:ACTOR_Y,x
        sta     a:ACTOR_VY,x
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
        adc     #$0010
        tay
        sep     #$20
        .a8
        phx
        lda     #$00
        xba
        lda     a:ACTOR_X,x
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0010
        sep     #$20
        .a8
        tax
        lda     #ACTOR_KIND_FOOTPRINT
        jsl     SpawnActor
        ply
        lda     a:ACTOR_VX,y
        bpl     @Skip
        lda     #$98
        sta     a:ACTOR_BANK,x
        bra     @Skip2
@Skip:  lda     #$B8
        sta     a:ACTOR_BANK,x
@Skip2:  tyx
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        sta     a:ABS16(wStompX)
        lda     a:ACTOR_VY,x
        sta     a:ABS16(wStompY)
        lda     #$0002
        sta     a:ABS16(wStompW)
        sta     a:ABS16(wStompH)
        sep     #$20
        .a8
        lda     #$0D
        jsr     PostYellowMenuCommand
        lda     a:ACTOR_X,x
        clc
        adc     a:ACTOR_VX,x
        sta     a:ACTOR_X,x
        lda     #$06
        sta     a:ACTOR_TIMER,x
        rts

; ----------------------------------------------------------------------------
; kind $3E: footprint left by $3D
ActorProc_3E_Footprint:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_3E_Footprint_State0
        .addr   ActorProc_3E_Footprint_State1
; ----------------------------------------------------------------------------
ActorProc_3E_Footprint_State0:  tyx
        lda     #$40
        jsl     PlaySfx2
        lda     #$10
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_3E_Footprint_State1:  tyx
        jsr     DrawActor
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  stz     a:ACTOR_KIND,x
@Return:  rts

; ----------------------------------------------------------------------------
; kind $41: surface map 1: periodically stamps $42 and kills ants there (menu command $0D); invisible human stomper (p1 JOURNAL: $42 shoe prints appear after it)
ActorProc_41_Stomper:
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_41_Stomper_State0
        .addr   ActorProc_41_Stomper_State1
        .addr   ActorProc_41_Stomper_State2
        .addr   ActorProc_41_Stomper_State3
; ----------------------------------------------------------------------------
ActorProc_41_Stomper_State0:  tyx
        stz     a:ACTOR_X+1,x
        stz     a:ACTOR_Y+1,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_41_Stomper_State1:  tyx
        lda     z:UIDP(wFrameCounter)
        and     #$02
        bne     @Return
        dec     a:ACTOR_TIMER,x
        bne     @Return
        lda     #$3C
        jsl     PlaySfx2
        lda     #$3C
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_41_Stomper_State2:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$40
        jsr     Random
        clc
        adc     #$40
        sta     a:ACTOR_X,x
        lda     #$3F
        sta     a:ACTOR_Y,x
        lda     #$02
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_41_Stomper_State3:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$02
        sta     a:ACTOR_TIMER,x
        jsr     ActorProc_41_Stomper_Stamp
        lda     a:ACTOR_Y,x
        bpl     @Return
        stz     a:ACTOR_TIMER,x
        lda     #$01
        sta     a:ACTOR_STATE,x
        stz     APUIO2
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_41_Stomper_Stamp:  lda     #$00
        xba
        lda     a:ACTOR_Y,x
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0008
        tay
        sep     #$20
        .a8
        phx
        lda     #$00
        xba
        lda     a:ACTOR_X,x
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0008
        tax
        sep     #$20
        .a8
        lda     #ACTOR_KIND_SHOE_PRINT
        jsl     SpawnActor
        plx
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        sta     a:ABS16(wStompX)
        lda     a:ACTOR_Y,x
        sta     a:ABS16(wStompY)
        lda     #$0002
        sta     a:ABS16(wStompW)
        sta     a:ABS16(wStompH)
        sep     #$20
        .a8
        lda     #$0D
        jsr     PostYellowMenuCommand
        dec     a:ACTOR_X,x
        dec     a:ACTOR_Y,x
        rts

; ----------------------------------------------------------------------------
; kind $42: shoe-sole footprint (seen, p1)
ActorProc_42_ShoePrint:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_42_ShoePrint_State0
        .addr   ActorProc_42_ShoePrint_State1
; ----------------------------------------------------------------------------
ActorProc_42_ShoePrint_State0:  tyx
        lda     #$10
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_42_ShoePrint_State1:  tyx
        jsr     DrawActor
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  stz     a:ACTOR_KIND,x
@Return:  rts

; ----------------------------------------------------------------------------
; kind $3F: scenario select: scenario box x8
ActorProc_3F_ScenarioBox:
        lda     a:ACTOR_XFRAC,x
        cmp     z:UIDP(wScenarioReached)
        bne     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  bcs     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $40: scenario select: selection highlight
ActorProc_40_ScenarioCursor:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_40_ScenarioCursor_State0
        .addr   ActorProc_40_ScenarioCursor_State1
; ----------------------------------------------------------------------------
ActorProc_40_ScenarioCursor_State0:  tyx
        stz     a:ACTOR_X+1,x
        stz     a:ACTOR_Y+1,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_40_ScenarioCursor_State1:  lda     #$00
        xba
        lda     z:UIDP(wScenario)
        tax
        lda     ScenarioIconY,x
        sta     a:ACTOR_Y,y
        lda     ScenarioIconX,x
        sta     a:ACTOR_X,y
        tyx
        lda     z:UIDP(wScenario)
        and     #$01
        bne     @Skip
        lda     #$98
        sta     a:ACTOR_BANK,x
        bra     @Skip2
@Skip:  lda     #$D8
        sta     a:ACTOR_BANK,x
@Skip2:  jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $43: house screen: blinking marker on the current section while wFlownBlack != 0
ActorProc_43_HouseNestMarker:
        lda     wFlownBlack
        beq     @Return
        phx
        lda     f:wCurSectionX
        sta     z:UIDP(wScratch69)
        lda     f:wCurSectionY
        sta     z:UIDP(wScratch6A)
        jsr     PostYellowMenuCommand_CellOffset
        rep     #$20
        .a16
        txa
        clc
        adc     #$0006
        plx
        sta     a:ACTOR_X,x
        tya
        sec
        sbc     #$000A
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        lda     z:UIDP(wFrameCounter)
        and     #$06
        sta     a:ACTOR_FRAME,x
        jsr     DrawActor
@Return:  rts
