; Scenario select (modes $17-$18).
; mode $17: scenario select setup (only for GAMEMODE_SCENARIO; otherwise skips to mode $19)
GM_ScenarioSelect_Init:  lda     a:ABS16(wGameMode)
        cmp     #$01
        beq     @init
        inc     z:UIDP(wMainMode)
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
@init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     ResetPpuState
        jsr     SetCursorLimitsFullScreen
        lda     #$09
        sta     BGMODE
        lda     #$00
        sta     z:UIDP(wBitmapMode)
        jsr     SetBgMapAddrs
        lda     #$50
        sta     BG12NBA
        lda     #$02
        sta     BG34NBA
        lda     #$A2
        sta     OBSEL
        jsr     SetObjSizeTable
        lda     #$03
        sta     a:ABS16(wTextColorBg)
        lda     #$02
        sta     a:ABS16(wTextColorShadow)
        lda     #$01
        sta     a:ABS16(wTextColor)
        lda     #$02
        sta     CGWSEL
        lda     #$41
        sta     CGADSUB
        lda     #$05
        sta     TM
        lda     #$10
        sta     TS
        lda     #$74
        sta     z:UIDP(wTextMapHigh)
        lda     #^MenusScenarioSelectGfx
        ldy     #.loword(MenusScenarioSelectGfx)
        jsr     Decompress
        ldx     #$4000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^TilemapsScenarioSelectTilemap
        ldy     #.loword(TilemapsScenarioSelectTilemap)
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
        lda     #$20
        xba
        lda     #$00
        jsr     FillTilemapIncrementing
        lda     #^MenusCursorBalloonGfx
        ldy     #.loword(MenusCursorBalloonGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^FontGfx
        ldy     #.loword(FontGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$5000
        jsr     DmaToVram
        lda     #$00
        ldx     #$7400
        jsr     FillTilemapByte
        lda     #^ScenarioSelectPalette
        ldy     #.loword(ScenarioSelectPalette)
        jsr     DmaPalette512
        lda     #$07
        sta     z:UIDP(wLoopCounter)
@spawnLoop:  lda     #$00
        xba
        lda     z:UIDP(wLoopCounter)
        tax
        lda     ScenarioIconY,x
        tay
        lda     ScenarioIconX,x
        tax
        lda     #ACTOR_KIND_SCENARIO_BOX
        jsl     SpawnActor
        lda     z:UIDP(wLoopCounter)
        sta     a:ACTOR_XFRAC,x
        dec     z:UIDP(wLoopCounter)
        bpl     @spawnLoop
        lda     #ACTOR_KIND_SCENARIO_CURSOR
        jsl     SpawnActor
        lda     z:UIDP(wScenarioReached)
        sta     z:UIDP(wScenario)
        jsr     DrawScenarioDescription
        jsr     EnableNmi
        jsr     FadeInMosaic
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $18: scenario select loop. Icons are 4 columns x 2 rows (even = top), so left/right
; is -/+2 and up/down -/+1; the cursor can't pass wScenarioReached. The clock is saved and
; restored around the screen. Out: mode $19 (confirm) or $16 (cancel).
GM_ScenarioSelect:  lda     z:UIDP(wClockHours)
        pha
        lda     z:UIDP(wClockMinutes)
        pha
        lda     z:UIDP(wClockSeconds)
        pha
        lda     z:UIDP(wClockFrames)
        pha
; scenario select per-frame input loop
ScenarioSelect_Loop:  jsr     WaitFrame
        lda     a:ABS16(wMouseConnected)
        bne     @mouse
        lda     #$00
        xba
        lda     z:UIDP(wJoyPressed+1)
        and     #$0F
        tax
        lda     z:UIDP(wScenario)
        clc
        adc     ScenarioCursorDpadDelta,x
        bra     ScenarioSelect_MoveCursor
@mouse:  stz     z:UIDP(wScratch65)
        lda     a:ABS16(wMouseDeltaX)
        bit     #$7F
        beq     @noXMove
        bit     #$80
        beq     @xRight
        lda     z:UIDP(wScenario)
        sec
        sbc     #$02
        bra     @xMove
@xRight:  lda     z:UIDP(wScenario)
        clc
        adc     #$02
@xMove:  bra     ScenarioSelect_MoveCursor
@noXMove:  lda     a:ABS16(wMouseDeltaY)
        bit     #$7F
        beq     @noYMove
        bit     #$80
        beq     @yDown
        lda     z:UIDP(wScenario)
        dec     a
        bra     @yMove
@yDown:  lda     z:UIDP(wScenario)
        inc     a
@yMove:  bra     ScenarioSelect_MoveCursor
@noYMove:  bra     ScenarioSelect_CheckCancel
; A = new scenario: ignored if above wScenarioReached (or wrapped negative); else select it,
; beep and redraw the description.
ScenarioSelect_MoveCursor:  cmp     z:UIDP(wScenarioReached)
        beq     @clamped
        bcc     @clamped
        bra     ScenarioSelect_CheckCancel
@clamped:  cmp     z:UIDP(wScenario)
        beq     ScenarioSelect_CheckCancel
        sta     z:UIDP(wScenario)
        lda     #$2C
        jsl     f:PlaySfx3
        jsr     WaitFrame
        jsr     DrawScenarioDescription
; B/right button: back out two modes
ScenarioSelect_CheckCancel:  lda     a:ABS16(wMouseConnected)
        bne     @mouse
        lda     z:UIDP(wJoyPressed+1)
        and     #$80
        bra     @checkCancel
@mouse:  lda     a:ABS16(wMouseButtonsHeld)
        and     #$02
@checkCancel:  beq     ScenarioSelect_CheckConfirm
        jsr     StopMusicAndFadeOut
        dec     z:UIDP(wMainMode)
        dec     z:UIDP(wMainMode)
        pla
        sta     z:UIDP(wClockFrames)
        pla
        sta     z:UIDP(wClockSeconds)
        pla
        sta     z:UIDP(wClockMinutes)
        pla
        sta     z:UIDP(wClockHours)
        rts

; ----------------------------------------------------------------------------
; Cheat: a click on a mouse in port 2 sets wScenarioReached = 7 (all unlocked).
; Then A / left click confirms.
ScenarioSelect_CheckConfirm:  lda     a:ABS16(wMouse2Connected)
        beq     @checkButton
        lda     a:ABS16(wMouse2ButtonsPressed)
        beq     @checkButton
        lda     #$07
        sta     z:UIDP(wScenarioReached)
@checkButton:  lda     a:ABS16(wMouseConnected)
        bne     @mouse
        lda     z:UIDP(wJoyPressed)
        and     #$80
        bne     @confirm
        jmp     ScenarioSelect_Loop

; ----------------------------------------------------------------------------
@confirm:  bra     ScenarioSelect_Confirm
@mouse:  lda     a:ABS16(wMouseButtonsPressed)
        and     #$01
        bne     ScenarioSelect_Confirm
        jmp     ScenarioSelect_Loop

; ----------------------------------------------------------------------------
; Confirm sound, SetupScenarioLevel(wScenario), APU command $C8 (stop music (?)), mode $19.
ScenarioSelect_Confirm:  lda     #$2E
        jsl     f:PlaySfx3
        lda     z:UIDP(wScenario)
        jsr     SetupScenarioLevel
        lda     #$C8
        sta     APUIO0
        jsr     FadeOutMosaic
        inc     z:UIDP(wMainMode)
        pla
        sta     z:UIDP(wClockFrames)
        pla
        sta     z:UIDP(wClockSeconds)
        pla
        sta     z:UIDP(wClockMinutes)
        pla
        sta     z:UIDP(wClockHours)
        rts

; ----------------------------------------------------------------------------
; A = scenario 0-7: wMapNumber from LevelToMapTable (map 4 = the house: indoor), 3 lives,
; section strengths 1/1, yellow nest founded.
SetupScenarioLevel:  xba
        lda     #$00
        xba
        tax
        lda     LevelToMapTable,x
        sta     a:ABS16(wMapNumber)
        cmp     #$04
        bne     @outdoor
        lda     #$01
        sta     a:ABS16(wIndoorArea)
        bra     @setStrengths
@outdoor:  stz     a:ABS16(wIndoorArea)
@setStrengths:  lda     #$03
        sta     a:ABS16(wYellowLives)
        lda     #$01
        ldy     #$0001
        jsr     SetSectionStrengths
        lda     #$01
        sta     f:wYellowFoundedNest
        rts

; ----------------------------------------------------------------------------
LevelToMapTable:
        .byte   $06
        .byte   $07
        .byte   $05
        .byte   $04
        .byte   $01
        .byte   $00
        .byte   $03
        .byte   $02
; Clear the bitmap, print wScenario's description (by map number), queue NMI job $1A.
DrawScenarioDescription:  jsl     PushDataBank7E
        jsl     ClearBitmapBuffer
        jsl     PopDataBank
        lda     #$00
        xba
        lda     z:UIDP(wScenario)
        tax
        lda     LevelToMapTable,x
        asl     a
        tax
        rep     #$20
        .a16
        lda     TextScenario_ByTheRiverThis_Pointers,x
        tay
        sep     #$20
        .a8
        ldx     #$9410
        lda     #$E0
        jsl     PrintWrappedText
        lda     #$1A
        sta     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
