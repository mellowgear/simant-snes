; House screen (modes $28-$29).
; mode $28: House screen (house roof); FullGameHandler enters it (message $2A) when END flag $10 is set
; while wBlackArea >= 2
GM_House_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        stz     a:ABS16(wPanelOpen)
        jsr     ResetPpuState
        lda     #$02
        sta     z:UIDP(wTickerSpeed)
        jsr     SetCursorLimitsFullScreen
        lda     #$02
        sta     z:UIDP(wDpadCursorSpeed)
        lda     #$01
        sta     BGMODE
        lda     #$00
        sta     z:UIDP(wBitmapMode)
        jsr     SetBgMapAddrs
        lda     #$60
        sta     BG12NBA
        lda     #$02
        sta     BG34NBA
        lda     #$02
        sta     OBSEL
        jsr     SetObjSizeTable
        lda     #$39
        sta     a:ABS16(wMenuHighlightPalette)
        lda     #$3D
        sta     z:UIDP(wTextAttr)
        sta     a:ABS16(wMenuPalette)
        lda     #$70
        sta     z:UIDP(wTextMapHigh)
        lda     #ACTOR_KIND_CURSOR
        jsl     SpawnActor
        stz     a:ABS16(wCursorDragX)
        lda     #$98
        sta     a:ABS16(wCursorHotspotY)
        lda     #ACTOR_KIND_MENU_HOTSPOTS
        jsl     SpawnActor
        rep     #$20
        .a16
        lda     #.loword(HouseHotspots)
        sta     a:ACTOR_XFRAC,x
        sep     #$20
        .a8
        lda     #^HouseHotspots
        sta     a:ACTOR_DIR,x
        lda     #ACTOR_KIND_HOUSE_BIRD
        jsl     SpawnActor
        lda     #ACTOR_KIND_HUMAN_SCENE
        jsl     SpawnActor
        lda     #ACTOR_KIND_MOWER_SCENE
        jsl     SpawnActor
        lda     #ACTOR_KIND_HOUSE_CAT
        jsl     SpawnActor
        lda     #ACTOR_KIND_HOUSE_NEST_MARKER
        jsl     SpawnActor
        lda     #ACTOR_KIND_HOUSE_SECTION_CURSOR
        jsl     SpawnActor
        ldx     #$0018
        ldy     #$0018
        lda     #ACTOR_KIND_HOUSE_ICON
        jsl     SpawnActor
        lda     #$02
        sta     a:ACTOR_FRAME,x
        ldx     #$0028
        ldy     #$0018
        lda     #ACTOR_KIND_HOUSE_ICON
        jsl     SpawnActor
        lda     #$06
        sta     a:ACTOR_FRAME,x
        ldx     #$0038
        ldy     #$0018
        lda     #ACTOR_KIND_HOUSE_ICON
        jsl     SpawnActor
        lda     #$20
        sta     a:ACTOR_FRAME,x
        lda     #ACTOR_KIND_HOUSE_RAIN_SPAWNER
        jsl     SpawnActor
        lda     #$FF
        sta     z:UIDP(wMenuSelection)
        lda     #^EvaluationHouseRoofGfx
        ldy     #.loword(EvaluationHouseRoofGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^FontGfx
        ldy     #.loword(FontGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$1000
        jsr     DmaToVram
        stz     a:ABS16(wHouseViewMode)
        jsr     LoadHouseBgMap
        lda     #^SpritesHumansDogsGfx
        ldy     #.loword(SpritesHumansDogsGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^SpritesHumansWalkingGfx
        ldy     #.loword(SpritesHumansWalkingGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$5000
        jsr     DmaToVram
        lda     #^EvaluationHouseGfx
        ldy     #.loword(EvaluationHouseGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$6000
        jsr     DmaToVram
        lda     #^House2Tilemap
        ldy     #.loword(House2Tilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7400
        jsr     DmaToVram
        jsr     DrawHouseYardMap
        ldx     #$3800
        ldy     #$2000
        jsr     DmaToVram
        ldx     #$7800
        lda     #$1C
        xba
        lda     #$00
        jsr     FillTilemapIncrementing
        lda     #^HousePalette
        ldy     #.loword(HousePalette)
        jsr     DmaPalette512
        lda     #$18
        jsl     f:PlayMusic
        stz     a:ABS16(wHouseState52)
        lda     #$07
        sta     a:ABS16(wHouseGraphView)
        lda     #$08
        sta     z:UIDP(wTickerCol)
        lda     #$1A
        sta     z:UIDP(wTickerRow)
        jsr     EnableNmi
        jsr     FadeInMosaic
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $29: House screen loop
GM_House:  lda     a:ABS16(wSimSpeed)
        sta     a:ABS16(wSimSpeedCounter)
        inc     a:ABS16(wTaskActive+4)
@Loop:  jsr     WaitFrame
        lda     a:ABS16(wPauseRequest)
        beq     @noPauseRequest
        jsr     TogglePause
@noPauseRequest:  stz     a:ABS16(wYellowStatusEvent)
        jsr     House_UpdatePopup
        bcs     GM_House
        jsr     House_CheckRedrawRequest
        bcs     GM_House
        jsr     MessageQueue_Pop
        bcc     @noMessage
        lda     #$1E
        sta     z:UIDP(wNmiVramJob)
        jsr     WaitFrame
        stz     a:ABS16(wHouseState52)
        jsr     WaitButtonsReleased
        bra     GM_House
@noMessage:  jsr     FollowYellowLayer
        lda     z:UIDP(wMainMode)
        cmp     #$29
        beq     @stillHouseMode
        jmp     House_StopAndFadeOut

; ----------------------------------------------------------------------------
@stillHouseMode:  jsr     CheckGameOver
        bcc     @notGameOver
        jmp     House_StopAndFadeOut

; ----------------------------------------------------------------------------
@notGameOver:  lda     a:ABS16(wMouseConnected)
        bne     @noCursorReset
        lda     JOY1H
        bit     #$40
        beq     @noCursorReset
        lda     #$18
        sta     z:UIDP(wCursorX)
        lda     #$18
        sta     z:UIDP(wCursorY)
@noCursorReset:  lda     z:UIDP(wMenuSelection)
        bmi     @noMenuSelection
        stz     a:ABS16(wTaskActive+4)
        xba
        lda     #$00
        xba
        asl     a
        tax
        jmp     (HouseMenuJumpTable,x)
@noMenuSelection:  jsr     House_CheckCellClick
        bcc     @noCellClick
        lda     f:wBlackStrengthGrid,x
        bne     @cellHasBlackAnts
        lda     #$38
        jsr     ShowMessage
        lda     #$1E
        sta     z:UIDP(wNmiVramJob)
        jsr     WaitFrame
        stz     a:ABS16(wHouseState52)
        jsr     WaitButtonsReleased
        jmp     GM_House

; ----------------------------------------------------------------------------
        bra     @noCellClick
@cellHasBlackAnts:  lda     #$2E
        jsl     f:PlaySfx3
        lda     a:ABS16(wHouseBusy)
        bne     @noSimTaskWait
        ldy     a:ABS16(wTaskCount)
        cpy     #$0004
        beq     @noSimTaskWait
        lda     #$01
        sta     a:ABS16(wSimTaskState)
@waitSimTask:  jsr     WaitFrame
        stz     a:ABS16(wYellowStatusEvent)
        lda     a:ABS16(wSimTaskState)
        cmp     #$02
        bne     @waitSimTask
@noSimTaskWait:  jsr     House_ClearDeadColonyStrength
        lda     z:UIDP(wCellX)
        sta     f:wCurSectionX
        lda     z:UIDP(wCellY)
        sta     f:wCurSectionY
        lda     #$1E
        jsr     WaitFrames
        lda     #$19
        sta     z:UIDP(wMainMode)
        ldy     #$0000
        sty     a:ABS16(wHouseBusy)
        bra     House_StopAndFadeOut
@noCellClick:  lda     a:ABS16(wMouseConnected)
        bne     @mouseCancelCheck
        lda     JOY1H
        and     #$80
        bne     @padCancel
        jmp     @Loop

; ----------------------------------------------------------------------------
@padCancel:  bra     House_CancelOrExit
@mouseCancelCheck:  lda     a:ABS16(wMouseButtonsHeld)
        and     #$02
        bne     House_CancelOrExit
        jmp     @Loop

; ----------------------------------------------------------------------------
; B/right-click: refuse if busy ($54) else run LA3BD and exit house
House_CancelOrExit:  lda     a:ABS16(wHouseBusy)
        beq     @notBusy
        lda     #$20
        jsr     ShowMessage
        jmp     GM_House

; ----------------------------------------------------------------------------
        lda     #$FF
        sta     z:UIDP(wMenuSelection)
@notBusy:  jsr     MapView_SetExitMode
; end house screen with mosaic fade out, set $4F
House_StopAndFadeOut:  stz     a:ABS16(wTaskActive+4)
        jsr     StopMusicAndFadeOutMosaic
        lda     #$01
        sta     a:ABS16(wPanelOpen)
        rts

; ----------------------------------------------------------------------------
; menu selection handlers for house screen
HouseMenuJumpTable:  .addr   House_ToggleMapView
        .addr   House_CycleGraphView
        .addr   House_CancelOrExit
; ----------------------------------------------------------------------------
; menu 0: toggle map views ($4C) and reload BG map
House_ToggleMapView:  lda     a:ABS16(wHouseViewMode)
        cmp     #$02
        bne     @toggleYardView
        jsr     DisableNmi
        jsr     DrawHouseYardMap
        lda     #$16
        sta     z:UIDP(wNmiVramJob)
        stz     a:ABS16(wHouseViewMode)
        jsr     EnableNmi
        jsr     WaitNmiVramJobDone
        bra     @reloadBgMap
@toggleYardView:  lda     #$01
        sec
        sbc     a:ABS16(wHouseViewMode)
        sta     a:ABS16(wHouseViewMode)
@reloadBgMap:  jsr     LoadHouseBgMap
        lda     #$FF
        sta     z:UIDP(wMenuSelection)
        jmp     GM_House

; ----------------------------------------------------------------------------
; menu 1: switch to / cycle the strength graph view ($4D)
House_CycleGraphView:  lda     a:ABS16(wHouseViewMode)
        cmp     #$02
        bne     @enterGraphView
        lda     a:ABS16(wHouseGraphView)
        dec     a
        and     #$07
        sta     a:ABS16(wHouseGraphView)
        bra     @redrawGraph
@enterGraphView:  lda     #$02
        sta     a:ABS16(wHouseViewMode)
@redrawGraph:  jsr     DisableNmi
        jsr     LoadHouseBgMap
        jsr     EnableNmi
        jsr     WaitFrame
        jsr     DisableNmi
        jsr     DrawHouseStrengthGraph
        lda     #$16
        sta     z:UIDP(wNmiVramJob)
        lda     #$FF
        sta     z:UIDP(wMenuSelection)
        jsr     EnableNmi
        jmp     GM_House

; ----------------------------------------------------------------------------
; zero strength grid cell for current section if a colony has no queen
House_ClearDeadColonyStrength:  lda     #$00
        xba
        lda     f:wCurSectionY
        asl     a
        asl     a
        asl     a
        clc
        adc     f:wCurSectionX
        asl     a
        tax
        lda     f:wBlackQueens
        bne     @blackQueenAlive
        rep     #$20
        .a16
        lda     #$0000
        sta     f:wBlackStrengthGrid,x
        sep     #$20
@blackQueenAlive:  .a8
        lda     f:wRedQueenAlive
        bne     @redQueenAlive
        rep     #$20
        .a16
        lda     #$0000
        sta     f:wRedStrengthGrid,x
        sep     #$20
@redQueenAlive:  .a8
        rts

; ----------------------------------------------------------------------------
; carry set + X = grid offset if A/left-click on a new 7x7 yard cell
House_CheckCellClick:  lda     a:ABS16(wMouseConnected)
        bne     @mouseClick
        lda     z:UIDP(wJoyPressed)
        bit     #$80
        bne     @padAPressed
        clc
        rts

; ----------------------------------------------------------------------------
@padAPressed:  bra     House_PickCellAtCursor
@mouseClick:  lda     a:ABS16(wMouseButtonsPressed)
        bit     #$01
        bne     House_PickCellAtCursor
        clc
        rts

; ----------------------------------------------------------------------------
; convert cursor to yard cell $93/$94; carry set if valid and not current
House_PickCellAtCursor:  lda     z:UIDP(wCursorX)
        sta     z:UIDP(wCellX)
        lda     z:UIDP(wCursorY)
        sta     z:UIDP(wCellY)
        jsr     HouseScreenToCell
        lda     z:UIDP(wCellX)
        cmp     #$07
        bcc     @xInRange
        clc
        rts

; ----------------------------------------------------------------------------
@xInRange:  lda     z:UIDP(wCellY)
        cmp     #$07
        bcc     @yInRange
        clc
        rts

; ----------------------------------------------------------------------------
@yInRange:  lda     z:UIDP(wCellX)
        cmp     f:wCurSectionX
        bne     @newCell
        lda     z:UIDP(wCellY)
        cmp     f:wCurSectionY
        bne     @newCell
        clc
        rts

; ----------------------------------------------------------------------------
@newCell:  lda     #$00
        xba
        lda     z:UIDP(wCellY)
        asl     a
        asl     a
        asl     a
        clc
        adc     z:UIDP(wCellX)
        asl     a
        tax
        sec
        rts

; ----------------------------------------------------------------------------
; if flag 7F:EE60 set, redraw current house view; carry = redrawn
House_CheckRedrawRequest:  lda     f:wYardSectionPassFlag
        bne     @redraw
        clc
        rts

; ----------------------------------------------------------------------------
@redraw:  lda     #$00
        sta     f:wYardSectionPassFlag
        lda     a:ABS16(wHouseViewMode)
        xba
        lda     #$00
        xba
        asl     a
        tax
        jsr     (HouseRedrawJumpTable,x)
        sec
        rts

; ----------------------------------------------------------------------------
; redraw handlers per view mode $4C
HouseRedrawJumpTable:  .addr   House_RedrawMap
        .addr   House_RedrawMap
        .addr   House_RedrawGraph
; ----------------------------------------------------------------------------
; rebuild yard strength map bitmap and queue VRAM upload
House_RedrawMap:  jsr     WaitFrame
        jsr     DisableNmi
        jsr     DrawHouseYardMap
        lda     #$16
        sta     z:UIDP(wNmiVramJob)
        jsr     EnableNmi
        jsr     WaitFrame
        rts

; ----------------------------------------------------------------------------
; rebuild strength bar graph bitmap and queue VRAM upload
House_RedrawGraph:  jsr     WaitFrame
        jsr     DisableNmi
        jsr     DrawHouseStrengthGraph
        lda     #$16
        sta     z:UIDP(wNmiVramJob)
        jsr     EnableNmi
        jsr     WaitFrame
        rts

; ----------------------------------------------------------------------------
; draw the 8x8 isometric grid lines into the bitmap
DrawHouseGridLines:  lda     #$01
        jsl     SetBitmaskBytes
        lda     #$07
        sta     z:UIDP(wLoopCounter)
@Loop:  stz     z:UIDP(wCellX)
        lda     z:UIDP(wLoopCounter)
        sta     z:UIDP(wCellY)
        jsl     f:HouseCellToScreen
        jsl     BitmapPixelAddr
        lda     #$07
        sta     z:UIDP(wCellX)
        jsl     f:HouseCellToScreen
        jsl     DrawLine
        lda     #$07
        sta     z:UIDP(wCellY)
        lda     z:UIDP(wLoopCounter)
        sta     z:UIDP(wCellX)
        jsl     f:HouseCellToScreen
        jsl     BitmapPixelAddr
        stz     z:UIDP(wCellY)
        jsl     f:HouseCellToScreen
        jsl     DrawLine
        dec     z:UIDP(wLoopCounter)
        bpl     @Loop
        rts

; ----------------------------------------------------------------------------
; draw isometric floor, grid and per-cell strength bars (row $4D or all)
DrawHouseStrengthGraph:  jsl     PushDataBank7E
        jsl     ClearBitmapBuffer
        lda     #$03
        jsl     SetBitmaskBytes
        ldy     #$0054
        sty     z:UIDP(wPointX)
        ldy     #$0070
        sty     z:UIDP(wPointY)
        lda     #$52
        sta     z:UIDP(wLoopCounter)
@Loop:  ldx     z:UIDP(wPointX)
        ldy     z:UIDP(wPointY)
        lda     z:UIDP(wPointX)
        clc
        adc     #$A5
        jsl     DrawHLine_2bpp
        lda     z:UIDP(wPointX)
        bne     @noBorrowHi
        dec     z:UIDP(wPointX+1)
@noBorrowHi:  dec     z:UIDP(wPointX)
        inc     z:UIDP(wPointY)
        bne     @noCarryHi
        inc     z:UIDP(wPointY+1)
@noCarryHi:  dec     z:UIDP(wLoopCounter)
        bpl     @Loop
        jsr     DrawHouseGridLines
        lda     a:ABS16(wHouseGraphView)
        cmp     #$07
        bne     @singleRow
        stz     z:UIDP(wCellY)
@rowLoop:  lda     #$06
        sta     z:UIDP(wCellX)
@cellLoop:  jsr     DrawHouseStrengthBars
        dec     z:UIDP(wCellX)
        bpl     @cellLoop
        inc     z:UIDP(wCellY)
        lda     z:UIDP(wCellY)
        cmp     #$07
        bne     @rowLoop
        bra     @popBank
@singleRow:  sta     z:UIDP(wCellY)
        lda     #$06
        sta     z:UIDP(wCellX)
@singleRowCellLoop:  jsr     DrawHouseStrengthBars
        dec     z:UIDP(wCellX)
        bpl     @singleRowCellLoop
@popBank:  jsl     PopDataBank
        rts

; ----------------------------------------------------------------------------
; draw black and red strength bars for cell ($93,$94)
DrawHouseStrengthBars:  lda     #$00
        xba
        lda     z:UIDP(wCellY)
        asl     a
        asl     a
        asl     a
        clc
        adc     z:UIDP(wCellX)
        asl     a
        tax
        lda     f:wRedStrengthGrid,x
        lsr     a
        lsr     a
        sta     z:UIDP(wPointBackupY)
        lda     f:wBlackStrengthGrid,x
        lsr     a
        lsr     a
        sta     z:UIDP(wPointBackupX)
        jsl     f:HouseCellToScreen
        rep     #$20
        .a16
        txa
        sec
        sbc     #$0004
        sta     z:UIDP(wPointX)
        tax
        tya
        clc
        adc     #$0006
        sta     z:UIDP(wPointY)
        sec
        sbc     z:UIDP(wPointBackupX)
        tay
        sep     #$20
        .a8
        lda     #$01
        jsl     SetBitmaskBytes
        jsl     BitmapPixelAddr
        rep     #$20
        .a16
        lda     z:UIDP(wPointX)
        clc
        adc     #$0007
        tax
        sep     #$20
        .a8
        ldy     z:UIDP(wPointY)
        jsl     DrawVLine
        lda     #$02
        jsl     SetBitmaskBytes
        rep     #$20
        .a16
        lda     z:UIDP(wPointX)
        clc
        adc     #$000A
        tax
        sep     #$20
        .a8
        lda     z:UIDP(wPointY)
        sec
        sbc     z:UIDP(wPointBackupY)
        tay
        jsl     BitmapPixelAddr
        rep     #$20
        .a16
        lda     z:UIDP(wPointX)
        clc
        adc     #$0011
        tax
        sep     #$20
        .a8
        ldy     z:UIDP(wPointY)
        jsl     DrawVLine
        rts

; ----------------------------------------------------------------------------
; draw all 7x7 yard cells colored by colony ownership plus grid
DrawHouseYardMap:  jsl     PushDataBank7E
        jsl     ClearBitmapBuffer
        lda     #$06
        sta     z:UIDP(wCellX)
@Loop:  lda     #$06
        sta     z:UIDP(wCellY)
@cellYLoop:  jsr     DrawHouseYardCell
        dec     z:UIDP(wCellY)
        bpl     @cellYLoop
        dec     z:UIDP(wCellX)
        bpl     @Loop
        jsr     DrawHouseGridLines
        jsl     PopDataBank
        rts

; ----------------------------------------------------------------------------
; fill cell ($93,$94) with color by black/red presence
DrawHouseYardCell:  lda     #$00
        xba
        lda     z:UIDP(wCellY)
        asl     a
        asl     a
        asl     a
        clc
        adc     z:UIDP(wCellX)
        asl     a
        tax
        lda     f:wBlackStrengthGrid,x
        bne     @hasBlack
        lda     f:wRedStrengthGrid,x
        bne     @redOnly
        lda     #$03
        bra     @fillCell
@redOnly:  lda     #$02
@fillCell:  bra     DrawHouseYardCell_Fill
@hasBlack:  lda     f:wRedStrengthGrid,x
        bne     @contested
        lda     #$01
        bra     DrawHouseYardCell_Fill
@contested:  lda     #$04
; draw cell rhombus using bitmask color A (dithered if contested)
DrawHouseYardCell_Fill:  jsl     SetBitmaskBytes
        jsl     f:HouseCellToScreen
        inx
        lda     #$0A
        sta     z:UIDP(wScratch6E)
@Loop:  lda     z:UIDP(wPenColor)
        cmp     #$04
        bne     @notContested
        lda     z:UIDP(wScratch6E)
        and     #$01
        inc     a
        jsl     SetBitmaskBytes_SkipStore
@notContested:  dex
        iny
        phx
        phy
        txa
        clc
        adc     #$17
        jsl     DrawHLine_2bpp
        ply
        plx
        dec     z:UIDP(wScratch6E)
        bpl     @Loop
        rts

; ----------------------------------------------------------------------------
; cell ($93,$94) -> isometric pixel X,Y in X/Y (long)
HouseCellToScreen:  lda     #$00
        xba
        lda     z:UIDP(wCellY)
        asl     a
        clc
        adc     z:UIDP(wCellY)
        asl     a
        asl     a
        sta     z:UIDP(wScratch65)
        lda     z:UIDP(wCellX)
        asl     a
        clc
        adc     z:UIDP(wCellX)
        asl     a
        asl     a
        asl     a
        sec
        sbc     z:UIDP(wScratch65)
        clc
        adc     #$54
        tax
        lda     #$6F
        clc
        adc     z:UIDP(wScratch65)
        tay
        rtl
; pixel ($93,$94) -> yard cell coords in $93/$94
HouseScreenToCell:  lda     z:UIDP(wCellX)
        sec
        sbc     #$54
        clc
        adc     z:UIDP(wCellY)
        sec
        sbc     #$6F
        sta     z:UIDP(wMulDivA)
        stz     z:UIDP(wMulDivA+1)
        lda     #$18
        sta     z:UIDP(wMulDivB)
        stz     z:UIDP(wMulDivB+1)
        jsr     Div16
        lda     z:UIDP(wMulDivResult)
        sta     z:UIDP(wCellX)
        lda     z:UIDP(wCellY)
        sec
        sbc     #$6F
        sta     z:UIDP(wMulDivA)
        stz     z:UIDP(wMulDivA+1)
        lda     #$0C
        sta     z:UIDP(wMulDivB)
        stz     z:UIDP(wMulDivB+1)
        jsr     Div16
        lda     z:UIDP(wMulDivResult)
        sta     z:UIDP(wCellY)
        rts

; ----------------------------------------------------------------------------
; load house tilemap or clear map per view $4C, set TM, queue BG upload
LoadHouseBgMap:  lda     a:ABS16(wHouseViewMode)
        bne     @notHouseView
        lda     #^TilemapsHouseTilemap
        ldy     #.loword(TilemapsHouseTilemap)
        jsr     Decompress
        phb
        ldy     #$1000
        ldx     #$2000
        lda     #$FF
        xba
        lda     #$07
        xba
        mvn     #$7E, #$00
        plb
        lda     #$17
        sta     TM
        bra     @queueUpload
@notHouseView:  cmp     #$02
        bne     @notGraphView
        lda     #$15
        sta     TM
        bra     @clearMap
@notGraphView:  lda     #$17
        sta     TM
@clearMap:  jsr     ClearCloseUpBgMap
@queueUpload:  lda     #$1E
        sta     z:UIDP(wNmiVramJob)
        stz     a:ABS16(wHouseState52)
        rts

; ----------------------------------------------------------------------------
; run next step of the house info popup state machine ($52)
House_UpdatePopup:  lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        lda     a:ABS16(wHouseState52)
        inc     a:ABS16(wHouseState52)
        xba
        lda     #$00
        xba
        asl     a
        tax
        jmp     (HousePopupJumpTable,x)
; steps for the house info popup
HousePopupJumpTable:  .addr   HousePopup_DrawFrame
        .addr   HousePopup_DrawBlackArea
        .addr   HousePopup_DrawRedArea
; ----------------------------------------------------------------------------
; queue house popup frame and labels (House, B Area, R Area)
HousePopup_DrawFrame:  stz     a:ABS16(wTaskActive+4)
        ldx     #$0014
        ldy     #.loword(TextPopup_FrameTop)
        jsr     QueueText01
        ldx     #$0114
        ldy     #.loword(TextPopup_House)
        jsr     QueueText01
        ldx     #$0214
        ldy     #.loword(TextPopup_BArea)
        jsr     QueueText01
        ldx     #$0314
        ldy     #.loword(TextPopup_RArea)
        jsr     QueueText01
        jsr     WaitFrame
        ldx     #$0414
        ldy     #.loword(TextPopup_FrameBottom)
        jsr     QueueText01
        lda     z:UIDP(wTickerRow)
        dec     a
        xba
        lda     z:UIDP(wTickerCol)
        dec     a
        tax
        ldy     #.loword(TextPopup_FrameTopWide)
        jsr     QueueText01
        lda     z:UIDP(wTickerRow)
        xba
        lda     z:UIDP(wTickerCol)
        dec     a
        tax
        ldy     #.loword(TextPopup_FrameMiddleWide)
        jsr     QueueText01
        lda     z:UIDP(wTickerRow)
        inc     a
        xba
        lda     z:UIDP(wTickerCol)
        dec     a
        tax
        ldy     #.loword(TextPopup_FrameBottomWide)
        jsr     QueueText01
        sec
        rts

; ----------------------------------------------------------------------------
; print wBlackArea in the popup
HousePopup_DrawBlackArea:  lda     #$02
        xba
        lda     #$1D
        tax
        lda     a:ABS16(wBlackArea)
        jsr     QueueDecimalByte
        clc
        rts

; ----------------------------------------------------------------------------
; print wRedArea in the popup and restart popup cycle
HousePopup_DrawRedArea:  lda     #$03
        xba
        lda     #$1D
        tax
        lda     a:ABS16(wRedArea)
        jsr     QueueDecimalByte
        lda     #$01
        sta     a:ABS16(wHouseState52)
        clc
        rts

; ----------------------------------------------------------------------------
; draw overview title frame then the overview kind label
DrawOverviewTitlePopup:  lda     #$2C
        sta     z:UIDP(wTextAttr)
        ldx     #$0101
        ldy     #.loword(TextPopup_A03C)
        lda     #$1E
        jsr     OpenTextBox
        jsr     DrawOverviewKindLabel
        rts

; ----------------------------------------------------------------------------
; draw label for current overview/scent view kind
DrawOverviewKindLabel:  lda     #$2C
        sta     z:UIDP(wTextAttr)
        stz     a:ABS16(wTextBoxBorders)
        lda     #$00
        xba
        lda     a:ABS16(wOverviewKind)
        beq     @scentViewKind
        lda     #$05
        bra     @drawLabel
@scentViewKind:  lda     a:ABS16(wScentView)
@drawLabel:  asl     a
        tax
        ldy     OverviewKindLabels,x
        ldx     #$0112
        lda     #$0C
        jsr     OpenTextBox
        inc     a:ABS16(wTextBoxBorders)
        rts

; ----------------------------------------------------------------------------
; text pointers for overview kind labels
OverviewKindLabels:
        textptr TextPopup_SurfaceOverview
        textptr TextPopup_BlackAntsNestScent
        textptr TextPopup_RedAntsNestScent
        textptr TextPopup_BlackAntsTrailScent
        textptr TextPopup_RedAntsTrailScent
        textptr TextPopup_NestOverview
; draw B Ants/R Ants panel and all population counts, or TRAIL label
DrawOverviewPopulationPanel:  lda     a:ABS16(wOverviewKind)
        bne     @drawPanel
        lda     a:ABS16(wScentView)
        bne     @drawTrailLabel
@drawPanel:  ldx     #$1501
        ldy     #.loword(TextPopup_BAntsRAnts)
        lda     #$1E
        jsr     OpenTextBox
        lda     #$03
        sta     z:UIDP(wLoopCounter)
@Loop:  lda     #$01
        sta     z:UIDP(wScratch6D)
@colonyLoop:  jsr     WaitFrame
        jsr     DrawOverviewPopulationStat
        dec     z:UIDP(wScratch6D)
        bpl     @colonyLoop
        dec     z:UIDP(wLoopCounter)
        bpl     @Loop
        rts

; ----------------------------------------------------------------------------
@drawTrailLabel:  ldx     #$1501
        ldy     #.loword(TextPopup_TRAI)
        lda     #$1E
        jsr     OpenTextBoxWords
        rts

; ----------------------------------------------------------------------------
; redraw one population stat chosen by frame counter
UpdateOverviewPopulationStat:  lda     a:ABS16(wOverviewKind)
        bne     @pickStat
        lda     a:ABS16(wScentView)
        beq     @pickStat
        rts

; ----------------------------------------------------------------------------
@pickStat:  lda     #$00
        xba
        lda     z:UIDP(wFrameCounter)
        and     #$03
        sta     z:UIDP(wLoopCounter)
        lda     z:UIDP(wFrameCounter)
        lsr     a
        lsr     a
        and     #$01
        sta     z:UIDP(wScratch6D)
; draw count and bar for stat $6C of colony $6D
DrawOverviewPopulationStat:  lda     #$00
        xba
        lda     z:UIDP(wScratch6D)
        asl     a
        clc
        adc     z:UIDP(wScratch6D)
        asl     a
        clc
        adc     z:UIDP(wLoopCounter)
        asl     a
        tax
        lda     z:UIDP(wLoopCounter)
        cmp     #$03
        rep     #$20
        .a16
        bne     @singleCount
        lda     f:wBlackEggs,x
        clc
        adc     f:wBlackWorkers,x
        bra     @haveCount
@singleCount:  lda     f:wBlackEggs,x
@haveCount:  pha
        tay
        sep     #$20
        .a8
        lda     z:UIDP(wLoopCounter)
        clc
        adc     #$16
        sta     z:UIDP(wTextY)
        lda     z:UIDP(wScratch6D)
        asl     a
        clc
        adc     z:UIDP(wScratch6D)
        asl     a
        asl     a
        clc
        adc     #$08
        sta     z:UIDP(wTextX)
        lda     a:ABS16(wMenuPalette)
        sta     z:UIDP(wTextAttr)
        ldx     z:UIDP(wTextX)
        jsr     QueueDecimal3
        lda     z:UIDP(wScratch6D)
        beq     @blackColor
        lda     a:ABS16(wMenuHighlightPalette)
        sta     z:UIDP(wTextAttr)
@blackColor:  inc     z:UIDP(wTextX)
        inc     z:UIDP(wTextX)
        inc     z:UIDP(wTextX)
        lda     #$40
        sta     z:UIDP(wBarMax)
        rep     #$20
        .a16
        pla
        cmp     #$0080
        bcc     @barInRange
        lda     #$007F
@barInRange:  sep     #$20
        .a8
        ldx     z:UIDP(wTextX)
        lsr     a
        jsr     QueueEnergyBar
        rts

; ----------------------------------------------------------------------------
