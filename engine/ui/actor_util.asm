; Actor/sprite helpers: movement, velocity, OAM sprite output, cursor hit test, Random, multiply, zero-RLE decompress.
; ----------------------------------------------------------------------------
; free the actor (Y) when ACTOR_TIMER reaches 0
ActorCountdownFree:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  stz     a:ACTOR_KIND,x
        rts

; ----------------------------------------------------------------------------
; kind $72: "THE END" lettering (seen, p1)
ActorProc_72_TheEndLetters:
        jsr     DrawActor
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0040
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     #$08
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; tile from [$82] / attr from [$85] at frame*8+dir, with height shadow
DrawActorDirFrame:  lda     #$00
        xba
        lda     a:ACTOR_FRAME,x
        asl     a
        asl     a
        asl     a
        clc
        adc     a:ACTOR_DIR,x
        tay
        lda     [wActorVector-$7E0100],y
        sta     z:UIDP(wSpriteTile)
        lda     #$01
        sta     z:UIDP(wSpriteTileHigh)
        lda     [wActorPtr85-$7E0100],y
        ora     a:ACTOR_BANK,x
        sta     z:UIDP(wSpriteAttr)
        jsr     SetSpritePosFromActor
        lda     a:ACTOR_HEIGHT,x
        sta     z:UIDP(wSpriteShadowOffset)
        jsr     DrawActorSprite
        stz     z:UIDP(wSpriteShadowOffset)
        rts

; ----------------------------------------------------------------------------
; ACTOR_VX/VY from heading ACTOR_DIR through the bank-0 sin/cos tables
SetActorVelocity:  lda     a:ACTOR_DIR,x
        sec
        sbc     #$02
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        pha
        phy
        jsl     Mode7_ScaledSin
        rep     #$20
        .a16
        sta     a:ACTOR_VY,x
        sep     #$20
        .a8
        ply
        pla
        jsl     Mode7_ScaledCos
        rep     #$20
        .a16
        sta     a:ACTOR_VX,x
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; add velocity to position (only on the UI task)
MoveActor:  lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        jsr     MoveActorX
        jsr     MoveActorY
@Return:  rts

; ----------------------------------------------------------------------------
MoveActorX:  lda     a:ACTOR_VX,x
        clc
        adc     a:ACTOR_XFRAC,x
        sta     a:ACTOR_XFRAC,x
        lda     a:ACTOR_VX+1,x
        bmi     @Skip
        xba
        lda     #$00
        bra     @Skip2
@Skip:  xba
        lda     #$FF
@Skip2:  xba
        rep     #$20
        .a16
        adc     a:ACTOR_X,x
        and     #$07FF
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
MoveActorY:  lda     a:ACTOR_VY,x
        clc
        adc     a:ACTOR_YFRAC,x
        sta     a:ACTOR_YFRAC,x
        lda     a:ACTOR_VY+1,x
        bmi     @Skip
        xba
        lda     #$00
        bra     @Skip2
@Skip:  xba
        lda     #$FF
@Skip2:  xba
        rep     #$20
        .a16
        adc     a:ACTOR_Y,x
        and     #$03FF
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; x = 0..$7F0, y = 0..$3F0 in 16 px steps
RandomizeActorPos:  lda     #$80
        jsr     Random
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        sta     a:ACTOR_X,x
        sep     #$20
        .a8
        lda     #$40
        jsr     Random
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
DrawActorShadowed:  jsr     SetSpriteTileFromActor
        lda     a:ACTOR_BANK,x
        and     #$20
        beq     @Skip
        jmp     @Skip2

; ----------------------------------------------------------------------------
@Skip:  lda     #$FF
        xba
        lda     #$F4
        ldy     #$FFF4
        jsr     SetSpriteAtActorOffset
        jsr     DrawActorSprite
        lda     z:UIDP(wSpriteAttr)
        and     #$7F
        sta     z:UIDP(wSpriteAttr)
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0010
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$02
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
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$10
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
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$10
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0008
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteTile)
        sec
        sbc     #$01
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0008
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteTile)
        sec
        sbc     #$01
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
@Skip2:  lda     #$FF
        xba
        lda     #$FC
        ldy     #$FFF4
        jsr     SetSpriteAtActorOffset
        jsr     DrawActorSprite
        lda     z:UIDP(wSpriteAttr)
        and     #$7F
        sta     z:UIDP(wSpriteAttr)
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0008
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$02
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
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$10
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
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$10
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0008
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteTile)
        sec
        sbc     #$01
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     #$0008
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteTile)
        sec
        sbc     #$01
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
DrawActorLarge:  jsr     SetSpriteTileFromActor
        lda     #$FF
        xba
        lda     #$D0
        ldy     #$FFD0
        jsr     SetSpriteAtActorOffset
        jsr     DrawActorSprite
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
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     #$0020
        sta     z:UIDP(wSpriteX)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteTile)
        sec
        sbc     #$04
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
        lda     z:UIDP(wSpriteTile)
        sec
        sbc     #$04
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
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$40
        sta     z:UIDP(wSpriteTile)
        jsr     DrawActorSprite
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
        adc     #$0020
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
DrawActorByBankMode:  lda     #$00
        xba
        lda     a:ACTOR_BANK,x
        txy
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        and     #$06
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   RandomizeActorPos_State0
        .addr   RandomizeActorPos_State1
        .addr   RandomizeActorPos_State2
        .addr   RandomizeActorPos_State3
; ----------------------------------------------------------------------------
RandomizeActorPos_State0:  tyx
        lda     #$FF
        xba
        lda     #$E0
        ldy     #$FFE0
        jsr     SetSpriteAtActorOffset
        jsr     SetSpriteTileFromActor
        jsr     DrawActorSprite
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
        adc     #$0040
        sta     z:UIDP(wSpriteTile)
        sep     #$20
        .a8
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
        lda     z:UIDP(wSpriteTile)
        sec
        sbc     #$0004
        sta     z:UIDP(wSpriteTile)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
RandomizeActorPos_State2:  tyx
        lda     #$FF
        xba
        lda     #$E0
        ldy     #$0000
        jsr     SetSpriteAtActorOffset
        jsr     SetSpriteTileFromActor
        jsr     DrawActorSprite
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
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        sec
        sbc     #$0020
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$0040
        sta     z:UIDP(wSpriteTile)
        sep     #$20
        .a8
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
        lda     z:UIDP(wSpriteTile)
        sec
        sbc     #$0004
        sta     z:UIDP(wSpriteTile)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
RandomizeActorPos_State1:  tyx
        lda     #$00
        xba
        lda     #$00
        ldy     #$FFE0
        jsr     SetSpriteAtActorOffset
        jsr     SetSpriteTileFromActor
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
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$0004
        sta     z:UIDP(wSpriteTile)
        sep     #$20
        .a8
        jsr     DrawActorSprite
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
        adc     #$0040
        sta     z:UIDP(wSpriteTile)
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
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteTile)
        sec
        sbc     #$0004
        sta     z:UIDP(wSpriteTile)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
RandomizeActorPos_State3:  tyx
        lda     #$00
        xba
        lda     #$00
        ldy     #$0000
        jsr     SetSpriteAtActorOffset
        jsr     SetSpriteTileFromActor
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
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$0004
        sta     z:UIDP(wSpriteTile)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        sec
        sbc     #$0020
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteTile)
        clc
        adc     #$0040
        sta     z:UIDP(wSpriteTile)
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
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteTile)
        sec
        sbc     #$0004
        sta     z:UIDP(wSpriteTile)
        sep     #$20
        .a8
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; sprite pos ($37,$39) = actor pos + (A, Y); a16 offsets
SetSpriteAtActorOffset:  rep     #$20
        .a16
        clc
        adc     a:ACTOR_X,x
        sta     z:UIDP(wSpriteX)
        tya
        clc
        adc     a:ACTOR_Y,x
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; sprite pos/tile/attr from the actor record, then DrawActorSprite
DrawActor:  jsr     SetSpritePosFromActor
        jsr     SetSpriteTileFromActor
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; $37/$39 = actor x/y minus the half size $3E (mirrored when ACTOR_BANK bit 7)
SetSpritePosFromActor:  lda     a:ACTOR_BANK,x
        rep     #$20
        .a16
        bmi     @Skip
        lda     a:ACTOR_X,x
        sec
        sbc     z:UIDP(wSpriteHalfSize)
        sta     z:UIDP(wSpriteX)
        lda     a:ACTOR_Y,x
        sec
        sbc     z:UIDP(wSpriteHalfSize)
        sta     z:UIDP(wSpriteY)
        bra     @Skip2
@Skip:  lda     a:ACTOR_X,x
        sec
        sbc     z:UIDP(wSpriteHalfSizeLarge)
        sta     z:UIDP(wSpriteX)
        lda     a:ACTOR_Y,x
        sec
        sbc     z:UIDP(wSpriteHalfSizeLarge)
        sta     z:UIDP(wSpriteY)
@Skip2:  sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; $3B/$3C = ACTOR_FRAMES + ACTOR_FRAME, $3D = ACTOR_BANK
SetSpriteTileFromActor:  lda     #$00
        xba
        lda     a:ACTOR_FRAME,x
        rep     #$20
        .a16
        clc
        adc     a:ACTOR_FRAMES,x
        sta     z:UIDP(wSpriteTile)
        sep     #$20
        .a8
        lda     a:ACTOR_BANK,x
        sta     z:UIDP(wSpriteAttr)
        rts

; ----------------------------------------------------------------------------
; put sprite at OAM cursor $32; if $44 != 0 also a shadow sprite (palette 1) at +$44,+$44 through cursor $34
DrawActorSprite:  phx
        ldy     z:UIDP(wOamCursor)
        jsr     PutOamSprite
        sty     z:UIDP(wOamCursor)
        lda     z:UIDP(wSpriteShadowOffset)
        beq     @Skip
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     z:UIDP(wSpriteShadowOffset)
        sta     z:UIDP(wSpriteX)
        lda     z:UIDP(wSpriteY)
        clc
        adc     z:UIDP(wSpriteShadowOffset)
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteAttr)
        pha
        and     #$F8
        ora     #$02
        sta     z:UIDP(wSpriteAttr)
        ldy     z:UIDP(wOamShadowCursor)
        jsr     PutOamSprite
        sty     z:UIDP(wOamShadowCursor)
        pla
        sta     z:UIDP(wSpriteAttr)
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sec
        sbc     z:UIDP(wSpriteShadowOffset)
        sta     z:UIDP(wSpriteX)
        lda     z:UIDP(wSpriteY)
        sec
        sbc     z:UIDP(wSpriteShadowOffset)
        sta     z:UIDP(wSpriteY)
        sep     #$20
@Skip:  .a8
        plx
        rts

; ----------------------------------------------------------------------------
; write one OAM entry at Y ($37 x, $39 y world coords minus scroll $05/$07, $3B tile, $3C/$3D attr) + its high-table bits; skips if off screen
PutOamSprite:  lda     #$00
        xba
        tya
        lsr     a
        and     #$06
        sta     z:UIDP(wScratch6A)
        lsr     a
        tax
        lda     OamHighMaskTable,x
        sta     z:UIDP(wOamHighMask)
        rep     #$20
        .a16
        tya
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tax
        lda     z:UIDP(wSpriteX)
        sec
        sbc     z:UIDP(wSpriteScrollX)
        clc
        adc     #$0040
        cmp     #$0140
        sep     #$20
        .a8
        bcc     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  rep     #$20
        .a16
        sec
        sbc     #$0040
        sep     #$20
        .a8
        sta     a:ABS16(wOamBuffer),y
        iny
        xba
        sta     z:UIDP(wScratch69)
        rep     #$20
        .a16
        lda     z:UIDP(wSpriteY)
        sec
        sbc     z:UIDP(wSpriteScrollY)
        clc
        adc     #$0020
        cmp     #$0100
        sep     #$20
        .a8
        bcc     @Skip2
        dey
        rts

; ----------------------------------------------------------------------------
@Skip2:  rep     #$20
        .a16
        sec
        sbc     #$0020
        sep     #$20
        .a8
        sta     a:ABS16(wOamBuffer),y
        iny
        lda     z:UIDP(wSpriteTile)
        sta     a:ABS16(wOamBuffer),y
        iny
        lda     z:UIDP(wSpriteTileHigh)
        lsr     a
        lda     z:UIDP(wSpriteAttr)
        rol     a
        sta     a:ABS16(wOamBuffer),y
        iny
        lda     #$00
        rol     a
        lsr     z:UIDP(wScratch69)
        rol     a
        sta     z:UIDP(wScratch69)
        lda     z:UIDP(wScratch6A)
        beq     @Skip3
@Loop:  asl     z:UIDP(wScratch69)
        dec     a
        bne     @Loop
@Skip3:  lda     a:ABS16(wOamBuffer+$200),x
        and     z:UIDP(wOamHighMask)
        ora     z:UIDP(wScratch69)
        sta     a:ABS16(wOamBuffer+$200),x
        rts

; ----------------------------------------------------------------------------
OamHighMaskTable:  .byte   $FC
        .byte   $F3
        .byte   $CF
        .byte   $3F
PutOamSpriteKeepX:  phx
        jsr     PutOamSprite
        plx
        rts

; ----------------------------------------------------------------------------
AddScrollToSpritePos:  rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        clc
        adc     z:UIDP(wSpriteScrollX)
        sta     z:UIDP(wSpriteX)
        lda     z:UIDP(wSpriteY)
        clc
        adc     z:UIDP(wSpriteScrollY)
        sta     z:UIDP(wSpriteY)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; carry set if a button (or demo $7B) is down and the cursor ($14,$15) is within 16 px of the actor
IsActorClicked:  lda     a:ABS16(wMouseConnected)
        bne     @Skip
        lda     JOY1L
        ora     JOY1H
        and     #$C0
        bne     @Skip3
        bra     @Skip2
@Skip:  lda     a:ABS16(wMouseButtonsHeld)
        and     #$03
        bne     @Skip3
@Skip2:  clc
        rts

; ----------------------------------------------------------------------------
@Skip3:  rep     #$20
        .a16
        lda     a:ACTOR_X,x
        sec
        sbc     z:UIDP(wSpriteScrollX)
        sep     #$20
        .a8
        xba
        bne     ReturnCarryClear
        xba
        sec
        sbc     z:UIDP(wCursorX)
        clc
        adc     #$10
        cmp     #$20
        bcs     ReturnCarryClear
        rep     #$20
        .a16
        lda     a:ACTOR_Y,x
        sec
        sbc     z:UIDP(wSpriteScrollY)
        sep     #$20
        .a8
        xba
        bne     ReturnCarryClear
        xba
        sec
        sbc     z:UIDP(wCursorY)
        clc
        adc     #$10
        cmp     #$20
        bcs     ReturnCarryClear
        sec
        rts

; ----------------------------------------------------------------------------
ReturnCarryClear:  clc
        rts

; ----------------------------------------------------------------------------
; jmp ($0182): actor handler dispatch
JumpVector82:  jmp     (ABS16(wActorVector))

; ----------------------------------------------------------------------------
; returns A = random 0..A-1 (LCG $2A = $2A*5+1 times A, high byte)
Random:  pha
        lda     z:UIDP(wRandomSeed)
        asl     a
        asl     a
        clc
        adc     z:UIDP(wRandomSeed)
        clc
        adc     #$01
        sta     z:UIDP(wRandomSeed)
        asl     z:UIDP(wRandomSeed+1)
        lda     #$20
        bit     z:UIDP(wRandomSeed+1)
        bcs     @Skip
        beq     @Skip2
        bra     @Skip3
@Skip:  beq     @Skip3
@Skip2:  inc     z:UIDP(wRandomSeed+1)
@Skip3:  lda     z:UIDP(wRandomSeed+1)
        clc
        adc     z:UIDP(wRandomSeed)
        xba
        pla
        jsr     Multiply8x8
        xba
        rts

; ----------------------------------------------------------------------------
; A(lo) * B(hi) -> A16 via $BE-$C0
Multiply8x8:  sta     z:UIDP(wMulDivA+1)
        xba
        sta     z:UIDP(wMulDivA+2)
        stz     z:UIDP(wMulDivA)
        ldy     #$0008
@Loop:  asl     z:UIDP(wMulDivA)
        rol     z:UIDP(wMulDivA+1)
        bcc     @Skip
        lda     z:UIDP(wMulDivA+2)
        clc
        adc     z:UIDP(wMulDivA)
        sta     z:UIDP(wMulDivA)
        lda     z:UIDP(wMulDivA+1)
        adc     #$00
        sta     z:UIDP(wMulDivA+1)
@Skip:  dey
        bne     @Loop
        lda     z:UIDP(wMulDivA+1)
        xba
        lda     z:UIDP(wMulDivA)
        rts

; ----------------------------------------------------------------------------
; copy [$82] -> [$85]; $DB,n = n zero bytes, $DB,$01 = literal $DB, $DB,$00 = end
DecompressZeroRLE:  lda     #$00
        xba
        ldy     #$0000
@Loop:  lda     [wActorVector-$7E0100]
        inc     z:UIDP(wActorVector)
        bne     @Skip
        inc     z:UIDP(wActorVector+1)
        bne     @Skip
        inc     z:UIDP(wActorVector+2)
        pha
        lda     #$80
        sta     z:UIDP(wActorVector+1)
        pla
@Skip:  cmp     #$DB
        bne     @Skip6
        lda     [wActorVector-$7E0100]
        inc     z:UIDP(wActorVector)
        bne     @Skip2
        inc     z:UIDP(wActorVector+1)
        bne     @Skip2
        inc     z:UIDP(wActorVector+2)
        pha
        lda     #$80
        sta     z:UIDP(wActorVector+1)
        pla
@Skip2:  cmp     #$00
        bne     @Skip3
        rts

; ----------------------------------------------------------------------------
@Skip3:  cmp     #$01
        bne     @Skip4
        lda     #$DB
        sta     [wActorPtr85-$7E0100],y
        iny
        bra     @Loop
        bra     @Skip5
@Skip4:  tax
        lda     #$00
@Loop2:  sta     [wActorPtr85-$7E0100],y
        iny
        dex
        bne     @Loop2
        bra     @Loop
@Skip5:  bra     @Skip7
@Skip6:  sta     [wActorPtr85-$7E0100],y
        iny
@Skip7:  bra     @Loop
; store A in wYellowMenuCommand unless one is pending
PostYellowMenuCommand:  ldy     a:ABS16(wYellowMenuCommand)
        bne     @Return
        sta     a:ABS16(wYellowMenuCommand)
@Return:  rts

; ----------------------------------------------------------------------------
PostYellowMenuCommand_CellOffset:  lda     #$00
        xba
        lda     z:UIDP(wScratch6A)
        asl     a
        clc
        adc     z:UIDP(wScratch69)
        asl     a
        asl     a
        sta     z:UIDP(wScratch6B)
        lda     z:UIDP(wScratch69)
        asl     a
        clc
        adc     z:UIDP(wScratch69)
        asl     a
        asl     a
        asl     a
        sec
        sbc     z:UIDP(wScratch6B)
        clc
        adc     #$54
        tax
        lda     #$6F
        clc
        adc     z:UIDP(wScratch6B)
        tay
        rts

; ----------------------------------------------------------------------------

