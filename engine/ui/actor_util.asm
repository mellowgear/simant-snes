; Actor/sprite helpers: movement, velocity, OAM sprite output, cursor hit test, Random, multiply, zero-RLE decompress.
; ----------------------------------------------------------------------------
; State handler: in Y = actor record. Count ACTOR_TIMER down and free the actor when it hits 0.
ActorCountdownFree:  tyx
        dec     a:ACTOR_TIMER,x
        beq     @Skip
        rts

; ----------------------------------------------------------------------------
@Skip:  stz     a:ACTOR_KIND,x
        rts

; ----------------------------------------------------------------------------
; kind $72: "THE END" lettering (seen, p1). Two sprites: the actor's own and tile $08 64 px right.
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
; Draw the actor from per-direction frame tables: tile = [wActorVector][frame*8+dir] (name table 1),
; attr = [wActorPtr85][same] | ACTOR_ATTR; plus the ACTOR_HEIGHT shadow sprite. Caller sets both pointers.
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
        ora     a:ACTOR_ATTR,x
        sta     z:UIDP(wSpriteAttr)
        jsr     SetSpritePosFromActor
        lda     a:ACTOR_HEIGHT,x
        sta     z:UIDP(wSpriteShadowOffset)
        jsr     DrawActorSprite
        stz     z:UIDP(wSpriteShadowOffset)
        rts

; ----------------------------------------------------------------------------
; ACTOR_VX/VY = speed Y * sin/cos of heading ACTOR_DIR: angle = (dir - 2) * 32 (Mode7_ScaledSin/Cos).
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
; Add ACTOR_VX/VY to the position (8.8; x wraps at $800, y at $400). Only while wCurrentTask = 4, so
; nothing moves on frames run by another task (?).
MoveActor:  lda     a:ABS16(wCurrentTask)
        cmp     #$04
        bne     @Return
        jsr     MoveActorX
        jsr     MoveActorY
@Return:  rts

; ----------------------------------------------------------------------------
; Sign-extend the 8.8 velocity and add it with the fraction byte; same for MoveActorY.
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
; Random position on the 16 px grid: x = 0..$7F0, y = 0..$3F0.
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
; Draw a 6-sprite figure: one sprite in ACTOR_ATTR's size at (-12,-12), then small ones walking tiles
; +2, +$10, +$10, -1, -1 around it. ACTOR_ATTR bit 5 (h-flip) mirrors the x walk. Used by kind $2F.
DrawActorShadowed:  jsr     SetSpriteTileFromActor
        lda     a:ACTOR_ATTR,x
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
; Draw a 3x3 block of 32 px sprites (tiles +4 per column, +$40 per row) centred on the actor
; (-48,-48 to the top left). No flipping.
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
; Draw a 2x2 block of 32 px sprites (tiles +4 / +$40) centred on the actor. ACTOR_ATTR bit 5 (h-flip)
; and bit 6 (v-flip) pick one of four layouts so the block mirrors as a whole.
DrawActorByBankMode:  lda     #$00
        xba
        lda     a:ACTOR_ATTR,x
        txy
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        and     #$06
        tax
        jmp     (@StateTable,x)
@StateTable:  .addr   DrawActorByBankMode_0
        .addr   DrawActorByBankMode_1
        .addr   DrawActorByBankMode_2
        .addr   DrawActorByBankMode_3
; ----------------------------------------------------------------------------
DrawActorByBankMode_0:  tyx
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
DrawActorByBankMode_2:  tyx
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
DrawActorByBankMode_1:  tyx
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
DrawActorByBankMode_3:  tyx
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
; wSpriteX/Y = actor position + (A, Y) (16-bit offsets; the caller puts A's high byte in B first).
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
; Draw the actor as one sprite: tile ACTOR_TILE + ACTOR_FRAME, attr ACTOR_ATTR, centred on ACTOR_X/Y.
DrawActor:  jsr     SetSpritePosFromActor
        jsr     SetSpriteTileFromActor
        jsr     DrawActorSprite
        rts

; ----------------------------------------------------------------------------
; wSpriteX/Y = actor position minus half the sprite size (wSpriteHalfSizeLarge when ACTOR_ATTR bit 7).
SetSpritePosFromActor:  lda     a:ACTOR_ATTR,x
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
; wSpriteTile (word, bit 8 into wSpriteTileHigh) = ACTOR_TILE + ACTOR_FRAME; wSpriteAttr = ACTOR_ATTR.
SetSpriteTileFromActor:  lda     #$00
        xba
        lda     a:ACTOR_FRAME,x
        rep     #$20
        .a16
        clc
        adc     a:ACTOR_TILE,x
        sta     z:UIDP(wSpriteTile)
        sep     #$20
        .a8
        lda     a:ACTOR_ATTR,x
        sta     z:UIDP(wSpriteAttr)
        rts

; ----------------------------------------------------------------------------
; Emit the sprite in wSprite* at wOamCursor. If wSpriteShadowOffset != 0 also emit a palette-2 copy that
; far down-right at wOamShadowCursor. Advances the cursors; preserves X and wSpriteX/Y/Attr.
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
; Write one OAM entry at offset Y of wOamBuffer: screen pos = wSpriteX/Y - wSpriteScrollX/Y, tile
; wSpriteTile, attr (wSpriteAttr << 1) | wSpriteTileHigh bit 0; wSpriteAttr bit 7 becomes the size bit
; and x bit 8 the high-table x bit. Out: Y += 4, or unchanged if the sprite is off screen (x outside
; -64..255, y outside -32..223). Trashes X.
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
        rol     a               ; carry out = size bit for the high table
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
; Keeps the other three sprites' bits of a high-table byte, by entry & 3.
OamHighMaskTable:  .byte   $FC
        .byte   $F3
        .byte   $CF
        .byte   $3F
; PutOamSprite preserving X.
PutOamSpriteKeepX:  phx
        jsr     PutOamSprite
        plx
        rts

; ----------------------------------------------------------------------------
; wSpriteX/Y += wSpriteScrollX/Y (screen to world coordinates for PutOamSprite).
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
; Carry set if a button is held (pad: A, B, X or Y; mouse: either button) and the actor's on-screen
; position is within 16 px of the cursor (wCursorX/Y) on both axes.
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
; jmp (wActorVector): UpdateActors' handler call.
JumpVector82:  jmp     (ABS16(wActorVector))

; ----------------------------------------------------------------------------
; Out: A = random 0..A-1. wRandomSeed lo = lo*5+1; hi = hi<<1 | (old bit 7 ^ old bit 4); the value is
; (hi + lo) * A >> 8. Separate from the sim RNG.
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
; A16 = A * B (8x8 unsigned; B = high byte of A on entry). Uses wMulDivA+0..2, Y.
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
; Unpack [wActorVector] to [wActorPtr85]: $DB,$00 = end, $DB,$01 = a literal $DB, $DB,n = n zeros,
; other bytes copy. The source pointer steps into the next LoROM bank at $8000.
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
; In: wScratch69 = column, wScratch6A = row of the 7x7 house yard map.
; Out: X = $54 + 20*col - 8*row, Y = $6F + 4*col + 8*row (the section's screen position (?)).
HouseSectionScreenPos:  lda     #$00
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

