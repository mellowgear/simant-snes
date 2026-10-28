; Actor handlers ActorProc_00_None-$1D range ($04:9B1A-$B17E), incl. the yellow ant status actor and the fight odds.
; kind $00: free slot; no-op
ActorProc_00_None:
        rts
; kind $03: surface overview: frame around the close-up view position ($010C/$010D)
ActorProc_03_SurfaceOverviewFrame:
        lda     z:UIDP(wSurfaceScrollX)
        asl     a
        sta     z:UIDP(wSpriteX)
        stz     z:UIDP(wSpriteX+1)
        lda     z:UIDP(wSurfaceScrollY)
        asl     a
        clc
        adc     #$20
        sta     z:UIDP(wSpriteY)
        stz     z:UIDP(wSpriteY+1)
        jsr     DrawSpriteQuad
        rts

; ----------------------------------------------------------------------------
; kind $04: nest overview: frame for nest view A ($010E/$010F); black nest (kind $07 live in black-nest state c1_lay)
ActorProc_04_BlackNestOverviewFrame:
        lda     z:UIDP(wBlackNestScrollX)
        asl     a
        sta     z:UIDP(wSpriteX)
        lda     z:UIDP(wBlackNestScrollY)
        asl     a
        clc
        adc     #$20
        sta     z:UIDP(wSpriteY)
        jsr     DrawSpriteQuad
        rts

; ----------------------------------------------------------------------------
; kind $05: nest overview: frame for nest view B ($0110/$0111), drawn $40 px right of A; red nest (kind $08 live in red-nest state c3_inred3)
ActorProc_05_RedNestOverviewFrame:
        lda     z:UIDP(wRedNestScrollX)
        clc
        adc     #$40
        asl     a
        sta     z:UIDP(wSpriteX)
        lda     z:UIDP(wRedNestScrollY)
        asl     a
        clc
        adc     #$20
        sta     z:UIDP(wSpriteY)
        jsr     DrawSpriteQuad
        rts

; ----------------------------------------------------------------------------
DrawSpriteQuad:  ldy     #$00C8
        sty     z:UIDP(wSpriteTile)
        lda     #$10
        sta     z:UIDP(wSpriteAttr)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0010
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     #$CE
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0008
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     #$EE
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0010
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     #$E8
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; kind $02: pointing-hand cursor; reads JOY1; spawned by every menu and play screen
ActorProc_02_Cursor:
        lda     a:ABS16(wEventPopupIndex)
        bmi     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     a:ABS16(wMouseConnected)
        bne     @Skip2
        lda     a:ABS16(wPlayActive)
        beq     @Skip2
        lda     f:JOY1L
        and     #$30
        beq     @Skip2
        jmp     @Skip14

; ----------------------------------------------------------------------------
@Skip2:  lda     a:ABS16(wMouseDeltaX)
        bmi     @Skip5
        clc
        adc     z:UIDP(wCursorX)
        bcs     @Skip3
        cmp     z:UIDP(wCursorMaxX)
        bcc     @Skip4
@Skip3:  lda     z:UIDP(wCursorMaxX)
        dec     a
@Skip4:  sta     z:UIDP(wCursorX)
        bra     @Skip8
@Skip5:  and     #$7F
        sta     a:ACTOR_XFRAC,x
        lda     z:UIDP(wCursorX)
        sec
        sbc     a:ACTOR_XFRAC,x
        bcc     @Skip6
        cmp     z:UIDP(wCursorMinX)
        bcs     @Skip7
@Skip6:  lda     z:UIDP(wCursorMinX)
        inc     a
@Skip7:  sta     z:UIDP(wCursorX)
@Skip8:  lda     a:ABS16(wMouseDeltaY)
        bmi     @Skip11
        clc
        adc     z:UIDP(wCursorY)
        bcs     @Skip9
        cmp     z:UIDP(wCursorMaxY)
        bcc     @Skip10
@Skip9:  lda     z:UIDP(wCursorMaxY)
        dec     a
@Skip10:  sta     z:UIDP(wCursorY)
        bra     @Skip14
@Skip11:  and     #$7F
        sta     a:ACTOR_XFRAC,x
        lda     z:UIDP(wCursorY)
        sec
        sbc     a:ACTOR_XFRAC,x
        bcc     @Skip12
        cmp     z:UIDP(wCursorMinY)
        bcs     @Skip13
@Skip12:  lda     z:UIDP(wCursorMinY)
        inc     a
@Skip13:  sta     z:UIDP(wCursorY)
@Skip14:  lda     #$00
        xba
        lda     z:UIDP(wCursorX)
        rep     #$20
        .a16
        clc
        adc     z:UIDP(wSpriteScrollX)
        clc
        adc     #$0008
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        lda     #$00
        xba
        lda     z:UIDP(wCursorY)
        rep     #$20
        .a16
        clc
        adc     z:UIDP(wSpriteScrollY)
        clc
        adc     #$0008
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     a:ABS16(wCursorDragX)
        sta     a:ACTOR_FRAMES,x
        sep     #$20
        .a8
        lda     a:ABS16(wCursorHotspotY)
        sta     a:ACTOR_BANK,x
        jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $06: surface close-up: mini-map in the top right (view frame + yellow ant dot)
ActorProc_06_SurfaceMiniMap:
        stz     z:UIDP(wSpriteTileHigh)
        lda     a:ABS16(wOverviewLayer)
        inc     a
        cmp     a:ABS16(wYellowLayer)
        bne     @Skip
        lda     a:ABS16(wYellowX)
        lsr     a
        clc
        adc     #$B0
        sta     z:UIDP(wSpriteX)
        stz     z:UIDP(wSpriteX+1)
        lda     a:ABS16(wYellowY)
        lsr     a
        clc
        adc     #$10
        sta     z:UIDP(wSpriteY)
        stz     z:UIDP(wSpriteY+1)
        jsr     AddScrollToSpritePos
        lda     #$18
        sta     z:UIDP(wSpriteAttr)
        lda     #$26
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
@Skip:  lda     z:UIDP(wSurfaceScrollX)
        lsr     a
        clc
        adc     #$B0
        sta     z:UIDP(wSpriteX)
        stz     z:UIDP(wSpriteX+1)
        lda     z:UIDP(wSurfaceScrollY)
        lsr     a
        clc
        adc     #$10
        sta     z:UIDP(wSpriteY)
        stz     z:UIDP(wSpriteY+1)
        jsr     AddScrollToSpritePos
        lda     #$18
        sta     z:UIDP(wSpriteAttr)
        ldy     #$0046
        sty     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        lda     #$B0
        sta     z:UIDP(wSpriteX)
        stz     z:UIDP(wSpriteX+1)
        lda     #$10
        sta     z:UIDP(wSpriteY)
        stz     z:UIDP(wSpriteY+1)
        jsr     AddScrollToSpritePos
        lda     #$C8
        sta     z:UIDP(wSpriteTile)
        lda     #$98
        sta     z:UIDP(wSpriteAttr)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     #$CC
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; kind $07: nest view A mini-map (view frame + yellow ant dot); black nest (kind $07 live in black-nest state c1_lay)
ActorProc_07_BlackNestMiniMap:
        jsr     ActorProc_08_RedNestMiniMap_DrawIfYellowLayer
        lda     z:UIDP(wBlackNestScrollX)
        lsr     a
        clc
        adc     #$C8
        sta     z:UIDP(wSpriteX)
        stz     z:UIDP(wSpriteX+1)
        lda     z:UIDP(wBlackNestScrollY)
        lsr     a
        clc
        adc     #$10
        sta     z:UIDP(wSpriteY)
        stz     z:UIDP(wSpriteY+1)
        jsr     AddScrollToSpritePos
        lda     #$18
        sta     z:UIDP(wSpriteAttr)
        ldy     #$0046
        sty     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        jsr     ActorProc_08_RedNestMiniMap_Draw
        rts

; ----------------------------------------------------------------------------
; kind $08: nest view B mini-map (view frame + yellow ant dot); red nest (kind $08 live in red-nest state c3_inred3)
ActorProc_08_RedNestMiniMap:
        jsr     ActorProc_08_RedNestMiniMap_DrawIfYellowLayer
        lda     z:UIDP(wRedNestScrollX)
        lsr     a
        clc
        adc     #$C8
        sta     z:UIDP(wSpriteX)
        stz     z:UIDP(wSpriteX+1)
        lda     z:UIDP(wRedNestScrollY)
        lsr     a
        clc
        adc     #$10
        sta     z:UIDP(wSpriteY)
        stz     z:UIDP(wSpriteY+1)
        jsr     AddScrollToSpritePos
        lda     #$18
        sta     z:UIDP(wSpriteAttr)
        ldy     #$0046
        sty     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        jsr     ActorProc_08_RedNestMiniMap_Draw
        rts

; ----------------------------------------------------------------------------
ActorProc_08_RedNestMiniMap_DrawIfYellowLayer:  lda     a:ABS16(wOverviewLayer)
        inc     a
        cmp     a:ABS16(wYellowLayer)
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     a:ABS16(wYellowX)
        lsr     a
        clc
        adc     #$C8
        sta     z:UIDP(wSpriteX)
        stz     z:UIDP(wSpriteX+1)
        lda     a:ABS16(wYellowY)
        lsr     a
        clc
        adc     #$10
        sta     z:UIDP(wSpriteY)
        stz     z:UIDP(wSpriteY+1)
        jsr     AddScrollToSpritePos
        lda     #$18
        sta     z:UIDP(wSpriteAttr)
        lda     #$26
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
ActorProc_08_RedNestMiniMap_Draw:  lda     #$C8
        sta     z:UIDP(wSpriteX)
        stz     z:UIDP(wSpriteX+1)
        lda     #$10
        sta     z:UIDP(wSpriteY)
        stz     z:UIDP(wSpriteY+1)
        jsr     AddScrollToSpritePos
        lda     #$C8
        sta     z:UIDP(wSpriteTile)
        lda     #$18
        sta     z:UIDP(wSpriteAttr)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0010
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     #$CE
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0010
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     #$EE
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0010
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     #$E8
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; kind $01: cutscenes: ends the scene early on a button press (resets the stack to $04FF); spawned by most story/title/lose modes
ActorProc_01_CutsceneSkip:
        lda     a:ABS16(wMouseConnected)
        bne     @Skip
        lda     z:UIDP(wJoyPressed)
        and     #$80
        bne     @Skip2
        lda     z:UIDP(wJoyPressed+1)
        and     #$90
        bne     @Skip2
        rts

; ----------------------------------------------------------------------------
        bra     @Skip2
@Skip:  lda     a:ABS16(wMouseButtonsPressed)
        and     #$03
        bne     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  stz     a:ACTOR_KIND,x
        ldx     #$04FF
        txs
        lda     #$16
        sta     z:UIDP(wMainMode)
        lda     #$80
        sta     INIDISP
        lda     #$00
        pha
        plb
        lda     #$00
        pha
        ldx     #$935B
        phx
        rtl
; kind $27: behavior panel button, lit when wBlackUseBehaviorTable != 0
ActorProc_27_BehaviorModeOn:
        lda     a:ABS16(wBlackUseBehaviorTable)
        beq     @Skip
        lda     #$19
        sta     a:ACTOR_BANK,x
        bra     @Skip2
@Skip:  lda     #$18
        sta     a:ACTOR_BANK,x
@Skip2:  jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $28: caste panel button, lit when $0288 != 0
ActorProc_28_CasteModeOn:
        lda     a:ABS16(wCasteAuto)
        beq     @Skip
        lda     #$19
        sta     a:ACTOR_BANK,x
        bra     @Skip2
@Skip:  lda     #$18
        sta     a:ACTOR_BANK,x
@Skip2:  jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $29: behavior panel button, lit when wBlackUseBehaviorTable == 0
ActorProc_29_BehaviorModeOff:
        lda     a:ABS16(wBlackUseBehaviorTable)
        bne     @Skip
        lda     #$19
        sta     a:ACTOR_BANK,x
        bra     @Skip2
@Skip:  lda     #$18
        sta     a:ACTOR_BANK,x
@Skip2:  jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $2A: caste panel button, lit when $0288 == 0
ActorProc_2A_CasteModeOff:
        lda     a:ABS16(wCasteAuto)
        bne     @Skip
        lda     #$19
        sta     a:ACTOR_BANK,x
        bra     @Skip2
@Skip:  lda     #$18
        sta     a:ACTOR_BANK,x
@Skip2:  jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $2B: both panels: EXIT button sprite at (36,84), lit when $28 == 2
ActorProc_2B_PanelExitButton:
        lda     z:UIDP(wMenuSelection)
        cmp     #$02
        bne     @Skip
        lda     #$19
        sta     a:ACTOR_BANK,x
        bra     @Skip2
@Skip:  lda     #$18
        sta     a:ACTOR_BANK,x
@Skip2:  jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $09: small soap bubble (seen, p1)
ActorProc_09_SmallBubble:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_09_SmallBubble_State0
        .addr   ActorProc_09_SmallBubble_State1
        .addr   ActorProc_09_SmallBubble_State2
; ----------------------------------------------------------------------------
ActorProc_09_SmallBubble_State0:  tyx
        jsr     RandomizeActorPos
        rep     #$20
        .a16
        lda     #$0100
        sta     a:ACTOR_VX,x
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     #$0100
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_09_SmallBubble_State1:  tyx
        jsr     MoveActor
        lda     z:UIDP(wFrameCounter)
        and     #$01
        bne     @Skip
        jsr     DrawActor
@Skip:  jsr     IsActorClicked
        bcs     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     #$02
        sta     a:ACTOR_FRAME,x
        lda     #$08
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_09_SmallBubble_State2:  tyx
        jsr     DrawActor
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  stz     a:ACTOR_KIND,x
        rts

; ----------------------------------------------------------------------------
; kind $0A, $16: rainbow soap bubble: drifts, pops when clicked; map 6 x2; $16 = same handler x5 on map 7 (not seen on screen)
ActorProc_0A_RainbowBubble:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_0A_RainbowBubble_State0
        .addr   ActorProc_0A_RainbowBubble_State1
        .addr   ActorProc_0A_RainbowBubble_State2
; ----------------------------------------------------------------------------
ActorProc_0A_RainbowBubble_State0:  tyx
        jsr     RandomizeActorPos
        rep     #$20
        .a16
        lda     #$0100
        sta     a:ACTOR_VX,x
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     #$0100
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_0A_RainbowBubble_State1:  tyx
        jsr     MoveActor
        lda     a:ACTOR_KIND,x
        cmp     #ACTOR_KIND_RAINBOW_BUBBLE_MAP7
        bne     @Skip
        lda     #$20
        sta     z:UIDP(wSpriteShadowOffset)
        jsr     DrawActor
        stz     z:UIDP(wSpriteShadowOffset)
        bra     @Skip2
@Skip:  lda     z:UIDP(wFrameCounter)
        and     #$01
        bne     @Skip2
        jsr     DrawActor
@Skip2:  jsr     IsActorClicked
        bcs     @Skip3
        rts

; ----------------------------------------------------------------------------
@Skip3:  lda     #$04
        sta     a:ACTOR_FRAME,x
        lda     #$08
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_0A_RainbowBubble_State2:  tyx
        lda     a:ACTOR_KIND,x
        cmp     #ACTOR_KIND_RAINBOW_BUBBLE_MAP7
        bne     @Skip
        lda     #$20
        sta     z:UIDP(wSpriteShadowOffset)
        jsr     DrawActor
        stz     z:UIDP(wSpriteShadowOffset)
        bra     @Skip2
@Skip:  jsr     DrawActor
@Skip2:  dec     a:ACTOR_TIMER,x
        beq     @Skip3
        rts

; ----------------------------------------------------------------------------
@Skip3:  stz     a:ACTOR_KIND,x
        rts

; ----------------------------------------------------------------------------
; kind $0B: big rainbow soap bubble (seen, p1)
ActorProc_0B_BigBubble:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_0B_BigBubble_State0
        .addr   ActorProc_0B_BigBubble_State1
        .addr   ActorProc_0B_BigBubble_State2
; ----------------------------------------------------------------------------
ActorProc_0B_BigBubble_State0:  tyx
        jsr     RandomizeActorPos
        rep     #$20
        .a16
        lda     #$0100
        sta     a:ACTOR_VX,x
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     #$0100
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_0B_BigBubble_State1:  tyx
        jsr     MoveActor
        lda     z:UIDP(wFrameCounter)
        and     #$01
        bne     @Skip
        jsr     DrawActorByBankMode
@Skip:  jsr     IsActorClicked
        bcs     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     #$08
        sta     a:ACTOR_FRAME,x
        lda     #$08
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_0B_BigBubble_State2:  tyx
        jsr     DrawActorByBankMode
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  stz     a:ACTOR_KIND,x
        rts

; ----------------------------------------------------------------------------
; kind $0C: butterfly with shadow (seen, p1)
ActorProc_0C_ButterflyShadowed:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_0C_ButterflyShadowed_State0
        .addr   ActorProc_0C_ButterflyShadowed_State1
; ----------------------------------------------------------------------------
ActorProc_0C_ButterflyShadowed_State0:  tyx
        jsr     RandomizeActorPos
        rep     #$20
        .a16
        lda     #$0100
        sta     a:ACTOR_VX,x
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     #$0080
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_0C_ButterflyShadowed_State1:  tyx
        jsr     IsActorClicked
        bcs     @Skip
        jsr     MoveActor
@Skip:  lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Skip3
        lda     a:ACTOR_FRAME,x
        clc
        adc     #$04
        cmp     #$0C
        bne     @Skip2
        lda     #$00
@Skip2:  sta     a:ACTOR_FRAME,x
@Skip3:  lda     a:ACTOR_VX+1,x
        bmi     @Skip4
        lda     #$BF
        sta     a:ACTOR_BANK,x
        bra     @Skip5
@Skip4:  lda     #$9F
        sta     a:ACTOR_BANK,x
@Skip5:  lda     #$10
        sta     z:UIDP(wSpriteShadowOffset)
        jsr     DrawActor
        stz     z:UIDP(wSpriteShadowOffset)
        rts

; ----------------------------------------------------------------------------
; kind $0D: never spawned: 4-sprite object crossing the screen fast (?)
ActorProc_0D_UnusedBigFlyer:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_0D_UnusedBigFlyer_State0
        .addr   ActorProc_0D_UnusedBigFlyer_State1
; ----------------------------------------------------------------------------
ActorProc_0D_UnusedBigFlyer_State0:  tyx
        rep     #$20
        .a16
        stz     a:ACTOR_X,x
        stz     a:ACTOR_Y,x
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     #$0400
        sta     a:ACTOR_VX,x
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     #$0080
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_0D_UnusedBigFlyer_State1:  tyx
        jsr     IsActorClicked
        bcs     @Skip
        jsr     MoveActor
@Skip:  lda     #$FE
        sta     z:UIDP(wSpriteAttr)
        lda     #$FF
        xba
        lda     #$E0
        ldy     #$FFD8
        jsr     SetSpriteAtActorOffset
        ldy     #$0100
        sty     z:UIDP(wSpriteTile)
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        beq     @Skip2
        lda     z:UIDP(wFrameCounter)
        and     #$02
        bne     @Skip2
        ldy     #$0104
        sty     z:UIDP(wSpriteTile)
@Skip2:  jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        sec
        sbc     #$0020
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$40
        sta     z:UIDP(wSpriteTile)
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        beq     @Skip3
        lda     z:UIDP(wFrameCounter)
        and     #$02
        bne     @Skip3
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0005
        sta     z:UIDP(wSpriteX)
        sep     #$20
@Skip3:  .a8
        jsr     DrawActorSprite
        lda     #$BE
        sta     z:UIDP(wSpriteAttr)
        lda     #$FF
        xba
        lda     #$E0
        ldy     #$0008
        jsr     SetSpriteAtActorOffset
        lda     #$00
        sta     z:UIDP(wSpriteTile)
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        beq     @Skip4
        lda     z:UIDP(wFrameCounter)
        and     #$02
        bne     @Skip4
        lda     #$04
        sta     z:UIDP(wSpriteTile)
@Skip4:  jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$40
        sta     z:UIDP(wSpriteTile)
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        beq     @Skip5
        lda     z:UIDP(wFrameCounter)
        and     #$02
        bne     @Skip5
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0005
        sta     z:UIDP(wSpriteX)
        sep     #$20
@Skip5:  .a8
        jsr     DrawActorSprite
        lda     #$BE
        sta     z:UIDP(wSpriteAttr)
        lda     #$80
        sta     z:UIDP(wSpriteTile)
        jsr     SetSpritePosFromActor
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     #$84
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
        lda     #$88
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
        lda     #$8C
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; kind $0E: never spawned: random-walking critter with 8-way frames (?)
ActorProc_0E_UnusedCrawler:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_0E_UnusedCrawler_State0
        .addr   ActorProc_0E_UnusedCrawler_State1
        .addr   ActorProc_0E_UnusedCrawler_State2
        .addr   ActorProc_0E_UnusedCrawler_State3
        .addr   ActorProc_0E_UnusedCrawler_State4
; ----------------------------------------------------------------------------
ActorProc_0E_UnusedCrawler_State0:  tyx
        jsr     RandomizeActorPos
        stz     a:ACTOR_DIR,x
        ldy     #$0080
        jsr     SetActorVelocity
        lda     #$3C
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_0E_UnusedCrawler_State1:  tyx
        jsr     MoveActor
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Skip
        lda     z:UIDP(wFrameCounter)
        lsr     a
        lsr     a
        and     #$01
        sta     a:ACTOR_FRAME,x
@Skip:  jsr     ActorProc_0E_UnusedCrawler_SetFramePtrs
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     #$04
        jsr     Random
        sta     a:ACTOR_FRAMES+1,x
        lda     #$02
        sta     a:ACTOR_FRAME,x
        lda     #$14
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_0E_UnusedCrawler_State2:  tyx
        jsr     ActorProc_0E_UnusedCrawler_SetFramePtrs
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     a:ACTOR_DIR,x
        inc     a
        and     #$07
        sta     a:ACTOR_DIR,x
        dec     a:ACTOR_FRAMES+1,x
        bpl     @Skip2
        lda     #$1E
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        bra     @Return
@Skip2:  lda     #$14
        sta     a:ACTOR_TIMER,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_0E_UnusedCrawler_State3:  tyx
        jsr     ActorProc_0E_UnusedCrawler_SetFramePtrs
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  ldy     #$0A00
        jsr     SetActorVelocity
        lda     #$07
        sta     a:ACTOR_TIMER,x
        lda     #$03
        sta     a:ACTOR_FRAME,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_0E_UnusedCrawler_State4:  tyx
        jsr     MoveActor
        lda     #$00
        xba
        lda     a:ACTOR_TIMER,x
        tay
        lda     ActorProc_0E_UnusedCrawler_FrameTable,y
        sta     a:ACTOR_HEIGHT,x
        jsr     ActorProc_0E_UnusedCrawler_SetFramePtrs
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$01
        sta     a:ACTOR_STATE,x
        lda     #$02
        sta     a:ACTOR_HEIGHT,x
        ldy     #$0080
        jsr     SetActorVelocity
        lda     #$3C
        jsr     Random
        sta     a:ACTOR_TIMER,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_0E_UnusedCrawler_FrameTable:  .byte   $04
        .byte   $06
        .byte   $08
        .byte   $0A
        .byte   $0C
        .byte   $0A
        .byte   $08
        .byte   $06
ActorProc_0E_UnusedCrawler_SetFramePtrs:  ldy     #$F0B8
        sty     z:UIDP(wActorVector)
        ldy     #$F0D8
        sty     z:UIDP(wActorPtr85)
        lda     #$01
        sta     z:UIDP(wActorVector+2)
        sta     z:UIDP(wActorPtr85+2)
        jsr     DrawActorDirFrame
        rts

; ----------------------------------------------------------------------------
; kind $0F: surface map 2 (spiders/moths set) x3: random walk, 8-way frames (?)
ActorProc_0F_SurfaceCrawlerA:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_0F_SurfaceCrawlerA_State0
        .addr   ActorProc_0F_SurfaceCrawlerA_State1
        .addr   ActorProc_0F_SurfaceCrawlerA_State2
        .addr   ActorProc_0F_SurfaceCrawlerA_State3
        .addr   ActorProc_0F_SurfaceCrawlerA_State4
; ----------------------------------------------------------------------------
ActorProc_0F_SurfaceCrawlerA_State0:  tyx
        jsr     RandomizeActorPos
        stz     a:ACTOR_DIR,x
        ldy     #$00C0
        jsr     SetActorVelocity
        lda     #$3C
        sta     a:ACTOR_TIMER,x
        lda     #$04
        sta     a:ACTOR_HEIGHT,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_0F_SurfaceCrawlerA_State1:  tyx
        jsr     MoveActor
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Skip
        lda     z:UIDP(wFrameCounter)
        lsr     a
        lsr     a
        and     #$01
        sta     a:ACTOR_FRAME,x
@Skip:  jsr     ActorProc_0F_SurfaceCrawlerA_SetFramePtrs
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     #$04
        jsr     Random
        sta     a:ACTOR_FRAMES+1,x
        lda     #$02
        sta     a:ACTOR_FRAME,x
        lda     #$14
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_0F_SurfaceCrawlerA_State2:  tyx
        jsr     ActorProc_0F_SurfaceCrawlerA_SetFramePtrs
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     a:ACTOR_DIR,x
        inc     a
        and     #$07
        sta     a:ACTOR_DIR,x
        dec     a:ACTOR_FRAMES+1,x
        bpl     @Skip3
        lda     a:ACTOR_DIR,x
        and     #$03
        bne     @Skip2
        lda     #$01
        sta     a:ACTOR_STATE,x
        lda     #$3C
        jsr     Random
        sta     a:ACTOR_TIMER,x
        ldy     #$00C0
        jsr     SetActorVelocity
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     #$1E
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        bra     @Return
@Skip3:  lda     #$14
        sta     a:ACTOR_TIMER,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_0F_SurfaceCrawlerA_State3:  tyx
        jsr     ActorProc_0F_SurfaceCrawlerA_SetFramePtrs
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  ldy     #$0800
        jsr     SetActorVelocity
        lda     #$09
        sta     a:ACTOR_TIMER,x
        lda     #$03
        sta     a:ACTOR_FRAME,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_0F_SurfaceCrawlerA_State4:  tyx
        jsr     MoveActor
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Skip
        lda     #$00
        xba
        lda     a:ACTOR_TIMER,x
        tay
        lda     ActorProc_0F_SurfaceCrawlerA_FrameTable,y
        sta     a:ACTOR_HEIGHT,x
@Skip:  jsr     ActorProc_0F_SurfaceCrawlerA_SetFramePtrs
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        bmi     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     #$01
        sta     a:ACTOR_STATE,x
        ldy     #$00C0
        jsr     SetActorVelocity
        lda     #$3C
        jsr     Random
        sta     a:ACTOR_TIMER,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_0F_SurfaceCrawlerA_FrameTable:  .byte   $04
        .byte   $07
        .byte   $0A
        .byte   $0D
        .byte   $10
        .byte   $13
        .byte   $10
        .byte   $0D
        .byte   $0A
        .byte   $07
ActorProc_0F_SurfaceCrawlerA_SetFramePtrs:  ldy     #$F0F8
        sty     z:UIDP(wActorVector)
        ldy     #$F118
        sty     z:UIDP(wActorPtr85)
        lda     #$01
        sta     z:UIDP(wActorVector+2)
        sta     z:UIDP(wActorPtr85+2)
        jsr     DrawActorDirFrame
        rts

; ----------------------------------------------------------------------------
; kind $10, $15: multi-sprite flyer: map 2 (moth) and kind $15 on map 7 (white butterfly) (?)
ActorProc_10_Butterfly:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_10_Butterfly_State0
        .addr   ActorProc_10_Butterfly_State1
; ----------------------------------------------------------------------------
ActorProc_10_Butterfly_State0:  tyx
        jsr     RandomizeActorPos
        rep     #$20
        .a16
        lda     #$0400
        sta     a:ACTOR_VX,x
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     #$0080
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_10_Butterfly_State1:  tyx
        jsr     IsActorClicked
        bcs     @Skip
        jsr     MoveActor
@Skip:  lda     #$20
        sta     z:UIDP(wSpriteShadowOffset)
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Skip2
        inc     a:ACTOR_FRAME,x
@Skip2:  lda     #$00
        xba
        lda     a:ACTOR_FRAME,x
        lsr     a
        lsr     a
        and     #$0F
        tay
        lda     ActorProc_10_Butterfly_TileTable,y
        sta     z:UIDP(wSpriteTile)
        lda     #$01
        sta     z:UIDP(wSpriteTileHigh)
        lda     a:ACTOR_VX+1,x
        bmi     @Skip3
        lda     #$BF
        sta     z:UIDP(wSpriteAttr)
        lda     #$00
        xba
        lda     #$00
        ldy     #$FFE0
        jsr     SetSpriteAtActorOffset
        bra     @Skip4
@Skip3:  lda     #$9F
        sta     z:UIDP(wSpriteAttr)
        lda     #$FF
        xba
        lda     #$E0
        ldy     #$FFE0
        jsr     SetSpriteAtActorOffset
@Skip4:  jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteAttr)
        eor     #$40
        sta     z:UIDP(wSpriteAttr)
        jsr     DrawActorSprite
        lda     a:ACTOR_VX+1,x
        bmi     @Skip5
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        bra     @Skip6
@Skip5:  rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
@Skip6:  .a8
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$04
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        sec
        sbc     #$0020
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteAttr)
        eor     #$40
        sta     z:UIDP(wSpriteAttr)
        jsr     DrawActorSprite
        stz     z:UIDP(wSpriteShadowOffset)
        rts

; ----------------------------------------------------------------------------
ActorProc_10_Butterfly_TileTable:  .byte   $80
        .byte   $88
        .byte   $C0
        .byte   $C8
        .byte   $80
        .byte   $88
        .byte   $C0
        .byte   $C8
        .byte   $80
        .byte   $80
        .byte   $80
        .byte   $80
        .byte   $80
        .byte   $80
        .byte   $80
        .byte   $80
; kind $11: hornet/wasp (seen, p1)
ActorProc_11_Hornet:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_11_Hornet_State0
        .addr   ActorProc_11_Hornet_State1
; ----------------------------------------------------------------------------
ActorProc_11_Hornet_State0:  tyx
        jsr     RandomizeActorPos
        rep     #$20
        .a16
        lda     #$0400
        sta     a:ACTOR_VX,x
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     #$0080
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_11_Hornet_State1:  tyx
        jsr     IsActorClicked
        bcs     @Skip
        jsr     MoveActor
@Skip:  lda     #$20
        sta     z:UIDP(wSpriteShadowOffset)
        lda     a:ACTOR_VX+1,x
        bmi     @Skip2
        lda     #$BF
        sta     z:UIDP(wSpriteAttr)
        bra     @Skip3
@Skip2:  lda     #$9F
        sta     z:UIDP(wSpriteAttr)
@Skip3:  lda     #$FF
        xba
        lda     #$F0
        ldy     #$FFBC
        jsr     SetSpriteAtActorOffset
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Skip4
        inc     a:ACTOR_FRAME,x
@Skip4:  lda     a:ACTOR_FRAME,x
        asl     a
        asl     a
        and     #$04
        clc
        adc     #$88
        sta     z:UIDP(wSpriteTile)
        lda     #$01
        sta     z:UIDP(wSpriteTileHigh)
        jsr     DrawActorSprite
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$40
        sta     z:UIDP(wSpriteTile)
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        lda     z:UIDP(wSpriteAttr)
        eor     #$40
        sta     z:UIDP(wSpriteAttr)
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0028
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        lda     z:UIDP(wSpriteTile)
        sec
        sbc     #$40
        sta     z:UIDP(wSpriteTile)
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        jsr     SetSpritePosFromActor
        lda     #$C0
        sta     z:UIDP(wSpriteTile)
        lda     a:ACTOR_VX+1,x
        bmi     @Skip5
        lda     #$BF
        sta     a:ACTOR_BANK,x
        bra     @Skip6
@Skip5:  lda     #$9F
        sta     a:ACTOR_BANK,x
@Skip6:  jsr     DrawActorSprite
        lda     a:ACTOR_VX+1,x
        bmi     @Skip7
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        bra     @Skip8
@Skip7:  rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
@Skip8:  .a8
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$04
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        stz     z:UIDP(wSpriteShadowOffset)
        rts

; ----------------------------------------------------------------------------
; kind $12, $13: clickable crawler with sfx: $12 = green stink bug, map 1 x2; $13 = ladybug, x3 on map 5
ActorProc_12_StinkBug:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_12_StinkBug_State0
        .addr   ActorProc_12_StinkBug_State1
        .addr   ActorProc_12_StinkBug_State2
        .addr   ActorProc_12_StinkBug_State3
        .addr   ActorProc_12_StinkBug_State4
        .addr   ActorProc_12_StinkBug_State5
; ----------------------------------------------------------------------------
ActorProc_12_StinkBug_State0:  tyx
        jsr     RandomizeActorPos
        stz     a:ACTOR_DIR,x
        ldy     #$00C0
        jsr     SetActorVelocity
        lda     #$3C
        sta     a:ACTOR_TIMER,x
        lda     #$04
        sta     a:ACTOR_HEIGHT,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_12_StinkBug_State1:  tyx
        jsr     MoveActor
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Skip
        lda     z:UIDP(wFrameCounter)
        lsr     a
        lsr     a
        and     #$01
        sta     a:ACTOR_FRAME,x
@Skip:  jsr     IsActorClicked
        bcc     @Skip2
        lda     #$4E
        jsl     PlaySfx3
        lda     #$78
        sta     a:ACTOR_TIMER,x
        lda     #$80
        sta     a:ACTOR_FRAME,x
        lda     #$05
        sta     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
@Skip2:  jsr     ActorProc_12_StinkBug_SetFramePtrs
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip3
        rts

; ----------------------------------------------------------------------------
@Skip3:  lda     #$04
        jsr     Random
        sta     a:ACTOR_0B,x
        lda     #$14
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_12_StinkBug_State2:  tyx
        jsr     ActorProc_12_StinkBug_SetFramePtrs
        jsr     IsActorClicked
        bcc     @Skip
        lda     #$4E
        jsl     PlaySfx3
        lda     #$78
        sta     a:ACTOR_TIMER,x
        lda     #$80
        sta     a:ACTOR_FRAME,x
        lda     #$05
        sta     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     a:ACTOR_DIR,x
        inc     a
        and     #$07
        sta     a:ACTOR_DIR,x
        dec     a:ACTOR_0B,x
        bpl     @Skip4
        lda     a:ACTOR_DIR,x
        clc
        adc     #$02
        and     #$03
        beq     @Skip3
        lda     #$01
        sta     a:ACTOR_STATE,x
        lda     #$3C
        jsr     Random
        sta     a:ACTOR_TIMER,x
        ldy     #$00C0
        jsr     SetActorVelocity
        rts

; ----------------------------------------------------------------------------
@Skip3:  lda     #$1E
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        bra     @Return
@Skip4:  lda     #$14
        sta     a:ACTOR_TIMER,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_12_StinkBug_State3:  tyx
        jsr     ActorProc_12_StinkBug_SetFramePtrs
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  ldy     #$0400
        jsr     SetActorVelocity
        lda     #$1E
        sta     a:ACTOR_TIMER,x
        lda     #$10
        sta     a:ACTOR_HEIGHT,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_12_StinkBug_State4:  tyx
        jsr     MoveActor
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Skip
        lda     z:UIDP(wFrameCounter)
        lsr     a
        and     #$01
        clc
        adc     #$02
        sta     a:ACTOR_FRAME,x
@Skip:  jsr     ActorProc_12_StinkBug_SetFramePtrs
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     #$01
        sta     a:ACTOR_STATE,x
        lda     #$04
        sta     a:ACTOR_HEIGHT,x
        ldy     #$00C0
        jsr     SetActorVelocity
        lda     #$3C
        jsr     Random
        sta     a:ACTOR_TIMER,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_12_StinkBug_State5:  tyx
        lda     z:UIDP(wFrameCounter)
        asl     a
        asl     a
        asl     a
        and     #$20
        ora     #$9E
        sta     a:ACTOR_BANK,x
        jsr     DrawActor
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  stz     a:ACTOR_DIR,x
        ldy     #$00C0
        jsr     SetActorVelocity
        lda     #$3C
        sta     a:ACTOR_TIMER,x
        lda     #$04
        sta     a:ACTOR_HEIGHT,x
        lda     #$01
        sta     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_12_StinkBug_SetFramePtrs:  ldy     #$F138
        sty     z:UIDP(wActorVector)
        ldy     #$F158
        sty     z:UIDP(wActorPtr85)
        lda     #$01
        sta     z:UIDP(wActorVector+2)
        sta     z:UIDP(wActorPtr85+2)
        jsr     DrawActorDirFrame
        rts

; ----------------------------------------------------------------------------
; kind $14: never spawned: walker that reads the nest/trail scent maps (?)
ActorProc_14_ScentFollower:
        jsr     ActorProc_14_ScentFollower_Draw
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_14_ScentFollower_State0
        .addr   ActorProc_14_ScentFollower_State1
        .addr   ActorProc_14_ScentFollower_State2
        .addr   ActorProc_14_ScentFollower_State3
        .addr   ActorProc_14_ScentFollower_State4
; ----------------------------------------------------------------------------
ActorProc_14_ScentFollower_State0:  tyx
        jsr     RandomizeActorPos
        rep     #$20
        .a16
        lda     #$00C0
        sta     a:ACTOR_VX,x
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     #$0040
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        lda     #$02
        sta     a:ACTOR_FRAME,x
        lda     #$C8
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_14_ScentFollower_State1:  tyx
        jsr     MoveActor
        jsr     ActorProc_14_ScentFollower_Draw
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Skip
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sep     #$20
        .a8
        sta     z:UIDP(wScratch69)
        rep     #$20
        .a16
        lda     a:ACTOR_Y,x
        clc
        adc     #$0018
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sep     #$20
        .a8
        sta     z:UIDP(wScratch6A)
        phx
        jsr     ActorProc_14_ScentFollower_CellIndex
        lda     #$00
        sta     wBlackNestScent,x
        sta     wRedNestScent,x
        sta     wBlackTrailScent,x
        sta     wRedTrailScent,x
        plx
@Skip:  jsr     IsActorClicked
        bcc     @Return
        dec     a:ACTOR_FRAME,x
        lda     #$0F
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_14_ScentFollower_State2:  tyx
        jsr     ActorProc_14_ScentFollower_Draw
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$78
        sta     a:ACTOR_TIMER,x
        dec     a:ACTOR_FRAME,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_14_ScentFollower_State3:  tyx
        jsr     ActorProc_14_ScentFollower_Draw
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$0F
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_FRAME,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_14_ScentFollower_State4:  tyx
        jsr     ActorProc_14_ScentFollower_Draw
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  rep     #$20
        .a16
        lda     a:ACTOR_VX,x
        eor     #$FFFF
        inc     a
        sta     a:ACTOR_VX,x
        sep     #$20
        .a8
        inc     a:ACTOR_FRAME,x
        lda     #$01
        sta     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_14_ScentFollower_CellIndex:  lda     z:UIDP(wScratch6A)
        lsr     a
        xba
        lda     z:UIDP(wScratch69)
        asl     a
        rep     #$20
        .a16
        lsr     a
        lsr     a
        sep     #$20
        .a8
        tax
        rts

; ----------------------------------------------------------------------------
ActorProc_14_ScentFollower_Draw:  lda     #$00
        xba
        lda     #$00
        ldy     #$FFE0
        jsr     SetSpriteAtActorOffset
        ldy     #$01C0
        sty     z:UIDP(wSpriteTile)
        lda     a:ACTOR_VX+1,x
        bpl     @Skip
        lda     #$9F
        sta     z:UIDP(wSpriteAttr)
        bra     @Skip2
@Skip:  lda     #$BF
        sta     z:UIDP(wSpriteAttr)
@Skip2:  jsr     DrawActorSprite
        lda     #$C4
        sta     z:UIDP(wSpriteTile)
        lda     a:ACTOR_VX+1,x
        bpl     @Skip3
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        bra     @Skip4
@Skip3:  rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
@Skip4:  .a8
        jsr     DrawActorSprite
        lda     #$CC
        sta     z:UIDP(wSpriteTile)
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        lda     #$C8
        sta     z:UIDP(wSpriteTile)
        lda     a:ACTOR_VX+1,x
        bpl     @Skip5
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        bra     @Skip6
@Skip5:  rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
@Skip6:  .a8
        jsr     DrawActorSprite
        lda     #$8E
        sta     z:UIDP(wSpriteTile)
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        sec
        sbc     #$0008
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     a:ACTOR_VX+1,x
        bpl     @Skip7
        lda     #$1F
        sta     z:UIDP(wSpriteAttr)
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0010
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        bra     @Skip8
@Skip7:  lda     #$3F
        sta     z:UIDP(wSpriteAttr)
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
@Skip8:  .a8
        jsr     DrawActorSprite
        lda     #$AE
        sta     z:UIDP(wSpriteTile)
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        clc
        adc     #$0010
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        lda     a:ACTOR_VX+1,x
        bpl     @Skip9
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0010
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        bra     @Skip10
@Skip9:  rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0010
        sta     z:UIDP(wSpriteX)
        sep     #$20
@Skip10:  .a8
        lda     a:ACTOR_FRAME,x
        asl     a
        clc
        adc     #$A8
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        sec
        sbc     #$0010
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteTile)
        sec
        sbc     #$20
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; kind $17: firefly (seen, p1)
ActorProc_17_Firefly:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_17_Firefly_State0
        .addr   ActorProc_17_Firefly_State1
; ----------------------------------------------------------------------------
ActorProc_17_Firefly_State0:  tyx
        jsr     RandomizeActorPos
        stz     a:ACTOR_DIR,x
        ldy     #$0200
        jsr     SetActorVelocity
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_17_Firefly_State1:  tyx
        jsr     IsActorClicked
        bcs     @Skip
        jsr     MoveActor
@Skip:  lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Skip3
        lda     z:UIDP(wFrameCounter)
        and     #$3E
        bne     @Skip2
        lda     #$03
        jsr     Random
        dec     a
        clc
        adc     a:ACTOR_DIR,x
        and     #$07
        sta     a:ACTOR_DIR,x
        ldy     #$0200
        jsr     SetActorVelocity
@Skip2:  lda     z:UIDP(wFrameCounter)
        lsr     a
        and     #$01
        sta     a:ACTOR_FRAME,x
@Skip3:  ldy     #$F178
        sty     z:UIDP(wActorVector)
        ldy     #$F188
        sty     z:UIDP(wActorPtr85)
        lda     #$01
        sta     z:UIDP(wActorVector+2)
        sta     z:UIDP(wActorPtr85+2)
        jsr     DrawActorDirFrame
        rts

; ----------------------------------------------------------------------------
        .byte   $F0
        .byte   $E5
        .byte   $E0
        .byte   $E5
        .byte   $F0
        .byte   $FB
        .byte   $00
        .byte   $FB
        .byte   $00
        .byte   $FB
        .byte   $F0
        .byte   $E5
        .byte   $E0
        .byte   $E5
        .byte   $F0
        .byte   $FB
; kind $18: win cutscene mode $32 / yard flight: bobbing winged ant
ActorProc_18_MatingFlightAnt:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_18_MatingFlightAnt_State0
        .addr   ActorProc_18_MatingFlightAnt_State1
        .addr   ActorProc_18_MatingFlightAnt_State2
; ----------------------------------------------------------------------------
ActorProc_18_MatingFlightAnt_State0:  tyx
        rep     #$20
        .a16
        lda     a:ACTOR_Y,x
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_18_MatingFlightAnt_State1:  tyx
        lda     z:UIDP(wFrameCounter)
        and     #$01
        bne     @Skip
        dec     a:ACTOR_VY,x
@Skip:  jsr     ActorProc_18_MatingFlightAnt_Draw
        lda     a:ACTOR_VY,x
        cmp     #$69
        bcc     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_18_MatingFlightAnt_State2:  tyx
        jsr     ActorProc_18_MatingFlightAnt_Draw
        rts

; ----------------------------------------------------------------------------
ActorProc_18_MatingFlightAnt_Draw:  lda     #$04
        ldy     #$0008
        jsr     ActorBobSin
        jsr     DrawActor
        lda     #$80
        jsr     DrawActorSpriteFlicker
        rts

; ----------------------------------------------------------------------------
; kind $19: win cutscene mode $32: the smaller winged ant (male) flying beside the queen, scaled by a Mode 7 sine (d1_marriage_mating_flight)
ActorProc_19_MatingFlightMale:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_19_MatingFlightMate_State0
        .addr   ActorProc_19_MatingFlightMate_State1
        .addr   ActorProc_19_MatingFlightMate_State2
; ----------------------------------------------------------------------------
ActorProc_19_MatingFlightMate_State0:  tyx
        rep     #$20
        .a16
        lda     a:ACTOR_Y,x
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_19_MatingFlightMate_State1:  tyx
        lda     z:UIDP(wFrameCounter)
        and     #$01
        bne     @Skip
        dec     a:ACTOR_VY,x
@Skip:  jsr     ActorProc_19_MatingFlightMate_Draw
        lda     a:ACTOR_VY,x
        cmp     #$65
        bcc     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_19_MatingFlightMate_State2:  tyx
        jsr     ActorProc_19_MatingFlightMate_Draw
        rts

; ----------------------------------------------------------------------------
ActorProc_19_MatingFlightMate_Draw:  lda     #$06
        ldy     #$0004
        jsr     ActorBobSin
        jsr     DrawActor
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0004
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     #$88
        jsr     DrawActorSpriteFlicker
        rts

; ----------------------------------------------------------------------------
DrawActorSpriteFlicker:  sta     z:UIDP(wScratch69)
        lda     z:UIDP(wFrameCounter)
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        and     #$40
        clc
        adc     z:UIDP(wScratch69)
        sta     z:UIDP(wSpriteTile)
        lda     #$18
        sta     z:UIDP(wSpriteAttr)
        jsr     DrawActorSprite
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$04
        sta     z:UIDP(wSpriteTile)
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        jsr     DrawActorSprite
ActorBobSin:  clc
        adc     a:ACTOR_DIR,x
        sta     a:ACTOR_DIR,x
        jsl     Mode7_ScaledSin
        rep     #$20
        .a16
        clc
        adc     a:ACTOR_VY,x
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; kind $63: title mode $0D: winged ant flying across the intro sky
ActorProc_63_TitleFlyingAnt:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_63_TitleFlyingAnt_State0
        .addr   ActorProc_63_TitleFlyingAnt_State1
; ----------------------------------------------------------------------------
ActorProc_63_TitleFlyingAnt_State0:  tyx
        stz     a:ACTOR_DIR,x
        stz     a:ACTOR_XFRAC,x
        stz     a:ACTOR_YFRAC,x
        rep     #$20
        .a16
        lda     #$0300
        sta     a:ACTOR_VX,x
        sep     #$20
        .a8
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_63_TitleFlyingAnt_State1:  tyx
        ldy     a:ACTOR_VX,x
        lda     a:ACTOR_DIR,x
        jsl     Mode7_ScaledSin
        rep     #$20
        .a16
        clc
        adc     a:ACTOR_VX,x
        eor     #$FFFF
        inc     a
        sep     #$20
        .a8
        clc
        adc     a:ACTOR_XFRAC,x
        sta     a:ACTOR_XFRAC,x
        lda     #$FF
        xba
        rep     #$20
        .a16
        adc     a:ACTOR_X,x
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     a:ACTOR_Y,x
        sec
        sbc     #$0001
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        jsr     ActorProc_63_TitleFlyingAnt_DrawBlink
        lda     a:ACTOR_DIR,x
        clc
        adc     #$08
        sta     a:ACTOR_DIR,x
        rep     #$20
        .a16
        lda     a:ACTOR_VX,x
        sec
        sbc     #$0004
        cmp     #$0003
        bcs     @Skip
        lda     #$0003
@Skip:  sta     a:ACTOR_VX,x
        sep     #$20
        .a8
        lda     a:ACTOR_Y,x
        cmp     #$20
        bcc     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  stz     a:ACTOR_KIND,x
        rts

; ----------------------------------------------------------------------------
ActorProc_63_TitleFlyingAnt_DrawBlink:  jsr     DrawActor
        lda     z:UIDP(wFrameCounter)
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        and     #$40
        clc
        adc     #$88
        sta     z:UIDP(wSpriteTile)
        lda     #$18
        sta     z:UIDP(wSpriteAttr)
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0004
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$04
        sta     z:UIDP(wSpriteTile)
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
; kind $1A: win cutscene mode $32: sky/cloud band, 4 sprites at y=0 from win/clouds ($16:D56A, VRAM $4000) above the Mode 7 fields
ActorProc_1A_MatingFlightClouds:
        ldy     #$0000
        sty     z:UIDP(wSpriteX)
        sty     z:UIDP(wSpriteY)
        ldy     #$0100
        sty     z:UIDP(wSpriteTile)
        lda     #$99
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
        ldy     #$0108
        sty     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0040
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        ldy     #$0180
        sty     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0040
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        ldy     #$0188
        sty     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; kind $1B: surface map 4 / house sections x2: cockroach
ActorProc_1B_Cockroach:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_1B_IndoorBugA_State0
        .addr   ActorProc_1B_IndoorBugA_State1
        .addr   ActorProc_1B_IndoorBugA_State2
        .addr   ActorProc_1B_IndoorBugA_State3
; ----------------------------------------------------------------------------
ActorProc_1B_IndoorBugA_State0:  tyx
        jsr     RandomizeActorPos
        stz     a:ACTOR_DIR,x
        ldy     #$0400
        jsr     SetActorVelocity
        lda     #$1E
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_1B_IndoorBugA_State1:  tyx
        jsr     MoveActor
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Skip
        lda     z:UIDP(wFrameCounter)
        lsr     a
        and     #$01
        sta     a:ACTOR_FRAME,x
@Skip:  jsr     ActorProc_1B_IndoorBugA_SetFramePtrs
        jsr     IsActorClicked
        bcc     ActorProc_1B_IndoorBugA_StepAnim
        lda     #$0F
        sta     a:ACTOR_FRAMES+1,x
        lda     #$0A
        sta     a:ACTOR_TIMER,x
        lda     #$03
        sta     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_1B_IndoorBugA_StepAnim:  .a8
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$03
        jsr     Random
        sta     a:ACTOR_FRAMES+1,x
        lda     #$0A
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_1B_IndoorBugA_State2:  tyx
        jsr     ActorProc_1B_IndoorBugA_SetFramePtrs
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     a:ACTOR_DIR,x
        inc     a
        and     #$07
        sta     a:ACTOR_DIR,x
        dec     a:ACTOR_FRAMES+1,x
        bpl     @Skip2
        ldy     #$0400
        jsr     SetActorVelocity
        lda     #$1E
        sta     a:ACTOR_TIMER,x
        dec     a:ACTOR_STATE,x
        bra     @Return
@Skip2:  lda     #$0A
        sta     a:ACTOR_TIMER,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_1B_IndoorBugA_State3:  tyx
        jsr     ActorProc_1B_IndoorBugA_SetFramePtrs
        lda     a:ACTOR_DIR,x
        inc     a
        and     #$07
        sta     a:ACTOR_DIR,x
        dec     a:ACTOR_FRAMES+1,x
        bpl     @Return
        ldy     #$0400
        jsr     SetActorVelocity
        lda     #$1E
        sta     a:ACTOR_TIMER,x
        lda     #$01
        sta     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_1B_IndoorBugA_SetFramePtrs:  ldy     #$F198
        sty     z:UIDP(wActorVector)
        ldy     #$F1A8
        sty     z:UIDP(wActorPtr85)
        lda     #$01
        sta     z:UIDP(wActorVector+2)
        sta     z:UIDP(wActorPtr85+2)
        jsr     DrawActorDirFrame
        rts

; ----------------------------------------------------------------------------
; kind $1C: small bug in the house room (seen, p1)
ActorProc_1C_HouseBug:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_1C_HouseBug_State0
        .addr   ActorProc_1C_HouseBug_State1
        .addr   ActorProc_1C_HouseBug_State2
; ----------------------------------------------------------------------------
ActorProc_1C_HouseBug_State0:  tyx
        jsr     RandomizeActorPos
        ldy     #$0380
        jsr     SetActorVelocity
        stz     a:ACTOR_DIR,x
        lda     #$50
        sta     a:ACTOR_TIMER,x
        lda     #$02
        sta     a:ACTOR_HEIGHT,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_1C_HouseBug_State1:  tyx
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Skip
        lda     z:UIDP(wFrameCounter)
        lsr     a
        lsr     a
        and     #$03
        clc
        adc     #$02
        sta     a:ACTOR_FRAME,x
@Skip:  jsr     ActorProc_1C_HouseBug_SetFramePtrs
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     #$06
        sta     a:ACTOR_TIMER,x
        lda     #$10
        sta     a:ACTOR_HEIGHT,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_1C_HouseBug_State2:  tyx
        jsr     MoveActor
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Skip
        lda     z:UIDP(wFrameCounter)
        lsr     a
        and     #$01
        sta     a:ACTOR_FRAME,x
@Skip:  jsr     ActorProc_1C_HouseBug_SetFramePtrs
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     #$0A
        jsr     Random
        bne     @Skip3
        lda     #$02
        sta     a:ACTOR_HEIGHT,x
        lda     #$5A
        sta     a:ACTOR_TIMER,x
        dec     a:ACTOR_STATE,x
        bra     @Return
@Skip3:  lda     #$03
        jsr     Random
        dec     a
        clc
        adc     a:ACTOR_DIR,x
        and     #$07
        sta     a:ACTOR_DIR,x
        ldy     #$0380
        jsr     SetActorVelocity
        lda     #$06
        sta     a:ACTOR_TIMER,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_1C_HouseBug_SetFramePtrs:  ldy     #$F1B8
        sty     z:UIDP(wActorVector)
        ldy     #$F1E8
        sty     z:UIDP(wActorPtr85)
        lda     #$01
        sta     z:UIDP(wActorVector+2)
        sta     z:UIDP(wActorPtr85+2)
        jsr     DrawActorDirFrame
        rts

; ----------------------------------------------------------------------------
; kind $1D: the player's yellow ant
ActorProc_1D_YellowAnt:
        lda     a:ABS16(wEndFlags)
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     a:ABS16(wSimTaskState)
        beq     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  jsr     ActorProc_1D_YellowAnt_CheckSelf
        lda     a:ABS16(wYellowStatusEvent)
        bmi     @Skip3
        beq     @Skip3
        sta     a:ACTOR_STATE,x
        xba
        lda     #$00
        xba
        tay
        lda     YellowAntStateTimers,y
        sta     a:ACTOR_TIMER,x
        lda     #$FF
        sta     a:ABS16(wYellowStatusEvent)
        stz     a:ACTOR_FRAME,x
@Skip3:  txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_1D_YellowAnt_State0
        .addr   ActorProc_1D_YellowAnt_State1
        .addr   ActorProc_1D_YellowAnt_State2
        .addr   ActorProc_1D_YellowAnt_State3
        .addr   ActorProc_1D_YellowAnt_State4
        .addr   ActorProc_1D_YellowAnt_State5
        .addr   ActorProc_1D_YellowAnt_State6
        .addr   ActorProc_1D_YellowAnt_State7
        .addr   ActorProc_1D_YellowAnt_State8
        .addr   ActorProc_1D_YellowAnt_State9
; ----------------------------------------------------------------------------
; ACTOR_TIMER for each ACTOR_STATE (wYellowStatusEvent) of the yellow ant status actor
YellowAntStateTimers:
        .byte   $00, $00, $00, $00, $64, $64, $64, $28, $28, $28
ActorProc_1D_YellowAnt_CheckSelf:  .a8
        lda     a:ACTOR_HEIGHT,x
        cmp     a:ABS16(wYellowKind)
        bne     @Skip2
        lda     a:ABS16(wYellowLayer)
        cmp     a:ACTOR_DIR,x
        bne     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  sta     a:ACTOR_DIR,x
@Skip2:  jsr     YellowAntPosToActor
        rts

; ----------------------------------------------------------------------------
ActorProc_1D_YellowAnt_State0:  tyx
        jsr     YellowAntPosToActor
        stz     z:UIDP(wYellowCarrySpriteAttr)
        stz     a:ACTOR_XFRAC,x
        stz     a:ACTOR_YFRAC,x
        stz     a:ACTOR_FRAME,x
        stz     a:ABS16(wYellowStatusEvent)
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_1D_YellowAnt_State1:  tyx
        jsr     YellowAntPosToTarget
        jsr     ActorStepTowardTarget
        beq     @Skip
        lda     z:UIDP(wFrameCounter)
        lsr     a
        and     #$01
        sta     a:ACTOR_FRAME,x
        bra     @Skip3
@Skip:  lda     a:ABS16(wYellowKind)
        and     #$08
        bne     @Skip2
        lda     z:UIDP(wFrameCounter)
        lsr     a
        lsr     a
        lsr     a
        and     #$01
        clc
        adc     #$02
        sta     a:ACTOR_FRAME,x
        bra     @Skip3
@Skip2:  stz     a:ACTOR_FRAME,x
@Skip3:  jsr     ActorProc_1D_YellowAnt_IfOnLayer2
        lda     a:ABS16(wYellowKind)
        bne     @Skip4
        lda     #$02
        sta     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Yellow ant in a fight (kind $70): wYellowWinChance = (energy + black pop - red pop)/8
; + YellowFightOddsTable[wFightClassPair], at least 0; the fight costs 10 energy (min 1).
@Skip4:  cmp     #YA_KIND_FIGHTING
        bne     @Return
        rep     #$20
        .a16
        ldy     a:ABS16(wFightClassPair)
        lda     f:wYellowEnergy
        clc
        adc     f:wBlackPopulation
        sec
        sbc     f:wRedPopulation
        cmp     #$8000
        ror     a
        cmp     #$8000
        ror     a
        cmp     #$8000
        ror     a
        clc
        adc     YellowFightOddsTable,y
        bpl     @Skip5
        lda     #$0000
@Skip5:  sta     a:ABS16(wYellowWinChance)
        sep     #$20
        .a8
        lda     f:wYellowEnergy
        sec
        sbc     #FIGHT_ENERGY_COST
        bpl     @Skip6
        lda     #$01
@Skip6:  sta     f:wYellowEnergy
        lda     #$03
        sta     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
@Return:  rts

; ----------------------------------------------------------------------------
; Base win chance (percent) by yellow class (row) vs opponent class (column):
; worker, soldier, breeder, queen (class table $02:C28F).
YellowFightOddsTable:
        .word   25, 10, 35, 0 ; worker
        .word   40, 25, 40, 5 ; soldier
        .word   15, 10, 25, 15 ; breeder
        .word   30, 25, 15, 15 ; queen
ActorProc_1D_YellowAnt_State2:  tyx
        lda     a:ABS16(wYellowKind)
        beq     @Skip
        stz     z:UIDP(wYellowCarrySpriteAttr)
        stz     a:ACTOR_FRAME,x
        stz     a:ABS16(wYellowStatusEvent)
        jsr     ActorProc_1D_YellowAnt_IfOnLayer2
        lda     #$01
        sta     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
@Skip:  jsr     YellowAntPosToActor
        lda     a:ABS16(wYellowHeading)
        lsr     a
        clc
        adc     #$70
        sta     z:UIDP(wYellowGfxFrame)
        jsr     ActorProc_1D_YellowAnt_IfOnLayer
        rts

; ----------------------------------------------------------------------------
ActorProc_1D_YellowAnt_State3:  tyx
        jsr     YellowAntPosToActor
        lda     z:UIDP(wFrameCounter)
        and     #$03
        bne     @Skip2
        lda     a:ACTOR_FRAME,x
        inc     a
        cmp     #$06
        bcc     @Skip
        lda     #$00
@Skip:  sta     a:ACTOR_FRAME,x
@Skip2:  lda     a:ACTOR_FRAME,x
        clc
        adc     #$0A
        sta     z:UIDP(wYellowGfxFrame)
        jsr     ActorProc_1D_YellowAnt_IfOnLayer
        lda     a:ABS16(wMouseConnected)
        bne     @Skip4
        lda     z:UIDP(wJoyPressed)
        ora     z:UIDP(wJoyPressed+1)
        bpl     @Skip3
        inc     a:ABS16(wYellowWinChance)
@Skip3:  bra     @Skip5
@Skip4:  lda     a:ABS16(wMouseButtonsPressed)
        beq     @Skip5
        inc     a:ABS16(wYellowWinChance)
@Skip5:  lda     a:ABS16(wYellowKind)
        cmp     #$70
        beq     @Return
        stz     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_1D_YellowAnt_State4:  tyx
        jsr     YellowAntPosToActor
        lda     z:UIDP(wFrameCounter)
        and     #$03
        bne     @Skip
        lda     a:ACTOR_FRAME,x
        inc     a
        and     #$03
        sta     a:ACTOR_FRAME,x
@Skip:  lda     a:ACTOR_FRAME,x
        clc
        adc     #$88
        sta     z:UIDP(wYellowGfxFrame)
        jsr     ActorProc_1D_YellowAnt_IfOnLayer
        dec     a:ACTOR_TIMER,x
        bne     @Return
        stz     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_1D_YellowAnt_State5:  tyx
        jsr     YellowAntPosToActor
        lda     z:UIDP(wFrameCounter)
        and     #$07
        bne     @Skip
        lda     a:ACTOR_FRAME,x
        inc     a
        and     #$01
        sta     a:ACTOR_FRAME,x
@Skip:  lda     a:ACTOR_FRAME,x
        clc
        adc     #$8E
        sta     z:UIDP(wYellowGfxFrame)
        jsr     ActorProc_1D_YellowAnt_IfOnLayer
        dec     a:ACTOR_TIMER,x
        bne     @Return
        stz     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_1D_YellowAnt_State6:  tyx
        jsr     YellowAntPosToActor
        lda     z:UIDP(wFrameCounter)
        and     #$07
        bne     @Skip
        lda     a:ACTOR_FRAME,x
        inc     a
        and     #$01
        sta     a:ACTOR_FRAME,x
@Skip:  lda     a:ACTOR_FRAME,x
        clc
        adc     #$08
        sta     z:UIDP(wYellowGfxFrame)
        jsr     ActorProc_1D_YellowAnt_IfOnLayer
        dec     a:ACTOR_TIMER,x
        bne     @Return
        stz     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_1D_YellowAnt_State7:  tyx
        jsr     YellowAntPosToActor
        lda     z:UIDP(wFrameCounter)
        and     #$03
        bne     @Skip
        lda     a:ACTOR_FRAME,x
        inc     a
        and     #$01
        sta     a:ACTOR_FRAME,x
@Skip:  lda     a:ACTOR_FRAME,x
        clc
        adc     #$8C
        sta     z:UIDP(wYellowGfxFrame)
        jsr     ActorProc_1D_YellowAnt_IfOnLayer
        dec     a:ACTOR_TIMER,x
        bne     @Return
        stz     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_1D_YellowAnt_State8:  tyx
        jsr     YellowAntPosToActor
        lda     z:UIDP(wFrameCounter)
        and     #$03
        bne     @Skip
        lda     a:ACTOR_FRAME,x
        inc     a
        and     #$01
        sta     a:ACTOR_FRAME,x
@Skip:  lda     a:ACTOR_FRAME,x
        clc
        adc     #$74
        sta     z:UIDP(wYellowGfxFrame)
        jsr     ActorProc_1D_YellowAnt_IfOnLayer
        dec     a:ACTOR_TIMER,x
        bne     @Return
        stz     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_1D_YellowAnt_State9:  tyx
        jsr     YellowAntPosToActor
        lda     #$00
        xba
        lda     a:ABS16(wYellowHeading)
        and     #$07
        tay
        lda     ActorProc_1D_YellowAnt_DirFrameTable,y
        clc
        adc     #$7C
        sta     z:UIDP(wYellowGfxFrame)
        lda     ActorProc_1D_YellowAnt_DirFlipTable,y
        ora     #$9B
        sta     z:UIDP(wSpriteAttr)
        ldy     #$00C0
        sty     z:UIDP(wSpriteTile)
        lda     #$FF
        xba
        lda     #$F8
        ldy     #$FFF8
        jsr     SetSpriteAtActorOffset
        jsr     DrawActorSprite
        jsr     ActorProc_1D_YellowAnt_DrainQueue
        dec     a:ACTOR_TIMER,x
        bne     @Return
        stz     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_1D_YellowAnt_IfOnLayer:  lda     a:ABS16(wOverviewLayer)
        inc     a
        cmp     a:ABS16(wYellowLayer)
        beq     @Skip
        stz     z:UIDP(wYellowCarrySpriteAttr)
        rts

; ----------------------------------------------------------------------------
@Skip:  rep     #$20
        .a16
        lda     a:ACTOR_X,x
        sec
        sbc     #$0008
        sta     z:UIDP(wYellowCarrySpriteX)
        lda     a:ACTOR_Y,x
        sec
        sbc     #$0008
        sta     z:UIDP(wYellowCarrySpriteY)
        sep     #$20
        .a8
        lda     #$9B
        sta     z:UIDP(wYellowCarrySpriteAttr)
        jsr     ActorProc_1D_YellowAnt_DrainQueue
        jsr     ActorProc_1D_YellowAnt_DrawSecondSprite
        rts

; ----------------------------------------------------------------------------
ActorProc_1D_YellowAnt_IfOnLayer2:
        lda     a:ABS16(wOverviewLayer)
        inc     a
        cmp     a:ABS16(wYellowLayer)
        beq     @Skip
        stz     z:UIDP(wYellowCarrySpriteAttr)
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$00
        xba
        lda     a:ABS16(wYellowKind)
        lsr     a
        lsr     a
        lsr     a
        and     #$0F
        tay
        lda     ActorProc_1D_YellowAnt_SpriteTileTable,y
        bpl     @Skip2
        stz     z:UIDP(wYellowCarrySpriteAttr)
        rts

; ----------------------------------------------------------------------------
@Skip2:  sta     z:UIDP(wYellowGfxFrame)
        lda     a:ACTOR_FRAME,x
        asl     a
        asl     a
        clc
        adc     z:UIDP(wYellowGfxFrame)
        sta     z:UIDP(wYellowGfxFrame)
        lda     a:ABS16(wYellowHeading)
        and     #$07
        tay
        lda     ActorProc_1D_YellowAnt_DirFrameTable,y
        clc
        adc     z:UIDP(wYellowGfxFrame)
        sta     z:UIDP(wYellowGfxFrame)
        lda     ActorProc_1D_YellowAnt_DirFlipTable,y
        ora     #$9B
        sta     z:UIDP(wYellowCarrySpriteAttr)
        lda     a:ABS16(wOverviewLayer)
        beq     @Skip3
        lda     z:UIDP(wYellowGfxFrame)
        clc
        adc     #$80
        sta     z:UIDP(wYellowGfxFrame)
@Skip3:  lda     #$00
        xba
        lda     a:ABS16(wYellowHeading)
        and     #$07
        asl     a
        tay
        lda     a:ABS16(wYellowKind)
        cmp     #$60
        bne     @Skip4
        rep     #$20
        .a16
        lda     a:ACTOR_X,x
        clc
        adc     ActorProc_1D_YellowAnt_DataA,y
        sec
        sbc     #$0010
        sta     z:UIDP(wYellowCarrySpriteX)
        lda     a:ACTOR_Y,x
        clc
        adc     ActorProc_1D_YellowAnt_DataB,y
        sec
        sbc     #$0010
        sta     z:UIDP(wYellowCarrySpriteY)
        sep     #$20
        .a8
        bra     @Skip5
@Skip4:  rep     #$20
        .a16
        lda     a:ACTOR_X,x
        sec
        sbc     ActorProc_1D_YellowAnt_DataA,y
        sta     z:UIDP(wYellowCarrySpriteX)
        lda     a:ACTOR_Y,x
        sec
        sbc     ActorProc_1D_YellowAnt_DataB,y
        sta     z:UIDP(wYellowCarrySpriteY)
        sep     #$20
@Skip5:  .a8
        jsr     ActorProc_1D_YellowAnt_DrainQueue
        jsr     ActorProc_1D_YellowAnt_DrawSecondSprite
        rts

; ----------------------------------------------------------------------------
ActorProc_1D_YellowAnt_DrawSecondSprite:  lda     z:UIDP(wYellowCarrySpriteAttr)
        bne     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  sta     z:UIDP(wSpriteAttr)
        ldy     z:UIDP(wYellowCarrySpriteX)
        sty     z:UIDP(wSpriteX)
        ldy     z:UIDP(wYellowCarrySpriteY)
        sty     z:UIDP(wSpriteY)
        ldy     #$00C0
        sty     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
ActorProc_1D_YellowAnt_SpriteTileTable:  .byte   $FF
        .byte   $00
        .byte   $10
        .byte   $20
        .byte   $30
        .byte   $28
        .byte   $40
        .byte   $50
        .byte   $30
        .byte   $58
        .byte   $FF
        .byte   $FF
        .byte   $60
        .byte   $FF
        .byte   $FF
        .byte   $FF
ActorProc_1D_YellowAnt_DirFrameTable:  .byte   $00
        .byte   $01
        .byte   $02
        .byte   $03
        .byte   $00
        .byte   $03
        .byte   $02
        .byte   $01
ActorProc_1D_YellowAnt_DirFlipTable:  .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $40
        .byte   $20
        .byte   $20
        .byte   $20
ActorProc_1D_YellowAnt_DataA:  .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $10
        .byte   $00
        .byte   $10
        .byte   $00
        .byte   $10
        .byte   $00
ActorProc_1D_YellowAnt_DataB:  .byte   $10
        .byte   $00
        .byte   $10
        .byte   $00
        .byte   $10
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $10
        .byte   $00
        .byte   $10
        .byte   $00
YellowAntPosToTarget:  rep     #$20
        .a16
        lda     a:ABS16(wYellowX)
        asl     a
        asl     a
        asl     a
        asl     a
        sta     a:ACTOR_VX,x
        lda     a:ABS16(wYellowY)
        asl     a
        asl     a
        asl     a
        asl     a
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
YellowAntPosToActor:  rep     #$20
        .a16
        lda     a:ABS16(wYellowX)
        asl     a
        asl     a
        asl     a
        asl     a
        sta     a:ACTOR_X,x
        lda     a:ABS16(wYellowY)
        asl     a
        asl     a
        asl     a
        asl     a
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        lda     a:ABS16(wYellowKind)
        sta     a:ACTOR_HEIGHT,x
        rts

; ----------------------------------------------------------------------------
ActorProc_1D_YellowAnt_DrainQueue:  lda     z:UIDP(wYellowGfxFrame)
        cmp     z:UIDP(wYellowGfxFrameLoaded)
        bne     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  phx
        xba
        lda     #$00
        xba
        tax
        lda     Data01_F218,x
        sta     z:UIDP(wActorVector+2)
        rep     #$20
        .a16
        txa
        asl     a
        tax
        lda     Data01_F308,x
        sta     z:UIDP(wActorVector)
        lda     #$1E00
        sta     z:UIDP(wActorPtr85)
        sep     #$20
        .a8
        stz     z:UIDP(wActorPtr85+2)
        jsr     DecompressZeroRLE
        plx
        rts

; ----------------------------------------------------------------------------
ActorStepTowardTarget:  ldy     #$0000
        stz     z:UIDP(wScratch69)
        rep     #$20
        .a16
        lda     a:ACTOR_VX,x
        sec
        sbc     a:ACTOR_X,x
        beq     @Skip2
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
        beq     @Skip
        iny
@Skip:  rep     #$20
        .a16
        adc     a:ACTOR_X,x
        sta     a:ACTOR_X,x
@Skip2:  sep     #$20
        .a8
        stz     z:UIDP(wScratch69)
        rep     #$20
        .a16
        lda     a:ACTOR_VY,x
        sec
        sbc     a:ACTOR_Y,x
        beq     @Skip4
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
        beq     @Skip3
        iny
@Skip3:  rep     #$20
        .a16
        adc     a:ACTOR_Y,x
        sta     a:ACTOR_Y,x
@Skip4:  sep     #$20
        .a8
        tya
        rts
