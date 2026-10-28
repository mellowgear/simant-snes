; engine/sim/message.asm -- message posting, terrain revert

; A = message code: pushes it onto the message ring (wMessageQueue) for the UI thread.
PostMessage:
        sta     $BF
        lda     f:LOWRAM(wMessageQueueWrite)
        tax
        lda     $BF
        sec
        sbc     #$0060
        cmp     #$0010
        bcc     PostMessage_Store
        bra     PostMessage_ScanBack
PostMessage_ScanLoop:  jsr     PostMessage_PrevSlot
        sep     #$20
        .a8
        lda     #$00
        xba
        lda     f:LOWRAM(wMessageQueue),x
        rep     #$20
        .a16
        sec
        sbc     #$0060
        cmp     #$0010
        bcs     PostMessage_ScanBack
        jsr     PostMessage_NextSlot
        bra     PostMessage_Store
PostMessage_ScanBack:  txa
        cmp     f:LOWRAM(wMessageQueueRead)
        bne     PostMessage_ScanLoop
PostMessage_Store:  lda     $BF
        sep     #$20
        .a8
        sta     f:LOWRAM(wMessageQueue),x
        rep     #$20
        .a16
        jsr     PostMessage_NextSlot
        sta     f:LOWRAM(wMessageQueueWrite)
        rtl
PostMessage_NextSlot:  txa
        inc     a
        and     #$001F
        tax
        rts

PostMessage_PrevSlot:  txa
        dec     a
        and     #$001F
        tax
        rts

; Y = tile: looks up the underlying ground terrain for the current map through the tables at
; $04:FF00-FF4F.
RevertToGround:
        sep     #$20
        .a8
        lda     #$00
        xba
        lda     z:SIMDP(wMapNumber)
        tax
        lda     f:::SurfaceMapBanks,x
        sta     $AD
        lda     f:::TerrainTableBanks,x
        sta     $B0
        txa
        asl     a
        tax
        rep     #$20
        .a16
        lda     f:::SurfaceMapPtrs,x
        sta     $AB
        lda     f:::TerrainTablePtrs,x
        sta     $AE
        sep     #$20
        .a8
        lda     #$00
        xba
        lda     [$AB],y
        tay
        lda     [$AE],y
        rep     #$20
        .a16
        rtl
