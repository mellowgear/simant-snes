; Actor handlers ($04:B17F-$C652).
; ----------------------------------------------------------------------------
; kind $1E: close-up spider
; Follows the sim spider (wSpiderActive/PixelX/Y/State/Heading/AnimFrame); handler conventions as in
; actor_procs_1.asm. 0 wait for wSpiderActive; 1 after 4f snap to the spider; 2 glide after it
; (ActorStepTowardTarget) with walk frames; wSpiderState 5 (attack (?)) plays gfx frames $0C, $0D
; (20f each), then holds $0E until the spider goes inactive.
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
; In: A = wanted gfx frame. If no popup is up and the last upload finished (wSpiderGfxChunk >= 4),
; set wSpiderGfxFrame = A and restart the chunked upload (wSpiderGfxChunk = 0). Changes wScratch69.
ActorProc_1E_Spider_RequestGfxFrame:  sta     z:UIDP(wScratch69)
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
; no rts: the step and draw still run this frame (see bugs_and_glitches.md)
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
        jsr     ActorProc_1E_Spider_RequestGfxFrame
        jsr     ActorProc_1E_Spider_DrawLoaded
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
        jsr     ActorProc_1E_Spider_RequestGfxFrame
        jsr     ActorProc_1E_Spider_DrawLoaded
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_1E_Spider_State5:  tyx
        lda     #$0E
        jsr     ActorProc_1E_Spider_RequestGfxFrame
        jsr     ActorProc_1E_Spider_DrawLoaded
        lda     a:ABS16(wSpiderActive)
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  stz     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Draw the loaded spider frame (skip while wSpiderGfxFrameLoaded is negative), flip by heading.
ActorProc_1E_Spider_DrawLoaded:  lda     z:UIDP(wSpiderGfxFrameLoaded)
        bmi     @Return
        lda     #$00
        xba
        lda     a:ABS16(wSpiderHeading)
        and     #$07
        tay
        lda     ActorProc_1E_Spider_DirFlipTable,y
        ora     #$9C
        sta     z:UIDP(wSpriteAttr)
        jsr     ActorProc_1E_Spider_Draw2x2
@Return:  rts

; ----------------------------------------------------------------------------
; Request gfx frame DirFrame[heading] + (wSpiderAnimFrame & 3), then draw the loaded one.
ActorProc_1E_Spider_DrawAnimFrame:  lda     #$00
        xba
        lda     a:ABS16(wSpiderHeading)
        and     #$07
        tay
        lda     a:ABS16(wSpiderAnimFrame)
        and     #$03
        clc
        adc     ActorProc_1E_Spider_DirFrameTable,y
        jsr     ActorProc_1E_Spider_RequestGfxFrame
        lda     z:UIDP(wSpiderGfxFrameLoaded)
        bpl     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     ActorProc_1E_Spider_DirFlipTable,y
        ora     #$9C
        sta     z:UIDP(wSpriteAttr)
        jsr     ActorProc_1E_Spider_Draw2x2
        rts

; ----------------------------------------------------------------------------
; gfx frame base per heading (3 drawn directions)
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
; Draw tiles $80/$84/$8C/$88 as a 2x2 of 32px sprites around ACTOR_X/Y, the quadrant order
; mirrored by wSpriteAttr flips (bit 5 = h, bit 6 = v). In: wSpriteAttr. Changes wSprite*.
ActorProc_1E_Spider_Draw2x2:  ldy     #$0080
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
; Shown while wMowerLocalTimer != 0: at 2*wMowerRect + (8,$28), nudged 8 px along its axis;
; frame/flip by wMowerDir & 3.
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
        sta     a:ACTOR_ATTR,x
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
; Shown while wMowerLocalTimer and wMowerEngineOn: at 2*wMowerFront + ($10,$30); frame/flip by dir.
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
        sta     a:ACTOR_ATTR,x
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
; Shown while wMowerLocalTimer != 0: at wMowerRect*16 + $40; wMowerDir & 3 picks how the two
; 64px halves (tiles $100/$180 or $108/$188) are laid out and flipped. Moves ACTOR_X/Y each frame.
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
; (dead load)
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
        sta     a:ACTOR_TILE,x
        sep     #$20
        .a8
        lda     #$98
        sta     a:ACTOR_ATTR,x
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
        sta     a:ACTOR_TILE,x
        sep     #$20
        .a8
        jsr     DrawActorByBankMode
        rts

; ----------------------------------------------------------------------------
ActorProc_48_MowerCloseUp_State1:  tyx
        rep     #$20
        .a16
        lda     #$0108
        sta     a:ACTOR_TILE,x
        sep     #$20
        .a8
        lda     #$98
        sta     a:ACTOR_ATTR,x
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
        sta     a:ACTOR_TILE,x
        sep     #$20
        .a8
        jsr     DrawActorByBankMode
        rts

; ----------------------------------------------------------------------------
ActorProc_48_MowerCloseUp_State2:  tyx
        rep     #$20
        .a16
        lda     #$0180
        sta     a:ACTOR_TILE,x
        sep     #$20
        .a8
        lda     #$D8
        sta     a:ACTOR_ATTR,x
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
        sta     a:ACTOR_TILE,x
        sep     #$20
        .a8
        jsr     DrawActorByBankMode
        rts

; ----------------------------------------------------------------------------
ActorProc_48_MowerCloseUp_State3:  tyx
        rep     #$20
        .a16
        lda     #$0188
        sta     a:ACTOR_TILE,x
        sep     #$20
        .a8
        lda     #$B8
        sta     a:ACTOR_ATTR,x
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
        sta     a:ACTOR_TILE,x
        sep     #$20
        .a8
        jsr     DrawActorByBankMode
        rts

; ----------------------------------------------------------------------------
; kind $1F: surface overview: spider marker
; While wSpiderActive: one 16px sprite at wSpiderPixel/8 + (-8,$18), tile $6A + dir frame.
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
; In: ACTOR_YFRAC = 0 behavior panel, else caste panel; ACTOR_XFRAC = step 0-14.
; Out: palette row 3 colour from the step's table; BG2 scroll shadows follow wPointX/Y so the
; triangle highlight tracks the slider.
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
; Every 16 frames load the next palette row ($01:F560-$F5C0, ping-pong) into palette row 5.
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
        ldx     ActorProc_73_TheEndText_PaletteTable,y
        lda     #$01
        ldy     #$0005
        jsl     QueuePaletteRow
        plx
        rts

; ----------------------------------------------------------------------------
; ROM addresses (bank $01) of the 4 palette rows, up then back down
ActorProc_73_TheEndText_PaletteTable:  .byte   $60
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
; Palette fade on row 1-8 (ACTOR_XFRAC & 7 + 1): steps ACTOR_TILE $40 -> 0 by 2 per frame
; through $01:F5E0+n, then moves to the next row (?).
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
        sta     a:ACTOR_TILE,x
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
        lda     a:ACTOR_TILE,x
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
        dec     a:ACTOR_TILE,x
        dec     a:ACTOR_TILE,x
        bpl     @Skip2
        lda     #$40
        sta     a:ACTOR_TILE,x
        inc     a:ACTOR_XFRAC,x
@Skip2:  rts

; kind $2C: both panels: crosshair marker dragged inside the triangle (c3_castep, c3_behp)
; ACTOR_X = wPointX + $4E, ACTOR_Y = $A7 - wPointY; draw.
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
; Caste-panel ants $21-$23 (soldiers wRatioA, workers wRatioB, breeders wRatioC; percent 0-100):
; below 5% a still idle pose; else animate faster the higher the share (PanelAntPercentToDelay).
; State 0 picks a random start frame.
ActorProc_21_CastePanelSoldiers:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_21_CastePanelSoldiers_State0
        .addr   ActorProc_21_CastePanelSoldiers_State1
; ----------------------------------------------------------------------------
ActorProc_21_CastePanelSoldiers_State0:  tyx
        lda     #$04
        jsr     Random
        sta     a:ACTOR_YFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_21_CastePanelSoldiers_State1:  tyx
        lda     z:UIDP(wRatioA)
        cmp     #$05
        bcs     @Skip
        rep     #$20
        .a16
        lda     #$0008
        sta     a:ACTOR_TILE,x
        sep     #$20
        .a8
        lda     #$08
        sta     a:ACTOR_DIR,x
        ldy     #$F644
        lda     #$02
        bra     @Skip2
@Skip:  jsr     PanelAntPercentToDelay
        rep     #$20
        .a16
        lda     #$0180
        sta     a:ACTOR_TILE,x
        sep     #$20
        .a8
        ldy     #$F640
        lda     #$04
@Skip2:  jsr     PanelAntDrawAnimPair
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
@StateTable:  .addr   ActorProc_22_CastePanelWorkers_State0
        .addr   ActorProc_22_CastePanelWorkers_State1
; ----------------------------------------------------------------------------
ActorProc_22_CastePanelWorkers_State0:  tyx
        lda     #$04
        jsr     Random
        sta     a:ACTOR_YFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_22_CastePanelWorkers_State1:  tyx
        lda     z:UIDP(wRatioB)
        cmp     #$05
        bcs     @Skip
        rep     #$20
        .a16
        lda     #$0008
        sta     a:ACTOR_TILE,x
        sep     #$20
        .a8
        lda     #$08
        sta     a:ACTOR_DIR,x
        ldy     #$F64A
        lda     #$02
        bra     @Skip2
@Skip:  jsr     PanelAntPercentToDelay
        rep     #$20
        .a16
        lda     #$0048
        sta     a:ACTOR_TILE,x
        sep     #$20
        .a8
        ldy     #$F646
        lda     #$04
@Skip2:  jsr     PanelAntDrawAnimPair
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
@StateTable:  .addr   ActorProc_23_CastePanelBreeders_State0
        .addr   ActorProc_23_CastePanelBreeders_State1
; ----------------------------------------------------------------------------
ActorProc_23_CastePanelBreeders_State0:  tyx
        lda     #$04
        jsr     Random
        sta     a:ACTOR_YFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_23_CastePanelBreeders_State1:  tyx
        lda     z:UIDP(wRatioC)
        cmp     #$05
        bcs     @Skip
        rep     #$20
        .a16
        lda     #$0008
        sta     a:ACTOR_TILE,x
        sep     #$20
        .a8
        lda     #$08
        sta     a:ACTOR_DIR,x
        ldy     #$F650
        lda     #$02
        bra     @Skip2
@Skip:  jsr     PanelAntPercentToDelay
        rep     #$20
        .a16
        lda     #$00C8
        sta     a:ACTOR_TILE,x
        sep     #$20
        .a8
        ldy     #$F64C
        lda     #$04
@Skip2:  jsr     PanelAntDrawAnimPair
        rts

; ----------------------------------------------------------------------------
; kind $24: behavior panel: forage ants x2, top
; Behavior-panel ants $24-$26 (forage wRatioC, dig wRatioB, nurse wRatioA): as $21-$23; the
; forager's delay is (100-pct)/4+1, the others use PanelAntDelayTable.
ActorProc_24_BehaviorPanelForagers:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_24_BehaviorPanelForagers_State0
        .addr   ActorProc_24_BehaviorPanelForagers_State1
; ----------------------------------------------------------------------------
ActorProc_24_BehaviorPanelForagers_State0:  tyx
        lda     #$03
        jsr     Random
        sta     a:ACTOR_YFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_24_BehaviorPanelForagers_State1:  tyx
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
@Skip2:  jsr     PanelAntDrawAnim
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
@StateTable:  .addr   ActorProc_25_BehaviorPanelDiggers_State0
        .addr   ActorProc_25_BehaviorPanelDiggers_State1
; ----------------------------------------------------------------------------
ActorProc_25_BehaviorPanelDiggers_State0:  tyx
        lda     #$03
        jsr     Random
        sta     a:ACTOR_YFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_25_BehaviorPanelDiggers_State1:  tyx
        lda     z:UIDP(wRatioB)
        cmp     #$05
        bcs     @Skip
        lda     #$08
        sta     a:ACTOR_DIR,x
        ldy     #$F665
        lda     #$03
        bra     @Skip2
@Skip:  lda     z:UIDP(wRatioB)
        jsr     PanelAntPercentToDelay
        ldy     #$F65D
        lda     #$08
@Skip2:  jsr     PanelAntDrawAnim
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
@StateTable:  .addr   ActorProc_26_BehaviorPanelNurse_State0
        .addr   ActorProc_26_BehaviorPanelNurse_State1
; ----------------------------------------------------------------------------
ActorProc_26_BehaviorPanelNurse_State0:  tyx
        lda     #$03
        jsr     Random
        sta     a:ACTOR_YFRAC,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Below 5%: idle nurse plus a lone egg (tiles $16C/$16E); else working nurse with egg (tile $10C).
ActorProc_26_BehaviorPanelNurse_State1:  tyx
        lda     z:UIDP(wRatioA)
        cmp     #$05
        bcs     @Skip
        lda     #$08
        sta     a:ACTOR_DIR,x
        ldy     #$F670
        lda     #$03
        jsr     PanelAntDrawAnim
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
        jsr     PanelAntPercentToDelay
        ldy     #$F668
        lda     #$08
        jsr     PanelAntDrawAnim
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
; In: A = percent 0-100. Out: ACTOR_DIR = PanelAntDelayTable[(100-A)/4] (frames per anim step).
PanelAntPercentToDelay:  xba
        lda     #$00
        xba
        sec
        sbc     #$64
        eor     #$FF
        inc     a
        lsr     a
        lsr     a
        tay
        lda     PanelAntDelayTable,y
        sta     a:ACTOR_DIR,x
        rts

; ----------------------------------------------------------------------------
; frames per animation step, from 100% (fast) down to 0% (slow)
PanelAntDelayTable:  .byte   $01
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
; PanelAntDrawAnim, then a second sprite $20 px right with tile+4.
PanelAntDrawAnimPair:  jsr     PanelAntDrawAnim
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
; In: Y = ROM frame list (bank $01), A = list length, ACTOR_DIR = delay. A new list restarts the
; timer (list ptr kept in ACTOR_VX). Every ACTOR_DIR+1 frames ACTOR_YFRAC steps (wraps at A) and
; ACTOR_FRAME = list[YFRAC]; then draws. Changes wActorVector, wScratch69.
PanelAntDrawAnim:  sta     z:UIDP(wScratch69)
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
; In: ACTOR_XFRAC/DIR = long ptr to a table of [x0,x1,y0,y1] byte boxes, ended by an entry with
; x0 == x1 (?). On a press while wMenuSelection < 0, the index of the box holding wCursorX/Y goes to
; wMenuSelection (A / left button) or wMenuSelection+1 (other button). ACTOR_ATTR = scratch index.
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
        stz     a:ACTOR_ATTR,x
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
        lda     a:ACTOR_ATTR,x
        sta     z:UIDP(wMenuSelection)
        bra     @Skip7
@Skip6:  lda     a:ACTOR_ATTR,x
        sta     z:UIDP(wMenuSelection+1)
@Skip7:  bra     @Return
@Skip8:  lda     a:ABS16(wMouseButtonsPressed)
        and     #$01
        beq     @Skip9
        lda     a:ACTOR_ATTR,x
        sta     z:UIDP(wMenuSelection)
        bra     @Return
@Skip9:  lda     a:ACTOR_ATTR,x
        sta     z:UIDP(wMenuSelection+1)
@Return:  rts

; ----------------------------------------------------------------------------
@Skip10:  iny
@Skip11:  iny
@Skip12:  iny
@Skip13:  inc     a:ACTOR_ATTR,x
        bra     @Loop
; kind $2E: house screen: lawn mower
; House screen (not in mode 0, not on view 2): mower at wMowerPixelX/Y, frame wMowerFrame,
; flips from wMowerSpriteFlip. Mower frames 6/8/$0A add the man's arm/pull-cord sprites (?); with no
; mower frame the man stands at ($40,$A0). Also draws a second sprite $10 below.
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
        sta     a:ACTOR_TILE,x
        lda     a:ABS16(wMowerPixelX)
        sta     a:ACTOR_X,x
        lda     a:ABS16(wMowerPixelY)
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        lda     a:ABS16(wMowerSpriteFlip)
        ora     #$84
        sta     a:ACTOR_ATTR,x
        lda     a:ABS16(wMowerSpriteFlip)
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
; House screen human at wHumanPixelX/Y, frame wHumanFrame, flips from wHumanSpriteFlip. If the human is
; below the mower (y > mower y + $12) it is drawn into the shadow OAM cursor (behind (?)).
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
        sta     a:ACTOR_TILE,x
        lda     a:ABS16(wHumanPixelX)
        sta     a:ACTOR_X,x
        lda     a:ABS16(wHumanPixelY)
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        lda     a:ABS16(wHumanSpriteFlip)
        ora     #$9C
        sta     a:ACTOR_ATTR,x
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
; Blinking (4 on/4 off) 3-sprite marker on the house map at the isometric cell of
; wCurSectionX/Y: x = 24*sx - 12*sy + $48, y = 12*sy + $6A.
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
; Static icon, palette $98, 3 px shadow.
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
        sta     a:ACTOR_ATTR,x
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
; Saves the spawn position as a screen offset (ACTOR_VX/VY) and redraws it scroll-relative.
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
        sta     a:ACTOR_ATTR,x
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
; Plays sfx $24 if the APU is idle (APUIO3 = 0); frames 0,2,4,6 at 2 UI frames each, then frees.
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
; Pop one (x,y) cell from the 16-entry wRainQueue ring and spawn kind $33 at cell*16+8.
; Changes wRainQueueTail.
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
; Frames 0,2 at 16 UI frames each, then frees.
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
; Pop one (x,y) cell from wPuffQueue and spawn kind $44 at cell*16+8. Changes wPuffQueueTail.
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
; In: ACTOR_ATTR bit 7 = red (palette $1D) else black ($18). Jitters +-4 px, its shadow offset
; (ACTOR_HEIGHT) grows 1 per UI frame as it rises; freed after 60 UI frames.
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
        lda     a:ACTOR_ATTR,x
        bmi     @Skip
        lda     #$18
        bra     @Skip2
@Skip:  lda     #$1D
@Skip2:  sta     a:ACTOR_ATTR,x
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
; Pop a 4-byte entry (attr, x, y, pad) from wFlyAwayQueue and spawn kind $67 at cell*16+8 with
; ACTOR_ATTR = attr. Changes wFlyAwayQueueTail.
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
        sta     a:ACTOR_ATTR,x
        plx
        rts

; ----------------------------------------------------------------------------
; kind $35: close-up: antlion (wAntlion*)
; Draws every antlion (wAntlionCount; wAntlionX/Y in cells, wAntlionSize): a pit of 4 sprites
; (tiles $20/$24/$60 + centre $42) and the antlion itself from FrameTable by size ($42 = none).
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
; antlion tile per wAntlionSize ($42 = pit only)
ActorProc_35_Antlion_FrameTable:  .byte   $42
        .byte   $48
        .byte   $4A
        .byte   $48
        .byte   $4A
        .byte   $4C
        .byte   $4E
        .byte   $48
; kind $36: event popup icon (ShowEventPopup)
; While wEventPopupIndex >= 0: a 2x2 of 32px sprites (tile $80+) at scroll + ($30,$3F) placed
; with PutOamSpriteKeepX in OAM slots 0-3 (always on top). Frees itself when the popup closes.
ActorProc_36_EventPopup:
        lda     a:ABS16(wEventPopupIndex)
        bpl     @Skip
        stz     a:ACTOR_KIND,x
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$99
        sta     a:ACTOR_ATTR,x
        rep     #$20
        .a16
        lda     #$0080
        sta     a:ACTOR_TILE,x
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
; Every 8 frames: ACTOR_TILE += $20 (8 rows), palette row 5 = $01:F673 + ACTOR_TILE.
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
        lda     a:ACTOR_TILE,x
        clc
        adc     #$20
        sta     a:ACTOR_TILE,x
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
; Start at a random section of the 7x7 house map (+$30, -$60), fall 2 px left / 4 down per UI
; frame for 24 frames, then free.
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
        jsr     HouseSectionScreenPos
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
; Every 8 frames while wRainActive: spawn kind $38.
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
; Random point on the overview (x 8-$106, y $28-$A6), shown 4 UI frames.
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
; Each UI frame while wRainActive: spawn kind $46.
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
; Hidden on view 2. 0-1 wait 192f, appear at ($A4,$50); 2 walk the fence 1 px/2f between x $A4
; and $F8, turning with sfx $46; 3-5 sit down (frames up to $C6), sit/tail anim, stand up; any
; click: 6 crouch 64f, 7 jump off (sfx $48, falls with gravity) for 35f, then back to 0.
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
        sta     a:ACTOR_ATTR,x
        rep     #$20
        .a16
        lda     #$000A
        sta     a:ACTOR_TILE,x
        sep     #$20
        .a8
        jsr     ActorProc_3A_HouseCat_RandomTimer
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; ACTOR_TIMER = 64 + random(64).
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
        sta     a:ACTOR_TILE,x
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
        lda     a:ACTOR_ATTR,x
        eor     #$20
        sta     a:ACTOR_ATTR,x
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
        sta     a:ACTOR_TILE,x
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
        lda     a:ACTOR_TILE,x
        clc
        adc     #$02
        sta     a:ACTOR_TILE,x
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
        sta     a:ACTOR_TILE,x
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
        sta     a:ACTOR_TILE,x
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
        lda     a:ACTOR_TILE,x
        sec
        sbc     #$02
        sta     a:ACTOR_TILE,x
        cmp     #$C0
        bne     @Return
        jsr     ActorProc_3A_HouseCat_RandomTimer
        stz     a:ACTOR_TILE+1,x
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
        sta     a:ACTOR_TILE,x
        lda     #$01
        sta     a:ACTOR_TILE+1,x
        jsr     DrawActor
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$48
        jsl     PlaySfx3
        lda     #$84
        sta     a:ACTOR_ATTR,x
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
        sta     a:ACTOR_TILE,x
        lda     #$01
        sta     a:ACTOR_TILE+1,x
        jsr     DrawActor
        dec     a:ACTOR_TIMER,x
        beq     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  stz     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; kind $3B: small black bird over the fence (seen, p1)
; Timer runs out: fly right along y $30 at 2 px/f for 128f, pause 64f, fly back left along y $60
; for 128f (flipped), repeat.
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
        sta     a:ACTOR_ATTR,x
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
        jsr     ActorProc_3B_HouseBird_FlapFrame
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
        sta     a:ACTOR_ATTR,x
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
        jsr     ActorProc_3B_HouseBird_FlapFrame
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  stz     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; ACTOR_FRAME from FlapTable by frame counter/4 (mostly glide, two flaps), draw.
ActorProc_3B_HouseBird_FlapFrame:  lda     #$00
        xba
        lda     z:UIDP(wFrameCounter)
        lsr     a
        lsr     a
        and     #$0F
        tay
        lda     ActorProc_3B_HouseBird_FlapTable,y
        sta     a:ACTOR_FRAME,x
        jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
ActorProc_3B_HouseBird_FlapTable:  .byte   $00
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
; Only in main mode $1E. Builds a 3-entry HDMA table at wWipeHdmaTable pointing into the
; $01:F773 offset table (moving with the frame counter while wTswShadow != 0) and runs it on
; channel 1 into BG2HOFS ($210D, 2 regs write-twice, indirect). Writes HDMAEN, DMA regs.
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
; UI task only. A giant walks across: after the timer, sfx $3C, 60f, then alternating left/right
; feet (y and y-2/+2) each 6f; every stamp spawns a $3E footprint and kills ants under it
; (menu command $0D, 2x2 cells). Turns around when x leaves 0-$7F.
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
; In: A = y offset (-2/+2). ACTOR_VY = y+A; spawn $3E at cell*16+$10, flipped by walk direction;
; wStompX/Y/W/H = the 2x2 cells; post command $0D; ACTOR_X += VX; ACTOR_TIMER = 6.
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
        sta     a:ACTOR_ATTR,x
        bra     @Skip2
@Skip:  lda     #$B8
        sta     a:ACTOR_ATTR,x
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
; Sfx $40, shown 16 UI frames, then freed.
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
; UI task only. After the timer: sfx $3C, 60f, then from (64+rnd64, $3F) stamps a $42 shoe
; print every 2 frames moving up-left 1 cell, killing ants there (command $0D), until y < 0;
; then silences the APU port 2 and waits again.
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
; Spawn $42 at cell*16+8; wStompX/Y/W/H = 2x2 cells; post command $0D; X--, Y--.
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
; Shown 16 UI frames, then freed.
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
; In: ACTOR_XFRAC = scenario number. Drawn only for scenarios above wScenarioReached (the cover
; on boxes not yet unlocked (?)).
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
; Highlight at ScenarioIconX/Y[wScenario]; odd scenarios use flipped palette $D8.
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
        sta     a:ACTOR_ATTR,x
        bra     @Skip2
@Skip:  lda     #$D8
        sta     a:ACTOR_ATTR,x
@Skip2:  jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $43: house screen: blinking marker on the current section while wFlownBlack != 0
; While wFlownBlack != 0: blinking marker (frames 0-6) on wCurSectionX/Y of the house map.
ActorProc_43_HouseNestMarker:
        lda     wFlownBlack
        beq     @Return
        phx
        lda     f:wCurSectionX
        sta     z:UIDP(wScratch69)
        lda     f:wCurSectionY
        sta     z:UIDP(wScratch6A)
        jsr     HouseSectionScreenPos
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
