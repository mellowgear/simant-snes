; Ant Encyclopedia (modes $2E-$2F).
; ----------------------------------------------------------------------------
; mode $2E: Ant Encyclopedia
GM_Encyclopedia_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     ResetPpuState
        jsr     SetCursorLimitsFullScreen
        lda     #$03
        sta     z:UIDP(wDpadCursorSpeed)
        lda     #$01
        sta     BGMODE
        lda     #$00
        sta     z:UIDP(wBitmapMode)
        jsr     SetBgMapAddrs
        lda     #$50
        sta     BG12NBA
        lda     #$02
        sta     BG34NBA
        lda     #$62
        sta     OBSEL
        jsr     SetObjSizeTable
        lda     #$03
        sta     a:ABS16(wTextColorBg)
        lda     #$02
        sta     a:ABS16(wTextColorShadow)
        lda     #$01
        sta     a:ABS16(wTextColor)
        lda     #$74
        sta     z:UIDP(wTextMapHigh)
        lda     #ACTOR_KIND_CURSOR
        jsl     SpawnActor
        stz     a:ABS16(wCursorTile)
        lda     #$18
        sta     a:ABS16(wCursorAttr)
        lda     #ACTOR_KIND_MENU_HOTSPOTS
        jsl     SpawnActor
        rep     #$20
        .a16
        lda     #.loword(EncyclopediaHotspots)
        sta     a:ACTOR_XFRAC,x
        sep     #$20
        .a8
        lda     #^EncyclopediaHotspots
        sta     a:ACTOR_DIR,x
        lda     #$FF
        sta     z:UIDP(wMenuSelection)
        lda     #^EncyclopediaBackgroundGfx
        ldy     #.loword(EncyclopediaBackgroundGfx)
        jsr     Decompress
        ldx     #$4000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^EncyclopediaTilemap
        ldy     #.loword(EncyclopediaTilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7000
        jsr     DmaToVram
        jsl     PushDataBank7E
        jsl     ClearBitmapBuffer
        jsl     PopDataBank
        ldx     #$3800
        ldy     #$2000
        jsr     DmaToVram
        ldx     #$7800
        lda     #$00
        xba
        lda     #$00
        jsr     FillTilemapIncrementing
        lda     #^SpritesHumansDogsGfx
        ldy     #.loword(SpritesHumansDogsGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^FontGfx
        ldy     #.loword(FontGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$6000
        jsr     DmaToVram
        rep     #$20
        .a16
        lda     #$0100
        sep     #$20
        .a8
        ldx     #$7400
        jsr     FillTilemapWord
        lda     #^EncyclopediaPalette
        ldy     #.loword(EncyclopediaPalette)
        jsr     DmaPalette512
        lda     #$0A
        jsl     f:PlayMusic
        jsr     EnableNmi
        jsr     DrawEncyclopediaIndexMenu
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $2F: the encyclopedia itself; runs until exit, then mode $16. 30 pages are
; messages $00-$1D (ShowMessage -> ShowEncyclopediaPicture), in five topics starting at
; $00/$06/$11/$14/$1A. Hotspots 0-4 pick a topic, 5 exit, 6 next page, 7 scroll.
GM_Encyclopedia:  jsr     FadeInMosaic
; Reset selection, set index cursor bounds and redraw topic menu
Encyclopedia_ShowIndex:  lda     #$FF
        sta     z:UIDP(wMenuSelection)
        jsr     SetEncyclopediaIndexCursorBounds
        jsr     DrawEncyclopediaIndexMenu
; Index input loop: dispatch selection or B/right-click exits
Encyclopedia_IndexLoop:  jsr     WaitFrame
        lda     z:UIDP(wMenuSelection)
        bmi     @noSelection
        xba
        lda     #$00
        xba
        asl     a
        tax
        jmp     (EncyclopediaMenuJumpTable,x)
@noSelection:  lda     a:ABS16(wMouseConnected)
        bne     @mouse
        lda     z:UIDP(wJoyPressed+1)
        and     #$80
        bne     Encyclopedia_FadeToMenu
        bra     @next
@mouse:  lda     a:ABS16(wMouseButtonsPressed)
        and     #$02
        bne     Encyclopedia_FadeToMenu
@next:  bra     Encyclopedia_IndexLoop
; Fade out and return to main menu (mode $16)
Encyclopedia_FadeToMenu:  jsr     StopMusicAndFadeOutMosaic
        lda     #$16
        sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; Mosaic out, show page wEncyclopediaTopic, redraw the page menu, mosaic in.
; wTextLines = page lines - 4 = scroll steps left.
Encyclopedia_ShowPage:  jsr     SetEncyclopediaPageCursorBounds
        jsr     MosaicFadeOut
        jsr     WaitFrame
        lda     a:ABS16(wEncyclopediaTopic)
        jsr     ShowMessage
        jsr     DrawEncyclopediaPageMenu
        jsr     MosaicFadeIn
        lda     z:UIDP(wTextLines)
        sec
        sbc     #$04
        sta     z:UIDP(wTextLines)
; Reset selection then enter page input loop
Encyclopedia_PageInput:  lda     #$FF
        sta     z:UIDP(wMenuSelection)
; Page input loop: dispatch selection or B/right-click back to index
Encyclopedia_PageLoop:  jsr     WaitFrame
        lda     z:UIDP(wMenuSelection)
        bmi     @noSelection
        xba
        lda     #$00
        xba
        asl     a
        tax
        jmp     (EncyclopediaMenuJumpTable,x)
@noSelection:  lda     a:ABS16(wMouseConnected)
        bne     @mouse
        lda     z:UIDP(wJoyPressed+1)
        and     #$80
        bne     Encyclopedia_ShowIndex
        bra     @next
@mouse:  lda     a:ABS16(wMouseButtonsPressed)
        and     #$02
        bne     Encyclopedia_ShowIndex
@next:  bra     Encyclopedia_PageLoop
; Jump table for encyclopedia menu selections
EncyclopediaMenuJumpTable:  .addr   Encyclopedia_Topic0
        .addr   Encyclopedia_Topic1
        .addr   Encyclopedia_Topic2
        .addr   Encyclopedia_Topic3
        .addr   Encyclopedia_Topic4
        .addr   Encyclopedia_FadeToMenu
        .addr   Encyclopedia_NextPage
        .addr   Encyclopedia_ScrollText
; ----------------------------------------------------------------------------
; Select topic page $00
Encyclopedia_Topic0:  stz     a:ABS16(wEncyclopediaTopic)
        bra     Encyclopedia_ShowPage
; Select topic page $06
Encyclopedia_Topic1:  lda     #$06
        sta     a:ABS16(wEncyclopediaTopic)
        bra     Encyclopedia_ShowPage
; Select topic page $11
Encyclopedia_Topic2:  lda     #$11
        sta     a:ABS16(wEncyclopediaTopic)
        bra     Encyclopedia_ShowPage
; Select topic page $14
Encyclopedia_Topic3:  lda     #$14
        sta     a:ABS16(wEncyclopediaTopic)
        bra     Encyclopedia_ShowPage
; Select topic page $1A
Encyclopedia_Topic4:  lda     #$1A
        sta     a:ABS16(wEncyclopediaTopic)
        bra     Encyclopedia_ShowPage
; Advance to next page; back to index at end of topic
Encyclopedia_NextPage:  inc     a:ABS16(wEncyclopediaTopic)
        lda     a:ABS16(wEncyclopediaTopic)
        cmp     #$06
        beq     @endOfTopic
        cmp     #$11
        beq     @endOfTopic
        cmp     #$14
        beq     @endOfTopic
        cmp     #$1A
        beq     @endOfTopic
        cmp     #$1E
        beq     @endOfTopic
        jmp     Encyclopedia_ShowPage

; ----------------------------------------------------------------------------
@endOfTopic:  jmp     Encyclopedia_ShowIndex

; ----------------------------------------------------------------------------
; Scroll the page text 10 px (BG3 VOFS, 1 px a frame) while wTextLines steps remain.
Encyclopedia_ScrollText:  dec     z:UIDP(wTextLines)
        bpl     @reload
        jmp     Encyclopedia_PageInput

; ----------------------------------------------------------------------------
@reload:  lda     #$09
        sta     z:UIDP(wLoopCounter)
@Loop:  jsr     WaitFrame
        rep     #$20
        .a16
        inc     z:UIDP(wBG3VOfsShadow)
        sep     #$20
        .a8
        dec     z:UIDP(wLoopCounter)
        bpl     @Loop
        jmp     Encyclopedia_PageInput

; ----------------------------------------------------------------------------
; Set cursor limits/position for the index menu
SetEncyclopediaIndexCursorBounds:  lda     #$7F
        sta     z:UIDP(wCursorMinX)
        sta     z:UIDP(wCursorX)
        lda     #$80
        sta     z:UIDP(wCursorMaxX)
        lda     #$28
        sta     z:UIDP(wCursorMinY)
        sta     z:UIDP(wCursorY)
        lda     #$78
        sta     z:UIDP(wCursorMaxY)
        rts

; ----------------------------------------------------------------------------
; Set cursor limits/position for the page view
SetEncyclopediaPageCursorBounds:  lda     #$EF
        sta     z:UIDP(wCursorMinX)
        sta     z:UIDP(wCursorX)
        lda     #$F0
        sta     z:UIDP(wCursorMaxX)
        lda     #$68
        sta     z:UIDP(wCursorMinY)
        sta     z:UIDP(wCursorY)
        lda     #$78
        sta     z:UIDP(wCursorMaxY)
        rts

; ----------------------------------------------------------------------------
; Ramp MOSAIC size 0->15 every 2 frames
MosaicFadeOut:  stz     z:UIDP(wLoopCounter)
@Loop:  jsr     SetMosaicLevel
        lda     #$02
        jsr     WaitFrames
        inc     z:UIDP(wLoopCounter)
        lda     z:UIDP(wLoopCounter)
        cmp     #$10
        bne     @Loop
        rts

; ----------------------------------------------------------------------------
; Ramp MOSAIC size 15->0 every 2 frames
MosaicFadeIn:  lda     #$0F
        sta     z:UIDP(wLoopCounter)
@Loop:  jsr     SetMosaicLevel
        lda     #$02
        jsr     WaitFrames
        dec     z:UIDP(wLoopCounter)
        bpl     @Loop
        rts

; ----------------------------------------------------------------------------
; Write MOSAIC = ($6C<<4)|$06
SetMosaicLevel:  lda     z:UIDP(wLoopCounter)
        asl     a
        asl     a
        asl     a
        asl     a
        ora     #$06
        sta     MOSAIC
        rts

; ----------------------------------------------------------------------------
; Queue the encyclopedia topic menu text rows
DrawEncyclopediaIndexMenu:  lda     #$0D
        sta     z:UIDP(wTextAttr)
        jsr     WaitFrame
        ldx     #$0303
        ldy     #$89E7
        jsr     QueueText01
        ldx     #$0403
        ldy     #$89E7
        jsr     QueueText01
        ldx     #$0503
        ldy     #$89F9
        jsr     QueueText01
        ldx     #$0603
        ldy     #$89E7
        jsr     QueueText01
        ldx     #$0703
        ldy     #$8A0B
        jsr     QueueText01
        ldx     #$0803
        ldy     #$89E7
        jsr     QueueText01
        ldx     #$0903
        ldy     #$8A1D
        jsr     QueueText01
        jsr     WaitFrame
        ldx     #$0A03
        ldy     #$89E7
        jsr     QueueText01
        ldx     #$0B03
        ldy     #$8A2F
        jsr     QueueText01
        ldx     #$0C03
        ldy     #$89E7
        jsr     QueueText01
        ldx     #$0D03
        ldy     #$8A41
        jsr     QueueText01
        ldx     #$0E03
        ldy     #$89E7
        jsr     QueueText01
        ldx     #$0F03
        ldy     #$8A53
        jsr     QueueText01
        jsr     WaitFrame
        ldx     #$0F03
        ldy     #$8A53
        jsr     QueueText01
        jsr     WaitFrame
        rts

; ----------------------------------------------------------------------------
; Queue the page-view side menu text rows
DrawEncyclopediaPageMenu:  lda     #$08
        sta     z:UIDP(wTextAttr)
        jsr     WaitFrame
        ldx     #$0303
        ldy     #$8A65
        jsr     QueueText01
        ldx     #$0403
        ldy     #$8A77
        jsr     QueueText01
        ldx     #$0503
        ldy     #$8A89
        jsr     QueueText01
        ldx     #$0603
        ldy     #$8A9B
        jsr     QueueText01
        ldx     #$0703
        ldy     #$8AAD
        jsr     QueueText01
        ldx     #$0803
        ldy     #$8ABF
        jsr     QueueText01
        ldx     #$0903
        ldy     #$8AD1
        jsr     QueueText01
        jsr     WaitFrame
        ldx     #$0A03
        ldy     #$8AE3
        jsr     QueueText01
        ldx     #$0B03
        ldy     #$8AF5
        jsr     QueueText01
        ldx     #$0C03
        ldy     #$8B07
        jsr     QueueText01
        ldx     #$0D03
        ldy     #$8B19
        jsr     QueueText01
        ldx     #$0E03
        ldy     #$8B2B
        jsr     QueueText01
        ldx     #$0F03
        ldy     #$8B3D
        jsr     QueueText01
        rts
