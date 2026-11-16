; Screen setup of the close-up, nest and map views (modes $1B, $1D, $1F, $21).
; mode $1D: surface close-up setup. BG mode 1 with 16x16 tiles on BG1-2 ($39). Per
; wMapNumber: three LZSS terrain tile chunks to $7E:2000/4000/6000 -> VRAM, object palettes,
; the map's ambient actors (MapActorSpawnTable), then spider, yellow ant, rain/puff/fly-away
; queues and ant lions. Ticker at row $19 col 8. Music $16. Next: mode $1E.
GM_CloseUp_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     ResetPpuState
        lda     a:ABS16(wOverviewKind)
        sta     a:ABS16(wOverviewLayer)
        jsr     SetScrollFromSurfaceTiles
        lda     #$39
        sta     BGMODE
        jsr     SetBgMapAddrs
        lda     #$62
        sta     OBSEL
        jsr     SetObjSizeTable
        jsr     SetVramIncAfterHigh
        lda     #$28
        sta     a:ABS16(wMenuHighlightPalette)
        lda     #$2C
        sta     z:UIDP(wTextAttr)
        sta     a:ABS16(wMenuPalette)
        lda     #$78
        sta     z:UIDP(wTextMapHigh)
        stz     z:UIDP(wLoopCounter)
; per-chunk loop of close-up gfx loading (indexed by wMapNumber*3+$6C)
CloseUpGfx_Loop:  lda     #$00
        xba
        lda     a:ABS16(wMapNumber)
        asl     a
        clc
        adc     a:ABS16(wMapNumber)
; (label never referenced) A = wMapNumber*3
LoadCloseUpGfx:
        clc
        adc     z:UIDP(wLoopCounter)
        tax
        lda     CloseUpTilesBanks,x
        sta     a:ABS16(wDecompSource+2)
        txa
        asl     a
        tax
        rep     #$20
        .a16
        lda     CloseUpTilesPtrs,x
        sta     a:ABS16(wDecompSource)
        sep     #$20
        .a8
        lda     #$7E
        sta     a:ABS16(wDecompDest+2)
        lda     z:UIDP(wLoopCounter)
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$20
        sta     a:ABS16(wDecompDest+1)
        stz     a:ABS16(wDecompDest)
        jsl     Far_LzssDecompressUnchecked
        inc     z:UIDP(wLoopCounter)
        lda     z:UIDP(wLoopCounter)
        cmp     #$03
        bne     CloseUpGfx_Loop
        ldx     #$6000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^MenusIconsGfx
        ldy     #.loword(MenusIconsGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #$00
        xba
        lda     a:ABS16(wMapNumber)
        tax
        lda     CloseUpSpriteBanks,x
        sta     a:ABS16(wDecompSource+2)
        txa
        asl     a
        tax
        rep     #$20
        .a16
        lda     CloseUpSpritePtrs,x
        sta     a:ABS16(wDecompSource)
        sep     #$20
        .a8
        lda     #$7E
        sta     a:ABS16(wDecompDest+2)
        ldy     #$2000
        sty     a:ABS16(wDecompDest)
        jsl     Far_LzssDecompressUnchecked
        ldx     #$2000
        ldy     #$5000
        jsr     DmaToVram
        lda     #^SpritesAntsGfx
        ldy     #.loword(SpritesAntsGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$3000
        jsr     DmaToVram
        lda     #^FontSmallGfx
        ldy     #.loword(FontSmallGfx)
        jsr     Decompress
        ldy     #$B76A
        sty     a:ABS16(wDecompSource)
        lda     #$10
        sta     a:ABS16(wDecompSource+2)
        ldy     #$3000
        sty     a:ABS16(wDecompDest)
        lda     #$7E
        sta     a:ABS16(wDecompDest+2)
        jsl     Far_LzssDecompressUnchecked
        ldx     #$2000
        ldy     #$6000
        jsr     DmaToVram
        stz     CGADD
        lda     #^CloseUpBgRow0Palette
        ldy     #.loword(CloseUpBgRow0Palette)
        ldx     #$0020
        jsr     DmaPalette
        lda     #^CloseUpBgRow1Palette
        ldy     #.loword(CloseUpBgRow1Palette)
        ldx     #$0020
        jsr     DmaPalette
        lda     #^CloseUpBgRows23Palette
        ldy     #.loword(CloseUpBgRows23Palette)
        ldx     #$0040
        jsr     DmaPalette
        lda     #$00
        xba
        lda     a:ABS16(wMapNumber)
        asl     a
        tax
        rep     #$20
        .a16
        lda     CloseUpBgPalPtrs,x
        tay
        txa
        lsr     a
        tax
        sep     #$20
        .a8
        lda     CloseUpBgPalBanks,x
        ldx     #$0080
        jsr     DmaPalette
        lda     #^CloseUpObjRows02Palette
        ldy     #.loword(CloseUpObjRows02Palette)
        ldx     #$0060
        jsr     DmaPalette
        lda     #^CloseUpObjRows35Palette
        ldy     #.loword(CloseUpObjRows35Palette)
        ldx     #$0060
        jsr     DmaPalette
        lda     #$00
        xba
        lda     a:ABS16(wMapNumber)
        asl     a
        tax
        rep     #$20
        .a16
        lda     CloseUpObjPalPtrs,x
        tay
        txa
        lsr     a
        tax
        sep     #$20
        .a8
        lda     CloseUpObjPalBanks,x
        ldx     #$0040
        jsr     DmaPalette
        jsr     DrawCloseUpTilemapJob
        jsr     NmiDispatchVramJob
        jsr     DrawSurfaceObjectsJob
        jsr     NmiDispatchVramJob
        lda     #ACTOR_KIND_CURSOR
        jsl     SpawnActor
        stz     a:ABS16(wCursorTile)
        lda     #$18
        sta     a:ABS16(wCursorAttr)
        jsr     SpawnViewIconsColumn
        lda     #ACTOR_KIND_SURFACE_MINI_MAP
        jsl     SpawnActor
        lda     a:ABS16(wMapNumber)
        xba
        lda     #$00
        xba
        asl     a
        tax
        jsr     (MapActorSpawnTable,x)
        lda     #ACTOR_KIND_SPIDER
        jsl     SpawnActor
        lda     #ACTOR_KIND_YELLOW_ANT
        jsl     SpawnActor
        lda     #ACTOR_KIND_RAIN_SPLASH_QUEUE
        jsl     SpawnActor
        lda     #ACTOR_KIND_CELL_PUFF_QUEUE
        jsl     SpawnActor
        lda     #ACTOR_KIND_FLY_AWAY_QUEUE
        jsl     SpawnActor
        lda     #ACTOR_KIND_ANTLION
        jsl     SpawnActor
        jsr     SetCursorLimitsPlayView
        lda     #$02
        sta     z:UIDP(wDpadCursorSpeed)
        lda     #$08
        sta     z:UIDP(wTickerCol)
        lda     #$19
        sta     z:UIDP(wTickerRow)
        lda     #$01
        sta     z:UIDP(wTickerSpeed)
        jsr     EnableNmi
        jsr     DrawViewMenuBar
        lda     a:ABS16(wYellowKind)
        cmp     #$60                    ; no branch: dead compare, music is always $16
        lda     #$16
        jsl     f:PlayMusic
        jsr     FadeInMosaic
        jsr     WaitButtonsReleased
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; per-wMapNumber routine table spawning that map's initial actors
MapActorSpawnTable:  .addr   SpawnMapActors0
        .addr   SpawnMapActors1
        .addr   SpawnMapActors2
        .addr   SpawnMapActors3
        .addr   SpawnMapActors4
        .addr   SpawnMapActors5
        .addr   SpawnMapActors6
        .addr   SpawnMapActors7
        .addr   SpawnMapActors8
        .addr   SpawnMapActors8
        .addr   SpawnMapActors8
        .addr   SpawnMapActors11
        .addr   SpawnMapActors11
        .addr   SpawnMapActors11
        .addr   SpawnMapActors11
        .addr   SpawnMapActors11
; ----------------------------------------------------------------------------
; spawn initial actors for map 0
SpawnMapActors0:  lda     #ACTOR_KIND_MAP0_PALETTE_CYCLE
        jsl     SpawnActor
        rts

; ----------------------------------------------------------------------------
; spawn initial actors for map 1
SpawnMapActors1:  lda     #ACTOR_KIND_STOMPER
        jsl     SpawnActor
        lda     #ACTOR_KIND_HORNET
        jsl     SpawnActor
        lda     #ACTOR_KIND_STINK_BUG
        jsl     SpawnActor
        lda     #ACTOR_KIND_STINK_BUG
        jsl     SpawnActor
        rts

; ----------------------------------------------------------------------------
; spawn initial actors for map 2
SpawnMapActors2:  lda     #ACTOR_KIND_BLUE_BUTTERFLY
        jsl     SpawnActor
        lda     #ACTOR_KIND_BEETLE
        jsl     SpawnActor
        lda     #ACTOR_KIND_BEETLE
        jsl     SpawnActor
        lda     #ACTOR_KIND_BEETLE
        jsl     SpawnActor
        rts

; ----------------------------------------------------------------------------
; spawn initial actors for map 3
SpawnMapActors3:  lda     #ACTOR_KIND_FIREFLY
        jsl     SpawnActor
        lda     #ACTOR_KIND_FIREFLY
        jsl     SpawnActor
        lda     #ACTOR_KIND_FIREFLY
        jsl     SpawnActor
        ldx     #$003E
        ldy     #$002A
        lda     #ACTOR_KIND_HUMAN_HAND
        jsl     SpawnActor
        ldx     #$003E
        ldy     #$002A
        lda     #ACTOR_KIND_HUMAN_HAND
        jsl     SpawnActor
        lda     #$80
        sta     a:ACTOR_TIMER,x
        rep     #$20
        .a16
        lda     #$0100
        sta     a:ACTOR_TILE,x
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; spawn initial actors for map 4 (falls into maps 11-15 set)
SpawnMapActors4:  lda     #ACTOR_KIND_FOOTSTEPS
        jsl     SpawnActor
; spawn initial actors for maps 11-15 (tail of map 4)
SpawnMapActors11:  lda     #ACTOR_KIND_HOUSE_BUG
        jsl     SpawnActor
        lda     #ACTOR_KIND_HOUSE_BUG
        jsl     SpawnActor
        lda     #ACTOR_KIND_HOUSE_BUG
        jsl     SpawnActor
        lda     #ACTOR_KIND_HOUSE_BUG
        jsl     SpawnActor
        lda     #ACTOR_KIND_HOUSE_BUG
        jsl     SpawnActor
        lda     #ACTOR_KIND_COCKROACH
        jsl     SpawnActor
        lda     #ACTOR_KIND_COCKROACH
        jsl     SpawnActor
        rts

; ----------------------------------------------------------------------------
; spawn initial actors for map 5
SpawnMapActors5:  lda     #ACTOR_KIND_LADYBUG
        jsl     SpawnActor
        lda     #ACTOR_KIND_LADYBUG
        jsl     SpawnActor
        lda     #ACTOR_KIND_LADYBUG
        jsl     SpawnActor
        rts

; ----------------------------------------------------------------------------
; spawn initial actors for map 6
SpawnMapActors6:  lda     #ACTOR_KIND_BIG_BUBBLE
        jsl     SpawnActor
        lda     #ACTOR_KIND_RAINBOW_BUBBLE
        jsl     SpawnActor
        lda     #ACTOR_KIND_RAINBOW_BUBBLE
        jsl     SpawnActor
        lda     #ACTOR_KIND_SMALL_BUBBLE
        jsl     SpawnActor
        lda     #ACTOR_KIND_SMALL_BUBBLE
        jsl     SpawnActor
        lda     #ACTOR_KIND_SMALL_BUBBLE
        jsl     SpawnActor
        lda     #ACTOR_KIND_BUTTERFLY_SHADOWED
        jsl     SpawnActor
        rts

; ----------------------------------------------------------------------------
; spawn initial actors for map 7
SpawnMapActors7:  lda     #ACTOR_KIND_DANDELION_SEED
        jsl     SpawnActor
        lda     #ACTOR_KIND_DANDELION_SEED
        jsl     SpawnActor
        lda     #ACTOR_KIND_DANDELION_SEED
        jsl     SpawnActor
        lda     #ACTOR_KIND_DANDELION_SEED
        jsl     SpawnActor
        lda     #ACTOR_KIND_DANDELION_SEED
        jsl     SpawnActor
        lda     #ACTOR_KIND_WHITE_BUTTERFLY
        jsl     SpawnActor
        rts

; ----------------------------------------------------------------------------
; spawn initial actors for maps 8-10
SpawnMapActors8:  lda     #ACTOR_KIND_MOWER_CLOSE_UP
        jsl     SpawnActor
        rts

; ----------------------------------------------------------------------------
; mode $1F: black nest view setup (black mini-map, black nest tiles, music $04). Next: $20.
GM_NestViewA_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     LoadCloseUpViewGfx
        jsr     SetScrollFromBlackNestTiles
        lda     #ACTOR_KIND_CURSOR
        jsl     SpawnActor
        stz     a:ABS16(wCursorTile)
        lda     #$18
        sta     a:ABS16(wCursorAttr)
        jsr     SpawnViewIconsColumn
        lda     #ACTOR_KIND_BLACK_NEST_MINI_MAP
        jsl     SpawnActor
        lda     #ACTOR_KIND_YELLOW_ANT
        jsl     SpawnActor
        lda     #ACTOR_KIND_CELL_PUFF_QUEUE
        jsl     SpawnActor
        jsr     DrawBlackNestViewJob
        jsr     NmiDispatchVramJob
        jsr     DrawBlackNestShadeJob
        jsr     NmiDispatchVramJob
        jsr     EnableNmi
        lda     #$04
        jsl     f:PlayMusic
        jsr     DrawViewMenuBar
        jsr     FadeInMosaic
        jsr     WaitButtonsReleased
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $21: red nest view setup (red mini-map, red nest tiles, music $06). Next: $22.
GM_NestViewB_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     LoadCloseUpViewGfx
        jsr     SetScrollFromRedNestTiles
        lda     #ACTOR_KIND_CURSOR
        jsl     SpawnActor
        stz     a:ABS16(wCursorTile)
        lda     #$18
        sta     a:ABS16(wCursorAttr)
        jsr     SpawnViewIconsColumn
        lda     #ACTOR_KIND_RED_NEST_MINI_MAP
        jsl     SpawnActor
        lda     #ACTOR_KIND_YELLOW_ANT
        jsl     SpawnActor
        lda     #ACTOR_KIND_CELL_PUFF_QUEUE
        jsl     SpawnActor
        jsr     DrawRedNestViewJob
        jsr     NmiDispatchVramJob
        jsr     DrawRedNestShadeJob
        jsr     NmiDispatchVramJob
        jsr     EnableNmi
        lda     #$06
        jsl     f:PlayMusic
        jsr     DrawViewMenuBar
        jsr     FadeInMosaic
        jsr     WaitButtonsReleased
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; PPU mode/OBSEL setup and decompress close-up terrain/ant/object/font gfx + palette
LoadCloseUpViewGfx:  jsr     ResetPpuState
        lda     a:ABS16(wOverviewKind)
        sta     a:ABS16(wOverviewLayer)
        stz     APUIO1
        lda     #$39
        sta     BGMODE
        jsr     SetBgMapAddrs
        lda     #$62
        sta     OBSEL
        jsr     SetObjSizeTable
        jsr     SetVramIncAfterHigh
        lda     #$28
        sta     a:ABS16(wMenuHighlightPalette)
        lda     #$2C
        sta     z:UIDP(wTextAttr)
        sta     a:ABS16(wMenuPalette)
        lda     #$78
        sta     z:UIDP(wTextMapHigh)
        lda     #^CloseupTerrainGfx
        ldy     #.loword(CloseupTerrainGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^MenusIconsGfx
        ldy     #.loword(MenusIconsGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^CloseupAntsGfx
        ldy     #.loword(CloseupAntsGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$3000
        jsr     DmaToVram
        lda     #^CloseupObjectsGfx
        ldy     #.loword(CloseupObjectsGfx)
        jsr     Decompress
        lda     #^FontSmallGfx
        ldy     #.loword(FontSmallGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$6000
        jsr     DmaToVram
        lda     #^CloseUpPalette
        ldy     #.loword(CloseUpPalette)
        jsr     DmaPalette512
        jsr     SetCursorLimitsPlayView
        lda     #$02
        sta     z:UIDP(wDpadCursorSpeed)
        lda     #$08
        sta     z:UIDP(wTickerCol)
        lda     #$19
        sta     z:UIDP(wTickerRow)
        lda     #$01
        sta     z:UIDP(wTickerSpeed)
        rts

; ----------------------------------------------------------------------------
; draw view menu bar text with short animated delay
DrawViewMenuBar:  lda     #$2C
        sta     z:UIDP(wTextAttr)
        ldx     #$1901
        ldy     #.loword(TextViewMenuBarTop)
        lda     #$1E
        jsr     OpenTextBox
        lda     #$06
        sta     z:UIDP(wLoopCounter)
@Loop:  jsr     WaitFrame
        jsr     UpdateStatusBar
        dec     z:UIDP(wLoopCounter)
        bpl     @Loop
        jsr     WaitFrame
        ldx     #$1D01
        ldy     #.loword(TextViewMenuBar)
        lda     #$1E
        jsr     OpenTextBox
        rts

; ----------------------------------------------------------------------------
; mode $1B: overview map setup (surface or a nest, per wOverviewKind). Draws all 8 overview
; strips into the bitmap with NMI off (their queued jobs are dropped), spawns the icon row
; and frame actors, then the title/kind/population popups and music. Next: $1C.
GM_MapView_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        stz     APUIO1
        jsr     ResetPpuState
        lda     a:ABS16(wOverviewKind)
        sta     a:ABS16(wOverviewLayer)
        lda     #$62
        sta     OBSEL
        jsr     SetObjSizeTable
        jsr     SetBgMapAddrs
        lda     #$01
        sta     BGMODE
        lda     #^FontGfx
        ldy     #.loword(FontGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$3000
        jsr     DmaToVram
        lda     #$00
        ldx     #$7400
        jsr     FillTilemapByte
        lda     #^FontSmallGfx
        ldy     #.loword(FontSmallGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$6000
        jsr     DmaToVram
        lda     #^MenusIconsGfx
        ldy     #.loword(MenusIconsGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^ViewIconsGfx
        ldy     #.loword(ViewIconsGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$5000
        jsr     DmaToVram
        lda     #$28
        sta     a:ABS16(wMenuHighlightPalette)
        lda     #$2C
        sta     z:UIDP(wTextAttr)
        sta     a:ABS16(wMenuPalette)
        lda     #$74
        sta     z:UIDP(wTextMapHigh)
        ldx     #$7000
        lda     #$1C
        xba
        lda     #$00
        jsr     FillTilemapIncrementing
        lda     #^MapViewPalette
        ldy     #.loword(MapViewPalette)
        jsr     DmaPalette512
        jsl     PushDataBank7E
        jsl     ClearBitmapBuffer
        jsl     PopDataBank
        lda     #$FF
        sta     z:UIDP(wOverviewStrip)
        jsr     DrawOverviewStrip
        jsr     DrawOverviewStrip
        jsr     DrawOverviewStrip
        jsr     DrawOverviewStrip
        jsr     DrawOverviewStrip
        jsr     DrawOverviewStrip
        jsr     DrawOverviewStrip
        jsr     DrawOverviewStrip
        ldx     #$5000
        ldy     #$0000
        jsr     DmaToVram
        stz     z:UIDP(wNmiVramJob)
        jsr     SpawnMapViewActors
        lda     #$00
        sta     z:UIDP(wCursorMinY)
        lda     #$90
        sta     z:UIDP(wCursorMaxY)
        lda     #$04
        sta     z:UIDP(wDpadCursorSpeed)
        lda     #$08
        sta     z:UIDP(wTickerCol)
        lda     #$1A
        sta     z:UIDP(wTickerRow)
        jsr     EnableNmi
        jsr     DrawOverviewTitlePopup
        jsr     WaitFrame
        jsr     DrawOverviewKindLabel
        jsr     WaitFrame
        jsr     DrawOverviewPopulationPanel
        jsr     WaitFrame
        ldx     #$1D01
        ldy     #.loword(TextOverviewMenuBar)
        lda     #$1E
        jsr     OpenTextBox
        jsr     WaitFrame
        lda     #$02
        jsl     f:PlayMusic
        lda     #$11
        sta     MOSAIC
        jsr     FadeIn
        jsr     WaitButtonsReleased
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; reset actor slots and spawn cursor/icon actors for the map view
SpawnMapViewActors:  jsl     ResetActorSlots
        lda     #ACTOR_KIND_CURSOR
        jsl     SpawnActor
        stz     a:ABS16(wCursorTile)
        lda     #$18
        sta     a:ABS16(wCursorAttr)
        jsr     SpawnViewIconsRow
        lda     a:ABS16(wOverviewKind)
        bne     @nestOverview
        lda     #ACTOR_KIND_SURFACE_OVERVIEW_FRAME
        jsl     SpawnActor
        lda     #ACTOR_KIND_OVERVIEW_SPIDER
        jsl     SpawnActor
        lda     #ACTOR_KIND_MOWER_OVERVIEW
        jsl     SpawnActor
        lda     #ACTOR_KIND_MOWER_OVERVIEW_ENGINE
        jsl     SpawnActor
        lda     #ACTOR_KIND_OVERVIEW_RAIN_SPAWNER
        jsl     SpawnActor
        bra     @done
@nestOverview:  lda     #ACTOR_KIND_BLACK_NEST_OVERVIEW_FRAME
        jsl     SpawnActor
        lda     #ACTOR_KIND_RED_NEST_OVERVIEW_FRAME
        jsl     SpawnActor
@done:  rts

; ----------------------------------------------------------------------------
; PPU setup and load font, menu icons, window gfx and palette for menu screens
LoadMenuScreenGfx:  jsr     ResetPpuState
        lda     #$09
        sta     BGMODE
        jsr     SetBgMapAddrs
        lda     #$62
        sta     OBSEL
        jsr     SetObjSizeTable
        lda     #$28
        sta     a:ABS16(wMenuHighlightPalette)
        lda     #$2C
        sta     z:UIDP(wTextAttr)
        sta     a:ABS16(wMenuPalette)
        lda     #$78
        sta     z:UIDP(wTextMapHigh)
        ldy     #$00E0
        sty     z:UIDP(wBigDigitBase)
        lda     #^FontGfx
        ldy     #.loword(FontGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$0000
        jsr     DmaToVram
        lda     #$00
        ldx     #$7000
        jsr     FillTilemapByte
        lda     #^MenusIconsGfx
        ldy     #.loword(MenusIconsGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^MenusWindowGfx
        ldy     #.loword(MenusWindowGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$3000
        jsr     DmaToVram
        lda     #^MainMenuTilemap
        ldy     #.loword(MainMenuTilemap)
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
        lda     #^MenuPalette
        ldy     #.loword(MenuPalette)
        jsr     DmaPalette512
        rts

; ----------------------------------------------------------------------------
