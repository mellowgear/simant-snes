; End-of-game checks per wGameMode (CheckGameOver, FullGameHandler) and the game over screen (mode $23).
; ----------------------------------------------------------------------------
; End-of-game check for the current wGameMode (GAMEMODE_*); C set = switched mode
CheckGameOver:  rep     #$20
        .a16
        lda     a:ABS16(wGameMode)
        asl     a
        tax
        sep     #$20
        .a8
        jmp     (CheckGameOverTable,x)
CheckGameOverTable:  .addr   CheckGameOver_Tutorial
        .addr   CheckGameOver_Scenario
        .addr   FullGameHandler
; ----------------------------------------------------------------------------
; tutorial: END flag $20 -> main menu
CheckGameOver_Tutorial:  lda     a:ABS16(wEndFlags)
        bit     #$20
        beq     @notOver
        lda     #$16
        sta     z:UIDP(wMainMode)
        sec
        rts

; ----------------------------------------------------------------------------
@notOver:  clc
        rts

; ----------------------------------------------------------------------------
; scenario: END $08 win (msg $2B), $10 / $01 lose (msg $25 / $2C) -> mode $23
CheckGameOver_Scenario:  lda     a:ABS16(wEndFlags)
        bit     #$08
        beq     @redQueenAlive
        lda     #MSG_RED_QUEEN_DESTROYED
        jsr     ShowMessage
        lda     #$23
        sta     z:UIDP(wMainMode)
        sec
        rts

; ----------------------------------------------------------------------------
@redQueenAlive:  bit     #$10
        beq     @blackQueenAlive
        lda     #$25
        jsr     ShowMessage
        lda     #$23
        sta     z:UIDP(wMainMode)
        sec
        rts

; ----------------------------------------------------------------------------
@blackQueenAlive:  bit     #$01
        beq     @notOver
        lda     #$2C
        jsr     ShowMessage
        lda     #$23
        sta     z:UIDP(wMainMode)
        sec
        rts

; ----------------------------------------------------------------------------
@notOver:  clc
        rts

; ----------------------------------------------------------------------------
; Full Game end check: END $10 with wBlackArea < 2 -> message $28, mode $23 (lost); END $10 otherwise ->
; message $2A, House screen (mode $28), clears wEndFlags; no red area and wBlackArea = $31 -> message $29
; (Full Game won), mode $23.
FullGameHandler:
        lda     a:ABS16(wEndFlags)
        bit     #$10
        beq     @blackQueenAlive
        lda     a:ABS16(wBlackArea)
        cmp     #$02
        bcs     @blackHasArea
        lda     #$28
        jsr     ShowMessage
        lda     #$23
        sta     z:UIDP(wMainMode)
        sec
        rts

; ----------------------------------------------------------------------------
        bra     @blackQueenAlive        ; unreachable
; Queen lost but the colony still holds 2+ sections: carry on in the house (mode $28).
@blackHasArea:  lda     #$2A
        jsr     ShowMessage
        lda     #$28
        sta     z:UIDP(wMainMode)
        rep     #$20
        .a16
        lda     #$0001
        sta     a:ABS16(wHouseBusy)
        lda     #$0001
        sta     f:wYellowFoundedNest
        lda     #$0000
        sta     a:ABS16(wEndFlags)
        sep     #$20
        .a8
        sec
        rts

; ----------------------------------------------------------------------------
@blackQueenAlive:  lda     a:ABS16(wRedArea)
        bne     @notOver
        lda     a:ABS16(wBlackArea)
        cmp     #$31
        bne     @notOver
        lda     #MSG_FULLGAME_WIN
        jsr     ShowMessage
        lda     #$23
        sta     z:UIDP(wMainMode)
        sec
        rts

; ----------------------------------------------------------------------------
@notOver:  clc
        rts

; ----------------------------------------------------------------------------
; mode $23: end-of-game screen (mosaic), dispatch on wGameMode via GameOverTable
GM_GameOver:  lda     a:ABS16(wInCloseUp)
        bne     @noMosaic
        lda     #$11
        sta     MOSAIC
        bra     @start
@noMosaic:  stz     MOSAIC
@start:  jsr     WaitFrame
        jsl     ResetActorSlots
        jsr     IrisWipeIn
        rep     #$20
        .a16
        lda     a:ABS16(wGameMode)
        asl     a
        tax
        sep     #$20
        .a8
        jsr     (GameOverTable,x)
        jsr     IrisWipeOut
        rts

; ----------------------------------------------------------------------------
GameOverTable:  .addr   GameOver_ShowMessage
        .addr   EndCheck_ScenarioWon
        .addr   EndCheck_BlackTakeover
; ----------------------------------------------------------------------------
; end table entry 0: print game-over text, wait for A/B, go to main menu (mode $16)
GameOver_ShowMessage:  lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        ldx     #$0A0A
        ldy     #$8B4F
        lda     #$0A
        jsr     OpenTextBox
        jsr     WaitAOrB
        lda     #$16
        sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; end table entry: if wEndFlags bit3, show scenario-cleared message and advance scenario/mode
EndCheck_ScenarioWon:  stz     APUIO0
        lda     a:ABS16(wEndFlags)
        bit     #$08
        beq     @lost
        lda     #$30
        sta     z:UIDP(wMainMode)
; Won: mating flight (mode $30). Only beating the newest scenario unlocks the next and
; offers a save; after the 8th, wScenarioReached = 8 skips the save and goes to autumn ($3E).
        lda     z:UIDP(wScenario)
        cmp     z:UIDP(wScenarioReached)
        bne     @done
        cmp     #$07
        beq     @lastScenario
        lda     #$2F
        bra     @showMessage
@lastScenario:  lda     #$31
@showMessage:  jsr     ShowMessage
        lda     #ACTOR_KIND_CURSOR
        jsl     SpawnActor
        inc     z:UIDP(wScenarioReached)
        jsr     SaveGameMenu
        jsl     ResetActorSlots
        lda     z:UIDP(wScenarioReached)
        cmp     #$08
        bne     @done
        lda     #$3E
        sta     z:UIDP(wMainMode)
@done:  bra     EndCheck_SharedRts
@lost:  lda     #$30
        jsr     ShowMessage
        lda     #$3C
        sta     z:UIDP(wMainMode)
; shared rts tail for end checks
EndCheck_SharedRts:  rts

; ----------------------------------------------------------------------------
; end table entry: flag bit4 message, or full-yard win message if red gone and black owns all $31 sections
EndCheck_BlackTakeover:  stz     APUIO0
        lda     a:ABS16(wEndFlags)
        bit     #$10
        beq     @blackQueenAlive
        lda     #$2E
        jsr     ShowMessage
        lda     #$3C
        sta     z:UIDP(wMainMode)
; no return after the lose branch: a takeover in the same frame would override mode $3C
@blackQueenAlive:  lda     a:ABS16(wRedArea)
        bne     @done
        lda     a:ABS16(wBlackArea)
        cmp     #$31
        bne     @done
        lda     #$2D
        jsr     ShowMessage
        lda     #$36
        sta     z:UIDP(wMainMode)
@done:  rts

; ----------------------------------------------------------------------------
; Save menu after a scenario win (skipped when wScenarioReached = 8): pick slot 1-4; on
; cancel, "quit without saving?" yes/no (no = back to the list). Saves via SaveGameToSlot.
SaveGameMenu:  lda     z:UIDP(wScenarioReached)
        cmp     #$08
        bne     @menu
        rts

; ----------------------------------------------------------------------------
@menu:  jsr     WaitFrame
        ldx     #$0000
        lda     #$04
        sta     a:ABS16(wTextBuffer),x
        inx
        ldy     #$0B09
        jsr     SaveMenu_AppendWord
        ldy     #$0B1F
        jsr     SaveMenu_AppendWord
        ldy     #$0B35
        jsr     SaveMenu_AppendWord
        ldy     #$0B4B
        jsr     SaveMenu_AppendWord
        jsr     BuildSaveSlotList
@slotMenu:  ldx     #$1001
        ldy     #$0B00
        lda     #$15
        jsr     RunMenu
        bcs     @save
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        ldx     #$110C
        ldy     #$8B61
        lda     #$0A
        jsr     OpenTextBox
        ldx     #$1014
        ldy     #$8B6A
        lda     #$06
        jsr     RunMenu
        bcc     @slotMenu
        lda     z:UIDP(wMenuCursor)
        bne     @slotMenu
        rts

; ----------------------------------------------------------------------------
@save:  lda     z:UIDP(wMenuCursor)
        jsr     SaveGameToSlot
        rts

; ----------------------------------------------------------------------------
; append Y (16-bit) to menu buffer $0B00,X; X+=2
SaveMenu_AppendWord:  rep     #$20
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
; A = slot: write clock and $12 to SRAM slot at $70:7FC0+A*16
SaveGameToSlot:  xba
        lda     #$00
        xba
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$7FC0
        sta     z:UIDP(wSaveSlotPtr)
        sep     #$20
        .a8
        lda     #$70
        sta     z:UIDP(wSaveSlotPtr+2)
        ldy     #$0000
        lda     z:UIDP(wClockHours)
        sta     [wSaveSlotPtr-$7E0100],y
        iny
        lda     z:UIDP(wClockMinutes)
        sta     [wSaveSlotPtr-$7E0100],y
        iny
        lda     z:UIDP(wClockSeconds)
        sta     [wSaveSlotPtr-$7E0100],y
        iny
        lda     z:UIDP(wClockFrames)
        sta     [wSaveSlotPtr-$7E0100],y
        iny
        lda     z:UIDP(wScenarioReached)
        sta     [wSaveSlotPtr-$7E0100],y
        rts

; ----------------------------------------------------------------------------
; A = slot 0-3: restore clock and wScenarioReached from SRAM $70:7FC0+slot*16.
; Valid = minutes/seconds/frames < 60 and clock not all zero (hours and the scenario byte
; are not checked); on failure the clock is partly overwritten. Out: carry set = loaded.
LoadGameFromSlot:  xba
        lda     #$00
        xba
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$7FC0
        sta     z:UIDP(wSaveSlotPtr)
        sep     #$20
        .a8
        lda     #$70
        sta     z:UIDP(wSaveSlotPtr+2)
        ldy     #$0000
        lda     [wSaveSlotPtr-$7E0100],y
        iny
        sta     z:UIDP(wClockHours)
        lda     [wSaveSlotPtr-$7E0100],y
        iny
        cmp     #$3C
        bcc     @minutesValid
        clc
        rts

; ----------------------------------------------------------------------------
@minutesValid:  sta     z:UIDP(wClockMinutes)
        lda     [wSaveSlotPtr-$7E0100],y
        iny
        cmp     #$3C
        bcc     @secondsValid
        clc
        rts

; ----------------------------------------------------------------------------
@secondsValid:  sta     z:UIDP(wClockSeconds)
        lda     [wSaveSlotPtr-$7E0100],y
        iny
        cmp     #$3C
        bcc     @framesValid
        clc
        rts

; ----------------------------------------------------------------------------
@framesValid:  sta     z:UIDP(wClockFrames)
        ora     z:UIDP(wClockSeconds)
        ora     z:UIDP(wClockMinutes)
        ora     z:UIDP(wClockHours)
        bne     @clockNonZero
        clc
        rts

; ----------------------------------------------------------------------------
@clockNonZero:  lda     [wSaveSlotPtr-$7E0100],y
        sta     z:UIDP(wScenarioReached)
        sec
        rts

; ----------------------------------------------------------------------------
; A = slot: zero the SRAM slot header
EraseSaveSlot:  xba
        lda     #$00
        xba
        rep     #$20
        .a16
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$7FC0
        sta     z:UIDP(wSaveSlotPtr)
        sep     #$20
        .a8
        lda     #$70
        sta     z:UIDP(wSaveSlotPtr+2)
        ldy     #$0000
        lda     #$00
        sta     [wSaveSlotPtr-$7E0100],y
        iny
        sta     [wSaveSlotPtr-$7E0100],y
        iny
        sta     [wSaveSlotPtr-$7E0100],y
        iny
        sta     [wSaveSlotPtr-$7E0100],y
        rts

; ----------------------------------------------------------------------------
; append one menu entry per SRAM save slot (4) to $0B00 buffer
BuildSaveSlotList:  lda     #$70
        sta     z:UIDP(wSaveSlotPtr+2)
        ldy     #$7FC0
        sty     z:UIDP(wSaveSlotPtr)
        stz     z:UIDP(wLoopCounter)
@Loop:  jsr     AppendSaveSlotEntry
        rep     #$20
        .a16
        lda     z:UIDP(wSaveSlotPtr)
        clc
        adc     #$0010
        sta     z:UIDP(wSaveSlotPtr)
        sep     #$20
        .a8
        inc     z:UIDP(wLoopCounter)
        lda     z:UIDP(wLoopCounter)
        cmp     #$04
        bne     @Loop
        lda     #$2C
        sta     z:UIDP(wTextAttr)
        rts

; ----------------------------------------------------------------------------
; append slot entry ($7C = slot ptr): numbered if used, empty text otherwise
AppendSaveSlotEntry:  ldy     #$0000
        lda     [wSaveSlotPtr-$7E0100],y
        iny
        ora     [wSaveSlotPtr-$7E0100],y
        iny
        ora     [wSaveSlotPtr-$7E0100],y
        iny
        ora     [wSaveSlotPtr-$7E0100],y
        iny
        cmp     #$00
        bne     @used
        jsr     AppendEmptySlotEntry
        bra     @done
@used:  phy
        ldy     #$8B77
        jsr     CopyStringToBuffer
        ply
        lda     [wSaveSlotPtr-$7E0100],y
        dec     a
        clc
        adc     #$31
        sta     a:ABS16(wTextBuffer),x
        inx
        lda     #$FF
        sta     a:ABS16(wTextBuffer),x
        inx
@done:  rts

; ----------------------------------------------------------------------------
; append saved-game entry if SRAM signature valid, else empty entry
AppendSavedGameEntry:  phx
        jsr     CheckSramSignature
        plx
        bcc     @empty
        ldy     #$8B8C
        jsr     CopyStringToBuffer
        lda     #$FF
        sta     a:ABS16(wTextBuffer),x
        inx
        bra     @done
@empty:  jsr     AppendEmptySlotEntry
@done:  rts

; ----------------------------------------------------------------------------
; append the empty-slot text to $0B00 buffer
AppendEmptySlotEntry:  ldy     #$8BA2
        jsr     CopyStringToBuffer
        lda     #$FF
        sta     a:ABS16(wTextBuffer),x
        inx
        rts

; ----------------------------------------------------------------------------
; store wBlackArea and clock hours/minutes to SRAM $70:7FA0
SaveRecordToSram:  lda     a:ABS16(wBlackArea)
        sta     f:sFullGameSave+$7FA0
        lda     z:UIDP(wClockHours)
        sta     f:sFullGameSave+$7FA1
        lda     z:UIDP(wClockMinutes)
        sta     f:sFullGameSave+$7FA2
        rts

; ----------------------------------------------------------------------------
; restore clock hours/minutes from SRAM $70:7FA1
LoadClockFromSram:  lda     f:sFullGameSave+$7FA1
        sta     z:UIDP(wClockHours)
        lda     f:sFullGameSave+$7FA2
        sta     z:UIDP(wClockMinutes)
        rts

; ----------------------------------------------------------------------------
; compare SRAM against the two signature strings; carry set if match
CheckSramSignature:  lda     #$70
        ldy     #$0000
        ldx     #$8BB8
        jsr     CompareStringPrefix
        bcc     @tryAlternate
        rts

; ----------------------------------------------------------------------------
@tryAlternate:  lda     #$70
        ldy     #$0000
        ldx     #$8BBE
        jsr     CompareStringPrefix
        rts
