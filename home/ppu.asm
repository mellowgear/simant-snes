; PPU register setup helpers.

; Common reset for every screen: no actors or sprites, empty rain/puff/fly-away queues,
; scroll 0, close-up map and BG3 map $7800 cleared, VRAM and palette queues empty,
; BG1-3+OBJ on, no windows/colour math/DMA/Mode 7, black fixed colour, gfx frames
; invalid ($FF, so nothing re-uploads), ticker and pause off, cursor centred, mosaic size 1
; (none) on BG1-4. Also clears APUIO2.
ResetPpuState:
        stz     APUIO2
        jsl     ResetActorSlots
        jsr     HideAllSprites
        ldy     #$0000
        sty     a:ABS16(wRainQueueHead)
        sty     a:ABS16(wRainQueueTail)
        sty     a:ABS16(wPuffQueueHead)
        sty     a:ABS16(wPuffQueueTail)
        sty     a:ABS16(wFlyAwayQueueHead)
        sty     a:ABS16(wFlyAwayQueueTail)
        jsr     ResetScrollShadows
        jsr     ClearCloseUpBgMap
        lda     #$00
        ldx     #$7800
        jsr     FillTilemapByte
        ldy     #$0000
        sty     z:UIDP(wVramWriteListLen)
        sty     z:UIDP(wPaletteQueueLen)
        stz     a:ABS16(wFollowYellowPending)
        lda     #$17
        sta     TM
        stz     TS
        stz     W12SEL
        stz     W34SEL
        stz     WOBJSEL
        stz     TMW
        stz     TSW
        stz     CGADSUB
        stz     MDMAEN
        stz     HDMAEN
        stz     M7SEL
        lda     #$E0
        sta     COLDATA
        lda     #$FF
        sta     z:UIDP(wYellowGfxFrame)
        sta     z:UIDP(wYellowGfxFrameLoaded)
        sta     z:UIDP(wSpiderGfxFrame)
        sta     z:UIDP(wSpiderGfxFrameLoaded)
        sta     z:UIDP(wSpiderGfxChunk)
        stz     z:UIDP(wTickerSpeed)
        stz     z:UIDP(wTickerDelay)
        stz     a:ABS16(wPauseRequest)
        lda     #$98
        sta     z:UIDP(wCursorX)
        lda     #$88
        sta     z:UIDP(wCursorY)
        lda     #$0F
        sta     MOSAIC
        rts

; ----------------------------------------------------------------------------
; Default VRAM layout (word addresses): BG1 tiles $0000, BG2 $3000, BG3/BG4 $6000; maps
; BG1 $7000, BG2 $7400, BG3 $7800, BG4 $7C00 (32x32 each).
SetBgMapAddrs:
        lda     #$30
        sta     BG12NBA
        lda     #$66
        sta     BG34NBA
        lda     #$70
        sta     BG1SC
        lda     #$74
        sta     BG2SC
        lda     #$78
        sta     BG3SC
        lda     #$7C
        sta     BG4SC
        rts

; ----------------------------------------------------------------------------
; Spawn the six view icons (frames 2-12) in a column at x=$18, y=$18..$68, plus a hotspot
; actor for ViewIconColumnHotspots. wMenuSelection = $FFFF (nothing chosen).
SpawnViewIconsColumn:  ldx     #$0018
        ldy     #$0018
        lda     #ACTOR_KIND_VIEW_ICON
        jsl     SpawnActor
        lda     #$02
        sta     a:ACTOR_FRAME,x
        ldx     #$0018
        ldy     #$0028
        lda     #ACTOR_KIND_VIEW_ICON
        jsl     SpawnActor
        lda     #$04
        sta     a:ACTOR_FRAME,x
        ldx     #$0018
        ldy     #$0038
        lda     #ACTOR_KIND_VIEW_ICON
        jsl     SpawnActor
        lda     #$06
        sta     a:ACTOR_FRAME,x
        ldx     #$0018
        ldy     #$0048
        lda     #ACTOR_KIND_VIEW_ICON
        jsl     SpawnActor
        lda     #$08
        sta     a:ACTOR_FRAME,x
        ldx     #$0018
        ldy     #$0058
        lda     #ACTOR_KIND_VIEW_ICON
        jsl     SpawnActor
        lda     #$0A
        sta     a:ACTOR_FRAME,x
        ldx     #$0018
        ldy     #$0068
        lda     #ACTOR_KIND_VIEW_ICON
        jsl     SpawnActor
        lda     #$0C
        sta     a:ACTOR_FRAME,x
        lda     #ACTOR_KIND_MENU_HOTSPOTS
        jsl     SpawnActor
        rep     #$20
        .a16
        lda     #.loword(ViewIconColumnHotspots)
        sta     a:ACTOR_XFRAC,x
        sep     #$20
        .a8
        lda     #^ViewIconColumnHotspots
        sta     a:ACTOR_DIR,x
        lda     #$FF
        sta     z:UIDP(wMenuSelection)
        sta     z:UIDP(wMenuSelection+1)
        rts

; ----------------------------------------------------------------------------
; As SpawnViewIconsColumn, but a row at y=$10, x=$18..$68 (ViewIconRowHotspots).
SpawnViewIconsRow:  ldx     #$0018
        ldy     #$0010
        lda     #ACTOR_KIND_VIEW_ICON
        jsl     SpawnActor
        lda     #$02
        sta     a:ACTOR_FRAME,x
        ldx     #$0028
        ldy     #$0010
        lda     #ACTOR_KIND_VIEW_ICON
        jsl     SpawnActor
        lda     #$04
        sta     a:ACTOR_FRAME,x
        ldx     #$0038
        ldy     #$0010
        lda     #ACTOR_KIND_VIEW_ICON
        jsl     SpawnActor
        lda     #$06
        sta     a:ACTOR_FRAME,x
        ldx     #$0048
        ldy     #$0010
        lda     #ACTOR_KIND_VIEW_ICON
        jsl     SpawnActor
        lda     #$08
        sta     a:ACTOR_FRAME,x
        ldx     #$0058
        ldy     #$0010
        lda     #ACTOR_KIND_VIEW_ICON
        jsl     SpawnActor
        lda     #$0A
        sta     a:ACTOR_FRAME,x
        ldx     #$0068
        ldy     #$0010
        lda     #ACTOR_KIND_VIEW_ICON
        jsl     SpawnActor
        lda     #$0C
        sta     a:ACTOR_FRAME,x
        lda     #ACTOR_KIND_MENU_HOTSPOTS
        jsl     SpawnActor
        rep     #$20
        .a16
        lda     #.loword(ViewIconRowHotspots)
        sta     a:ACTOR_XFRAC,x
        sep     #$20
        .a8
        lda     #^ViewIconRowHotspots
        sta     a:ACTOR_DIR,x
        lda     #$FF
        sta     z:UIDP(wMenuSelection)
        sta     z:UIDP(wMenuSelection+1)
        rts

; ----------------------------------------------------------------------------
