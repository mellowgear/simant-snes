; Status/history and evaluation screens (modes $2A-$2D).
; mode $2C: Status screen. Shows colony energy, black food share, eggs hatched % and fights
; "won" %, plus (Full Game) black and red share of the 49 yard sections. Music $12.
GM_Status_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     ResetPpuState
        lda     #$09
        sta     BGMODE
        jsr     SetBgMapAddrs
        lda     #$28
        sta     z:UIDP(wTextAttr)
        lda     #$70
        sta     z:UIDP(wTextMapHigh)
        ldy     #$00E0
        sty     z:UIDP(wBigDigitBase)
        lda     #^EvaluationStatusTextGfx
        ldy     #.loword(EvaluationStatusTextGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$0000
        jsr     DmaToVram
        lda     a:ABS16(wGameMode)
        cmp     #$02
        bne     @tilemapNormal
        lda     #^StatusAltTilemap
        ldy     #.loword(StatusAltTilemap)
        jsr     Decompress
        bra     @tilemapDone
@tilemapNormal:  lda     #^StatusTilemap
        ldy     #.loword(StatusTilemap)
        jsr     Decompress
@tilemapDone:  ldx     #$0800
        ldy     #$7000
        jsr     DmaToVram
        lda     #^MenusWindowGfx
        ldy     #.loword(MenusWindowGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$3000
        jsr     DmaToVram
        lda     a:ABS16(wGameMode)
        cmp     #$02
        bne     @tilemap2Normal
        lda     #^StatusAlt2Tilemap
        ldy     #.loword(StatusAlt2Tilemap)
        jsr     Decompress
        bra     @tilemap2Done
@tilemap2Normal:  lda     #^Status2Tilemap
        ldy     #.loword(Status2Tilemap)
        jsr     Decompress
@tilemap2Done:  ldx     #$0800
        ldy     #$7400
        jsr     DmaToVram
        lda     #^FontSmallGfx
        ldy     #.loword(FontSmallGfx)
        jsr     Decompress
        ldx     #$1000
        ldy     #$6000
        jsr     DmaToVram
        lda     #$00
        ldx     #$7800
        jsr     FillTilemapByte
        lda     #^MenuPalette
        ldy     #.loword(MenuPalette)
        jsr     DmaPalette512
        lda     #$12
        jsl     f:PlayMusic
        jsr     EnableNmi
        lda     #$28
        sta     z:UIDP(wTextAttr)
; Eggs hatched = (laid - lost) / laid. "Fights won" = wStatBlackKilled / all killed,
; i.e. the black LOSS share (FightWinner bumps the loser's counter; see bugs_and_glitches.md). No zero-total guard.
        lda     #$00
        xba
        lda     f:wBlackColonyEnergy
        tay
        ldx     #$0717
        jsr     QueueBigDecimal3
        rep     #$20
        .a16
        lda     wBlackNestFood
        clc
        adc     f:wRedNestFood
        tax
        lda     wBlackNestFood
        sep     #$20
        .a8
        jsr     PercentOf16
        ldx     #$0A17
        jsr     QueueBigDecimal3
        rep     #$20
        .a16
        lda     f:wStatEggsLaid
        tay
        sec
        sbc     f:wStatEggsLost
        sta     z:UIDP(wMulDivA)
        lda     f:wStatEggsLaid+2
        tax
        sbc     f:wStatEggsLost+2
        sta     z:UIDP(wMulDivA+2)
        sep     #$20
        .a8
        jsr     PercentOf32
        ldx     #$0D17
        jsr     QueueBigDecimal3
        rep     #$20
        .a16
        lda     f:wStatBlackKilled
        sta     z:UIDP(wMulDivA)
        lda     f:wStatBlackKilled+2
        sta     z:UIDP(wMulDivA+2)
        lda     f:wStatBlackKilled
        clc
        adc     f:wStatRedKilled
        tay
        lda     f:wStatBlackKilled+2
        adc     f:wStatRedKilled+2
        tax
        sep     #$20
        .a8
        jsr     PercentOf32
        ldx     #$1017
        jsr     QueueBigDecimal3
        lda     a:ABS16(wGameMode)
        cmp     #$02
        bne     @fadeIn
        rep     #$20
        .a16
        lda     f:wBlackCells
        ldx     #$0031
        sep     #$20
        .a8
        jsr     PercentOf16
        ldx     #$1317
        jsr     QueueBigDecimal3
        rep     #$20
        .a16
        lda     f:wRedCells
        ldx     #$0031
        sep     #$20
        .a8
        jsr     PercentOf16
        ldx     #$1617
        jsr     QueueBigDecimal3
@fadeIn:  jsr     FadeInMosaic
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; A(16) = value, X = total: returns Y = value*100/total
PercentOf16:  rep     #$20
        .a16
        sta     z:UIDP(wMulDivA)
        lda     #$0064
        sta     z:UIDP(wMulDivB)
        sep     #$20
        .a8
        jsr     Mul16x16To32
        rep     #$20
        .a16
        lda     z:UIDP(wMulDivResult)
        sta     z:UIDP(wMulDivA)
        lda     z:UIDP(wMulDivResult+2)
        sta     z:UIDP(wMulDivA+2)
        stx     z:UIDP(wMulDivB)
        stz     z:UIDP(wMulDivB+2)
        sep     #$20
        .a8
        jsr     Div32
        ldy     z:UIDP(wMulDivResult)
        rts

; ----------------------------------------------------------------------------
; 32-bit value*100 / X:Y total; returns Y = percent
PercentOf32:  phx
        phy
        rep     #$20
        .a16
        lda     #$0064
        sta     z:UIDP(wMulDivB)
        stz     z:UIDP(wMulDivB+2)
        sep     #$20
        .a8
        jsr     Mul32x32
        rep     #$20
        .a16
        lda     z:UIDP(wMulDivResult)
        sta     z:UIDP(wMulDivA)
        lda     z:UIDP(wMulDivResult+2)
        sta     z:UIDP(wMulDivA+2)
        pla
        sta     z:UIDP(wMulDivB)
        pla
        sta     z:UIDP(wMulDivB+2)
        sep     #$20
        .a8
        jsr     Div32
        ldy     z:UIDP(wMulDivResult)
        rts

; ----------------------------------------------------------------------------
; mode $2D: wait for A/B, then back to the play view it came from.
GM_Status:  jsr     WaitAOrB
        jsr     MapView_SetExitMode
        jsr     StopMusicAndFadeOutMosaic
        rts

; ----------------------------------------------------------------------------
; mode $2A: History graph screen. Bitmap BG1 for the graphs, 12 menu items with hotspots;
; items already in wGraphSlots are coloured and plotted.
GM_Evaluation_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     ResetPpuState
        lda     #$01
        sta     BGMODE
        lda     #$01
        sta     z:UIDP(wBitmapMode)
        lda     #$62
        sta     OBSEL
        jsr     SetBgMapAddrs
        lda     #$50
        sta     BG12NBA
        lda     #^EvaluationEvalMenuGfx
        ldy     #.loword(EvaluationEvalMenuGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$5000
        jsr     DmaToVram
        lda     #^TilemapsEvalMenuTilemap
        ldy     #.loword(TilemapsEvalMenuTilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7400
        jsr     DmaToVram
        lda     #^FontSmallGfx
        ldy     #.loword(FontSmallGfx)
        jsr     Decompress
        ldx     #$1000
        ldy     #$6000
        jsr     DmaToVram
        lda     #$00
        ldx     #$7800
        jsr     FillTilemapByte
        lda     #^PanelsBehaviorAntsGfx
        ldy     #.loword(PanelsBehaviorAntsGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        jsl     PushDataBank7E
        jsl     ClearBitmapBuffer
        jsl     PopDataBank
        ldx     #$7000
        ldy     #$0000
        jsr     DmaToVram
        ldx     #$7000
        lda     #$1C
        xba
        lda     #$00
        jsr     FillTilemapIncrementing
        lda     #$78
        sta     z:UIDP(wTextMapHigh)
        lda     #ACTOR_KIND_CURSOR
        jsl     SpawnActor
        stz     a:ABS16(wCursorTile)
        lda     #$18
        sta     a:ABS16(wCursorAttr)
        lda     #$02
        sta     z:UIDP(wDpadCursorSpeed)
        lda     #ACTOR_KIND_MENU_HOTSPOTS
        jsl     SpawnActor
        rep     #$20
        .a16
        lda     #.loword(EvalMenuHotspots)
        sta     a:ACTOR_XFRAC,x
        sep     #$20
        .a8
        lda     #^EvalMenuHotspots
        sta     a:ACTOR_DIR,x
        lda     #^EvalMenuPalette
        ldy     #.loword(EvalMenuPalette)
        jsr     DmaPalette512
        jsr     EnableNmi
        lda     #$2C
        sta     z:UIDP(wTextAttr)
        ldx     #$1501
        ldy     #.loword(TextEvalBox)
        lda     #$1E
        jsr     OpenTextBox
        lda     #$0B
        sta     z:UIDP(wMenuSelection)
@drawItemsLoop:  jsr     WaitFrame
        jsr     DrawEvalItemState
        dec     z:UIDP(wMenuSelection)
        bpl     @drawItemsLoop
        jsr     DrawSelectedGraphs
        jsr     SetCursorLimitsFullScreen
        lda     #$12
        jsl     f:PlayMusic
        jsr     WaitFrame
        lda     #$2C
        sta     z:UIDP(wTextAttr)
        ldx     #$1D01
        ldy     #.loword(TextEvalMenuBar)
        lda     #$1E
        jsr     OpenTextBox
        jsr     FadeInMosaic
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $2B: B / right click = item $0B (exit); $0A clears all graphs; others toggle a slot.
GM_Evaluation:  jsr     WaitFrame
        lda     a:ABS16(wMouseConnected)
        bne     @mouse
        lda     z:UIDP(wJoyPressed+1)
        and     #$80
        beq     @handle
        lda     #$0B
        sta     z:UIDP(wMenuSelection)
@handle:  bra     Evaluation_HandleSelection
@mouse:  lda     a:ABS16(wMouseButtonsPressed)
        and     #$02
        beq     Evaluation_HandleSelection
        lda     #$0B
        sta     z:UIDP(wMenuSelection)
; act on wMenuSelection: exit, clear graphs, or toggle graph slot
Evaluation_HandleSelection:  lda     z:UIDP(wMenuSelection)
        bmi     GM_Evaluation
        cmp     #$0B
        bne     @notExit
        jsr     MapView_SetExitMode
        jsr     StopMusicAndFadeOutMosaic
        rts

; ----------------------------------------------------------------------------
@notExit:  cmp     #$0A
        bne     @toggleGraph
        lda     #$FF
        sta     z:UIDP(wMenuSelection)
        bra     GM_Evaluation
@toggleGraph:  jsr     EraseSelectedGraphs
        jsr     ToggleGraphSlot
        lda     #$2C
        jsl     f:PlaySfx3
        jsr     DrawSelectedGraphs
        lda     #$FF
        sta     z:UIDP(wMenuSelection)
        bra     GM_Evaluation
; toggle wMenuSelection in graph slots $45-$48 and redraw item highlight
ToggleGraphSlot:  lda     z:UIDP(wMenuSelection)
        cmp     a:ABS16(wGraphSlots)
        bne     @notSlot0
        lda     #$FF
        sta     a:ABS16(wGraphSlots)
        bra     @removed
@notSlot0:  cmp     a:ABS16(wGraphSlots+1)
        bne     @notSlot1
        lda     #$FF
        sta     a:ABS16(wGraphSlots+1)
        bra     @removed
@notSlot1:  cmp     a:ABS16(wGraphSlots+2)
        bne     @notSlot2
        lda     #$FF
        sta     a:ABS16(wGraphSlots+2)
        bra     @removed
@notSlot2:  cmp     a:ABS16(wGraphSlots+3)
        bne     @findFree
        lda     #$FF
        sta     a:ABS16(wGraphSlots+3)
@removed:  lda     #$2C
        sta     z:UIDP(wTextAttr)
        jsr     DrawEvalMenuItem
        rts

; ----------------------------------------------------------------------------
@findFree:  lda     a:ABS16(wGraphSlots)
        bpl     @slot0Used
        lda     z:UIDP(wMenuSelection)
        sta     a:ABS16(wGraphSlots)
        lda     #$04
        bra     @added
@slot0Used:  lda     a:ABS16(wGraphSlots+1)
        bpl     @slot1Used
        lda     z:UIDP(wMenuSelection)
        sta     a:ABS16(wGraphSlots+1)
        lda     #$05
        bra     @added
@slot1Used:  lda     a:ABS16(wGraphSlots+2)
        bpl     @slot2Used
        lda     z:UIDP(wMenuSelection)
        sta     a:ABS16(wGraphSlots+2)
        lda     #$06
        bra     @added
@slot2Used:  lda     a:ABS16(wGraphSlots+3)
        bpl     @allUsed
        lda     z:UIDP(wMenuSelection)
        sta     a:ABS16(wGraphSlots+3)
        lda     #$07
        bra     @added
@allUsed:  lda     z:UIDP(wMenuSelection)
        pha
        lda     a:ABS16(wGraphSlots+3)
        sta     z:UIDP(wMenuSelection)
        lda     #$2C
        sta     z:UIDP(wTextAttr)
        jsr     DrawEvalMenuItem
        pla
        sta     z:UIDP(wMenuSelection)
        sta     a:ABS16(wGraphSlots+3)
        lda     #$07
@added:  asl     a
        asl     a
        ora     #$20
        sta     z:UIDP(wTextAttr)
        jsr     DrawEvalMenuItem
        rts

; ----------------------------------------------------------------------------
; redraw current eval item in the colour of its graph slot (or plain)
DrawEvalItemState:  lda     a:ABS16(wGraphSlots)
        cmp     z:UIDP(wMenuSelection)
        bne     @notSlot0
        lda     #$04
        bra     @draw
@notSlot0:  lda     a:ABS16(wGraphSlots+1)
        cmp     z:UIDP(wMenuSelection)
        bne     @notSlot1
        lda     #$05
        bra     @draw
@notSlot1:  lda     a:ABS16(wGraphSlots+2)
        cmp     z:UIDP(wMenuSelection)
        bne     @notSlot2
        lda     #$06
        bra     @draw
@notSlot2:  lda     a:ABS16(wGraphSlots+3)
        cmp     z:UIDP(wMenuSelection)
        bne     @unselected
        lda     #$07
        bra     @draw
@unselected:  lda     #$03
@draw:  asl     a
        asl     a
        ora     #$20
        sta     z:UIDP(wTextAttr)
        jsr     DrawEvalMenuItem
        rts

; ----------------------------------------------------------------------------
; print eval menu item wMenuSelection at its table position
DrawEvalMenuItem:  lda     #$00
        xba
        lda     z:UIDP(wMenuSelection)
        tax
        lda     EvalMenuItemY,x
        xba
        lda     EvalMenuItemX,x
        tax
        lda     #$00
        xba
        lda     z:UIDP(wMenuSelection)
        asl     a
        asl     a
        asl     a
        sec
        sbc     z:UIDP(wMenuSelection)
        rep     #$20
        .a16
        clc
        adc     #$9BAC
        tay
        sep     #$20
        .a8
        jsr     QueueText01
        rts

; ----------------------------------------------------------------------------
; evaluation menu item X positions
EvalMenuItemX:
        .byte   $01
        .byte   $09
        .byte   $11
        .byte   $19
        .byte   $01
        .byte   $09
        .byte   $11
        .byte   $19
        .byte   $01
        .byte   $09
        .byte   $11
        .byte   $19
; evaluation menu item Y positions
EvalMenuItemY:
        .byte   $15
        .byte   $15
        .byte   $15
        .byte   $15
        .byte   $17
        .byte   $17
        .byte   $17
        .byte   $17
        .byte   $19
        .byte   $19
        .byte   $19
        .byte   $19
; plot each active graph slot in its slot colour
DrawSelectedGraphs:  lda     #$03
        sta     z:UIDP(wLoopCounter)
@Loop:  lda     #$00
        xba
        lda     z:UIDP(wLoopCounter)
        tax
        lda     a:ABS16(wGraphSlots),x
        bmi     @next
        sta     z:UIDP(wCurrentMessage)
        lda     z:UIDP(wLoopCounter)
        inc     a
        jsl     SetBitmaskBytes
        jsr     PlotHistoryGraph
@next:  dec     z:UIDP(wLoopCounter)
        bpl     @Loop
        lda     #$0E
        sta     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; replot each active graph slot with colour 0
EraseSelectedGraphs:  lda     #$03
        sta     z:UIDP(wLoopCounter)
@Loop:  lda     #$00
        xba
        lda     z:UIDP(wLoopCounter)
        tax
        lda     a:ABS16(wGraphSlots),x
        bmi     @next
        sta     z:UIDP(wCurrentMessage)
        lda     #$00
        jsl     SetBitmaskBytes
        jsr     PlotHistoryGraph
@next:  dec     z:UIDP(wLoopCounter)
        bpl     @Loop
        rts

; ----------------------------------------------------------------------------
; Plot history item wCurrentMessage: 64-word ring at $7F:F6D7 + item*$80, the last
; wHistoryCount samples. Values clamp to 255; y = $9F - v/2, x steps 4 px. Needs 2+ samples.
PlotHistoryGraph:  lda     f:wHistoryCount
        cmp     #$02
        bcs     @enoughSamples
        rts

; ----------------------------------------------------------------------------
@enoughSamples:  lda     z:UIDP(wCurrentMessage)
        xba
        lda     #$00
        rep     #$20
        .a16
        lsr     a
        clc
        adc     #$F6D7
        sta     z:UIDP(wMenuItems)
        sep     #$20
        .a8
        lda     #$7F
        sta     z:UIDP(wMenuItems+2)
        lda     #$00
        xba
        lda     f:wHistoryIndex
        sec
        sbc     f:wHistoryCount
        and     #$3F
        asl     a
        tay
        rep     #$20
        .a16
        lda     [wMenuItems-$7E0100],y
        cmp     #$0100
        bcc     @clamped
        lda     #$00FF
@clamped:  sep     #$20
        .a8
        phy
        lsr     a
        sec
        sbc     #$9F
        eor     #$FF
        inc     a
        tay
        jsl     PushDataBank7E
        ldx     #$0000
        stx     z:UIDP(wPointX)
        jsl     BitmapPixelAddr
        lda     f:wHistoryCount
        dec     a
        sta     z:UIDP(wScratch6E)
@plotLoop:  rep     #$20
        .a16
        lda     z:UIDP(wPointX)
        clc
        adc     #$0004
        tax
        sta     z:UIDP(wPointX)
        pla
        inc     a
        inc     a
        and     #$007E
        tay
        pha
        lda     [wMenuItems-$7E0100],y
        cmp     #$0100
        bcc     @clamped2
        lda     #$00FF
@clamped2:  sep     #$20
        .a8
        lsr     a
        sec
        sbc     #$9F
        eor     #$FF
        inc     a
        tay
        jsl     DrawLine
        dec     z:UIDP(wScratch6E)
        bne     @plotLoop
        ply
        jsl     PopDataBank
        rts

; ----------------------------------------------------------------------------
