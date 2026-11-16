; New game / map build (modes $19-$1A) and the play loops of the map, close-up and nest views ($1C-$22).
; ----------------------------------------------------------------------------
; Mode $19: in the Full Game, pick wIndoorArea and wMapNumber for the current yard section
; (SectionIndoorAreas/SectionMapNumbers, index Y*8+X) and clear wHouseBusy. Other games keep them.
; Then on to mode $1A.
GM_NewGame:  lda     a:ABS16(wGameMode)
        cmp     #$02
        bne     @next
        lda     #$00
        xba
        lda     f:wCurSectionY
        asl     a
        asl     a
        asl     a
        clc
        adc     f:wCurSectionX
        tax
        lda     SectionIndoorAreas,x
        sta     a:ABS16(wIndoorArea)
        lda     SectionMapNumbers,x
        sta     a:ABS16(wMapNumber)
        ldy     #$0000
        sty     a:ABS16(wHouseBusy)
@next:  inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; Mode $1A: start a level. NMI off throughout except a short APU reset.
; Resets the view scrolls, overview/scent view, message queue, wEndFlags and the caste/behaviour
; ratios; builds wSurfaceTerrain unless a save was just loaded; copies the map's ant-lion level
; table ($4E bytes) to wAntlionLevelTable; for a fresh level takes the section strengths from the
; Full Game grids and calls Far_ResetLevelState. Tutorial (wGameMode 0) clears wSpiderActive; all
; but the Full Game clear wMowerLocalTimer. Then follows the yellow ant's layer, starts the sim task
; and loads the map's sound set (MapSoundSetTable).
; Changes: wInCloseUp=1, wSavedGameLoaded=0, wSoundSet, the scroll and ratio words above.
GM_BuildMap:  jsr     DisableNmi
        lda     #$38
        sta     z:UIDP(wSurfaceScrollX)
        lda     #$18
        sta     z:UIDP(wBlackNestScrollX)
        sta     z:UIDP(wRedNestScrollX)
        lda     #$18
        sta     z:UIDP(wSurfaceScrollY)
        lda     #$00
        sta     z:UIDP(wBlackNestScrollY)
        sta     z:UIDP(wRedNestScrollY)
        stz     a:ABS16(wOverviewKind)
        stz     a:ABS16(wScentView)
        stz     a:ABS16(wInCloseUp)
        stz     a:ABS16(wUnused0053)
        stz     a:ABS16(wHouseViewMode)
        lda     #$01
        sta     a:ABS16(wBlackUseBehaviorTable)
        sta     a:ABS16(wCasteAuto)
        rep     #$20
        .a16
        stz     a:ABS16(wMessageQueueWrite)
        stz     a:ABS16(wMessageQueueRead)
        stz     a:ABS16(wEndFlags)
        sep     #$20
        .a8
        lda     a:ABS16(wSavedGameLoaded)
        bne     @fromSave
        jsr     BuildSurfaceTerrain
@fromSave:  ldy     #$003C
        sty     a:ABS16(wForagerRatio)
        ldy     #$0014
        sty     a:ABS16(wDiggerRatio)
        sty     a:ABS16(wNurseRatio)
        ldy     #$0028
        sty     a:ABS16(wCasteSoldiers)
        ldy     #$003C
        sty     a:ABS16(wCasteWorkers)
        ldy     #$0000
        sty     a:ABS16(wCasteBreedersA)
        sty     a:ABS16(wCasteBreedersB)
        lda     #$01
        sta     z:UIDP(wPaletteRowSrc+2)
        lda     #$00
        xba
        lda     a:ABS16(wMapNumber)
        asl     a
        tax
        rep     #$20
        .a16
        ; per-map tables, index wMapNumber*2
        lda     MapOverviewTileOffsets,x
        sta     a:ABS16(wMapTableIndex)
        lda     MapAntlionLevelTablePtrs,x
        sta     z:UIDP(wPaletteRowSrc)
        ldx     #$0000
        ldy     #$0000
@copyLoop:  lda     [wPaletteRowSrc-$7E0100],y
        iny
        iny
        sta     f:wAntlionLevelTable,x
        inx
        inx
        cpx     #$004E
        bcc     @copyLoop
        sep     #$20
        .a8
        lda     a:ABS16(wSavedGameLoaded)
        bne     @levelReady
        rep     #$20
        .a16
        ; fresh level: seed the colonies from this section's Full Game strengths
        lda     f:wCurSectionY
        asl     a
        asl     a
        asl     a
        clc
        adc     f:wCurSectionX
        asl     a
        tax
        lda     f:wBlackStrengthGrid,x
        sta     f:wLevelBlackAnts
        lda     f:wRedStrengthGrid,x
        sta     f:wLevelRedAnts
        lda     f:wCurSectionX
        sta     f:wLevelHazardArgX
        lda     f:wCurSectionY
        sta     f:wLevelHazardArgY
        sep     #$20
        .a8
        phb
        lda     #$7F
        pha
        plb
        phd
        pea     $0200
        pld
        rep     #$20
        .a16
        jsl     Far_ResetLevelState
        sep     #$20
        .a8
        pld
        plb
        rep     #$20
        .a16
        lda     #$0001
        sta     f:wYardBlackSpreadOn
        sep     #$20
@levelReady:  .a8
        stz     a:ABS16(wSavedGameLoaded)
        lda     f:LOWRAM(wGameMode)
        cmp     #$02
        beq     @fullGame
        cmp     #$00
        bne     @notTutorial
        rep     #$20
        .a16
        lda     #$0000
        sta     a:ABS16(wSpiderActive)
        sep     #$20
@notTutorial:  .a8
        rep     #$20
        .a16
        lda     #$0000
        sta     f:wMowerLocalTimer
        sep     #$20
@fullGame:  .a8
        lda     #$01
        sta     a:ABS16(wFollowYellowPending)
        jsr     FollowYellowLayer
        lda     #$01
        sta     a:ABS16(wInCloseUp)
        jsr     MapView_StartSimTask
        jsr     EnableNmi
        ; silence the APU ports for 4 frames before loading the new sound set
        stz     APUIO0
        stz     APUIO1
        stz     APUIO2
        stz     APUIO3
        lda     #$04
        jsr     WaitFrames
        jsr     DisableNmi
        lda     #$00
        xba
        lda     a:ABS16(wMapNumber)
        tax
        lda     MapSoundSetTable,x
        sta     a:ABS16(wSoundSet)
        ldx     #$0A00
        jsl     SoundEntry_LoadSet
        jsr     EnableNmi
        rts

; ----------------------------------------------------------------------------
; Create the sim thread (SimThread) as task 2 with wTaskCount=4 (paused), left inactive
; (wTaskActive+4=0) until a view loop enables it. Runs with B=0, D=0.
MapView_StartSimTask:  phb
        lda     #$00
        pha
        plb
        phd
        pea     $00
        pld
        ldy     #$0004
        sty     a:ABS16(wTaskCount)
        lda     #^SimThread
        ldx     #.loword(SimThread)
        jsr     CreateTask
        pld
        plb
        stz     a:ABS16(wTaskActive+4)
        rts

; ----------------------------------------------------------------------------
; Mode $1C: overview map loop. Each frame draws one overview strip with NMI/IRQ off
; (DrawOverviewStrip) and one population stat, pops a sim message, handles clicks (MapView_ClickJump),
; Select (to the close-up of wOverviewKind), Y/X/pause and the menu bar, then CheckGameOver.
; Exits when wMainMode changes, with the sim stopped and music faded out.
GM_MapView:  lda     a:ABS16(wSimSpeed)
        sta     a:ABS16(wSimSpeedCounter)
        inc     a:ABS16(wTaskActive+4)
@Loop:  jsr     WaitFrame
        stz     a:ABS16(wYellowStatusEvent)
        stz     NMITIMEN
        jsr     DrawOverviewStrip
        lda     z:UIDP(wNmitimenShadow)
        sta     NMITIMEN
        jsr     UpdateOverviewPopulationStat
        jsr     MessageQueue_Pop
        bcc     @noMessage
        jsr     ResumeAfterMenu
        bra     @Loop
@noMessage:  jsr     MapView_ClickJump
        lda     a:ABS16(wMouseConnected)
        bne     @noPause
        ; pad only: Select ($20 of JOY1H) zooms into the close-up
        lda     JOY1H
        bit     #$20
        beq     @noSelect
        stz     a:ABS16(wTaskActive+4)
        lda     #$01
        sta     a:ABS16(wInCloseUp)
        jsr     MapView_SetExitMode
        jsr     StopMusicAndFadeOut
        rts

; ----------------------------------------------------------------------------
@noSelect:  bit     #$40
        beq     @noY
        lda     #$18
        sta     z:UIDP(wCursorX)
        lda     #$10
        sta     z:UIDP(wCursorY)
@noY:  lda     JOY1L
        bit     #$40
        beq     @noX
        jsr     CenterOnYellow
@noX:  lda     a:ABS16(wPauseRequest)
        beq     @noPause
        jsr     TogglePause
@noPause:  lda     z:UIDP(wMenuSelection)
        cmp     #$06
        bcs     @noMenu
        jsr     PauseForMenu
        jsr     RunMenuBarSelection
        jsr     ResumeAfterMenu
@noMenu:  jsr     FollowYellowLayer
        jsr     CheckGameOver
        lda     z:UIDP(wMainMode)
        cmp     #$1C
        beq     @Loop
        stz     a:ABS16(wTaskActive+4)
        jsr     StopMusicAndFadeOut
        rts

; ----------------------------------------------------------------------------
; Mode $1E: surface close-up loop. Even frames redraw the 16x12 base tilemap (job $09), odd frames the
; object layer (job $0A); a menu or click is handled after each. Also redraws one status-bar field
; per pass. Select returns to the overview (mode $1B, wInCloseUp=0) with a mosaic fade.
GM_CloseUp:  lda     a:ABS16(wSimSpeed)
        sta     a:ABS16(wSimSpeedCounter)
        inc     a:ABS16(wTaskActive+4)
@Loop:  jsr     WaitFrame
        jsr     DrawCloseUpTilemapJob
        jsr     CloseUp_HandleSelection
        jsr     WaitFrame
        jsr     DrawSurfaceObjectsJob
        jsr     CloseUp_HandleSelection
        jsr     UpdateStatusBar
        jsr     MessageQueue_Pop
        bcc     @noMessage
        jsr     ResumeAfterMenu
        bra     @Loop
@noMessage:  lda     a:ABS16(wMouseConnected)
        bne     @noPause
        lda     JOY1H
        bit     #$20
        beq     @noSelect
        stz     a:ABS16(wTaskActive+4)
        lda     #$1B
        sta     z:UIDP(wMainMode)
        stz     a:ABS16(wInCloseUp)
        jsr     StopMusicAndFadeOutMosaic
        rts

; ----------------------------------------------------------------------------
@noSelect:  bit     #$40
        beq     @noY
        lda     #$18
        sta     z:UIDP(wCursorX)
        lda     #$18
        sta     z:UIDP(wCursorY)
@noY:  lda     JOY1L
        bit     #$40
        beq     @noX
        jsr     CenterOnYellow
@noX:  lda     a:ABS16(wPauseRequest)
        beq     @noPause
        jsr     TogglePause
@noPause:  jsr     CloseUp_ScrollCursor
        jsr     FollowYellowLayer
        jsr     CheckGameOver
        lda     z:UIDP(wMainMode)
        cmp     #$1E
        beq     @Loop
        stz     a:ABS16(wTaskActive+4)
        jsr     StopMusicAndFadeOutMosaic
        rts

; ----------------------------------------------------------------------------
; Close-up per frame: run the menu if one was selected, else handle a map click.
CloseUp_HandleSelection:  jsr     CloseUp_TryRunMenu
        bcc     @noMenu
        rts

; ----------------------------------------------------------------------------
@noMenu:  jsr     CloseUp_HandleClick
        rts

; ----------------------------------------------------------------------------
; If wMenuSelection < 6 (a menu-bar item), pause the sim, run it and resume.
; Output: carry set if a menu ran. Shared by nothing else; the nest views have copies.
CloseUp_TryRunMenu:  lda     z:UIDP(wMenuSelection)
        cmp     #$06
        bcs     @noMenu
        jsr     PauseForMenu
        jsr     RunMenuBarSelection
        jsr     ResumeAfterMenu
        sec
        rts

; ----------------------------------------------------------------------------
@noMenu:  clc
        rts

; ----------------------------------------------------------------------------
; Close-up click. wMenuSelection / +1 = 6 means left / right click on the map.
; Left: set the dig/move target at the cursor cell, wClickCommand=0.
; Right: on the yellow ant open YellowAntMenu; on an ant (occupant >= 8, bit 7 = red) show its info
; and set wClickCommand 4 (black) or 3 (red); else wClickCommand=1.
; Changes: wMenuSelection(+1)=$FF, wCellX/Y, wTool*, wFind*, wClickCommand.
CloseUp_HandleClick:  lda     z:UIDP(wMenuSelection)
        cmp     #$06
        beq     @leftClick
        lda     z:UIDP(wMenuSelection+1)
        cmp     #$06
        beq     @rightClick
        rts

; ----------------------------------------------------------------------------
@leftClick:  lda     #$FF
        sta     z:UIDP(wMenuSelection)
        jsr     CloseUp_CursorToCell
        lda     #$00
        sta     a:ABS16(wClickCommand)
        rts

; ----------------------------------------------------------------------------
@rightClick:  lda     #$FF
        sta     z:UIDP(wMenuSelection+1)
        jsr     CloseUp_CursorToCell
        lda     a:ABS16(wYellowLayer)
        cmp     #$01
        bne     @notYellow
        lda     z:UIDP(wCellX)
        cmp     a:ABS16(wYellowX)
        bne     @notYellow
        lda     z:UIDP(wCellY)
        cmp     a:ABS16(wYellowY)
        bne     @notYellow
        jsr     YellowAntMenu
        rts

; ----------------------------------------------------------------------------
; occupancy 1-7 are not ants (food, pebbles... (?))
@notYellow:  jsl     f:CellIndex128
        lda     wSurfaceOccupancy,x
        beq     @noAnt
        bmi     @redAnt
        cmp     #$08
        bcc     @noAnt
        jsr     CloseUp_ShowAntInfo
        lda     #$04
        sta     a:ABS16(wClickCommand)
        rts

; ----------------------------------------------------------------------------
@redAnt:  and     #$7F
        cmp     #$08
        bcc     @noAnt
        ora     #$80
        jsr     CloseUp_ShowAntInfo
        lda     #$03
        sta     a:ABS16(wClickCommand)
        rts

; ----------------------------------------------------------------------------
@noAnt:  lda     #$01
        sta     a:ABS16(wClickCommand)
        rts

; ----------------------------------------------------------------------------
; wCellX/Y = cursor/16 + surface scroll (one cell = one 16x16 tile); then SetDigTarget for layer 1.
CloseUp_CursorToCell:  lda     #$00
        xba
        lda     z:UIDP(wCursorX)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     z:UIDP(wSurfaceScrollX)
        sta     z:UIDP(wCellX)
        tax
        lda     z:UIDP(wCursorY)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     z:UIDP(wSurfaceScrollY)
        sta     z:UIDP(wCellY)
        tay
        lda     #$01
        jsr     SetDigTarget
        rts

; ----------------------------------------------------------------------------
; In: A = occupancy id (bit 7 = red). Look up that creature at wToolTarget on the surface:
; sets wFindObjectId/X/Y/Layer=1, result in wFoundObjectIndex (FindSurfaceObjectAt).
CloseUp_ShowAntInfo:  xba
        lda     #$00
        xba
        rep     #$20
        .a16
        sta     a:ABS16(wFindObjectId)
        lda     a:ABS16(wToolTargetX)
        sta     a:ABS16(wFindObjectX)
        lda     a:ABS16(wToolTargetY)
        sta     a:ABS16(wFindObjectY)
        lda     #$0001
        sta     a:ABS16(wFindObjectLayer)
        sep     #$20
        .a8
        jsr     FindSurfaceObjectAt
        rts

; ----------------------------------------------------------------------------
; Mode $20: black nest close-up loop. Same shape as GM_CloseUp: shade layer (job $0C) and base+object
; layer (job $0B) on alternate frames. Select returns to mode $1B.
GM_NestViewA:  lda     a:ABS16(wSimSpeed)
        sta     a:ABS16(wSimSpeedCounter)
        inc     a:ABS16(wTaskActive+4)
@Loop:  jsr     WaitFrame
        jsr     DrawBlackNestShadeJob
        jsr     BlackNest_HandleSelection
        jsr     WaitFrame
        jsr     DrawBlackNestViewJob
        jsr     BlackNest_HandleSelection
        jsr     UpdateStatusBar
        jsr     MessageQueue_Pop
        bcc     @noMessage
        jsr     ResumeAfterMenu
        bra     @Loop
@noMessage:  lda     a:ABS16(wMouseConnected)
        bne     @noPause
        lda     JOY1H
        bit     #$20
        beq     @noSelect
        stz     a:ABS16(wTaskActive+4)
        lda     #$1B
        sta     z:UIDP(wMainMode)
        stz     a:ABS16(wInCloseUp)
        jsr     StopMusicAndFadeOutMosaic
        rts

; ----------------------------------------------------------------------------
@noSelect:  bit     #$40
        beq     @noY
        lda     #$18
        sta     z:UIDP(wCursorX)
        lda     #$18
        sta     z:UIDP(wCursorY)
@noY:  lda     JOY1L
        bit     #$40
        beq     @noX
        jsr     CenterOnYellow
@noX:  lda     a:ABS16(wPauseRequest)
        beq     @noPause
        jsr     TogglePause
@noPause:  jsr     BlackNest_ScrollCursor
        jsr     FollowYellowLayer
        jsr     CheckGameOver
        lda     z:UIDP(wMainMode)
        cmp     #$20
        beq     @Loop
        stz     a:ABS16(wTaskActive+4)
        jsr     StopMusicAndFadeOutMosaic
        rts

; ----------------------------------------------------------------------------
; Black nest per frame: run the menu if one was selected, else handle a map click.
BlackNest_HandleSelection:  jsr     BlackNest_TryRunMenu
        bcc     @noMenu
        rts

; ----------------------------------------------------------------------------
@noMenu:  jsr     BlackNest_HandleClick
        rts

; ----------------------------------------------------------------------------
; Copy of CloseUp_TryRunMenu: carry set if a menu-bar item ran.
BlackNest_TryRunMenu:  lda     z:UIDP(wMenuSelection)
        cmp     #$06
        bcs     @noMenu
        jsr     PauseForMenu
        jsr     RunMenuBarSelection
        jsr     ResumeAfterMenu
        sec
        rts

; ----------------------------------------------------------------------------
@noMenu:  clc
        rts

; ----------------------------------------------------------------------------
; Black nest click, as CloseUp_HandleClick but on layer 2. A left click also sets the cursor kind:
; wClickCommand 0 on open floor, 2 on wall (terrain $20-$2E or $4F-$5E). A right click on an empty
; entrance cell ($2E/$5D) leaves wClickCommand unchanged.
BlackNest_HandleClick:  lda     z:UIDP(wMenuSelection)
        cmp     #$06
        beq     @leftClick
        lda     z:UIDP(wMenuSelection+1)
        cmp     #$06
        beq     @rightClick
        rts

; ----------------------------------------------------------------------------
@leftClick:  lda     #$FF
        sta     z:UIDP(wMenuSelection)
        jsr     BlackNest_CursorToCell
        jsl     f:CellIndex64
        lda     wBlackNestTerrain,x
        cmp     #$20
        bcc     @floorCursor
        cmp     #$2F
        bcc     @wallCursor
        cmp     #$4F
        bcc     @floorCursor
        cmp     #$5F
        bcc     @wallCursor
@floorCursor:  lda     #$00
        sta     a:ABS16(wClickCommand)
        rts

; ----------------------------------------------------------------------------
@wallCursor:  lda     #$02
        sta     a:ABS16(wClickCommand)
        rts

; ----------------------------------------------------------------------------
@rightClick:  lda     #$FF
        sta     z:UIDP(wMenuSelection+1)
        jsr     BlackNest_CursorToCell
        lda     a:ABS16(wYellowLayer)
        cmp     #$02
        bne     @notYellow
        lda     z:UIDP(wCellX)
        cmp     a:ABS16(wYellowX)
        bne     @notYellow
        lda     z:UIDP(wCellY)
        cmp     a:ABS16(wYellowY)
        bne     @notYellow
        jsr     YellowAntMenu
        rts

; ----------------------------------------------------------------------------
@notYellow:  jsl     f:CellIndex64
        lda     wBlackNestOccupancy,x
        beq     @empty
        bmi     @redAnt
        cmp     #$08
        bcc     @noAnt
        jsr     BlackNest_ShowAntInfo
        lda     #$04
        sta     a:ABS16(wClickCommand)
        rts

; ----------------------------------------------------------------------------
@redAnt:  and     #$7F
        cmp     #$08
        bcc     @noAnt
        ora     #$80
        jsr     BlackNest_ShowAntInfo
        lda     #$03
        sta     a:ABS16(wClickCommand)
        rts

; ----------------------------------------------------------------------------
@empty:  lda     f:wBlackNestTerrain,x
        cmp     #$2E
        beq     @done
        cmp     #$5D
        beq     @done
@noAnt:  lda     #$01
        sta     a:ABS16(wClickCommand)
@done:  rts

; ----------------------------------------------------------------------------
; wCellX/Y = cursor/16 + black nest scroll; then SetDigTarget for layer 2.
BlackNest_CursorToCell:  lda     #$00
        xba
        lda     z:UIDP(wCursorX)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     z:UIDP(wBlackNestScrollX)
        sta     z:UIDP(wCellX)
        tax
        lda     z:UIDP(wCursorY)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     z:UIDP(wBlackNestScrollY)
        sta     z:UIDP(wCellY)
        tay
        lda     #$02
        jsr     SetDigTarget
        rts

; ----------------------------------------------------------------------------
; In: A = occupancy id. As CloseUp_ShowAntInfo for layer 2 (FindBlackNestObjectAt).
BlackNest_ShowAntInfo:  xba
        lda     #$00
        xba
        rep     #$20
        .a16
        sta     a:ABS16(wFindObjectId)
        lda     a:ABS16(wToolTargetX)
        sta     a:ABS16(wFindObjectX)
        lda     a:ABS16(wToolTargetY)
        sta     a:ABS16(wFindObjectY)
        lda     #$0002
        sta     a:ABS16(wFindObjectLayer)
        sep     #$20
        .a8
        jsr     FindBlackNestObjectAt
        rts

; ----------------------------------------------------------------------------
; Mode $22: red nest close-up loop; GM_NestViewA with the job order swapped. Select returns to $1B.
GM_NestViewB:  lda     a:ABS16(wSimSpeed)
        sta     a:ABS16(wSimSpeedCounter)
        inc     a:ABS16(wTaskActive+4)
@Loop:  jsr     WaitFrame
        jsr     DrawRedNestViewJob
        jsr     RedNest_HandleSelection
        jsr     WaitFrame
        jsr     DrawRedNestShadeJob
        jsr     RedNest_HandleSelection
        jsr     UpdateStatusBar
        jsr     MessageQueue_Pop
        bcc     @noMessage
        jsr     ResumeAfterMenu
        bra     @Loop
@noMessage:  lda     a:ABS16(wMouseConnected)
        bne     @noPause
        lda     JOY1H
        bit     #$20
        beq     @noSelect
        stz     a:ABS16(wTaskActive+4)
        lda     #$1B
        sta     z:UIDP(wMainMode)
        stz     a:ABS16(wInCloseUp)
        jsr     StopMusicAndFadeOutMosaic
        rts

; ----------------------------------------------------------------------------
@noSelect:  bit     #$40
        beq     @noY
        lda     #$18
        sta     z:UIDP(wCursorX)
        lda     #$18
        sta     z:UIDP(wCursorY)
@noY:  lda     JOY1L
        bit     #$40
        beq     @noX
        jsr     CenterOnYellow
@noX:  lda     a:ABS16(wPauseRequest)
        beq     @noPause
        jsr     TogglePause
@noPause:  jsr     RedNest_ScrollCursor
        jsr     FollowYellowLayer
        jsr     CheckGameOver
        lda     z:UIDP(wMainMode)
        cmp     #$22
        beq     @Loop
        stz     a:ABS16(wTaskActive+4)
        jsr     StopMusicAndFadeOutMosaic
        rts

; ----------------------------------------------------------------------------
; Red nest per frame: run the menu if one was selected, else handle a map click.
RedNest_HandleSelection:  jsr     RedNest_TryRunMenu
        bcc     @noMenu
        rts

; ----------------------------------------------------------------------------
@noMenu:  jsr     RedNest_HandleClick
        rts

; ----------------------------------------------------------------------------
; Copy of CloseUp_TryRunMenu: carry set if a menu-bar item ran.
RedNest_TryRunMenu:  lda     z:UIDP(wMenuSelection)
        cmp     #$06
        bcs     @noMenu
        jsr     PauseForMenu
        jsr     RunMenuBarSelection
        jsr     ResumeAfterMenu
        sec
        rts

; ----------------------------------------------------------------------------
@noMenu:  clc
        rts

; ----------------------------------------------------------------------------
; Red nest click: BlackNest_HandleClick on layer 3 (wRedNestTerrain / wRedNestOccupancy).
RedNest_HandleClick:  lda     z:UIDP(wMenuSelection)
        cmp     #$06
        beq     @leftClick
        lda     z:UIDP(wMenuSelection+1)
        cmp     #$06
        beq     @rightClick
        rts

; ----------------------------------------------------------------------------
@leftClick:  lda     #$FF
        sta     z:UIDP(wMenuSelection)
        jsr     RedNest_CursorToCell
        jsl     f:CellIndex64
        lda     f:wRedNestTerrain,x
        cmp     #$20
        bcc     @floorCursor
        cmp     #$2F
        bcc     @wallCursor
        cmp     #$4F
        bcc     @floorCursor
        cmp     #$5F
        bcc     @wallCursor
@floorCursor:  lda     #$00
        sta     a:ABS16(wClickCommand)
        rts

; ----------------------------------------------------------------------------
@wallCursor:  lda     #$02
        sta     a:ABS16(wClickCommand)
        rts

; ----------------------------------------------------------------------------
@rightClick:  lda     #$FF
        sta     z:UIDP(wMenuSelection+1)
        jsr     RedNest_CursorToCell
        lda     a:ABS16(wYellowLayer)
        cmp     #$03
        bne     @notYellow
        lda     z:UIDP(wCellX)
        cmp     a:ABS16(wYellowX)
        bne     @notYellow
        lda     z:UIDP(wCellY)
        cmp     a:ABS16(wYellowY)
        bne     @notYellow
        jsr     YellowAntMenu
        rts

; ----------------------------------------------------------------------------
@notYellow:  jsl     f:CellIndex64
        lda     f:wRedNestOccupancy,x
        beq     @empty
        bmi     @redAnt
        cmp     #$08
        bcc     @noAnt
        jsr     RedNest_ShowAntInfo
        lda     #$04
        sta     a:ABS16(wClickCommand)
        rts

; ----------------------------------------------------------------------------
@redAnt:  and     #$7F
        cmp     #$08
        bcc     @noAnt
        ora     #$80
        jsr     RedNest_ShowAntInfo
        lda     #$03
        sta     a:ABS16(wClickCommand)
        rts

; ----------------------------------------------------------------------------
@empty:  lda     f:wRedNestTerrain,x
        cmp     #$2E
        beq     @done
        cmp     #$5D
        beq     @done
@noAnt:  lda     #$01
        sta     a:ABS16(wClickCommand)
@done:  rts

; ----------------------------------------------------------------------------
; wCellX/Y = cursor/16 + red nest scroll; then SetDigTarget for layer 3.
RedNest_CursorToCell:  lda     #$00
        xba
        lda     z:UIDP(wCursorX)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     z:UIDP(wRedNestScrollX)
        sta     z:UIDP(wCellX)
        tax
        lda     z:UIDP(wCursorY)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     z:UIDP(wRedNestScrollY)
        sta     z:UIDP(wCellY)
        tay
        lda     #$03
        jsr     SetDigTarget
        rts

; ----------------------------------------------------------------------------
; In: A = occupancy id. As CloseUp_ShowAntInfo for layer 3 (FindRedNestObjectAt).
RedNest_ShowAntInfo:  xba
        lda     #$00
        xba
        rep     #$20
        .a16
        sta     a:ABS16(wFindObjectId)
        lda     a:ABS16(wToolTargetX)
        sta     a:ABS16(wFindObjectX)
        lda     a:ABS16(wToolTargetY)
        sta     a:ABS16(wFindObjectY)
        lda     #$0003
        sta     a:ABS16(wFindObjectLayer)
        sep     #$20
        .a8
        jsr     FindRedNestObjectAt
        rts

; ----------------------------------------------------------------------------
; Right click on the yellow ant: stop the sim and run its command menu.
; Queen (wYellowKind $40): in a nest view a one-item menu (command 9), on the surface a menu whose
; choice becomes command 8+n. Others: the 17-row ant menu, command n+1, with a per-item SFX
; (YellowAntMenuSfx). Cancel stores nothing.
; Output: wYellowMenuCommand. Restarts the sim on the way out.
YellowAntMenu:  stz     a:ABS16(wTaskActive+4)
        lda     a:ABS16(wYellowKind)
        cmp     #$40
        bne     @notQueen
        lda     a:ABS16(wOverviewKind)
        beq     @mapLayer
        ldx     #$0A0A
        ldy     #$874A
        lda     #$0C
        jsr     RunMenu
        bcc     YellowAntMenu_Resume
        lda     #$09
        bra     @storeCommand
@mapLayer:  ldx     #$0A0A
        ldy     #$872F
        lda     #$0C
        jsr     RunMenu
        bcc     YellowAntMenu_Resume
        lda     z:UIDP(wMenuCursor)
        clc
        adc     #$08
@storeCommand:  bra     YellowAntMenu_StoreCommand
@notQueen:  ldx     #$0A08
        ldy     #$86E8
        lda     #$11
        jsr     RunMenu
        bcc     YellowAntMenu_Resume
        lda     #$00
        xba
        lda     z:UIDP(wMenuCursor)
        tax
        lda     YellowAntMenuSfx,x
        jsl     f:PlaySfx3
        lda     z:UIDP(wMenuCursor)
        inc     a
; Tail entry: A -> wYellowMenuCommand, then resume.
YellowAntMenu_StoreCommand:  sta     a:ABS16(wYellowMenuCommand)
; Tail entry: restore the view's VRAM job and let the sim task run again.
YellowAntMenu_Resume:  jsr     RestoreViewVramJob
        lda     a:ABS16(wSimSpeed)
        sta     a:ABS16(wSimSpeedCounter)
        inc     a:ABS16(wTaskActive+4)
        rts

; ----------------------------------------------------------------------------
; In: wMenuSelection = menu-bar item 0-5. Run its handler (MenuBarHandlers), then clear the selection.
RunMenuBarSelection:  jsr     WaitFrame
        lda     z:UIDP(wMenuSelection)
        cmp     #$06
        bcc     @dispatch
        rts

; ----------------------------------------------------------------------------
@dispatch:  xba
        lda     #$00
        xba
        asl     a
        tax
        jsr     (MenuBarHandlers,x)
        lda     #$FF
        sta     z:UIDP(wMenuSelection)
        rts

; ----------------------------------------------------------------------------
; Jump table: the top menu-bar item handlers
MenuBarHandlers:  .addr   MenuBar_Map
        .addr   MenuBar_Scent
        .addr   MenuBar_Info
        .addr   MenuBar_Game
        .addr   MenuBar_Records
        .addr   MenuBar_Options
; ----------------------------------------------------------------------------
; Map menu: 3 overviews and 3 close-ups. Sets wOverviewKind, wInCloseUp (1 = close-up) and
; wMainMode (the view's init mode). Choosing the overview already shown just redraws its actors,
; label and population panel.
MenuBar_Map:  ldx     #$0605
        ldy     #$8756
        lda     #$11
        jsr     RunMenu
        bcs     @chosen
        rts

; ----------------------------------------------------------------------------
@chosen:  lda     #$00
        xba
        lda     z:UIDP(wMenuCursor)
        tax
        lda     MapMenuOverviewKinds,x
        sta     a:ABS16(wOverviewKind)
        lda     MapMenuCloseUpFlags,x
        sta     a:ABS16(wInCloseUp)
        lda     MapMenuModes,x
        ; tables hold init modes; the loop mode is one higher
        inc     a
        cmp     z:UIDP(wMainMode)
        beq     @sameMode
        dec     a
        sta     z:UIDP(wMainMode)
        bra     @done
@sameMode:  lda     a:ABS16(wInCloseUp)
        bne     @done
        jsr     WaitFrame
        jsr     SpawnMapViewActors
        jsr     WaitFrame
        jsr     DrawOverviewKindLabel
        jsr     WaitFrame
        jsr     DrawOverviewPopulationPanel
@done:  rts

; ----------------------------------------------------------------------------
; Map menu choice -> wOverviewKind
MapMenuOverviewKinds:
        .byte   $00
        .byte   $01
        .byte   $02
        .byte   $00
        .byte   $01
        .byte   $02
; Map menu choice -> wInCloseUp (0 = overview, 1 = close-up)
MapMenuCloseUpFlags:
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $01
        .byte   $01
        .byte   $01
; Map menu choice -> target wMainMode
MapMenuModes:
        .byte   $1B
        .byte   $1B
        .byte   $1B
        .byte   $1D
        .byte   $1F
        .byte   $21
; Scent menu: wScentView = choice (0 hide, black nest, red nest, black trail, red trail).
; In the overview also redraws the label and population panel.
MenuBar_Scent:  ldx     #$0805
        ldy     #$87C9
        lda     #$0D
        jsr     RunMenu
        bcs     @chosen
        rts

; ----------------------------------------------------------------------------
@chosen:  lda     z:UIDP(wMenuCursor)
        sta     a:ABS16(wScentView)
        lda     a:ABS16(wInCloseUp)
        beq     @drawLabel
        rts

; ----------------------------------------------------------------------------
@drawLabel:  jsr     DrawOverviewKindLabel
        jsr     DrawOverviewPopulationPanel
        rts

; ----------------------------------------------------------------------------
; Info menu: Behavior -> mode $24, Caste -> mode $26 (both GM_ControlPanel).
MenuBar_Info:  ldx     #$0A05
        ldy     #$8809
        lda     #$0A
        jsr     RunMenu
        bcs     @chosen
        rts

; ----------------------------------------------------------------------------
@chosen:  lda     z:UIDP(wMenuCursor)
        bne     @notFirst
        lda     #$24
        bra     @setMode
@notFirst:  lda     #$26
@setMode:  sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; Game menu: Save Game / Main Menu through GameMenuHandlers.
MenuBar_Game:  ldx     #$0C05
        ldy     #$881D
        lda     #$0A
        jsr     RunMenu
        bcs     @chosen
        rts

; ----------------------------------------------------------------------------
@chosen:  lda     z:UIDP(wMenuCursor)
        xba
        lda     #$00
        xba
        asl     a
        tax
        jmp     (GameMenuHandlers,x)
; Jump table: Game menu items (save, quit)
GameMenuHandlers:  .addr   GameMenu_Save
        .addr   GameMenu_Quit
; ----------------------------------------------------------------------------
; Save Game. Outside the Full Game shows "Can't save during game." Otherwise asks to confirm, runs the
; sim at speed 1 until it parks (wSimTaskState 1 -> 2), and refuses ("can't save now") once wEndFlags
; is set. Else plays music $10, shows "Saving..." with the save actors and writes the yard
; (Far_SaveWriteYard). A result of $FF means "Save data is too big. Summarize?"; after the Yes/No
; menu it writes the summarized save (Far_SaveWriteYard2), "Sorry, can't save." if that fails too.
; A good write is followed by SaveRecordToSram.
; Preserves wTaskSliceReload/Counter and wTaskCount (pushed); restores the music.
GameMenu_Save:  lda     a:ABS16(wGameMode)
        cmp     #$02
        beq     @fullGame
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        ldx     #$0A0A
        ldy     #$88A9
        lda     #$0C
        jsr     OpenTextBox
        jsr     WaitTenSecondsOrButton
        rts

; ----------------------------------------------------------------------------
@fullGame:  ldx     #$1005
        ldy     #$8836
        lda     #$05
        jsr     RunMenu
        bcs     @chosen
        rts

; ----------------------------------------------------------------------------
@chosen:  lda     z:UIDP(wMenuCursor)
        beq     @confirmed
        rts

; ----------------------------------------------------------------------------
@confirmed:  lda     a:ABS16(wTaskSliceReload)
        pha
        lda     a:ABS16(wTaskSliceCounter)
        pha
        ldy     a:ABS16(wTaskCount)
        phy
        lda     #$01
        sta     a:ABS16(wSimSpeed)
        sta     a:ABS16(wSimSpeedCounter)
        ldy     #$0006
        sty     a:ABS16(wTaskCount)
        lda     a:ABS16(wSimSpeed)
        sta     a:ABS16(wSimSpeedCounter)
        inc     a:ABS16(wTaskActive+4)
        lda     #$01
        sta     a:ABS16(wSimTaskState)
@waitSimIdle:  jsr     WaitFrame
        stz     a:ABS16(wYellowStatusEvent)
        lda     a:ABS16(wSimTaskState)
        cmp     #$02
        bne     @waitSimIdle
        stz     a:ABS16(wTaskActive+4)
        lda     a:ABS16(wEndFlags)
        beq     @notEnded
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        ldx     #$0A0A
        ldy     #$88C1
        lda     #$0C
        jsr     OpenTextBox
        jsr     WaitTenSecondsOrButton
        jmp     GameMenu_Save_Restore

; ----------------------------------------------------------------------------
@notEnded:  lda     a:ABS16(wMusicCommand)
        pha
        lda     #$10
        jsl     f:PlayMusic
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        ldx     #$0A08
        ldy     #$8843
        lda     #$10
        jsr     OpenTextBox
        lda     a:ABS16(wMenuHighlightPalette)
        sta     z:UIDP(wTextAttr)
        ldx     #$0D09
        ldy     #$885A
        jsr     QueueText01
        lda     #ACTOR_KIND_SAVE_ANIM
        jsl     SpawnActor
        lda     #ACTOR_KIND_SAVE_PROGRESS_BAR
        jsl     SpawnActor
        phb
        lda     #$7F
        pha
        plb
        phd
        pea     $0200
        pld
        rep     #$20
        .a16
        jsl     Far_SaveWriteYard
        sep     #$20
        .a8
        pld
        plb
        pha
        lda     #$30
        jsl     f:PlaySfx3
        lda     #$01
        sta     a:ABS16(wSimTaskState)
        jsr     WaitFrame
        pla
        cmp     #$FF
        bne     @quietSave2
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        ldx     #$0A08
        ldy     #$8868
        lda     #$10
        jsr     OpenTextBox
; the answer is never read: Yes and No both summarize (see bugs_and_glitches.md)
@confirmLoop:  ldx     #$1014
        ldy     #$8889
        lda     #$06
        jsr     RunMenu
        bcc     @confirmLoop
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        ldx     #$0A08
        ldy     #$8843
        lda     #$10
        jsr     OpenTextBox
        lda     #ACTOR_KIND_SAVE_PROGRESS_BAR
        jsl     SpawnActor
        phb
        lda     #$7F
        pha
        plb
        phd
        pea     $0200
        pld
        rep     #$20
        .a16
        jsl     Far_SaveWriteYard2
        sep     #$20
        .a8
        pld
        plb
        pha
        lda     #$30
        jsl     f:PlaySfx3
        pla
        cmp     #$FF
        bne     @quietSave
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        ldx     #$0A08
        ldy     #$8896
        lda     #$10
        jsr     OpenTextBox
        jsr     WaitTenSecondsOrButton
        bra     @saved
@quietSave:  jsr     SaveRecordToSram
@saved:  bra     GameMenu_Save_RestoreMusic
@quietSave2:  jsr     SaveRecordToSram
; Tail entry: clear wSimTaskState and restore the pushed music.
GameMenu_Save_RestoreMusic:  stz     a:ABS16(wSimTaskState)
        pla
        jsl     f:PlayMusic
; Tail entry: restore the pushed wTaskCount and task-slice counters.
GameMenu_Save_Restore:  jsr     WaitFrame
        ply
        sty     a:ABS16(wTaskCount)
        pla
        sta     a:ABS16(wTaskSliceCounter)
        pla
        sta     a:ABS16(wTaskSliceReload)
        rts

; ----------------------------------------------------------------------------
; Main Menu: on Yes, wMainMode=$16 (GM_MainMenu); zero the APU ports and wait until the SPC echoes 0.
GameMenu_Quit:  ldx     #$0C05
        ldy     #$88D7
        lda     #$0E
        jsr     RunMenu
        bcs     @chosen
        rts

; ----------------------------------------------------------------------------
@chosen:  lda     z:UIDP(wMenuCursor)
        beq     @confirmed
        rts

; ----------------------------------------------------------------------------
@confirmed:  lda     #$16
        sta     z:UIDP(wMainMode)
        stz     APUIO0
        stz     APUIO1
        stz     APUIO2
        stz     APUIO3
@waitApu:  lda     APUIO0
        ora     APUIO1
        ora     APUIO2
        ora     APUIO3
        bne     @waitApu
        rts

; ----------------------------------------------------------------------------
; Records menu (House / History / Status) through EditMenuHandlers. Outside the Full Game
; (wGameMode != 1... (?) the scenario menu) House is left out and the choice is shifted by one.
MenuBar_Records:  lda     a:ABS16(wGameMode)
        cmp     #$01
        beq     @scenarioMenu
        ldx     #$0D05
        ldy     #$88F8
        lda     #$0A
        jsr     RunMenu
        bcs     @chosen
        rts

; ----------------------------------------------------------------------------
@chosen:  lda     z:UIDP(wMenuCursor)
        bra     @dispatch
@scenarioMenu:  ldx     #$0D05
        ldy     #$8917
        lda     #$0A
        jsr     RunMenu
        bcs     @scenarioChosen
        rts

; ----------------------------------------------------------------------------
@scenarioChosen:  lda     z:UIDP(wMenuCursor)
        inc     a
@dispatch:  xba
        lda     #$00
        xba
        asl     a
        tax
        jmp     (EditMenuHandlers,x)
; Jump table: House ($28), History ($2A, GM_Evaluation), Status ($2C)
EditMenuHandlers:  .addr   EditMenu_House
        .addr   EditMenu_History
        .addr   EditMenu_Status
; ----------------------------------------------------------------------------
; wMainMode = $28 (GM_House_Init)
EditMenu_House:  lda     #$28
        sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; wMainMode = $2A (GM_Evaluation_Init: the history graphs)
EditMenu_History:  lda     #$2A
        sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; wMainMode = $2C (GM_Status_Init)
EditMenu_Status:  lda     #$2C
        sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; Options menu: Sound / mouse speed / Speed through OptionsMenuHandlers.
MenuBar_Options:  ldx     #$0E05
        ldy     #$892C
        lda     #$05
        jsr     RunMenu
        bcs     @chosen
        rts

; ----------------------------------------------------------------------------
@chosen:  lda     #$00
        xba
        lda     z:UIDP(wMenuCursor)
        asl     a
        tax
        jmp     (OptionsMenuHandlers,x)
; Jump table: Sound, mouse speed, Speed
OptionsMenuHandlers:  .addr   OptionsMenu_Sound
        .addr   OptionsMenu_MouseSpeed
        .addr   OptionsMenu_Speed
; ----------------------------------------------------------------------------
; Sound submenu: Music or SFX, then On/Off. Music off zeroes APUIO0, on replays wMusicCommand.
; SFX sets all three wSfxEnabled channels. Cancel in the On/Off menu goes back to the first menu.
OptionsMenu_Sound:  ldx     #$0E05
        ldy     #$8945
        lda     #$05
        jsr     RunMenu
        bcs     @chosen
        rts

; ----------------------------------------------------------------------------
@chosen:  lda     z:UIDP(wMenuCursor)
        bne     @sfxChosen
        ldx     #$0E05
        ldy     #$8954
        lda     #$05
        jsr     RunMenu
        bcc     OptionsMenu_Sound
        lda     z:UIDP(wMenuCursor)
        sta     a:ABS16(wMusicEnabled)
        bne     @musicOn
        stz     APUIO0
        bra     @done
@musicOn:  lda     a:ABS16(wMusicCommand)
        jsl     f:PlayMusic
@done:  rts

; ----------------------------------------------------------------------------
@sfxChosen:  ldx     #$0E05
        ldy     #$8954
        lda     #$05
        jsr     RunMenu
        bcc     OptionsMenu_Sound
        lda     z:UIDP(wMenuCursor)
        sta     a:ABS16(wSfxEnabled+2)
        sta     a:ABS16(wSfxEnabled+1)
        sta     a:ABS16(wSfxEnabled)
        rts

; ----------------------------------------------------------------------------
; Mouse speed submenu: wMouseSpeedSetting = choice.
OptionsMenu_MouseSpeed:  ldx     #$0E05
        ldy     #$8961
        lda     #$06
        jsr     RunMenu
        bcs     @chosen
        rts

; ----------------------------------------------------------------------------
@chosen:  lda     z:UIDP(wMenuCursor)
        sta     a:ABS16(wMouseSpeedSetting)
        rts

; ----------------------------------------------------------------------------
; Speed submenu: shows the current speed (Fast/Medium/Slow/Paused) then sets it. Choices 1-3 set
; wSimSpeed(+Counter) and wTaskCount=6; choice 4 pauses (StopTicker, wTaskCount=4).
OptionsMenu_Speed:  jsr     WaitFrame
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        lda     #$00
        xba
        lda     a:ABS16(wTaskCount)
        cmp     #$04
        bne     @notPaused
        lda     #$03
        bra     @showSpeed
@notPaused:  lda     a:ABS16(wSimSpeed)
        dec     a
@showSpeed:  asl     a
        tax
        rep     #$20
        .a16
        lda     TextGameMenu_Fast3_Pointers,x
        tay
        sep     #$20
        .a8
        ldx     #$0B05
        lda     #$07
        jsr     OpenTextBox
        ldx     #$0E05
        ldy     #$897D
        lda     #$07
        jsr     RunMenu
        bcs     @chosen
        rts

; ----------------------------------------------------------------------------
@chosen:  lda     z:UIDP(wMenuCursor)
        inc     a
        cmp     #$04
        bne     @setSpeed
        jsr     StopTicker
        ldy     #$0004
        sty     a:ABS16(wTaskCount)
        bra     @done
@setSpeed:  sta     a:ABS16(wSimSpeed)
        sta     a:ABS16(wSimSpeedCounter)
        ldy     #$0006
        sty     a:ABS16(wTaskCount)
@done:  rts

; ----------------------------------------------------------------------------
; Toggle pause: wTaskCount 6 -> 4 (and StopTicker) or 4 -> 6. Beeps (SFX $30), clears wPauseRequest.
TogglePause:  lda     a:ABS16(wTaskCount)
        cmp     #$04
        beq     @paused
        ldy     #$0004
        sty     a:ABS16(wTaskCount)
        jsr     StopTicker
        bra     @beep
@paused:  ldy     #$0006
        sty     a:ABS16(wTaskCount)
@beep:  lda     #$30
        jsl     f:PlaySfx3
        stz     a:ABS16(wPauseRequest)
        rts

; ----------------------------------------------------------------------------
; wNmiVramJob = $0D in the overview loop ($1C), else $0C; then wait a frame.
RestoreViewVramJob:  lda     z:UIDP(wMainMode)
        cmp     #$1C
        bne     @otherView
        lda     #$0D
        bra     @setJob
@otherView:  lda     #$0C
@setJob:  sta     z:UIDP(wNmiVramJob)
        jsr     WaitFrame
        rts

; ----------------------------------------------------------------------------
; Close-up: a cursor at a screen edge (8 px from the edge) is pushed back and the view scrolls one cell.
; With the pad, L or R + dpad scrolls directly (DpadScrollDX/DY). Clamps, then wSpriteScroll from tiles.
; Changes: wCursorX/Y, wSurfaceScrollX/Y, wSpriteScrollX/Y.
CloseUp_ScrollCursor:  lda     #$08
        cmp     z:UIDP(wCursorY)
        bcc     @notTop
        inc     a
        sta     z:UIDP(wCursorY)
        dec     z:UIDP(wSurfaceScrollY)
        jsr     ClampSurfaceTileScroll
@notTop:  lda     #$A8
        cmp     z:UIDP(wCursorY)
        bcs     @notBottom
        dec     a
        sta     z:UIDP(wCursorY)
        inc     z:UIDP(wSurfaceScrollY)
        jsr     ClampSurfaceTileScroll
@notBottom:  lda     #$08
        cmp     z:UIDP(wCursorX)
        bcc     @notLeft
        inc     a
        sta     z:UIDP(wCursorX)
        dec     z:UIDP(wSurfaceScrollX)
        jsr     ClampSurfaceTileScroll
@notLeft:  lda     #$E8
        cmp     z:UIDP(wCursorX)
        bcs     @notRight
        dec     a
        sta     z:UIDP(wCursorX)
        inc     z:UIDP(wSurfaceScrollX)
        jsr     ClampSurfaceTileScroll
@notRight:  lda     a:ABS16(wMouseConnected)
        bne     @applyScroll
        lda     JOY1L
        and     #$30
        beq     @applyScroll
        lda     JOY1H
        and     #$0F
        beq     @applyScroll
        xba
        lda     #$00
        xba
        tay
        lda     DpadScrollDX,y
        clc
        adc     z:UIDP(wSurfaceScrollX)
        sta     z:UIDP(wSurfaceScrollX)
        lda     DpadScrollDY,y
        clc
        adc     z:UIDP(wSurfaceScrollY)
        sta     z:UIDP(wSurfaceScrollY)
        jsr     ClampSurfaceTileScroll
@applyScroll:  jsr     SetScrollFromSurfaceTiles
        rts

; ----------------------------------------------------------------------------
; JOY1H low nibble (R L D U... bit0 right, bit1 left) -> X scroll delta
DpadScrollDX:
        .byte   $00
        .byte   $01
        .byte   $FF
        .byte   $00
        .byte   $00
        .byte   $01
        .byte   $FF
        .byte   $00
        .byte   $00
        .byte   $01
        .byte   $FF
        .byte   $00
        .byte   $00
        .byte   $01
        .byte   $FF
        .byte   $00
; Dpad nibble -> Y scroll delta
DpadScrollDY:
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $01
        .byte   $01
        .byte   $01
        .byte   $01
        .byte   $FF
        .byte   $FF
        .byte   $FF
        .byte   $FF
        .byte   $00
        .byte   $00
        .byte   $00
        .byte   $00
; As CloseUp_ScrollCursor for the black nest scroll; clamps once at the end.
BlackNest_ScrollCursor:  lda     #$08
        cmp     z:UIDP(wCursorY)
        bcc     @notTop
        inc     a
        sta     z:UIDP(wCursorY)
        dec     z:UIDP(wBlackNestScrollY)
@notTop:  lda     #$A8
        cmp     z:UIDP(wCursorY)
        bcs     @notBottom
        dec     a
        sta     z:UIDP(wCursorY)
        inc     z:UIDP(wBlackNestScrollY)
@notBottom:  lda     #$08
        cmp     z:UIDP(wCursorX)
        bcc     @notLeft
        inc     a
        sta     z:UIDP(wCursorX)
        dec     z:UIDP(wBlackNestScrollX)
@notLeft:  lda     #$E8
        cmp     z:UIDP(wCursorX)
        bcs     @notRight
        dec     a
        sta     z:UIDP(wCursorX)
        inc     z:UIDP(wBlackNestScrollX)
@notRight:  lda     a:ABS16(wMouseConnected)
        bne     @applyScroll
        lda     JOY1L
        and     #$30
        beq     @applyScroll
        lda     JOY1H
        and     #$0F
        beq     @applyScroll
        xba
        lda     #$00
        xba
        tay
        lda     DpadScrollDX,y
        clc
        adc     z:UIDP(wBlackNestScrollX)
        sta     z:UIDP(wBlackNestScrollX)
        lda     DpadScrollDY,y
        clc
        adc     z:UIDP(wBlackNestScrollY)
        sta     z:UIDP(wBlackNestScrollY)
@applyScroll:  jsr     ClampBlackNestTileScroll
        jsr     SetScrollFromBlackNestTiles
        rts

; ----------------------------------------------------------------------------
; As CloseUp_ScrollCursor for the red nest scroll; clamps once at the end.
RedNest_ScrollCursor:  lda     #$08
        cmp     z:UIDP(wCursorY)
        bcc     @notTop
        inc     a
        sta     z:UIDP(wCursorY)
        dec     z:UIDP(wRedNestScrollY)
@notTop:  lda     #$A8
        cmp     z:UIDP(wCursorY)
        bcs     @notBottom
        dec     a
        sta     z:UIDP(wCursorY)
        inc     z:UIDP(wRedNestScrollY)
@notBottom:  lda     #$08
        cmp     z:UIDP(wCursorX)
        bcc     @notLeft
        inc     a
        sta     z:UIDP(wCursorX)
        dec     z:UIDP(wRedNestScrollX)
@notLeft:  lda     #$E8
        cmp     z:UIDP(wCursorX)
        bcs     @notRight
        dec     a
        sta     z:UIDP(wCursorX)
        inc     z:UIDP(wRedNestScrollX)
@notRight:  lda     a:ABS16(wMouseConnected)
        bne     @applyScroll
        lda     JOY1L
        and     #$30
        beq     @applyScroll
        lda     JOY1H
        and     #$0F
        beq     @applyScroll
        xba
        lda     #$00
        xba
        tay
        lda     DpadScrollDX,y
        clc
        adc     z:UIDP(wRedNestScrollX)
        sta     z:UIDP(wRedNestScrollX)
        lda     DpadScrollDY,y
        clc
        adc     z:UIDP(wRedNestScrollY)
        sta     z:UIDP(wRedNestScrollY)
@applyScroll:  jsr     ClampRedNestTileScroll
        jsr     SetScrollFromRedNestTiles
        rts

; ----------------------------------------------------------------------------
; If wFollowYellowPending and the yellow ant is alive: centre on it and switch to the close-up of
; its layer (YellowLayerViewHandlers). Clears wFollowYellowPending.
FollowYellowLayer:  lda     a:ABS16(wFollowYellowPending)
        bne     @pending
        rts

; ----------------------------------------------------------------------------
@pending:  stz     a:ABS16(wFollowYellowPending)
        lda     a:ABS16(wYellowLives)
        bne     @alive
        rts

; ----------------------------------------------------------------------------
@alive:  jsr     CenterOnYellow
        lda     #$00
        xba
        lda     a:ABS16(wYellowLayer)
        asl     a
        tax
        jmp     (YellowLayerViewHandlers,x)
; Jump table by wYellowLayer: none, surface, black nest, red nest
YellowLayerViewHandlers:  .addr   FollowYellow_None
        .addr   FollowYellow_Surface
        .addr   FollowYellow_BlackNest
        .addr   FollowYellow_RedNest
; ----------------------------------------------------------------------------
; Go to the surface close-up (mode $1D) unless already there.
FollowYellow_Surface:  lda     z:UIDP(wMainMode)
        cmp     #$1E
        bne     @switchView
        rts

; ----------------------------------------------------------------------------
@switchView:  lda     #$1D
        sta     z:UIDP(wMainMode)
        lda     #$00
        sta     a:ABS16(wOverviewKind)
        lda     #$01
        sta     a:ABS16(wInCloseUp)
; No-op (layer 0)
FollowYellow_None:  rts

; ----------------------------------------------------------------------------
; Go to the black nest close-up (mode $1F) unless already there.
FollowYellow_BlackNest:  lda     z:UIDP(wMainMode)
        cmp     #$20
        bne     @switchView
        rts

; ----------------------------------------------------------------------------
@switchView:  lda     #$1F
        sta     z:UIDP(wMainMode)
        lda     #$01
        sta     a:ABS16(wOverviewKind)
        lda     #$01
        sta     a:ABS16(wInCloseUp)
        rts

; ----------------------------------------------------------------------------
; Go to the red nest close-up (mode $21) unless already there.
FollowYellow_RedNest:  lda     z:UIDP(wMainMode)
        cmp     #$22
        bne     @switchView
        rts

; ----------------------------------------------------------------------------
@switchView:  lda     #$21
        sta     z:UIDP(wMainMode)
        lda     #$02
        sta     a:ABS16(wOverviewKind)
        lda     #$01
        sta     a:ABS16(wInCloseUp)
        rts

; ----------------------------------------------------------------------------
; Centre the view of the yellow ant's layer on it (each helper returns at once on other layers).
CenterOnYellow:  jsr     CenterOnYellow_Surface
        jsr     CenterOnYellow_BlackNest
        jsr     CenterOnYellow_RedNest
        rts

; ----------------------------------------------------------------------------
; Yellow on the surface: scroll = its cell - (8,6), clamped; then PlaceCursorOnYellow.
CenterOnYellow_Surface:  lda     a:ABS16(wYellowLayer)
        cmp     #$01
        beq     @onLayer
        rts

; ----------------------------------------------------------------------------
@onLayer:  lda     a:ABS16(wYellowX)
        sec
        sbc     #$08
        sta     z:UIDP(wSurfaceScrollX)
        lda     a:ABS16(wYellowY)
        sec
        sbc     #$06
        sta     z:UIDP(wSurfaceScrollY)
        jsr     ClampSurfaceTileScroll
        lda     z:UIDP(wSurfaceScrollY)
        xba
        lda     z:UIDP(wSurfaceScrollX)
        jsr     PlaceCursorOnYellow
        rts

; ----------------------------------------------------------------------------
; Yellow in the black nest: scroll = its cell - (8,6), clamped; then PlaceCursorOnYellow.
CenterOnYellow_BlackNest:  lda     a:ABS16(wYellowLayer)
        cmp     #$02
        beq     @onLayer
        rts

; ----------------------------------------------------------------------------
@onLayer:  lda     a:ABS16(wYellowX)
        sec
        sbc     #$08
        sta     z:UIDP(wBlackNestScrollX)
        lda     a:ABS16(wYellowY)
        sec
        sbc     #$06
        sta     z:UIDP(wBlackNestScrollY)
        jsr     ClampBlackNestTileScroll
        lda     z:UIDP(wBlackNestScrollY)
        xba
        lda     z:UIDP(wBlackNestScrollX)
        jsr     PlaceCursorOnYellow
        rts

; ----------------------------------------------------------------------------
; Yellow in the red nest: scroll = its cell - (8,6), clamped; then PlaceCursorOnYellow.
CenterOnYellow_RedNest:  lda     a:ABS16(wYellowLayer)
        cmp     #$03
        beq     @onLayer
        rts

; ----------------------------------------------------------------------------
@onLayer:  lda     a:ABS16(wYellowX)
        sec
        sbc     #$08
        sta     z:UIDP(wRedNestScrollX)
        lda     a:ABS16(wYellowY)
        sec
        sbc     #$06
        sta     z:UIDP(wRedNestScrollY)
        jsr     ClampRedNestTileScroll
        lda     z:UIDP(wRedNestScrollY)
        xba
        lda     z:UIDP(wRedNestScrollX)
        jsr     PlaceCursorOnYellow
        rts

; ----------------------------------------------------------------------------
; In: A = scroll X, B = scroll Y. In a close-up of the yellow ant's layer, put the cursor on it:
; cursor = (cell - scroll)*16 + 8. Uses wScratch65.
PlaceCursorOnYellow:  sta     z:UIDP(wScratch65)
        lda     a:ABS16(wInCloseUp)
        bne     @closeUp
        rts

; ----------------------------------------------------------------------------
@closeUp:  lda     a:ABS16(wYellowLayer)
        dec     a
        cmp     a:ABS16(wOverviewKind)
        beq     @sameLayer
        rts

; ----------------------------------------------------------------------------
@sameLayer:  lda     a:ABS16(wYellowX)
        sec
        sbc     z:UIDP(wScratch65)
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$08
        sta     z:UIDP(wCursorX)
        xba
        sta     z:UIDP(wScratch65)
        lda     a:ABS16(wYellowY)
        sec
        sbc     z:UIDP(wScratch65)
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$08
        sta     z:UIDP(wCursorY)
        rts

; ----------------------------------------------------------------------------
; Overview click (pad A or left mouse): set the scroll of the layer under the cursor. The map starts
; at y=$20 and has 2 px per cell; in the nest overview the left half is the black nest, the right half
; the red one (also sets wOverviewKind 1/2).
MapView_ClickJump:  lda     a:ABS16(wMouseConnected)
        bne     @mouse
        lda     JOY1L
        and     #$80
        bne     @clicked
        rts

; ----------------------------------------------------------------------------
        ; unreachable
        bra     @clicked
@mouse:  lda     a:ABS16(wMouseButtonsHeld)
        cmp     #$01
        beq     @clicked
        rts

; ----------------------------------------------------------------------------
@clicked:  lda     a:ABS16(wOverviewKind)
        bne     @nestOverview
        lda     z:UIDP(wCursorY)
        sec
        sbc     #$20
        bpl     @surfaceInMap
        rts

; ----------------------------------------------------------------------------
@surfaceInMap:  lsr     a
        sta     z:UIDP(wSurfaceScrollY)
        lda     z:UIDP(wCursorX)
        lsr     a
        sta     z:UIDP(wSurfaceScrollX)
        jsr     ClampSurfaceTileScroll
        rts

; ----------------------------------------------------------------------------
@nestOverview:  lda     z:UIDP(wCursorX)
        bmi     @redHalf
        lda     z:UIDP(wCursorY)
        sec
        sbc     #$20
        bpl     @blackInMap
        rts

; ----------------------------------------------------------------------------
@blackInMap:  lsr     a
        sta     z:UIDP(wBlackNestScrollY)
        lda     z:UIDP(wCursorX)
        lsr     a
        sta     z:UIDP(wBlackNestScrollX)
        jsr     ClampBlackNestTileScroll
        lda     #$01
        sta     a:ABS16(wOverviewKind)
        rts

; ----------------------------------------------------------------------------
@redHalf:  lda     z:UIDP(wCursorY)
        sec
        sbc     #$20
        bpl     @redInMap
        rts

; ----------------------------------------------------------------------------
@redInMap:  lsr     a
        sta     z:UIDP(wRedNestScrollY)
        lda     z:UIDP(wCursorX)
        sec
        sbc     #$80
        lsr     a
        sta     z:UIDP(wRedNestScrollX)
        jsr     ClampRedNestTileScroll
        lda     #$02
        sta     a:ABS16(wOverviewKind)
        rts

; ----------------------------------------------------------------------------
; wMainMode = $1B (overview) or $1D + 2*wOverviewKind (that layer's close-up init), by wInCloseUp.
MapView_SetExitMode:  lda     a:ABS16(wInCloseUp)
        bne     @closeUp
        lda     #$1B
        bra     @setMode
@closeUp:  lda     a:ABS16(wOverviewKind)
        asl     a
        clc
        adc     #$1D
@setMode:  sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; Before a menu: no NMI VRAM job, sim task stopped.
PauseForMenu:  stz     z:UIDP(wNmiVramJob)
        stz     a:ABS16(wTaskActive+4)
        rts

; ----------------------------------------------------------------------------
; After a menu: restore the VRAM job, wait for all buttons up, restart the sim task.
ResumeAfterMenu:  jsr     WaitFrame
        jsr     RestoreViewVramJob
        jsr     WaitButtonsReleased
        lda     a:ABS16(wSimSpeed)
        sta     a:ABS16(wSimSpeedCounter)
        inc     a:ABS16(wTaskActive+4)
        jsr     WaitFrame
        rts
