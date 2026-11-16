; RunMenu: the text menus (cursor row in wMenuCursor, pad or mouse) and their helpers.

; Modal text menu. A = box width, X = left column, wBoxTop = top row, Y = item list (bank 1 (?)): count byte,
; then a text pointer per item. Draws the box, then the cursor's row picks the item.
; Confirm: A button / left click on an item. Cancel: B / right click.
; Out: carry set = chosen, wMenuCursor = item; carry clear = cancelled.
; Saves and restores wTextAttr, the cursor limits and wDpadCursorSpeed; wMenuSelection = $FFFF.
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
        bra     @confirm                ; unreachable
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
        bra     @cancel                 ; unreachable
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
; Blink item wMenuCursor 5 times between wMenuPalette and wMenuHighlightPalette (4 frames each).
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
; X = left column, A = width, Y = item list (wBoxTop already set): set wBox* and cursor
; limits (cursor locked to the column right of the box), then draw the empty box.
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
; Draw item wMenuCursor's text in its box row with wTextAttr; nothing if out of range.
DrawMenuCursorItem:  lda     z:UIDP(wMenuCursor)
        cmp     [wMenuItems-$7E0100]
        bcc     @inRange
        rts

; ----------------------------------------------------------------------------
@inRange:  clc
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
