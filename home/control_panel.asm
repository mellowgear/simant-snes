; Behavior / Caste control panels (modes $24-$27).
; modes $24/$26: Control > Behavior ($24) and Control > Caste ($26) panel setup (same handler).
; Loads that panel's gfx, palette, music and ratios, then resumes the sim task: the colony
; keeps running while the panel is open.
GM_ControlPanel_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        stz     a:ABS16(wPanelOpen)
        jsr     ResetPpuState
        lda     #$02
        sta     z:UIDP(wTickerSpeed)
        jsr     SetCursorLimitsFullScreen
        lda     #$B0
        sta     z:UIDP(wCursorMaxY)
        lda     #$02
        sta     z:UIDP(wDpadCursorSpeed)
        lda     #$09
        sta     BGMODE
        jsr     SetBgMapAddrs
        lda     #$62
        sta     OBSEL
        jsr     SetObjSizeTable
        lda     #$2C
        sta     z:UIDP(wTextAttr)
        lda     #$78
        sta     z:UIDP(wTextMapHigh)
        ldy     #$01E0
        sty     z:UIDP(wBigDigitBase)
        lda     #ACTOR_KIND_CURSOR
        jsl     SpawnActor
        stz     a:ABS16(wCursorTile)
        lda     #$18
        sta     a:ABS16(wCursorAttr)
        lda     #ACTOR_KIND_MENU_HOTSPOTS
        jsl     SpawnActor
        rep     #$20
        .a16
        lda     #.loword(ControlPanelHotspots)
        sta     a:ACTOR_XFRAC,x
        sep     #$20
        .a8
        lda     #^ControlPanelHotspots
        sta     a:ACTOR_DIR,x
        lda     #$FF
        sta     z:UIDP(wMenuSelection)
        lda     z:UIDP(wMainMode)
        cmp     #$24
        bne     @castePanel
        ldx     #$0024
        ldy     #$002C
        lda     #ACTOR_KIND_BEHAVIOR_MODE_ON
        jsl     SpawnActor
        ldx     #$0024
        ldy     #$003C
        lda     #ACTOR_KIND_BEHAVIOR_MODE_OFF
        jsl     SpawnActor
        ldx     #$0024
        ldy     #$0054
        lda     #ACTOR_KIND_PANEL_EXIT_BUTTON
        jsl     SpawnActor
        ldx     #$0070
        ldy     #$0038
        lda     #ACTOR_KIND_BEHAVIOR_PANEL_FORAGERS
        jsl     SpawnActor
        ldx     #$0090
        ldy     #$0038
        lda     #ACTOR_KIND_BEHAVIOR_PANEL_FORAGERS
        jsl     SpawnActor
        ldx     #$0010
        ldy     #$00C8
        lda     #ACTOR_KIND_BEHAVIOR_PANEL_DIGGERS
        jsl     SpawnActor
        ldx     #$0030
        ldy     #$00C8
        lda     #ACTOR_KIND_BEHAVIOR_PANEL_DIGGERS
        jsl     SpawnActor
        ldx     #$00F0
        ldy     #$00C8
        lda     #ACTOR_KIND_BEHAVIOR_PANEL_NURSE
        jsl     SpawnActor
        lda     #ACTOR_KIND_PANEL_SLIDER
        jsl     SpawnActor
        lda     #ACTOR_KIND_PANEL_COLOUR_CYCLE
        jsl     SpawnActor
        lda     #$00
        sta     a:ACTOR_YFRAC,x
        bra     @loadTextGfx
@castePanel:  ldx     #$0024
        ldy     #$002C
        lda     #ACTOR_KIND_CASTE_MODE_ON
        jsl     SpawnActor
        ldx     #$0024
        ldy     #$003C
        lda     #ACTOR_KIND_CASTE_MODE_OFF
        jsl     SpawnActor
        ldx     #$0024
        ldy     #$0054
        lda     #ACTOR_KIND_PANEL_EXIT_BUTTON
        jsl     SpawnActor
        ldx     #$0070
        ldy     #$0030
        lda     #ACTOR_KIND_CASTE_PANEL_BREEDERS
        jsl     SpawnActor
        ldx     #$0010
        ldy     #$00C8
        lda     #ACTOR_KIND_CASTE_PANEL_WORKERS
        jsl     SpawnActor
        ldx     #$00D0
        ldy     #$00C8
        lda     #ACTOR_KIND_CASTE_PANEL_SOLDIERS
        jsl     SpawnActor
        lda     #ACTOR_KIND_PANEL_SLIDER
        jsl     SpawnActor
        lda     #ACTOR_KIND_PANEL_COLOUR_CYCLE
        jsl     SpawnActor
        lda     #$01
        sta     a:ACTOR_YFRAC,x
@loadTextGfx:  lda     #^PanelsPanelTextGfx
        ldy     #.loword(PanelsPanelTextGfx)
        jsr     Decompress
        ldx     #$4000
        ldy     #$0000
        jsr     DmaToVram
        lda     z:UIDP(wMainMode)
        cmp     #$24
        bne     @casteTilemap
        lda     #^BehaviorPanelTilemap
        ldy     #.loword(BehaviorPanelTilemap)
        jsr     Decompress
        bra     @dmaTilemap
@casteTilemap:  lda     #^CastePanelTilemap
        ldy     #.loword(CastePanelTilemap)
        jsr     Decompress
@dmaTilemap:  ldx     #$0800
        ldy     #$7000
        jsr     DmaToVram
        lda     #^PanelsPanelBackgroundGfx
        ldy     #.loword(PanelsPanelBackgroundGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$3000
        jsr     DmaToVram
        lda     #^TilemapsPanelBackgroundTilemap
        ldy     #.loword(TilemapsPanelBackgroundTilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7400
        jsr     DmaToVram
        lda     z:UIDP(wMainMode)
        cmp     #$24
        bne     @casteAntsGfx
        lda     #^PanelsBehaviorAntsGfx
        ldy     #.loword(PanelsBehaviorAntsGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^PanelsBehaviorAnts2Gfx
        ldy     #.loword(PanelsBehaviorAnts2Gfx)
        jsr     Decompress
        bra     @dmaAntsGfx
@casteAntsGfx:  lda     #$17
        ldy     #.loword(TextPopup_SurfaceOverview)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^PanelsCasteAnts2Gfx
        ldy     #.loword(PanelsCasteAnts2Gfx)
        jsr     Decompress
@dmaAntsGfx:  ldx     #$2000
        ldy     #$5000
        jsr     DmaToVram
        lda     #^FontSmallGfx
        ldy     #.loword(FontSmallGfx)
        jsr     Decompress
        ldx     #$1000
        ldy     #$6000
        jsr     DmaToVram
        lda     z:UIDP(wMainMode)
        cmp     #$24
        bne     @castePalette
        lda     #^MenuPalette
        ldy     #.loword(MenuPalette)
        jsr     DmaPalette512
        bra     @clearTilemap
@castePalette:  lda     #^CastePanelPalette
        ldy     #.loword(CastePanelPalette)
        jsr     DmaPalette512
@clearTilemap:  lda     #$00
        ldx     #$7800
        jsr     FillTilemapByte
        lda     z:UIDP(wMainMode)
        cmp     #$24
        bne     @loadCasteRatios
        jsr     LoadBehaviorRatios
        bra     @drawNumbers
@loadCasteRatios:  jsr     LoadCasteRatios
@drawNumbers:  jsr     DrawControlPanelNumbers
        lda     z:UIDP(wMainMode)
        cmp     #$24
        bne     @casteMusic
        lda     #$0C
        jsl     f:PlayMusic
        bra     @setupDisplay
@casteMusic:  lda     #$0E
        jsl     f:PlayMusic
@setupDisplay:  lda     #$08
        sta     z:UIDP(wTickerCol)
        lda     #$18
        sta     z:UIDP(wTickerRow)
        jsr     EnableNmi
        jsr     FadeInMosaic
        lda     a:ABS16(wSimSpeed)
        sta     a:ABS16(wSimSpeedCounter)
        inc     a:ABS16(wTaskActive+4)
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; modes $25/$27: control panel loop; $25 Behavior (auto flag wBlackUseBehaviorTable), $27 Caste (auto flag $0288)
GM_ControlPanel:  jsr     WaitFrame
        lda     a:ABS16(wPauseRequest)
        beq     @notPaused
        jsr     TogglePause
@notPaused:  stz     a:ABS16(wYellowStatusEvent)
        jsr     MessageQueue_Pop
        bcc     @noMessage
        jsr     ResumeAfterMenu
        bra     GM_ControlPanel
@noMessage:  jsr     FollowYellowLayer
        lda     z:UIDP(wMainMode)
        cmp     #$25
        beq     @inPanelMode
        cmp     #$27
        beq     @inPanelMode
        jmp     ControlPanel_Close

; ----------------------------------------------------------------------------
@inPanelMode:  jsr     CheckGameOver
        bcc     @notGameOver
        jmp     ControlPanel_Close

; ----------------------------------------------------------------------------
@notGameOver:  lda     z:UIDP(wMenuSelection)
        bmi     @noMenuSelection
        xba
        lda     #$00
        xba
        asl     a
        tax
        jmp     (ControlPanelMenuJumpTable,x)
@noMenuSelection:  lda     z:UIDP(wMainMode)
        cmp     #$25
        bne     @casteAutoFlag
        lda     a:ABS16(wBlackUseBehaviorTable)
        bra     @testAutoFlag
@casteAutoFlag:  lda     a:ABS16(wCasteAuto)
@testAutoFlag:  beq     ControlPanel_HandleDrag
        lda     z:UIDP(wMainMode)
        cmp     #$25
        bne     @loadCaste
        jsr     LoadBehaviorRatios
        bra     @drawNumbers
@loadCaste:  jsr     LoadCasteRatios
@drawNumbers:  jsr     DrawControlPanelNumbers
        bra     ControlPanel_CheckExit
; manual mode: if A/left button held, move triangle cursor and recompute the three ratios.
; Point = (cursor x - $4E, $A7 - cursor y): origin at the triangle's bottom-left corner.
; A point or ratio outside the triangle is undone from the backups.
ControlPanel_HandleDrag:  lda     a:ABS16(wMouseConnected)
        bne     @mouse
        lda     JOY1L
        bit     #$80
        bne     @dragging
        bra     @notDragging
@mouse:  lda     a:ABS16(wMouseButtonsHeld)
        bit     #$01
        bne     @dragging
@notDragging:  bra     ControlPanel_CheckExit
@dragging:  jsr     SaveCursorPoint
        lda     z:UIDP(wCursorX)
        sec
        sbc     #$4E
        sta     z:UIDP(wPointX)
        lda     #$A7
        sec
        sbc     z:UIDP(wCursorY)
        sta     z:UIDP(wPointY)
        jsr     ValidateCursorPoint
        bcc     ControlPanel_CheckExit
        jsr     SaveRatios
        jsr     CursorPointToRatios
        jsr     ValidateRatios
        bcc     @invalidRatios
        jsr     RatiosToCursorPoint
        jsr     DrawControlPanelNumbers
        lda     z:UIDP(wMainMode)
        cmp     #$25
        bne     @storeCaste
        jsr     StoreBehaviorRatios
        bra     @stored
@storeCaste:  jsr     StoreCasteRatios
@stored:  bra     ControlPanel_CheckExit
@invalidRatios:  jsr     RestoreCursorPoint
; check B/right button (exit) and Y (recentre cursor), else loop GM_ControlPanel
ControlPanel_CheckExit:  lda     a:ABS16(wMouseConnected)
        bne     @mouse
        lda     JOY1H
        bit     #$80
        bne     ControlPanel_RestoreMode
        bit     #$40
        beq     @noRecentre
        lda     #$24
        sta     z:UIDP(wCursorX)
        lda     #$2C
        sta     z:UIDP(wCursorY)
@noRecentre:  bra     ControlPanel_Loop
@mouse:  lda     a:ABS16(wMouseButtonsHeld)
        bit     #$02
        bne     ControlPanel_RestoreMode
; jump back to top of GM_ControlPanel loop
ControlPanel_Loop:  jmp     GM_ControlPanel

; ----------------------------------------------------------------------------
; menu item 2: play click sfx then exit panel
ControlPanel_ExitButton:  lda     #$2C
        jsl     f:PlaySfx3
; back to the view the panel was opened from (MapView_SetExitMode), then ControlPanel_Close
ControlPanel_RestoreMode:  jsr     MapView_SetExitMode
; pause the sim task, fade out, wPanelOpen = 1
ControlPanel_Close:  stz     a:ABS16(wTaskActive+4)
        jsr     StopMusicAndFadeOutMosaic
        lda     #$01
        sta     a:ABS16(wPanelOpen)
        rts

; ----------------------------------------------------------------------------
; jump table indexed by wMenuSelection (auto, manual, exit, 3x toggle)
ControlPanelMenuJumpTable:  .addr   ControlPanel_SetAuto
        .addr   ControlPanel_SetManual
        .addr   ControlPanel_ExitButton
        .addr   ControlPanel_ToggleNumbers
        .addr   ControlPanel_ToggleNumbers
        .addr   ControlPanel_ToggleNumbers
; ----------------------------------------------------------------------------
; set auto flag (wBlackUseBehaviorTable or $0288) to 1, click sfx
ControlPanel_SetAuto:  lda     z:UIDP(wMainMode)
        cmp     #$25
        bne     @casteMode
        lda     #$01
        sta     a:ABS16(wBlackUseBehaviorTable)
        bra     @playClick
@casteMode:  lda     #$01
        sta     a:ABS16(wCasteAuto)
@playClick:  lda     #$2C
        jsl     f:PlaySfx3
        lda     #$FF
        sta     z:UIDP(wMenuSelection)
        jmp     GM_ControlPanel

; ----------------------------------------------------------------------------
; clear auto flag (wBlackUseBehaviorTable or $0288), click sfx
ControlPanel_SetManual:  lda     z:UIDP(wMainMode)
        cmp     #$25
        bne     @casteMode
        lda     #$00
        sta     a:ABS16(wBlackUseBehaviorTable)
        bra     @playClick
@casteMode:  lda     #$00
        sta     a:ABS16(wCasteAuto)
@playClick:  lda     #$2C
        jsl     f:PlaySfx3
        lda     #$FF
        sta     z:UIDP(wMenuSelection)
        jmp     GM_ControlPanel

; ----------------------------------------------------------------------------
; toggle $44 (percent vs count display), click sfx, redraw numbers
ControlPanel_ToggleNumbers:  lda     #$01
        sec
        sbc     a:ABS16(wControlPanelNumbers)
        sta     a:ABS16(wControlPanelNumbers)
        lda     #$2C
        jsl     f:PlaySfx3
        lda     #$FF
        sta     z:UIDP(wMenuSelection)
        jsr     WaitFrame
        jsr     DrawControlPanelNumbers
        jmp     GM_ControlPanel

; ----------------------------------------------------------------------------
; copy current ratios $A4/$A6/$A8 to backup $AA/$AC/$AE
SaveRatios:  rep     #$20
        .a16
        lda     z:UIDP(wRatioA)
        sta     z:UIDP(wRatioBackupA)
        lda     z:UIDP(wRatioB)
        sta     z:UIDP(wRatioBackupB)
        lda     z:UIDP(wRatioC)
        sta     z:UIDP(wRatioBackupC)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; copy triangle point $9E/$A0 to backup $9A/$9C
SaveCursorPoint:  rep     #$20
        .a16
        lda     z:UIDP(wPointX)
        sta     z:UIDP(wPointBackupX)
        lda     z:UIDP(wPointY)
        sta     z:UIDP(wPointBackupY)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; carry set if all ratios $A4/$A6/$A8 < 101, else restore from backup (falls into RestoreRatios)
ValidateRatios:  rep     #$20
        .a16
        lda     z:UIDP(wRatioA)
        cmp     #$0065
        bcs     RestoreRatios
        lda     z:UIDP(wRatioB)
        cmp     #$0065
        bcs     RestoreRatios
        lda     z:UIDP(wRatioC)
        cmp     #$0065
        bcs     RestoreRatios
        sep     #$20
        .a8
        sec
        rts

; ----------------------------------------------------------------------------
; restore ratios $A4/$A6/$A8 from backup; returns carry clear
RestoreRatios:  .a16
        rep     #$20
        lda     z:UIDP(wRatioBackupA)
        sta     z:UIDP(wRatioA)
        lda     z:UIDP(wRatioBackupB)
        sta     z:UIDP(wRatioB)
        lda     z:UIDP(wRatioBackupC)
        sta     z:UIDP(wRatioC)
        sep     #$20
        .a8
        clc
        rts

; ----------------------------------------------------------------------------
; carry set if point $9E<$65 and $A0<$57, else restore point (falls into RestoreCursorPoint)
ValidateCursorPoint:  lda     z:UIDP(wPointX)
        cmp     #$65
        bcs     RestoreCursorPoint
        lda     z:UIDP(wPointY)
        cmp     #$57
        bcs     RestoreCursorPoint
        sec
        rts

; ----------------------------------------------------------------------------
; restore triangle point $9E/$A0 from backup; returns carry clear
RestoreCursorPoint:  rep     #$20
        .a16
        lda     z:UIDP(wPointBackupX)
        sta     z:UIDP(wPointX)
        lda     z:UIDP(wPointBackupY)
        sta     z:UIDP(wPointY)
        sep     #$20
        .a8
        clc
        rts

; ----------------------------------------------------------------------------
; load behaviour shares nurse/dig/forage into wRatioA/B/C and compute the cursor point
LoadBehaviorRatios:  ldy     a:ABS16(wNurseRatio)
        sty     z:UIDP(wRatioA)
        ldy     a:ABS16(wDiggerRatio)
        sty     z:UIDP(wRatioB)
        ldy     a:ABS16(wForagerRatio)
        sty     z:UIDP(wRatioC)
        jsr     RatiosToCursorPoint
        rts

; ----------------------------------------------------------------------------
; write wRatioA/B/C back to wNurseRatio/wDiggerRatio/wForagerRatio
StoreBehaviorRatios:  ldy     z:UIDP(wRatioA)
        sty     a:ABS16(wNurseRatio)
        ldy     z:UIDP(wRatioB)
        sty     a:ABS16(wDiggerRatio)
        ldy     z:UIDP(wRatioC)
        sty     a:ABS16(wForagerRatio)
        rts

; ----------------------------------------------------------------------------
; load caste ratios ($0292,$0290,$0294) into $A4/$A6/$A8 and compute cursor point
LoadCasteRatios:  jsr     CopyCasteRatiosToPanel
        ldy     a:ABS16(wCastePanelC)
        sty     z:UIDP(wRatioC)
        ldy     a:ABS16(wCastePanelA)
        sty     z:UIDP(wRatioB)
        ldy     a:ABS16(wCastePanelB)
        sty     z:UIDP(wRatioA)
        jsr     RatiosToCursorPoint
        rts

; ----------------------------------------------------------------------------
; copy caste fields $027E/$0280/$0282+$0284 into panel vars $0290/$0292/$0294
CopyCasteRatiosToPanel:  rep     #$20
        .a16
        lda     a:ABS16(wCasteWorkers)
        sta     a:ABS16(wCastePanelA)
        lda     a:ABS16(wCasteSoldiers)
        sta     a:ABS16(wCastePanelB)
        lda     a:ABS16(wCasteBreedersA)
        clc
        adc     a:ABS16(wCasteBreedersB)
        sta     a:ABS16(wCastePanelC)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; write $A4/$A6/$A8 back to caste vars ($0282/$0284 each get half of $A8)
StoreCasteRatios:  ldy     z:UIDP(wRatioC)
        sty     a:ABS16(wCastePanelC)
        ldy     z:UIDP(wRatioB)
        sty     a:ABS16(wCastePanelA)
        ldy     z:UIDP(wRatioA)
        sty     a:ABS16(wCastePanelB)
        rep     #$20
        .a16
        lda     a:ABS16(wCastePanelA)
        sta     a:ABS16(wCasteWorkers)
        lda     a:ABS16(wCastePanelB)
        sta     a:ABS16(wCasteSoldiers)
        lda     a:ABS16(wCastePanelC)
        lsr     a
        sta     a:ABS16(wCasteBreedersA)
        sta     a:ABS16(wCasteBreedersB)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; draw the three values (percent, or ant counts when wControlPanelNumbers = 0) with suffix text
DrawControlPanelNumbers:  lda     #$70
        sta     z:UIDP(wTextMapHigh)
        lda     a:ABS16(wControlPanelNumbers)
        beq     @showCounts
        jsr     DrawRatioValues
        lda     #$31
        sta     z:UIDP(wTextAttr)
        ldx     #$081C
        ldy     #.loword(TextControlPanel_RatioMark)
        jsr     QueueText01
        ldx     #$141E
        ldy     #.loword(TextControlPanel_RatioMark)
        jsr     QueueText01
        ldx     #$1407
        ldy     #.loword(TextControlPanel_RatioMark)
        jsr     QueueText01
        bra     @finish
@showCounts:  jsr     SaveRatios
        lda     z:UIDP(wMainMode)
        cmp     #$26
        bcs     @casteCounts
        jsr     BehaviorRatiosToCounts
        bra     @drawValues
@casteCounts:  jsr     CasteRatiosToCounts
@drawValues:  jsr     DrawRatioValues
        lda     #$31
        sta     z:UIDP(wTextAttr)
        ldx     #$081C
        ldy     #.loword(TextControlPanel_CountMark)
        jsr     QueueText01
        ldx     #$141E
        ldy     #.loword(TextControlPanel_CountMark)
        jsr     QueueText01
        ldx     #$1407
        ldy     #.loword(TextControlPanel_CountMark)
        jsr     QueueText01
        jsr     RestoreRatios
@finish:  lda     #$78
        sta     z:UIDP(wTextMapHigh)
        rts

; ----------------------------------------------------------------------------
; print wRatioC (top corner: forage/breeders), wRatioA (bottom right), wRatioB (bottom left)
DrawRatioValues:  lda     #$30
        sta     z:UIDP(wTextAttr)
        ldx     #$0719
        ldy     z:UIDP(wRatioC)
        jsr     QueueBigDecimal3
        ldx     #$131B
        ldy     z:UIDP(wRatioA)
        jsr     QueueBigDecimal3
        ldx     #$1304
        ldy     z:UIDP(wRatioB)
        jsr     QueueBigDecimal3
        rts

; ----------------------------------------------------------------------------
; convert behavior percentages to ant counts of wBlackPopulation into $A4/$A6/$A8
BehaviorRatiosToCounts:  rep     #$20
        .a16
        lda     a:ABS16(wForagerRatio)
        sep     #$20
        .a8
        jsr     PercentOfBlackPopulation
        rep     #$20
        .a16
        lda     z:UIDP(wMulDivResult)
        sta     z:UIDP(wRatioC)
        lda     a:ABS16(wDiggerRatio)
        sep     #$20
        .a8
        jsr     PercentOfBlackPopulation
        rep     #$20
        .a16
        lda     z:UIDP(wMulDivResult)
        sta     z:UIDP(wRatioB)
        lda     a:ABS16(wNurseRatio)
        sep     #$20
        .a8
        jsr     PercentOfBlackPopulation
        rep     #$20
        .a16
        lda     z:UIDP(wMulDivResult)
        sta     z:UIDP(wRatioA)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; A16 = percent; returns $C6 = wBlackPopulation*A/100
PercentOfBlackPopulation:  rep     #$20
        .a16
        sta     z:UIDP(wMulDivB)
        lda     f:wBlackPopulation
        sta     z:UIDP(wMulDivA)
        sep     #$20
        .a8
        jsr     Mul16x16To32
        rep     #$20
        .a16
        lda     z:UIDP(wMulDivResult)
        sta     z:UIDP(wMulDivA)
        lda     z:UIDP(wMulDivResult+2)
        sta     z:UIDP(wMulDivA+2)
        lda     #$0064
        sta     z:UIDP(wMulDivB)
        stz     z:UIDP(wMulDivB+2)
        sep     #$20
        .a8
        jsr     Div32
        rts

; ----------------------------------------------------------------------------
; convert caste percentages to counts of wBlackEggs into $A4/$A6/$A8
CasteRatiosToCounts:  rep     #$20
        .a16
        lda     a:ABS16(wCastePanelB)
        sep     #$20
        .a8
        jsr     PercentOfBlackEggs
        rep     #$20
        .a16
        lda     z:UIDP(wMulDivResult)
        sta     z:UIDP(wRatioA)
        lda     a:ABS16(wCastePanelA)
        sep     #$20
        .a8
        jsr     PercentOfBlackEggs
        rep     #$20
        .a16
        lda     z:UIDP(wMulDivResult)
        sta     z:UIDP(wRatioB)
        lda     a:ABS16(wCastePanelC)
        sep     #$20
        .a8
        jsr     PercentOfBlackEggs
        rep     #$20
        .a16
        lda     z:UIDP(wMulDivResult)
        sta     z:UIDP(wRatioC)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; A16 = percent; returns $C6 = wBlackEggs*A/100
PercentOfBlackEggs:  rep     #$20
        .a16
        sta     z:UIDP(wMulDivB)
        lda     f:wBlackEggs
        sta     z:UIDP(wMulDivA)
        sep     #$20
        .a8
        jsr     Mul16x16To32
        rep     #$20
        .a16
        lda     z:UIDP(wMulDivResult)
        sta     z:UIDP(wMulDivA)
        lda     z:UIDP(wMulDivResult+2)
        sta     z:UIDP(wMulDivA+2)
        lda     #$0064
        sta     z:UIDP(wMulDivB)
        stz     z:UIDP(wMulDivB+2)
        sep     #$20
        .a8
        jsr     Div32
        rts

; ----------------------------------------------------------------------------
; Barycentric split of wPointX/Y on an equilateral triangle of side 100 ($1BB67/$10000 = sqrt 3):
; t = y/sqrt3, wRatioA = x - t, wRatioB = 100 - x - t, wRatioC = 100 - A - B (= 2t, top corner).
CursorPointToRatios:  rep     #$20
        .a16
        lda     #$0000
        sta     z:UIDP(wMulDivA)
        lda     z:UIDP(wPointY)
        sta     z:UIDP(wMulDivA+2)
        lda     #$BB67
        sta     z:UIDP(wMulDivB)
        lda     #$0001
        sta     z:UIDP(wMulDivB+2)
        sep     #$20
        .a8
        jsr     Div32
        rep     #$20
        .a16
        lda     z:UIDP(wMulDivResult)
        sta     z:UIDP(wMode7Angle)
        lda     z:UIDP(wPointX)
        sec
        sbc     z:UIDP(wMode7Angle)
        sta     z:UIDP(wRatioA)
        lda     #$0064
        sec
        sbc     z:UIDP(wPointX)
        sec
        sbc     z:UIDP(wMode7Angle)
        sta     z:UIDP(wRatioB)
        lda     #$0064
        sec
        sbc     z:UIDP(wRatioA)
        sec
        sbc     z:UIDP(wRatioB)
        sta     z:UIDP(wRatioC)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; Inverse: wPointX = A + C/2, wPointY = C*sqrt3/2.
RatiosToCursorPoint:  rep     #$20
        .a16
        lda     z:UIDP(wRatioC)
        sta     z:UIDP(wMulDivA)
        lsr     a
        clc
        adc     z:UIDP(wRatioA)
        sta     z:UIDP(wPointX)
        lda     #$0000
        sta     z:UIDP(wMulDivA+2)
        lda     #$BB67
        sta     z:UIDP(wMulDivB)
        lda     #$0001
        sta     z:UIDP(wMulDivB+2)
        sep     #$20
        .a8
        jsr     Mul32x32
        rep     #$20
        .a16
        lda     z:UIDP(wMulDivResult+2)
        lsr     a
        sta     z:UIDP(wPointY)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
