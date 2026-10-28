; Main menu (mode $16) and its actions, incl. the hidden L+R debug menu.

; ----------------------------------------------------------------------------
; mode $16: title/main menu (Full Game, Scenario, Saved Game, Tutorial, Ant Information)
GM_MainMenu:  lda     a:ABS16(wSoundSet)
        cmp     #$00
        beq     @apuIdle
        stz     APUIO0
        stz     APUIO1
        stz     APUIO2
        stz     APUIO3
        lda     #$04
        jsr     WaitFrames
@apuIdle:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        lda     a:ABS16(wSoundSet)
        cmp     #$00
        beq     @soundSetLoaded
        lda     #$00
        sta     a:ABS16(wSoundSet)
        ldx     #$0A00
        jsl     SoundEntry_LoadSet
@soundSetLoaded:  jsr     LoadMenuScreenGfx
        lda     #$28
        sta     a:ABS16(wMenuHighlightPalette)
        lda     #$2C
        sta     a:ABS16(wMenuPalette)
        lda     #ACTOR_KIND_CURSOR
        jsl     SpawnActor
        stz     a:ABS16(wCursorDragX)
        lda     #$18
        sta     a:ABS16(wCursorHotspotY)
        stz     a:ABS16(wSavedGameLoaded)
        jsr     EnableNmi
        lda     #$08
        jsl     f:PlayMusic
        jsr     FadeIn
        lda     #$14
        jsr     WaitFrames
        rep     #$20
        .a16
        lda     #$0006
        sta     f:wCurSectionX
        lda     #$0006
        sta     f:wCurSectionY
        sep     #$20
        .a8
        lda     JOY1L
        cmp     #$30
        bne     MainMenu_NormalChoice
        lda     a:ABS16(wMouse2ButtonsHeld)   ; both mouse-2 buttons + L+R: debug menu
        cmp     #$03
        bne     MainMenu_NormalChoice
        ldx     #$0908
        ldy     #$80E9
        lda     #$0C
        jsr     RunMenu
        bcs     MainMenu_DebugChoice
        stz     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
MainMenu_DebugChoice:  lda     z:UIDP(wMenuCursor)
        xba
        lda     #$00
        xba
        asl     a
        tax
        jsr     (MainMenuActions+10,x)
        rts

; ----------------------------------------------------------------------------
MainMenu_NormalChoice:  ldx     #$0908
        ldy     #$80A2
        lda     #$0F
        jsr     RunMenu
        bcs     @runAction
        stz     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
@runAction:  lda     z:UIDP(wMenuCursor)
        xba
        lda     #$00
        xba
        asl     a
        tax
        jsr     (MainMenuActions,x)
        lda     a:ABS16(wGameMode)
        cmp     #$01
        beq     @fadeOut
        lda     #$C8
        sta     APUIO0
@fadeOut:  jsr     FadeOut
        rts

; ----------------------------------------------------------------------------
MainMenuActions:  .addr   MainMenu_FullGame
        .addr   MainMenu_Scenario
        .addr   MainMenu_SavedGame
        .addr   MainMenu_Tutorial
        .addr   MainMenu_AntInfo
        .addr   DebugMenu_Marriage
        .addr   DebugMenu_FullEnd
        .addr   DebugMenu_ScenarioEnd
        .addr   DebugMenu_GameOver
        .addr   DebugMenu_SoundTest
; ----------------------------------------------------------------------------
MainMenu_FullGame:  ldy     #$0002
        sty     a:ABS16(wGameMode)
        jsr     DisableNmi
        phb
        lda     #$7F
        pha
        plb
        phd
        pea     $0200
        pld
        rep     #$20
        .a16
        jsl     Far_ResetFullGameState
        sep     #$20
        .a8
        pld
        plb
        lda     #$00
        ldy     #$0001
        jsr     SetSectionStrengths
        lda     #$00
        sta     f:wYellowFoundedNest
        jsr     EnableNmi
        lda     #$FF
        sta     a:ABS16(wYellowLives)
        jsr     ResetGameClock
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
MainMenu_Scenario:  ldy     #$0001
        sty     a:ABS16(wGameMode)
        stz     z:UIDP(wScenarioReached)
        jsr     ResetGameClock
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
MainMenu_SavedGame:  jsr     WaitFrame
        ldx     #$0000
        lda     #$05
        sta     a:ABS16(wTextBuffer),x
        inx
        ldy     #$0B0B
        jsr     MainMenu_AppendWord
        ldy     #$0B21
        jsr     MainMenu_AppendWord
        ldy     #$0B37
        jsr     MainMenu_AppendWord
        ldy     #$0B4D
        jsr     MainMenu_AppendWord
        ldy     #$0B63
        jsr     MainMenu_AppendWord
        jsr     AppendSavedGameEntry
        jsr     BuildSaveSlotList
@slotMenu:  ldx     #$0903
        ldy     #$0B00
        lda     #$15
        jsr     RunMenu
        bcs     @slotChosen
        rts

; ----------------------------------------------------------------------------
@slotChosen:  lda     z:UIDP(wMenuCursor)
        sta     z:UIDP(wCurrentMessage)
        ldx     #$1014
        ldy     #$8122
        lda     #$07
        jsr     RunMenu
        bcc     @slotMenu
        lda     z:UIDP(wMenuCursor)
        beq     @loadChosen
        jmp     @eraseChosen

; ----------------------------------------------------------------------------
@loadChosen:  lda     z:UIDP(wCurrentMessage)
        bne     @loadSlot
        jsr     CheckSramSignature
        bcs     @haveSignature
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        ldx     #$1014
        ldy     #$8132
        lda     #$07
        jsr     OpenTextBox
        bra     MainMenu_SavedGame
        bra     @startYard
@haveSignature:  jsr     DisableNmi
        rep     #$20
        .a16
        jsl     Save_Checksum
        cmp     f:sFullGameSave+5
        sep     #$20
        .a8
        beq     @checksumOk
        lda     #$00
        sta     f:sFullGameSave
        jsr     EnableNmi
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        ldx     #$1012
        ldy     #$813A
        lda     #$08
        jsr     OpenTextBox
        jmp     MainMenu_SavedGame

; ----------------------------------------------------------------------------
@checksumOk:  jsr     LoadClockFromSram
        phb
        lda     #$7F
        pha
        plb
        phd
        pea     $0200
        pld
        rep     #$20
        .a16
        jsl     Far_SaveLoadYard
        sep     #$20
        .a8
        pld
        plb
        lda     #$01
        sta     a:ABS16(wSavedGameLoaded)
        jsr     EnableNmi
@startYard:  lda     #$1A
        sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
        bra     @done
@loadSlot:  lda     #$01
        sta     a:ABS16(wGameMode)
        lda     z:UIDP(wCurrentMessage)
        dec     a
        jsr     LoadGameFromSlot
        bcs     @startSlot
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        ldx     #$1014
        ldy     #$8132
        lda     #$07
        jsr     OpenTextBox
        jmp     MainMenu_SavedGame

; ----------------------------------------------------------------------------
@startSlot:  lda     #$17
        sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
@done:  bra     MainMenu_SharedRts
@eraseChosen:  lda     z:UIDP(wCurrentMessage)
        bne     @eraseSlot
        lda     #$00
        sta     f:sFullGameSave
        jmp     MainMenu_SavedGame

; ----------------------------------------------------------------------------
        bra     MainMenu_SharedRts
@eraseSlot:  dec     a
        jsr     EraseSaveSlot
        jmp     MainMenu_SavedGame

; ----------------------------------------------------------------------------
; shared rts for main menu actions
MainMenu_SharedRts:  rts

; ----------------------------------------------------------------------------
; append Y (16-bit) to menu buffer $0B00,X; X+=2
MainMenu_AppendWord:  rep     #$20
        .a16
        tya
        sep     #$20
        .a8
        sta     a:ABS16(wTextBuffer),x
        inx
        xba
        sta     a:ABS16(wTextBuffer),x
        inx
        rts

; ----------------------------------------------------------------------------
MainMenu_Tutorial:  jsr     DisableNmi
        phb
        lda     #$7F
        pha
        plb
        phd
        pea     $0200
        pld
        rep     #$20
        .a16
        jsl     Far_ResetFullGameState
        sep     #$20
        .a8
        pld
        plb
        lda     #$08
        sta     a:ABS16(wMapNumber)
        lda     #$01
        ldy     #$0001
        jsr     SetSectionStrengths
        lda     #$01
        sta     f:wYellowFoundedNest
        ldy     #$0000
        sty     a:ABS16(wGameMode)
        lda     #$FF
        sta     a:ABS16(wYellowLives)
        stz     a:ABS16(wIndoorArea)
        jsr     EnableNmi
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
MainMenu_AntInfo:  lda     #$2E
        sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
DebugMenu_Marriage:  lda     #$30
        sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
DebugMenu_FullEnd:  lda     #$36
        sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
DebugMenu_ScenarioEnd:  lda     #$3E
        sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
DebugMenu_GameOver:  lda     #$3C
        sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
DebugMenu_SoundTest:  lda     #$44
        sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; zero clock hours/minutes/seconds/frames
ResetGameClock:  stz     z:UIDP(wClockHours)
        stz     z:UIDP(wClockMinutes)
        stz     z:UIDP(wClockSeconds)
        stz     z:UIDP(wClockFrames)
        rts

; ----------------------------------------------------------------------------
; A = black, Y = red strength for the current section (wCurSectionX/Y) in wBlack/wRedStrengthGrid
SetSectionStrengths:  xba
        lda     #$00
        xba
        rep     #$20
        .a16
        pha
        lda     f:wCurSectionY
        asl     a
        asl     a
        asl     a
        clc
        adc     f:wCurSectionX
        asl     a
        tax
        pla
        sta     f:wBlackStrengthGrid,x
        tya
        sta     f:wRedStrengthGrid,x
        sep     #$20
        .a8
        rts
