; Message queue, text boxes and event popups.

; Called by the play views: run the ticker, then pop one message from the 32-entry ring
; wMessageQueue and show it. The sim task (slot 4) is paused while it shows.
; Message $41: a black-ant yellow ant (kind $10) gets message $4C instead; otherwise the
; reborn-as menu (no cancel) sets wYellowKind, then EVENT_REBORN.
; Out: carry set = a message was shown.
MessageQueue_Pop:
        jsr     UpdateTicker
        ldx     a:ABS16(wMessageQueueRead)
        cpx     a:ABS16(wMessageQueueWrite)
        bne     @haveMessage
        clc
        rts

; ----------------------------------------------------------------------------
@haveMessage:  stz     a:ABS16(wTaskActive+4)
        lda     a:ABS16(wMessageQueue),x
        pha
        txa
        inc     a
        and     #$1F
        sta     a:ABS16(wMessageQueueRead)
        pla
        cmp     #$41
        bne     @show
        lda     a:ABS16(wYellowKind)
        cmp     #$10
        bne     @notKind10
        lda     #$4C
        bra     @show
@notKind10:  jsr     WaitFrame
@rebirthMenu:  ldx     #$0808
        ldy     #$A196
        lda     #$0F
        jsr     RunMenu
        bcc     @rebirthMenu
        lda     #$00
        xba
        lda     z:UIDP(wMenuCursor)
        tax
        lda     YellowRebornKindTable,x
        sta     a:ABS16(wYellowKind)
        jsr     WaitFrame
        lda     #EVENT_REBORN
@show:  jsr     ShowMessage
        sec
        rts

; ----------------------------------------------------------------------------
; wYellowKind values for the reborn-as menu choices
YellowRebornKindTable:
        .byte   $10
        .byte   $30
        .byte   $20

; A = message id: wCurrentMessage = A, dispatch ShowMessageJumpTable[A/16].
ShowMessage:
        sta     z:UIDP(wCurrentMessage)
        xba
        lda     #$00
        xba
        lsr     a
        lsr     a
        lsr     a
        and     #$FE
        tax
        jmp     (ShowMessageJumpTable,x)
; ShowMessage handlers by message id / 16: $00-$1F encyclopedia pages, $20-$3F text boxes,
; $40-$4F event popups, $60-$6F ticker, $80-$BF tutorial boxes; the rest do nothing.
ShowMessageJumpTable:  .addr   ShowEncyclopediaPicture
        .addr   ShowEncyclopediaPicture
        .addr   ShowTextBoxMessage
        .addr   ShowTextBoxMessage
        .addr   ShowEventPopup
        .addr   ShowMessage_None
        .addr   StartTickerMessage
        .addr   ShowMessage_None
        .addr   ShowTutorialMessage
        .addr   ShowTutorialMessage
        .addr   ShowTutorialMessage
        .addr   ShowTutorialMessage
        .addr   ShowMessage_None
        .addr   ShowMessage_None
        .addr   ShowMessage_None
        .addr   ShowMessage_None
; ----------------------------------------------------------------------------
; Unused message class (rts)
ShowMessage_None:  rts

; ----------------------------------------------------------------------------
; Message $20-$3F: play its TextBoxMessageSfx, open TextBoxTable[id & $1F], wait 10 s or a button.
ShowTextBoxMessage:  lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        lda     #$00
        xba
        lda     z:UIDP(wCurrentMessage)
        and     #$1F
        sta     z:UIDP(wCurrentMessage)
        tay
        lda     TextBoxMessageSfx,y
        jsl     f:PlaySfx3
        lda     z:UIDP(wCurrentMessage)
        asl     a
        tax
        ldy     TextBoxTable,x
        ldx     #$0608
        lda     #$12
        jsr     OpenTextBox
        jsr     WaitTenSecondsOrButton
        rts

; ----------------------------------------------------------------------------
TextBoxTable:
        textptr TextPopup_PleaseSelectAnotherArea
        textptr TextPopup_Change
        textptr TextPopup_TheBlackQueenIs
        textptr TextPopup_TheBlackQueenIs
        textptr TextPopup_TheBlackQueenIs
        textptr TextPopup_TheBlackQueenIs
        textptr TextPopup_TheYellowAntWas
        textptr TextPopup_TheYellowAntRegained
        textptr TextPopup_AllBlackColoniesHave
        textptr TextPopup_AllRedColoniesHave
        textptr TextPopup_RedAntsHaveTaken
        textptr TextPopup_TheRedQueenHas
        textptr TextPopup_TheYellowAntHas
        textptr TextPopup_CongratulationsYouConqueredT
        textptr TextPopup_GameOverThereIs
        textptr TextPopup_CongratulationsSaveYourGame
        textptr TextPopup_YouReASquashed
        textptr TextPopup_CongratulationsYouHaveCleare
        textptr TextPopup_YouCanOnlyEnter
        textptr TextPopup_YouCanOnlyEnter
        textptr TextPopup_YouCanOnlyEnter
        textptr TextPopup_YouCanOnlyEnter
        textptr TextPopup_YouCanOnlyEnter
        textptr TextPopup_YouCanOnlyEnter
        textptr TextPopup_YouCanOnlyEnter
        textptr TextPopup_YouCanTDig
        textptr TextPopup_YouCanTDig
        textptr TextPopup_YouCanTDig
        textptr TextPopup_YouCanTDig
        textptr TextPopup_TheYellowAntWas2
        textptr TextPopup_TheYellowAntWas2
        textptr TextPopup_TheYellowAntWas2
; Sfx id per text box message
TextBoxMessageSfx:
        .byte   $54
        .byte   $54
        .byte   $54
        .byte   $54
        .byte   $54
        .byte   $54
        .byte   $58
        .byte   $30
        .byte   $54
        .byte   $54
        .byte   $54
        .byte   $4A
        .byte   $54
        .byte   $08
        .byte   $0A
        .byte   $08
        .byte   $0A
        .byte   $54
        .byte   $54
        .byte   $54
        .byte   $54
        .byte   $54
        .byte   $54
        .byte   $54
        .byte   $54
        .byte   $54
        .byte   $54
        .byte   $54
        .byte   $54
        .byte   $54
        .byte   $54
        .byte   $54
; Message $40-$4F: event popup (wEventPopupIndex = id & $0F) with its sfx. With wPanelOpen,
; a big box plus picture (NMI jobs $1F/$20 load its map and palette), else a small box.
; Close-up and nest views (modes $1D-$21) also update the status bar. Waits 10 s or a button; in
; nest view A (mode $20) an event with flags 0 re-runs its setup (mode $1F).
ShowEventPopup:
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        jsr     WaitFrame
        lda     #$00
        xba
        lda     z:UIDP(wCurrentMessage)
        and     #$0F
        sta     a:ABS16(wEventPopupIndex)
        tay
        asl     a
        tax
        lda     EventPopupSfx,y
        pha
        lda     EventPopupFlags,y
        tay
        pla
        jsl     f:PlaySfxOnChannel
        phx
        lda     a:ABS16(wPanelOpen)
        beq     @smallPopup
        lda     #$FF
        sta     z:UIDP(wSpiderGfxFrame)
        sta     z:UIDP(wSpiderGfxFrameLoaded)
        sta     z:UIDP(wSpiderGfxChunk)
        jsr     DisableNmi
        plx
        phx
        ldy     EventPictureGfxTab,x
        rep     #$20
        .a16
        txa
        lsr     a
        tax
        sep     #$20
        .a8
        lda     EventPictureTab,x
        jsr     Decompress
        jsr     EnableNmi
        jsr     WaitFrame
        lda     #$1F
        sta     z:UIDP(wNmiVramJob)
        jsr     WaitFrame
        lda     #$20
        sta     z:UIDP(wNmiVramJob)
        jsr     WaitFrame
        lda     #ACTOR_KIND_EVENT_POPUP
        jsl     SpawnActor
        plx
        ldy     EventPopupText_Big,x
        ldx     #$0805
        lda     #$16
        bra     @open
@smallPopup:  plx
        ldy     EventPopupText,x
        ldx     #$0809
        lda     #$0E
@open:  jsr     OpenTextBox
        lda     z:UIDP(wMainMode)
        cmp     #$1D
        bcc     @notCloseUp
        cmp     #$22
        bcs     @notCloseUp
        lda     #$05
        sta     z:UIDP(wStatusBarField)
        jsr     UpdateStatusBar
@notCloseUp:  jsr     WaitTenSecondsOrButton
        lda     z:UIDP(wMainMode)
        cmp     #$20
        bne     @done
        lda     #$00
        xba
        lda     a:ABS16(wEventPopupIndex)
        tay
        lda     EventPopupFlags,y
        bne     @done
        lda     #$1F
        sta     z:UIDP(wMainMode)
@done:  lda     #$FF
        sta     a:ABS16(wEventPopupIndex)
        rts

; ----------------------------------------------------------------------------
EventPopupText_Big:
        textptr TextPopup_TheYellowAntWas2
        textptr TextPopup_TheYellowAntIs
        textptr TextPopup_TheYellowAntWas4
        textptr TextPopup_TheYellowAntJust
        textptr TextPopup_OooopAntsCanT
        textptr TextPopup_TheYellowAntWas6
        textptr TextPopup_OuchABigClumsy
        textptr TextPopup_BzzzztDidnTYour
        textptr TextPopup_TheCaterPillarWas
        textptr TextPopup_TheAntsDestroyedThe
        textptr TextPopup_ItIsAboutTo
        textptr TextPopup_TheWingedAntsHave
        textptr TextPopup_AYellowAntIs
        textptr TextPopup_TheYellowAntStarved
EventPopupText:
        textptr TextPopup_TheYellowAntWas3
        textptr TextPopup_TheYellowAntIs2
        textptr TextPopup_TheYellowAntWas5
        textptr TextPopup_TheYellowAntJust2
        textptr TextPopup_OooopAntsCanT2
        textptr TextPopup_TheYellowAntWas7
        textptr TextPopup_OuchABigClumsy2
        textptr TextPopup_BzzzztDidnTYour2
        textptr TextPopup_TheCaterPillarWas2
        textptr TextPopup_TheAntsDestroyedThe2
        textptr TextPopup_ItIsAboutTo2
        textptr TextPopup_TheWingedAntsHave2
        textptr TextPopup_AYellowAntIs2
        textptr TextPopup_TheYellowAntStarved2
EventPictureTab:
        .byte   ^EventPictures1Gfx
        .byte   ^EventPictures1Gfx
        .byte   ^EventPictures1Gfx
        .byte   ^EventPictures1Gfx
        .byte   ^EventPictures2Gfx
        .byte   ^EventPictures2Gfx
        .byte   ^EventPictures2Gfx
        .byte   ^EventPictures2Gfx
        .byte   ^EventPictures3Gfx
        .byte   ^EventPictures3Gfx
        .byte   ^EventPictures3Gfx
        .byte   ^EventPictures3Gfx
        .byte   ^EventPictures1Gfx
        .byte   ^EventPictures2Gfx
EventPictureGfxTab:
        .word   .loword(EventPictures1Gfx)
        .word   .loword(EventPictures1Gfx)
        .word   .loword(EventPictures1Gfx)
        .word   .loword(EventPictures1Gfx)
        .word   .loword(EventPictures2Gfx)
        .word   .loword(EventPictures2Gfx)
        .word   .loword(EventPictures2Gfx)
        .word   .loword(EventPictures2Gfx)
        .word   .loword(EventPictures3Gfx)
        .word   .loword(EventPictures3Gfx)
        .word   .loword(EventPictures3Gfx)
        .word   .loword(EventPictures3Gfx)
        .word   .loword(EventPictures1Gfx)
        .word   .loword(EventPictures2Gfx)
; Per-event A param for PlaySfxOnChannel (sound id)
EventPopupSfx:
        .byte   $4C
        .byte   $56
        .byte   $4C
        .byte   $4C
        .byte   $4C
        .byte   $4C
        .byte   $4C
        .byte   $4C
        .byte   $4A
        .byte   $4A
        .byte   $28
        .byte   $4A
        .byte   $56
        .byte   $4C
; Per-event Y param for PlaySfxOnChannel; zero ends yellow-ant play in mode $20
EventPopupFlags:
        .byte   $00
        .byte   $03
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $03
        .byte   $03
        .byte   $03
        .byte   $03
        .byte   $03
        .byte   $00
; Message $60-$6F: start the ticker (unless it already shows this text), then resume the sim
; task and return carry clear straight to MessageQueue_Pop's caller (drops one frame).
StartTickerMessage:  jsr     IsTickerMessageActive
        bcs     @alreadyActive
        sty     z:UIDP(wTickerText)
        sta     z:UIDP(wTickerActive)
        stz     z:UIDP(wTickerScroll)
@alreadyActive:  lda     a:ABS16(wSimSpeed)
        sta     a:ABS16(wSimSpeedCounter)
        inc     a:ABS16(wTaskActive+4)
        pla
        pla
        clc
        rts

; ----------------------------------------------------------------------------
; Look up ticker text ptr into Y; carry set if already scrolling it
IsTickerMessageActive:  lda     #$00
        xba
        lda     z:UIDP(wCurrentMessage)
        sec
        sbc     #$60
        cmp     #$10
        bcs     @notActive
        asl     a
        tax
        ldy     TickerTextPtrs,x
        lda     #$01
        cmp     z:UIDP(wTickerActive)
        bne     @notActive
        cpy     z:UIDP(wTickerText)
        bne     @notActive
        sec
        rts

; ----------------------------------------------------------------------------
@notActive:  clc
        rts

; ----------------------------------------------------------------------------
; Ticker message text pointers
TickerTextPtrs:
        .byte   $7A
        .byte   $B0
        .byte   $7A
        .byte   $B0
        .byte   $9A
        .byte   $B0
        .byte   $BA
        .byte   $B0
        .byte   $DA
        .byte   $B0
        .byte   $FA
        .byte   $B0
        .byte   $1A
        .byte   $B1
        .byte   $3A
        .byte   $B1
        .byte   $5A
        .byte   $B1
        .byte   $7A
        .byte   $B1
        .byte   $7A
        .byte   $B1
        .byte   $7A
        .byte   $B1
        .byte   $7A
        .byte   $B1
        .byte   $7A
        .byte   $B1
        .byte   $7A
        .byte   $B1
        .byte   $7A
        .byte   $B1
; Per frame: with wTaskCount = 4 (no sim task yet) a fixed text; no ticker: the view hint;
; else every wTickerSpeed+1 frames scroll a 16-char window over the 32-char text, 64 steps.
UpdateTicker:  lda     a:ABS16(wTaskCount)
        cmp     #$04
        bne     @notTaskFull
        jsr     DrawTickerTaskFull
        rts

; ----------------------------------------------------------------------------
@notTaskFull:  lda     z:UIDP(wTickerActive)
        bne     @tickerActive
        jsr     DrawTickerHint
        rts

; ----------------------------------------------------------------------------
@tickerActive:  dec     z:UIDP(wTickerDelay)
        bmi     @scrollStep
        rts

; ----------------------------------------------------------------------------
@scrollStep:  lda     z:UIDP(wTickerSpeed)
        sta     z:UIDP(wTickerDelay)
        inc     z:UIDP(wTickerScroll)
        lda     z:UIDP(wTickerScroll)
        cmp     #$40
        bcc     @drawWindow
        jsr     StopTicker
        rts

; ----------------------------------------------------------------------------
@drawWindow:  lda     #$00
        xba
        lda     z:UIDP(wTickerScroll)
        and     #$1F
        tay
        ldx     #$0000
@Loop:  lda     [wTickerText-$7E0100],y
        iny
        sta     a:ABS16(wTextBuffer),x
        inx
        tya
        and     #$1F
        tay
        cpx     #$0010
        bne     @Loop
        lda     #$FF
        sta     a:ABS16(wTextBuffer),x
        inx
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        jsr     GetTickerPos
        ldy     #$0B00
        jsr     QueueText01
        rts

; ----------------------------------------------------------------------------
; Load ticker screen position ($25/$26) into X
GetTickerPos:  lda     z:UIDP(wTickerRow)
        xba
        lda     z:UIDP(wTickerCol)
        tax
        rts

; ----------------------------------------------------------------------------
; Clear ticker active flag
StopTicker:  stz     z:UIDP(wTickerActive)
        rts

; ----------------------------------------------------------------------------
; Fixed ticker text ($B17A) while only MainLoop exists (wTaskCount = 4) (?)
DrawTickerTaskFull:  lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        jsr     GetTickerPos
        ldy     #$B17A
        jsr     QueueText01
        rts

; ----------------------------------------------------------------------------
; Draw per-map/scent-view hint text in ticker
DrawTickerHint:  lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        lda     #$00
        xba
        lda     a:ABS16(wScentView)
        beq     @mapHint
        dec     a
        asl     a
        tax
        rep     #$20
        .a16
        lda     TextTutorial_BlackNest_Pointers,x
        tay
        sep     #$20
        .a8
        bra     @draw
@mapHint:  lda     a:ABS16(wMapNumber)
        asl     a
        tax
        rep     #$20
        .a16
        lda     TextTutorial_River_Pointers,x
        tay
        sep     #$20
@draw:  .a8
        jsr     GetTickerPos
        jsr     QueueText01
        rts

; ----------------------------------------------------------------------------
; Message $80-$BF: tutorial box TutorialTextPointers[id & $3F], wait for A/B and release.
ShowTutorialMessage:  lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        lda     #$00
        xba
        lda     z:UIDP(wCurrentMessage)
        and     #$3F
        asl     a
        tax
        ldy     TutorialTextPointers,x
        ldx     #$0706
        lda     #$18
        jsr     OpenTextBox
        jsr     WaitAOrB
        jsr     WaitButtonsReleased
        rts

; ----------------------------------------------------------------------------
.include "data/text/tutorial_pointers.asm"
; Message $00-$1F: encyclopedia page. LZSS the picture to $7E:2000 (NMI jobs $21-$23),
; load its palette row, print the page text into the bitmap, BG3 scrolled to the top.
ShowEncyclopediaPicture:  lda     #$00
        xba
        lda     z:UIDP(wCurrentMessage)
        and     #$1F
        sta     z:UIDP(wCurrentMessage)
        jsr     DisableNmi
        lda     #$00
        xba
        lda     z:UIDP(wCurrentMessage)
        tax
        lda     EncyclopediaPictureBanks,x
        sta     a:ABS16(wDecompSource+2)
        txa
        asl     a
        tax
        rep     #$20
        .a16
        lda     EncyclopediaPicturePtrs,x
        sta     a:ABS16(wDecompSource)
        sep     #$20
        .a8
        lda     #$7E
        sta     a:ABS16(wDecompDest+2)
        ldy     #$2000
        sty     a:ABS16(wDecompDest)
        jsl     Far_LzssDecompressUnchecked
        jsr     EnableNmi
        jsr     WaitFrame
        lda     #$21
        sta     z:UIDP(wNmiVramJob)
        lda     #$04
        jsr     WaitFrames
        lda     #$00
        xba
        lda     z:UIDP(wCurrentMessage)
        tax
        lda     MessagePaletteRows,x
        asl     a
        asl     a
        asl     a
        rep     #$20
        .a16
        asl     a
        asl     a
        clc
        adc     #.loword(EncyclopediaPalette+$200)
        tax
        sep     #$20
        .a8
        lda     #^EncyclopediaPalette
        ldy     #$0002
        jsl     f:QueuePaletteRow
        lda     #$02
        jsr     WaitFrames
        jsr     DisableNmi
        jsl     PushDataBank7E
        jsl     ClearBitmapBuffer
        jsl     PopDataBank
        lda     #$00
        xba
        lda     z:UIDP(wCurrentMessage)
        asl     a
        tax
        rep     #$20
        .a16
        lda     TextEncyclopedia_SimantIsBasedOn_Pointers,x
        tay
        sep     #$20
        .a8
        ldx     #$0010
        lda     #$D8
        jsl     PrintWrappedText
        ldy     #$FF6E
        sty     z:UIDP(wBG3VOfsShadow)
        jsr     EnableNmi
        jsr     WaitFrame
        lda     #$16
        sta     z:UIDP(wNmiVramJob)
        lda     #$09
        jsr     WaitFrames
        rts

; ----------------------------------------------------------------------------
