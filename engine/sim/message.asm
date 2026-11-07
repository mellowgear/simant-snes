; engine/sim/message.asm -- message posting, terrain revert

; PostMessage: A = message code; queues it in the 32-byte ring wMessageQueue for the UI thread.
; Codes $60-$6F always append. Any other code drops every entry queued after the newest
; $6x entry (or the whole queue) and takes its place, so only the latest such message waits.
; Out: wMessageQueueWrite advanced. Uses $BF as scratch.
PostMessage:
        sta     $BF
        lda     f:LOWRAM(wMessageQueueWrite)
        tax
        ; $6x codes: append at the write index
        lda     $BF
        sec
        sbc     #$0060
        cmp     #$0010
        bcc     PostMessage_Store
        bra     PostMessage_ScanBack
; walk back toward the read index for the newest $6x entry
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
        ; found one: store just after it
        jsr     PostMessage_NextSlot
        bra     PostMessage_Store
PostMessage_ScanBack:  txa
        cmp     f:LOWRAM(wMessageQueueRead)
        bne     PostMessage_ScanLoop
; store, write index = slot + 1
PostMessage_Store:  lda     $BF
        sep     #$20
        .a8
        sta     f:LOWRAM(wMessageQueue),x
        rep     #$20
        .a16
        jsr     PostMessage_NextSlot
        sta     f:LOWRAM(wMessageQueueWrite)
        rtl
; ring index helpers: X = (X +/- 1) & 31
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

; Y = map cell index: returns A = the level's original ground terrain for that cell,
; via the per-map surface map and terrain-translation table pointed to at $04:FF00-FF4F.
; Used to restore ground under removed objects (?). Uses $AB-$B0 as long pointers.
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
