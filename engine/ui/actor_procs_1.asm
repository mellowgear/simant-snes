; Actor handlers ActorProc_00_None-$1D range ($04:9B1A-$B17E), incl. the yellow ant status actor and the fight odds.
; kind $00: free slot; no-op
; Handler convention (both actor_procs files): in X = actor record (ACTOR_*), D = $0100, A 8-bit.
; State-machine kinds do txy, jump on ACTOR_STATE, and each state starts with tyx. Most movement
; and animation only steps when wCurrentTask == 4 (the sim task, so actors move at sim speed and freeze while paused; MoveActor checks the same).
ActorProc_00_None:
        rts
; kind $03: surface overview: frame around the close-up view position ($010C/$010D)
; Out: four corner sprites at 2*scroll (+$20 y). Changes wSpriteX/Y/Tile/Attr.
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
        jsr     DrawOverviewViewFrame
        rts

; ----------------------------------------------------------------------------
; kind $04: nest overview: frame for nest view A ($010E/$010F); black nest (kind $07 live in black-nest state c1_lay)
; Out: as kind $03, from wBlackNestScroll. Leaves wSpriteX+1/Y+1 as they were.
ActorProc_04_BlackNestOverviewFrame:
        lda     z:UIDP(wBlackNestScrollX)
        asl     a
        sta     z:UIDP(wSpriteX)
        lda     z:UIDP(wBlackNestScrollY)
        asl     a
        clc
        adc     #$20
        sta     z:UIDP(wSpriteY)
        jsr     DrawOverviewViewFrame
        rts

; ----------------------------------------------------------------------------
; kind $05: nest overview: frame for nest view B ($0110/$0111), drawn $40 px right of A; red nest (kind $08 live in red-nest state c3_inred3)
; Out: as kind $03, from wRedNestScroll, x +$40 (right-hand nest panel).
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
        jsr     DrawOverviewViewFrame
        rts

; ----------------------------------------------------------------------------
; Draw the 4-corner view frame (tiles $C8/$CE/$EE/$E8, attr $10) with its top-left at wSpriteX/Y.
; Corners are $10 apart (frame = 32x16 overview px = one close-up screen).
; In: wSpriteX/Y. Out: wSpriteX/Y left at the bottom-left corner; wSpriteTile/Attr changed.
DrawOverviewViewFrame:  ldy     #$00C8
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
; In: wMouseDelta*, wCursorX/Y, wCursorMin/Max*, wSpriteScroll*. Out: wCursorX/Y moved and clamped;
; ACTOR_X/Y = cursor + scroll + 8; ACTOR_TILE/ATTR from wCursorTile/wCursorAttr; drawn.
; Frozen while an event popup is up (wEventPopupIndex >= 0). ACTOR_XFRAC is scratch here.
ActorProc_02_Cursor:
        lda     a:ABS16(wEventPopupIndex)
        bmi     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     a:ABS16(wMouseConnected)
        bne     @Skip2
        lda     a:ABS16(wInCloseUp)
        beq     @Skip2
; pad in a close-up: holding L or R skips the move (?)
        lda     f:JOY1L
        and     #$30
        beq     @Skip2
        jmp     @Skip14

; ----------------------------------------------------------------------------
@Skip2:  lda     a:ABS16(wMouseDeltaX)
; deltas are sign+magnitude: bit 7 = left/up, low 7 bits = distance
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
        lda     a:ABS16(wCursorTile)
        sta     a:ACTOR_TILE,x
        sep     #$20
        .a8
        lda     a:ABS16(wCursorAttr)
        sta     a:ACTOR_ATTR,x
        jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $06: surface close-up: mini-map in the top right (view frame + yellow ant dot)
; Mini-map at ($B0,$10) + scroll: yellow-ant dot (tile $26) when it is on this layer,
; view rectangle (tile $46) at scroll/2, then the map border (tiles $C8/$CC, attr $98).
; Changes wSprite* and wSpriteTileHigh (cleared).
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
; As kind $06 at x $C8, using wBlackNestScroll.
ActorProc_07_BlackNestMiniMap:
        jsr     NestMiniMapYellowDot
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
        jsr     NestMiniMapFrame
        rts

; ----------------------------------------------------------------------------
; kind $08: nest view B mini-map (view frame + yellow ant dot); red nest (kind $08 live in red-nest state c3_inred3)
; As kind $06 at x $C8, using wRedNestScroll.
ActorProc_08_RedNestMiniMap:
        jsr     NestMiniMapYellowDot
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
        jsr     NestMiniMapFrame
        rts

; ----------------------------------------------------------------------------
; Draw the yellow-ant dot (tile $26) on the nest mini-map at (wYellowX/2+$C8, wYellowY/2+$10)
; if wYellowLayer == wOverviewLayer+1. Changes wSprite*.
NestMiniMapYellowDot:  lda     a:ABS16(wOverviewLayer)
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
; Draw the 4-corner nest mini-map border at ($C8,$10) + scroll. Changes wSprite*.
NestMiniMapFrame:  lda     #$C8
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
; In: wJoyPressed (A, B or Start) or a mouse button. On a press: frees the slot, resets S to $04FF,
; sets wMainMode = $16, forces blank and rtl's to $00:935B (main loop (?)). Never returns otherwise.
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
; unreachable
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
; The four mode buttons $27-$2A light (ACTOR_ATTR $19) or dim ($18) the sprite palette, then draw.
ActorProc_27_BehaviorModeOn:
        lda     a:ABS16(wBlackUseBehaviorTable)
        beq     @Skip
        lda     #$19
        sta     a:ACTOR_ATTR,x
        bra     @Skip2
@Skip:  lda     #$18
        sta     a:ACTOR_ATTR,x
@Skip2:  jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $28: caste panel button, lit when $0288 != 0
ActorProc_28_CasteModeOn:
        lda     a:ABS16(wCasteAuto)
        beq     @Skip
        lda     #$19
        sta     a:ACTOR_ATTR,x
        bra     @Skip2
@Skip:  lda     #$18
        sta     a:ACTOR_ATTR,x
@Skip2:  jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $29: behavior panel button, lit when wBlackUseBehaviorTable == 0
ActorProc_29_BehaviorModeOff:
        lda     a:ABS16(wBlackUseBehaviorTable)
        bne     @Skip
        lda     #$19
        sta     a:ACTOR_ATTR,x
        bra     @Skip2
@Skip:  lda     #$18
        sta     a:ACTOR_ATTR,x
@Skip2:  jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $2A: caste panel button, lit when $0288 == 0
ActorProc_2A_CasteModeOff:
        lda     a:ABS16(wCasteAuto)
        bne     @Skip
        lda     #$19
        sta     a:ACTOR_ATTR,x
        bra     @Skip2
@Skip:  lda     #$18
        sta     a:ACTOR_ATTR,x
@Skip2:  jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $2B: both panels: EXIT button sprite at (36,84), lit when $28 == 2
ActorProc_2B_PanelExitButton:
        lda     z:UIDP(wMenuSelection)
        cmp     #$02
        bne     @Skip
        lda     #$19
        sta     a:ACTOR_ATTR,x
        bra     @Skip2
@Skip:  lda     #$18
        sta     a:ACTOR_ATTR,x
@Skip2:  jsr     DrawActor
        rts

; ----------------------------------------------------------------------------
; kind $09: small soap bubble (seen, p1)
; Drifts at (+1,+1) px/frame, drawn every other frame (see-through); a click pops it (frame 2,
; 8 frames) and frees the slot.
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
; Random start position, velocity (1.0, 1.0).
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
; kind $0A, $16: drifts, pops when clicked: $0A rainbow soap bubble (map 6, w9c), $16 dandelion seed puff (Level 2, map 7, p2)
; Same as $09, pop frame 4; the dandelion seed is drawn every frame with a $20 shadow instead.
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
        cmp     #ACTOR_KIND_DANDELION_SEED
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
        cmp     #ACTOR_KIND_DANDELION_SEED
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
; Same as $09 with DrawActorByBankMode (large sprites), pop frame 8.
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
; Drifts (1.0, 0.5); stops while the cursor is on it. Frames 0/4/8 flap, flipped by VX sign,
; $10 px shadow. Never despawns.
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
        sta     a:ACTOR_ATTR,x
        bra     @Skip5
@Skip4:  lda     #$9F
        sta     a:ACTOR_ATTR,x
@Skip5:  lda     #$10
        sta     z:UIDP(wSpriteShadowOffset)
        jsr     DrawActor
        stz     z:UIDP(wSpriteShadowOffset)
        rts

; ----------------------------------------------------------------------------
; kind $0D: never spawned: 4-sprite object crossing the screen fast (?)
; Starts at (0,0), velocity (4.0, 0.5). Draws a 2x2 block of 32px sprites at (-$20,-$28) with a
; 2-frame flap, plus a row of four ($80-$8C) going left from the actor. Never despawns.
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
; Same walk/turn/hop machine as the beetle ($0F) with frame tables at $01:F0B8/$F0D8; never spawned.
; States: 1 walk 60f, 2 turn 1-4 eighths, 3 crouch 30f, 4 hop (ACTOR_HEIGHT arc), back to 1.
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
        sta     a:ACTOR_TILE+1,x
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
; ACTOR_TILE+1 is reused as the turn count (frames come from wActorVector here)
        dec     a:ACTOR_TILE+1,x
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
; ACTOR_HEIGHT per hop frame (ACTOR_TIMER 0-7): rises and falls
ActorProc_0E_UnusedCrawler_FrameTable:  .byte   $04
        .byte   $06
        .byte   $08
        .byte   $0A
        .byte   $0C
        .byte   $0A
        .byte   $08
        .byte   $06
; Point wActorVector/wActorPtr85 at this kind's frame tables (bank $01) and draw by ACTOR_DIR.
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
; kind $0F: reddish-brown beetle with long antennae (Level 8, map 2): random walk, 8-way frames (seen, p2)
; Random walk: 1 walk (0.75 px/f) for 60f, 2 turn one eighth every 20f, 1-4 times; if it ends on a
; heading with dir&3 != 0, 3 crouch 30f then 4 hop (8.0 px/f, height arc), else straight back to 1.
ActorProc_0F_Beetle:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_0F_Beetle_State0
        .addr   ActorProc_0F_Beetle_State1
        .addr   ActorProc_0F_Beetle_State2
        .addr   ActorProc_0F_Beetle_State3
        .addr   ActorProc_0F_Beetle_State4
; ----------------------------------------------------------------------------
ActorProc_0F_Beetle_State0:  tyx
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
ActorProc_0F_Beetle_State1:  tyx
        jsr     MoveActor
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Skip
        lda     z:UIDP(wFrameCounter)
        lsr     a
        lsr     a
        and     #$01
        sta     a:ACTOR_FRAME,x
@Skip:  jsr     ActorProc_0F_Beetle_SetFramePtrs
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     #$04
        jsr     Random
        sta     a:ACTOR_TILE+1,x
        lda     #$02
        sta     a:ACTOR_FRAME,x
        lda     #$14
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_0F_Beetle_State2:  tyx
        jsr     ActorProc_0F_Beetle_SetFramePtrs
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
        dec     a:ACTOR_TILE+1,x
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
ActorProc_0F_Beetle_State3:  tyx
        jsr     ActorProc_0F_Beetle_SetFramePtrs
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
ActorProc_0F_Beetle_State4:  tyx
        jsr     MoveActor
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Skip
        lda     #$00
        xba
        lda     a:ACTOR_TIMER,x
        tay
        lda     ActorProc_0F_Beetle_FrameTable,y
        sta     a:ACTOR_HEIGHT,x
@Skip:  jsr     ActorProc_0F_Beetle_SetFramePtrs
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
; ACTOR_HEIGHT during the hop (indexed by ACTOR_TIMER 9..0)
ActorProc_0F_Beetle_FrameTable:  .byte   $04
        .byte   $07
        .byte   $0A
        .byte   $0D
        .byte   $10
        .byte   $13
        .byte   $10
        .byte   $0D
        .byte   $0A
        .byte   $07
; Frame tables $01:F0F8/$F118; draw by ACTOR_DIR.
ActorProc_0F_Beetle_SetFramePtrs:  ldy     #$F0F8
        sty     z:UIDP(wActorVector)
        ldy     #$F118
        sty     z:UIDP(wActorPtr85)
        lda     #$01
        sta     z:UIDP(wActorVector+2)
        sta     z:UIDP(wActorPtr85+2)
        jsr     DrawActorDirFrame
        rts

; ----------------------------------------------------------------------------
; kind $10, $15: butterfly: $10 dark blue (Level 8, map 2), $15 big white with shadow (Level 2, map 7) (seen, p2)
; Flies (4.0, 0.5), stops under the cursor. Draws a 2x2 of 32px sprites (tile from TileTable by
; ACTOR_FRAME/4, wings mirrored by attr bit 6), facing by VX sign, $20 shadow. Never despawns.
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
; flap cycle: 8 flapping steps, then 8 gliding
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
; Flies (4.0, 0.5), stops under the cursor. Body: 4 sprites stacked down the left column
; (2-frame wing flap), then 2 more at the actor position; $20 shadow. Never despawns.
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
        sta     a:ACTOR_ATTR,x
        bra     @Skip6
@Skip5:  lda     #$9F
        sta     a:ACTOR_ATTR,x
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
; Same walk/turn/hop machine as $0F (frames $01:F138/$F158; turn count in ACTOR_TURNS; hops
; 4.0 px/f for 30f at height $10 when the heading ends at 2 or 6). Clicking it (states 1-2)
; plays sfx $4E and goes to 5: flashes palette for 120f, then resumes walking.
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
        sta     a:ACTOR_TURNS,x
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
        dec     a:ACTOR_TURNS,x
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
        sta     a:ACTOR_ATTR,x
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
; Frame tables $01:F138/$F158; draw by ACTOR_DIR.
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
; Never spawned. Walks sideways (0.75, 0.25), 2x3 sprite body drawn every frame (twice: once
; here, once in the state). Each UI frame it zeroes all four scent layers in the cell under it.
; A click stops it: frame steps down/up over 15+120+15 frames, then it reverses VX and walks on.
ActorProc_14_ScentEraser:
        jsr     ActorProc_14_ScentEraser_Draw
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_14_ScentEraser_State0
        .addr   ActorProc_14_ScentEraser_State1
        .addr   ActorProc_14_ScentEraser_State2
        .addr   ActorProc_14_ScentEraser_State3
        .addr   ActorProc_14_ScentEraser_State4
; ----------------------------------------------------------------------------
ActorProc_14_ScentEraser_State0:  tyx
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
ActorProc_14_ScentEraser_State1:  tyx
        jsr     MoveActor
        jsr     ActorProc_14_ScentEraser_Draw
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
; erase black/red nest and trail scent at the 16 px cell under its feet (y+$18)
        phx
        jsr     ActorProc_14_ScentEraser_CellIndex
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
ActorProc_14_ScentEraser_State2:  tyx
        jsr     ActorProc_14_ScentEraser_Draw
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
ActorProc_14_ScentEraser_State3:  tyx
        jsr     ActorProc_14_ScentEraser_Draw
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
ActorProc_14_ScentEraser_State4:  tyx
        jsr     ActorProc_14_ScentEraser_Draw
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
; In: wScratch69 = cell x, wScratch6A = cell y (16 px cells). Out: X = (y/2)*256 + (x*2)/4 (?),
; the byte offset into the scent maps. A 16-bit.
ActorProc_14_ScentEraser_CellIndex:  lda     z:UIDP(wScratch6A)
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
; Draw the 7-sprite body facing by VX sign; ACTOR_FRAME picks the head tile ($A8 + 2*frame).
ActorProc_14_ScentEraser_Draw:  lda     #$00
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
; Flies at 2.0 px/f in ACTOR_DIR; on 2 of every 64 frames turns -1/0/+1 eighth at random. Stops under the
; cursor; 2-frame blink. Frame tables $01:F178/$F188. Never despawns.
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
; unreferenced 16-byte table after the firefly code (a sine-like y wobble (?))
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
; In: ACTOR_Y = start. State 0 saves it in ACTOR_VY as the bob centre; 1 rises 1 px every
; 2 frames until the centre is above y $69; 2 hovers. Drawn bobbing (sine, ACTOR_DIR phase)
; with flapping wings (tiles $80/$C0).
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
; Bob +4 phase/frame, amplitude 8; draw body; draw wings.
ActorProc_18_MatingFlightAnt_Draw:  lda     #$04
        ldy     #$0008
        jsr     ActorBobSin
        jsr     DrawActor
        lda     #$80
        jsr     DrawActorSpriteFlicker
        rts

; ----------------------------------------------------------------------------
; kind $19: win cutscene mode $32: the smaller winged ant (male) flying beside the queen, scaled by a Mode 7 sine (d1_marriage_mating_flight)
; As $18 but stops at y $65, bob +6/frame amplitude 4, wings $88/$C8 shifted 4 px left.
ActorProc_19_MatingFlightMale:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_19_MatingFlightMale_State0
        .addr   ActorProc_19_MatingFlightMale_State1
        .addr   ActorProc_19_MatingFlightMale_State2
; ----------------------------------------------------------------------------
ActorProc_19_MatingFlightMale_State0:  tyx
        rep     #$20
        .a16
        lda     a:ACTOR_Y,x
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_19_MatingFlightMale_State1:  tyx
        lda     z:UIDP(wFrameCounter)
        and     #$01
        bne     @Skip
        dec     a:ACTOR_VY,x
@Skip:  jsr     ActorProc_19_MatingFlightMale_Draw
        lda     a:ACTOR_VY,x
        cmp     #$65
        bcc     @Skip2
        rts

; ----------------------------------------------------------------------------
@Skip2:  inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_19_MatingFlightMale_State2:  tyx
        jsr     ActorProc_19_MatingFlightMale_Draw
        rts

; ----------------------------------------------------------------------------
ActorProc_19_MatingFlightMale_Draw:  lda     #$06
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
; Draw a wing pair: tile A (or A+$40 on alternate 2-frame steps), attr $18, at wSpriteX/Y and +$20.
; In: A = base tile, wSpriteX/Y. Changes wSprite*, wScratch69.
; Falls into ActorBobSin (no rts): see docs/bugs_and_glitches.md.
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
; ACTOR_DIR += A; ACTOR_Y = ACTOR_VY + sin(ACTOR_DIR) scaled by Y (Mode7_ScaledSin).
; In: A = phase step, Y = amplitude, X = actor.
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
; Title intro ant: x drifts left by VX (starts 3.0, minus 4/256 per frame, floor 3/256) plus a
; sine weave, climbs 1 px/frame, freed once above y $20.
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
; Draw the ant body, then its flapping wings (tiles $88/$C8, as DrawActorSpriteFlicker).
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
; Four 64px-spaced sprites across the top of the screen (tiles $100/$108/$180/$188, attr $99).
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
; Runs fast (4.0 px/f) in ACTOR_DIR for 30f, then spins 0-2 extra eighths (10f each) and runs on.
; Clicked: spins on the spot through 16 eighths (two turns) at one per frame, then runs.
; Frame tables $01:F198/$F1A8; turn count kept in ACTOR_TILE+1.
ActorProc_1B_Cockroach:
        txy
        lda     #$00
        xba
        lda     a:ACTOR_STATE,x
        asl     a
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   ActorProc_1B_Cockroach_State0
        .addr   ActorProc_1B_Cockroach_State1
        .addr   ActorProc_1B_Cockroach_State2
        .addr   ActorProc_1B_Cockroach_State3
; ----------------------------------------------------------------------------
ActorProc_1B_Cockroach_State0:  tyx
        jsr     RandomizeActorPos
        stz     a:ACTOR_DIR,x
        ldy     #$0400
        jsr     SetActorVelocity
        lda     #$1E
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
ActorProc_1B_Cockroach_State1:  tyx
        jsr     MoveActor
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Skip
        lda     z:UIDP(wFrameCounter)
        lsr     a
        and     #$01
        sta     a:ACTOR_FRAME,x
@Skip:  jsr     ActorProc_1B_Cockroach_SetFramePtrs
        jsr     IsActorClicked
        bcc     ActorProc_1B_Cockroach_StepAnim
        lda     #$0F
        sta     a:ACTOR_TILE+1,x
        lda     #$0A
        sta     a:ACTOR_TIMER,x
        lda     #$03
        sta     a:ACTOR_STATE,x
        rts

; ----------------------------------------------------------------------------
; Shared tail of state 1: count down the run, then pick 0-2 extra turns and go to state 2.
ActorProc_1B_Cockroach_StepAnim:  .a8
        lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  lda     #$03
        jsr     Random
        sta     a:ACTOR_TILE+1,x
        lda     #$0A
        sta     a:ACTOR_TIMER,x
        inc     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
ActorProc_1B_Cockroach_State2:  tyx
        jsr     ActorProc_1B_Cockroach_SetFramePtrs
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
        dec     a:ACTOR_TILE+1,x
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
ActorProc_1B_Cockroach_State3:  tyx
        jsr     ActorProc_1B_Cockroach_SetFramePtrs
        lda     a:ACTOR_DIR,x
        inc     a
        and     #$07
        sta     a:ACTOR_DIR,x
        dec     a:ACTOR_TILE+1,x
        bpl     @Return
        ldy     #$0400
        jsr     SetActorVelocity
        lda     #$1E
        sta     a:ACTOR_TIMER,x
        lda     #$01
        sta     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
; Frame tables $01:F198/$F1A8; draw by ACTOR_DIR.
ActorProc_1B_Cockroach_SetFramePtrs:  ldy     #$F198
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
; 1 sits 80-90f (crouch frames, height 2); 2 hops at 3.5 px/f (height $10), turning -1/0/+1 eighth
; every 6f, with a 1-in-10 chance per step to land and sit again. Frame tables $01:F1B8/$F1E8.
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
; Frame tables $01:F1B8/$F1E8; draw by ACTOR_DIR.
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
; Mirrors the yellow ant (wYellowX/Y*16, wYellowKind, wYellowHeading) into this actor and draws
; it on its layer. Idle while wEndFlags or wSimTaskState is set. A positive wYellowStatusEvent
; forces ACTOR_STATE to that value (timer from YellowAntStateTimers) and is acked with $FF.
; States: 0 init, 1 walk/carry, 2 dead/hidden (?), 3 fighting, 4-9 timed status animations.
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
; If the ant's kind changed, or its layer changed (saved in ACTOR_DIR), snap the actor to it.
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
; Glide toward wYellowX/Y*16 (1/4 of the gap per frame). Moving: 2-frame walk; still: slow 2-frame
; idle unless the kind has bit 3. Kind 0 -> state 2; kind YA_KIND_FIGHTING -> set up the fight.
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
@Skip3:  jsr     ActorProc_1D_YellowAnt_DrawWalkIfOnLayer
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
; Kind 0: show gfx frame $70 + heading/2 (?) until a kind comes back, then back to state 1.
ActorProc_1D_YellowAnt_State2:  tyx
        lda     a:ABS16(wYellowKind)
        beq     @Skip
        stz     z:UIDP(wYellowCarrySpriteAttr)
        stz     a:ACTOR_FRAME,x
        stz     a:ABS16(wYellowStatusEvent)
        jsr     ActorProc_1D_YellowAnt_DrawWalkIfOnLayer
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
        jsr     ActorProc_1D_YellowAnt_DrawGfxIfOnLayer
        rts

; ----------------------------------------------------------------------------
; Fight animation (gfx frames $0A-$0F). Every button press adds 1 to wYellowWinChance.
; Ends (state 0) once wYellowKind is no longer $70.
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
        jsr     ActorProc_1D_YellowAnt_DrawGfxIfOnLayer
; button mashing during a fight raises the win chance by 1 per press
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
; Timed animations: 4 = frames $88-$8B, 5 = $8E/$8F, 6 = $08/$09, 7 = $8C/$8D, 8 = $74/$75,
; 9 = $7C+dir (drawn here directly). Each returns to state 0 when ACTOR_TIMER runs out.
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
        jsr     ActorProc_1D_YellowAnt_DrawGfxIfOnLayer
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
        jsr     ActorProc_1D_YellowAnt_DrawGfxIfOnLayer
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
        jsr     ActorProc_1D_YellowAnt_DrawGfxIfOnLayer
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
        jsr     ActorProc_1D_YellowAnt_DrawGfxIfOnLayer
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
        jsr     ActorProc_1D_YellowAnt_DrawGfxIfOnLayer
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
        jsr     ActorProc_1D_YellowAnt_LoadGfxFrame
        dec     a:ACTOR_TIMER,x
        bne     @Return
        stz     a:ACTOR_STATE,x
@Return:  rts

; ----------------------------------------------------------------------------
; If the ant is on the shown layer: carried-item sprite at actor -8,-8, attr $9B, gfx frame
; wYellowGfxFrame (loaded if new). Else clears wYellowCarrySpriteAttr (nothing drawn).
ActorProc_1D_YellowAnt_DrawGfxIfOnLayer:  lda     a:ABS16(wOverviewLayer)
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
        jsr     ActorProc_1D_YellowAnt_LoadGfxFrame
        jsr     ActorProc_1D_YellowAnt_DrawSecondSprite
        rts

; ----------------------------------------------------------------------------
; If on the shown layer: gfx frame = KindGfxTable[kind/8] + 4*ACTOR_FRAME + DirFrame[heading]
; (+$80 in the nests); flip from DirFlipTable. Position = actor - CarryOffset[heading] - ...,
; added instead for kind $60. Table entry $FF = draw nothing.
ActorProc_1D_YellowAnt_DrawWalkIfOnLayer:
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
        lda     ActorProc_1D_YellowAnt_KindGfxTable,y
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
        adc     ActorProc_1D_YellowAnt_CarryOffsetX,y
        sec
        sbc     #$0010
        sta     z:UIDP(wYellowCarrySpriteX)
        lda     a:ACTOR_Y,x
        clc
        adc     ActorProc_1D_YellowAnt_CarryOffsetY,y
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
        sbc     ActorProc_1D_YellowAnt_CarryOffsetX,y
        sta     z:UIDP(wYellowCarrySpriteX)
        lda     a:ACTOR_Y,x
        sec
        sbc     ActorProc_1D_YellowAnt_CarryOffsetY,y
        sta     z:UIDP(wYellowCarrySpriteY)
        sep     #$20
@Skip5:  .a8
        jsr     ActorProc_1D_YellowAnt_LoadGfxFrame
        jsr     ActorProc_1D_YellowAnt_DrawSecondSprite
        rts

; ----------------------------------------------------------------------------
; Draw the 32px sprite (tile $C0) at wYellowCarrySpriteX/Y with wYellowCarrySpriteAttr (0 = skip).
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
; base gfx frame per wYellowKind/8 ($FF = not drawn)
ActorProc_1D_YellowAnt_KindGfxTable:  .byte   $FF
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
; frame offset per heading 0-7 (4 drawn directions, the rest mirrored)
ActorProc_1D_YellowAnt_DirFrameTable:  .byte   $00
        .byte   $01
        .byte   $02
        .byte   $03
        .byte   $00
        .byte   $03
        .byte   $02
        .byte   $01
; OAM flip bits per heading
ActorProc_1D_YellowAnt_DirFlipTable:  .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $40
        .byte   $20
        .byte   $20
        .byte   $20
; sprite offset per heading (words), x then y table
ActorProc_1D_YellowAnt_CarryOffsetX:  .byte   $00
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
ActorProc_1D_YellowAnt_CarryOffsetY:  .byte   $10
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
; ACTOR_VX/VY = wYellowX/Y * 16 (the target for ActorStepTowardTarget). Leaves A 16-bit.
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
; ACTOR_X/Y = wYellowX/Y * 16; ACTOR_HEIGHT = wYellowKind. Leaves A 16-bit.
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
; If wYellowGfxFrame != wYellowGfxFrameLoaded, decompress that frame (YellowAntGfxPtrs/Banks)
; into $00:1E00 with DecompressZeroRLE. Changes wActorVector, wActorPtr85. A 16-bit on entry.
ActorProc_1D_YellowAnt_LoadGfxFrame:  lda     z:UIDP(wYellowGfxFrame)
        cmp     z:UIDP(wYellowGfxFrameLoaded)
        bne     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  phx
        xba
        lda     #$00
        xba
        tax
        lda     YellowAntGfxBanks,x
        sta     z:UIDP(wActorVector+2)
        rep     #$20
        .a16
        txa
        asl     a
        tax
        lda     YellowAntGfxPtrs,x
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
; Move ACTOR_X/Y a quarter of the way to ACTOR_VX/VY (8.8, remainder in ACTOR_XFRAC/YFRAC).
; In: X = actor, A 16-bit. Out: A = number of axes that moved a whole pixel (0 = arrived).
; Changes wScratch69.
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
