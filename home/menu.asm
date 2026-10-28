; RunMenu: the text menus (cursor row in wMenuCursor, pad or mouse) and their helpers.
RunMenu:  .a8
        sta     z:UIDP(wMenuCursor)
        lda     z:UIDP(wTextAttr)
        pha
        lda     z:UIDP(wCursorMinX)
        pha
        lda     z:UIDP(wCursorMaxX)
        pha
        lda     z:UIDP(wCursorMinY)
        pha
        lda     z:UIDP(wCursorMaxY)
        pha
        lda     z:UIDP(wDpadCursorSpeed)
        pha
        lda     #$02
        sta     z:UIDP(wDpadCursorSpeed)
        jsr     WaitFrame
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        lda     z:UIDP(wMenuCursor)
        jsr     SetupMenuBox
        jsr     WaitFrame
        lda     [wMenuItems-$7E0100]
        sta     z:UIDP(wMenuCursor)
@drawLoop:  jsr     DrawMenuCursorItem
        lda     z:UIDP(wMenuCursor)
        cmp     #$03
        bne     @notSlot3
        jsr     WaitFrame
@notSlot3:  dec     z:UIDP(wMenuCursor)
        bpl     @drawLoop
        lda     #$FF
        sta     z:UIDP(wMenuCursor)
        sta     z:UIDP(wMenuCursorPrev)
@inputLoop:  jsr     WaitFrame
        lda     z:UIDP(wMenuCursor)
        sta     z:UIDP(wMenuCursorPrev)
        lda     z:UIDP(wCursorY)
        lsr     a
        lsr     a
        lsr     a
        sec
        sbc     z:UIDP(wBoxTop)
        cmp     [wMenuItems-$7E0100]
        bcc     @inRange
        lda     #$FF
@inRange:  sta     z:UIDP(wMenuCursor)
        cmp     z:UIDP(wMenuCursorPrev)
        beq     @sameItem
        lda     z:UIDP(wMenuCursor)
        pha
        lda     z:UIDP(wMenuCursorPrev)
        sta     z:UIDP(wMenuCursor)
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        jsr     DrawMenuCursorItem
        lda     #$2C
        jsl     f:PlaySfx3
        pla
        sta     z:UIDP(wMenuCursor)
        lda     a:ABS16(wMenuHighlightPalette)
        sta     z:UIDP(wTextAttr)
        jsr     DrawMenuCursorItem
@sameItem:  lda     a:ABS16(wMouseConnected)
        bne     @mouseConfirm
        lda     z:UIDP(wJoyPressed)
        and     #$80
        bne     @confirm
        bra     @checkCancel
        bra     @confirm
@mouseConfirm:  lda     a:ABS16(wMouseButtonsPressed)
        and     #$01
        bne     @confirm
        bra     @checkCancel
@confirm:  lda     z:UIDP(wMenuCursor)
        cmp     [wMenuItems-$7E0100]
        bcs     @checkCancel
        lda     #$2E
        jsl     f:PlaySfx3
        jsr     FlashMenuCursor
        jsr     SetCursorLimitsFullScreen
        pla
        sta     z:UIDP(wDpadCursorSpeed)
        pla
        sta     z:UIDP(wCursorMaxY)
        pla
        sta     z:UIDP(wCursorMinY)
        pla
        sta     z:UIDP(wCursorMaxX)
        pla
        sta     z:UIDP(wCursorMinX)
        pla
        sta     z:UIDP(wTextAttr)
        lda     #$FF
        sta     z:UIDP(wMenuSelection)
        sta     z:UIDP(wMenuSelection+1)
        sec
        rts

; ----------------------------------------------------------------------------
@checkCancel:  lda     a:ABS16(wMouseConnected)
        bne     @mouseCancel
        lda     z:UIDP(wJoyPressed+1)
        and     #$80
        bne     @cancel
        jmp     @inputLoop

; ----------------------------------------------------------------------------
        bra     @cancel
@mouseCancel:  lda     a:ABS16(wMouseButtonsPressed)
        and     #$02
        bne     @cancel
        jmp     @inputLoop

; ----------------------------------------------------------------------------
@cancel:  jsr     WaitFrame
        jsr     WaitFrame
        jsr     SetCursorLimitsFullScreen
        pla
        sta     z:UIDP(wDpadCursorSpeed)
        pla
        sta     z:UIDP(wCursorMaxY)
        pla
        sta     z:UIDP(wCursorMinY)
        pla
        sta     z:UIDP(wCursorMaxX)
        pla
        sta     z:UIDP(wCursorMinX)
        pla
        sta     z:UIDP(wTextAttr)
        lda     #$FF
        sta     z:UIDP(wMenuSelection)
        sta     z:UIDP(wMenuSelection+1)
        clc
        rts

; ----------------------------------------------------------------------------
; blink selected menu item 5 times between palettes $2E/$2F
FlashMenuCursor:  lda     #$04
        sta     z:UIDP(wLoopCounter)
@Loop:  lda     #$04
        jsr     WaitFrames
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        jsr     DrawMenuCursorItem
        lda     #$04
        jsr     WaitFrames
        lda     a:ABS16(wMenuHighlightPalette)
        sta     z:UIDP(wTextAttr)
        jsr     DrawMenuCursorItem
        dec     z:UIDP(wLoopCounter)
        bpl     @Loop
        jsr     WaitFrame
        jsr     WaitFrame
        rts

; ----------------------------------------------------------------------------
; X = pos, A = height, Y = item list: compute menu box bounds
SetupMenuBox:  stx     z:UIDP(wBoxLeft)
        clc
        adc     z:UIDP(wBoxLeft)
        dec     a
        sta     z:UIDP(wBoxRight)
        sty     z:UIDP(wMenuItems)
        lda     #$01
        sta     z:UIDP(wMenuItems+2)
        lda     z:UIDP(wBoxTop)
        clc
        adc     [wMenuItems-$7E0100]
        dec     a
        sta     z:UIDP(wBoxBottom)
        lda     z:UIDP(wBoxRight)
        inc     a
        inc     a
        asl     a
        asl     a
        asl     a
        sta     z:UIDP(wCursorMinX)
        sta     z:UIDP(wCursorMaxX)
        sta     z:UIDP(wCursorX)
        lda     z:UIDP(wBoxTop)
        asl     a
        asl     a
        asl     a
        sta     z:UIDP(wCursorMinY)
        sta     z:UIDP(wCursorY)
        lda     z:UIDP(wBoxBottom)
        inc     a
        asl     a
        asl     a
        asl     a
        sta     z:UIDP(wCursorMaxY)
        lda     z:UIDP(wBoxTop)
        dec     a
        xba
        lda     z:UIDP(wBoxLeft)
        tax
        jsr     DrawTextBoxTopEdge
        jsr     WaitFrame
        stz     z:UIDP(wMenuCursor)
@itemLoop:  lda     z:UIDP(wBoxTop)
        clc
        adc     z:UIDP(wMenuCursor)
        xba
        lda     z:UIDP(wBoxLeft)
        tax
        jsr     DrawTextBoxMiddleRow
        inc     z:UIDP(wMenuCursor)
        lda     z:UIDP(wMenuCursor)
        and     #$01
        bne     @evenItem
        jsr     WaitFrame
@evenItem:  lda     z:UIDP(wMenuCursor)
        cmp     [wMenuItems-$7E0100]
        bne     @itemLoop
        jsr     WaitFrame
        lda     z:UIDP(wBoxTop)
        clc
        adc     z:UIDP(wMenuCursor)
        xba
        lda     z:UIDP(wBoxLeft)
        tax
        jsr     DrawTextBoxBottomEdge
        rts

; ----------------------------------------------------------------------------
; draw menu item wMenuCursor (if in range) in palette $8C
DrawMenuCursorItem:  lda     z:UIDP(wMenuCursor)
        cmp     [wMenuItems-$7E0100]
        bcc     @outOfRange
        rts

; ----------------------------------------------------------------------------
@outOfRange:  clc
        adc     z:UIDP(wBoxTop)
        xba
        lda     z:UIDP(wBoxLeft)
        tax
        lda     #$00
        xba
        lda     z:UIDP(wMenuCursor)
        asl     a
        inc     a
        tay
        lda     [wMenuItems-$7E0100],y
        iny
        xba
        lda     [wMenuItems-$7E0100],y
        xba
        tay
        jsr     QueueText01
        rts
