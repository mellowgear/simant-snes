; Hidden sound test (mode $44).
; ----------------------------------------------------------------------------
; mode $44: hidden sound test: five values $3F-$43 edited with the pad (+-1 and +-$10); a press on the fifth loads that sound set (SoundEntry_LoadSet)
GM_SoundTest:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        stz     APUIO0
        jsr     LoadMenuScreenGfx
        ldx     #$0000
        ldy     #$0000
        lda     #ACTOR_KIND_CURSOR
        jsl     SpawnActor
        jsr     EnableNmi
        jsr     FadeIn
        lda     #$14
        jsr     WaitFrames
        lda     z:UIDP(wCursorMaxX)
        pha
        lda     z:UIDP(wCursorMaxY)
        pha
        lda     z:UIDP(wCursorMinX)
        sta     z:UIDP(wCursorMaxX)
        lda     z:UIDP(wCursorMinY)
        sta     z:UIDP(wCursorMaxY)
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        ldx     #$0A08
        ldy     #$8BC4
        lda     #$0F
        jsr     OpenTextBox
        stz     a:ABS16(wSoundTestValues)
        stz     a:ABS16(wSoundTestValues+1)
        stz     a:ABS16(wSoundTestValues+2)
        stz     a:ABS16(wSoundTestValues+3)
        stz     a:ABS16(wSoundTestValues+4)
        stz     z:UIDP(wMenuCursor)
@Loop:  jsr     WaitFrame
        jsr     DrawApuPortValues
        lda     z:UIDP(wJoyPressed+1)
        and     #$08
        beq     @upDone
        dec     z:UIDP(wMenuCursor)
        bpl     @upDone
        lda     #$04
        sta     z:UIDP(wMenuCursor)
@upDone:  lda     z:UIDP(wJoyPressed+1)
        and     #$04
        beq     @downDone
        inc     z:UIDP(wMenuCursor)
        lda     z:UIDP(wMenuCursor)
        cmp     #$05
        bcc     @downDone
        stz     z:UIDP(wMenuCursor)
@downDone:  lda     #$00
        xba
        lda     z:UIDP(wMenuCursor)
        tax
        lda     JOY1H
        and     #$40
        beq     @yDone
        lda     z:UIDP(wJoyPressed+1)
        and     #$40
        beq     @yRepeat
        lda     #$10
        sta     z:UIDP(wSoundTestRepeat)
        bra     @decValue
@yRepeat:  dec     z:UIDP(wSoundTestRepeat)
        bne     @yDone
        lda     #$08
        sta     z:UIDP(wSoundTestRepeat)
@decValue:  dec     a:ABS16(wSoundTestValues),x
@yDone:  lda     JOY1L
        and     #$80
        beq     @aDone
        lda     z:UIDP(wJoyPressed)
        and     #$80
        beq     @aRepeat
        lda     #$10
        sta     z:UIDP(wSoundTestRepeat)
        bra     @incValue
@aRepeat:  dec     z:UIDP(wSoundTestRepeat)
        bne     @aDone
        lda     #$08
        sta     z:UIDP(wSoundTestRepeat)
@incValue:  inc     a:ABS16(wSoundTestValues),x
@aDone:  lda     JOY1H
        and     #$80
        beq     @bDone
        lda     z:UIDP(wJoyPressed+1)
        and     #$80
        beq     @bRepeat
        lda     #$10
        sta     z:UIDP(wSoundTestRepeat)
        bra     @subSixteen
@bRepeat:  dec     z:UIDP(wSoundTestRepeat)
        bne     @bDone
        lda     #$08
        sta     z:UIDP(wSoundTestRepeat)
@subSixteen:  lda     a:ABS16(wSoundTestValues),x
        sec
        sbc     #$10
        sta     a:ABS16(wSoundTestValues),x
@bDone:  lda     JOY1L
        and     #$40
        beq     @xDone
        lda     z:UIDP(wJoyPressed)
        and     #$40
        beq     @xRepeat
        lda     #$10
        sta     z:UIDP(wSoundTestRepeat)
        bra     @addSixteen
@xRepeat:  dec     z:UIDP(wSoundTestRepeat)
        bne     @xDone
        lda     #$08
        sta     z:UIDP(wSoundTestRepeat)
@addSixteen:  lda     a:ABS16(wSoundTestValues),x
        clc
        adc     #$10
        sta     a:ABS16(wSoundTestValues),x
@xDone:  lda     z:UIDP(wJoyPressed+1)
        and     #$10
        beq     @startDone
        cpx     #$0004
        bne     @writeApuPort
        lda     a:ABS16(wSoundTestValues+4)
        phx
        ldx     #$0A00
        jsl     SoundEntry_LoadSet
        phx
        pha
        ldx     #$0000
        ldy     #$8BF9
        jsr     CopyStringToBuffer
        pla
        jsr     PrintSigned16
        ldy     #$8C04
        jsr     CopyStringToBuffer
        rep     #$20
        .a16
        pla
        sep     #$20
        .a8
        jsr     PrintSigned16
        lda     #$FF
        sta     a:ABS16(wTextBuffer),x
        inx
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        ldx     #$1110
        ldy     #$0B00
        lda     #$0C
        jsr     OpenTextBox
        plx
        bra     @startDone
@writeApuPort:  lda     a:ABS16(wSoundTestValues),x
        sta     APUIO0,x
@startDone:  lda     z:UIDP(wJoyPressed+1)
        and     #$20
        bne     @exitSoundTest
        jmp     @Loop

; ----------------------------------------------------------------------------
@exitSoundTest:  lda     #$16
        sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; print signed 16-bit value as sign + hex
PrintSigned16:  xba
        bpl     @highBitClear
        xba
        rep     #$20
        .a16
        eor     #$FFFF
        inc     a
        sep     #$20
        .a8
        pha
        xba
        jsr     BufferHexByteNoLead
        pla
        jsr     BufferHexByteNoLead
        bra     @printSuffix
@highBitClear:  xba
        pha
        xba
        pha
        lda     #$2D
        sta     a:ABS16(wTextBuffer),x
        inx
        pla
        jsr     BufferHexByteNoLead
        pla
        jsr     BufferHexByteNoLead
@printSuffix:  ldy     #$8C10
        jsr     CopyStringToBuffer
        rts

; ----------------------------------------------------------------------------
; sound test: print APUIO0-3 values as hex
DrawApuPortValues:  lda     #$2C
        sta     z:UIDP(wTextAttr)
        ldx     #$0A12
        lda     APUIO0
        jsr     QueueHexByte
        ldx     #$0B12
        lda     APUIO1
        jsr     QueueHexByte
        ldx     #$0C12
        lda     APUIO2
        jsr     QueueHexByte
        ldx     #$0D12
        lda     APUIO3
        jsr     QueueHexByte
        ldx     #$0A15
        lda     a:ABS16(wSoundTestValues)
        jsr     QueueHexByte
        ldx     #$0B15
        lda     a:ABS16(wSoundTestValues+1)
        jsr     QueueHexByte
        ldx     #$0C15
        lda     a:ABS16(wSoundTestValues+2)
        jsr     QueueHexByte
        ldx     #$0D15
        lda     a:ABS16(wSoundTestValues+3)
        jsr     QueueHexByte
        ldx     #$0E15
        lda     a:ABS16(wSoundTestValues+4)
        jsr     QueueHexByte
        lda     z:UIDP(wFrameCounter)
        and     #$10
        bne     @done
        lda     #$0A
        clc
        adc     z:UIDP(wMenuCursor)
        xba
        lda     #$15
        tax
        ldy     #$8BF6
        jsr     QueueText01
@done:  rts
