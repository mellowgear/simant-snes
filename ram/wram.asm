; ram/wram.asm -- WRAM bank $7E
; the wave-1 facts of ram_from_code.txt are folded in.
; Conventions (read first):
;  * Every name is an absolute 24-bit equate, e.g. wYellowEnergy = $7FE940.
;  * The sim thread (banks $02/$03) runs with D=$0200 and DBR=$7F: a direct-page
;    operand $46 there means $7E0246 (wYellowX) and an absolute $E940 means $7FE940.
;    In code write e.g. `lda z:wYellowX-$0200` / `lda a:wYellowEnergy & $FFFF`, or use the
;    SIMDP() / ABS16() helpers in macros/ram.asm.
;  * $7E0000-$7E1FFF is also visible at $0000-$1FFF in banks $00-$3F/$80-$BF.
;  * (?) after a meaning = name/meaning is a guess. ram_symbols.tsv lists all names.

; ------------------------------------------------------------------------------
; Kernel: NMI round-robin task switcher (NMI $00:803E, tail $00:80D0-$8100)
; Four task slots, one word each, indexed by Y = task*2. Two tasks are used:
; MainLoop (Y=2, 1-frame slice) and SimThread ($02:8024, Y=4) whose reload value is wSimSpeed.

wCurrentTask                 = $7E0000 ; [2] running task slot *2 (NMI round robin saves S at wTaskSavedSP,y)
wTaskCount                   = $7E0002 ; [2] number of tasks *2 (CreateTask $00:8113, NMI round robin)
wTaskSavedSP                 = $7E000A ; [8] saved stack pointer per task (4 words)
wTaskSliceReload             = $7E0012 ; [8] frames per slice, reload value per task (4 words); [0,1,1,0] Fast, [0,1,3,0] Slow
wSimSpeed                    = $7E0016 ; [2] speed: = wTaskSliceReload+4 (sim task reload). 1 Fast 2 Normal 3 Slow (SPEED_*)
wTaskSliceCounter            = $7E001A ; [8] frames left in the current slice per task (4 words)
wSimSpeedCounter             = $7E001E ; [2] slice counter of the sim task (= wTaskSliceCounter+4); reloaded from wSimSpeed
wTaskActive                  = $7E0022 ; [8] nonzero = task runnable (4 words)

; ------------------------------------------------------------------------------
; Sound command mirrors (bank 0 PlayMusic $00:8E88 / PlaySfx $00:8E97-$8EA3)
; Indexed by APU port number (0 music, 1-3 SFX).

wMusicEnabled                = $7E0033 ; [1] music on (1) / off (0); port-0 entry of the $33,y enable table
wSfxEnabled                  = $7E0034 ; [3] SFX on/off for ports 1-3 ($33,y with y=port)
wMusicCommand                = $7E0037 ; [1] last music command sent to port 0
wSfxToggle                   = $7E003B ; [4] per-port bit-0 retrigger counter ($3B,y)

; ------------------------------------------------------------------------------
; Misc low page

wMouse2Connected             = $7E0072 ; [1] port-2 entry of wMouseConnected (UpdateMousePort X=1); ScenarioSelect: port-2 click sets $12=7; was misnamed wTutorialMsgIndex
wFrameCounter                = $7E0100 ; [1] frame counter; (>>1 & mask) used as cheap randomness
wClockFrames                 = $7E0101 ; [1] frames in the current second, wraps at 60 (NMI)
wClockSeconds                = $7E0102 ; [1] play clock seconds 0-59 (NMI; WaitSeconds $00:BA9E)
wClockMinutes                = $7E0103 ; [1] play clock minutes (NMI)
wClockHours                  = $7E0104 ; [1] play clock hours (NMI)
wStatusBarField              = $7E0109 ; [1] status-bar field to redraw next (0-5, UpdateStatusBar); was misnamed wNotPaused
wNmitimenShadow              = $7E010A ; [1] NMITIMEN value written by EnableNmi $00:896D
wMainMode                    = $7E010B ; [1] front-end mode, index into GameModeTable ($00:9369, 69 modes; MainLoop runs with D=$0100)
wCursorX                     = $7E0114 ; [1] hand cursor screen x (fingertip)
wCursorY                     = $7E0115 ; [1] hand cursor screen y (mirrors $0139/$0D11 in encyclopedia)
wTickerActive                = $7E0121 ; [1] 1 while a ticker message scrolls (StartTickerMessage/StopTicker)
wMenuCursor                  = $7E011A ; [1] menu cursor row / choice index (MainMenuActions, scenario select, sound test). Not the mouse speed
wNmiVramJob                  = $7E0188 ; [1] NMI VRAM job number*2 (NmiDispatchVramJob $00:814F: jmp ($815A,x), 37 jobs)

; ------------------------------------------------------------------------------
; Spider ($7E0200-$0221; Spider_Tick $03:D89B; sim DP $00-$21)

wSpiderActive                = $7E0200 ; [2] spider exists
wSpiderPixelX                = $7E0202 ; [2] x in px (tile = >>4)
wSpiderPixelY                = $7E0204 ; [2] y in px
wSpiderHomeX                 = $7E0206 ; [2] home tile x
wSpiderHomeY                 = $7E0208 ; [2] home tile y
wSpiderState                 = $7E020A ; [2] SPIDER_* state 0-5
wSpiderVictim                = $7E020C ; [2] victim slot; $FFFF yellow ant, $FFFE none
wSpiderHeading               = $7E020E ; [2] heading 0-7
wSpiderAnimFrame             = $7E0210 ; [2] animation frame
wSpiderEatTimer              = $7E0212 ; [2] eat/rest timer
wSpiderCorpseColor           = $7E0214 ; [2] corpse colour 0 black / 4 red
wSpiderTickCounter           = $7E0216 ; [2] tick counter (kill check every 4 ticks)
wSpiderCounter18             = $7E0218 ; [2] counts 10..1 per spider rest; both branches place the corpse, so it has no effect
wSpiderDeathTimer            = $7E021C ; [2] dying countdown (10 ticks)
wSpiderVictimFlags           = $7E021E ; [2] victim creature flags
wSpiderPlayerCommand         = $7E0220 ; [2] player command, only used by the dead possess mode

; ------------------------------------------------------------------------------
; Human and lawnmower (Full Game; Human_Tick $03:EC8C, Mower_Tick $03:E689)

wHumanPixelX                 = $7E0222 ; [2] yard-map pixel x
wHumanPixelY                 = $7E0224 ; [2] yard-map pixel y
wHumanFrame                  = $7E0226 ; [2] animation frame, read by the human sprite proc
wHumanDir                    = $7E0228 ; [2] direction (4/5 = pause)
wHumanSectionX               = $7E022A ; [2] yard section x
wHumanSectionY               = $7E022C ; [2] yard section y
wHumanTurnTimer              = $7E022E ; [2] turn every 4 ticks
wMowerPixelX                 = $7E0236 ; [2] yard-map pixel x
wMowerPixelY                 = $7E0238 ; [2] yard-map pixel y
wMowerSectionY               = $7E023A ; [2] section y (note: Y before X)
wMowerSectionX               = $7E023C ; [2] section x
wMowerDir                    = $7E023E ; [2] direction
wMowerFrame                  = $7E0240 ; [2] animation frame, read by the mower sprite proc
wMowerTurnTimer              = $7E0242 ; [2] countdown to the mower's next random turn

; ------------------------------------------------------------------------------
; Yellow ant (sim DP $46-$66; YA_Tick $03:C0FD)
; $7E0245 reads as x*16 (sub-tile) in play; copies of x at $026C/$0270 (unnamed).

wYellowX                     = $7E0246 ; [2] tile x (16-px tiles; nest coords when underground)
wYellowY                     = $7E0248 ; [2] tile y
wYellowLayer                 = $7E024A ; [2] LAYER_* 1 surface, 2 black nest, 3 red nest
wYellowHeading               = $7E024C ; [2] heading 0-7
wYellowKind                  = $7E0250 ; [2] kind byte YA_KIND_* ($10 worker, $30 soldier, +$08 carrying...)
wYellowTrailStrength         = $7E0252 ; [2] food trail strength, starts at 200
wYellowColony                = $7E0254 ; [2] player colony, 0 black
wYellowCarriedFlags          = $7E0258 ; [2] flags of the carried creature (egg/larva)
wYellowPossessMode           = $7E0266 ; [2] possess-the-spider mode; always 0 (only writer is dead code $03:8AFD)

; ------------------------------------------------------------------------------
; Sim direct-page flags and game mode (sim DP $86-$EF)

wBlackUseBehaviorTable       = $7E0286 ; [2] control-panel flag (1/0): nonzero = PickNextState uses NextStateTab rows, ratios recomputed from counts, eggs hatch ungated; 0 = wBlackDefaultState. likely 1 = Auto, as for the caste flag $0288 (SetAutoCasteShares)
wNurseRatio                  = $7E028E ; [2] nurse % of the behaviour triangle ($8A/$8C/$8E); while wBlackUseBehaviorTable == 0 an egg hatches only if Rand_Min2(50) <= it, else its age resets; was wEggHatchGate
wMapNumber                   = $7E0296 ; [1] surface map / tileset number 0-15 (MAP_*); scenario n uses $00:D798[n-1]
wIndoorArea                  = $7E0297 ; [1] 1 = indoor (house): no caterpillar/rain
wGameMode                    = $7E0299 ; [1] GAMEMODE_* 0 tutorial 1 scenario 2 Full Game
wEndFlags                    = $7E02A7 ; [1] game event flags END_* ($08 win, $10 black lost a cell ...)
wYellowLives                 = $7E02A9 ; [1] lives left (status bar)
wOverviewKind                = $7E02B1 ; [1] layer shown by the overview: 0 surface, else a nest (QueueTileRedraw compares the cell's layer)
wScentView                   = $7E02B4 ; [1] overview scent layer SCENTVIEW_* (0 hide,1-4)
wYellowMenuCommand           = $7E02B7 ; [1] B-menu command YACMD_* for YA_DoMenuCommand $03:D792
wMessageQueueWrite           = $7E02BB ; [2] write index of wMessageQueue
wMessageQueueRead            = $7E02BD ; [2] read index of wMessageQueue
wYellowWinChance             = $7E02C3 ; [1] yellow ant wins a fight if Rand(100) < this; set (energy+black-red pop)/8
wSimTaskState                = $7E02E1 ; [1] 2 = sim task parked waiting for the main loop
wBlackArea                   = $7E02ED ; [2] B.Area: cells with black>0 (copied from wBlackCells each pass $03:F2CE)
wRedArea                     = $7E02EF ; [2] R.Area: cells with red>0

; ------------------------------------------------------------------------------
; LZ decompressor parameters (setup $00:8D7E, call $02:8010)

wCompressLength              = $7E02CD ; [2] byte count for Lzss_Compress (Save_Compress: $EF85-$5000); also stored at wGfxBuffer3+7
wDecompSource                = $7E02CF ; [3] long source pointer (bank at $02D1)
wDecompDest                  = $7E02D4 ; [3] long destination pointer (default $7E2000)

; ------------------------------------------------------------------------------
; Buffers

wActorSlots                  = $7E0600 ; [$500] UI actor (sprite object) slots, scanned by SpawnActor $04:99C1
wCursorWorldX                = $7E0602 ; [2] actor slot 0 X (slot 0 = kind $02 cursor in every play-screen state, e.g. c3_inred3, c1_lay); screen = this - [$0105/$0107]; code reaches it as slot-relative +2/+4
wCursorWorldY                = $7E0604 ; [2] actor slot 0 Y (slot 0 = kind $02 cursor in every play-screen state, e.g. c3_inred3, c1_lay); screen = this - [$0105/$0107]; code reaches it as slot-relative +2/+4
wSoundDirImage               = $7E0A00 ; [$E7] sample directory + instrument image built by LoadSoundSet (DP=X=$0A00) for ARAM $3D00
wSpcUploadPtr                = $7E0AE7 ; [3] long source pointer for SpcSendBlock: DP $E7-$E9 of the sound loader, DP = caller X = $0A00 at every SoundEntry_* call (was listed at $7E00E7)
wVramWriteList               = $7E0C00 ; [$100] queued VRAM writes: runs of (addr, words.., $FFFF); QueueText01 $00:C4D8, flushed by NmiFlushVramList $00:C804
wOamBuffer                   = $7E0D00 ; [$220] OAM shadow, DMA'd to OAMDATA every NMI
wMessageQueue                = $7E0FE0 ; [$20] 32-byte ring of message codes (MSG_*/EVENT_*)
wCloseUpBgMap                = $7E1000 ; [$180] close-up BG tilemap (16x12 words; DrawCloseUpTilemap $00:E7D6)
wGfxBuffer1                  = $7E2000 ; [$2000] decompression/graphics staging (tile sheet slot 0)
wGfxBuffer2                  = $7E4000 ; [$2000] graphics staging (tile sheet slot 1; win cutscene clouds/wings)
wGfxBuffer3                  = $7E6000 ; [$2000] graphics staging (tile sheet slot 2)

; ------------------------------------------------------------------------------
; UI thread (D=$0100): pad, mouse, menus, scroll shadows (wave 3, bank $00 / $04)

wPauseRequest                = $7E002A ; [1] set to 1 by NmiCheckPause on a START press; the UI loops then open the pause/menu (LA0D2)
wMouseConnected              = $7E0071 ; [1] port 1 (port 2 at +1): nonzero = mouse signature seen (UpdateMousePort); menus then read wMouseButtons*
wMouseButtonsHeld            = $7E007B ; [1] port 1 buttons held (bit 0 left, bit 1 right; from JOYxL bits 6/7)
wMouse2ButtonsHeld           = $7E007C ; [1] port 2 buttons held; both held + L+R on pad 1 opens the debug menu
wMouseButtonsPressed         = $7E007D ; [1] port 1 buttons newly pressed (held & ~previous $7F)
wMenuSelection               = $7E0128 ; [2] menu/icon selection, $FF = none; screens dispatch on it (jmp (table,x)) and reset it to $FF; WaitSecondsOrButton ($00:8804) borrows it as the target second
wBG1HOfsShadow               = $7E0146 ; [2] BG1HOFS, written every NMI by NmiWriteScroll
wBG1VOfsShadow               = $7E0148 ; [2] BG1VOFS
wBG2HOfsShadow               = $7E014A ; [2] BG2HOFS
wBG2VOfsShadow               = $7E014C ; [2] BG2VOFS
wBG3HOfsShadow               = $7E014E ; [2] BG3HOFS
wBG3VOfsShadow               = $7E0150 ; [2] BG3VOFS
wJoyHeldPrev                 = $7E015C ; [4] JOY1/JOY2 of the previous ReadJoypads call (2 words)
wJoyPressed                  = $7E0160 ; [4] newly pressed buttons, JOY1 at +0 (low byte = JOY1L), JOY2 at +2 (ReadJoypads)
wFightClassPair              = $7E02C5 ; [2] 2*(4*class(yellow) + class(opponent)), set by $02:C252; index into YellowFightOddsTable $04:AE06
wYellowStatusEvent           = $7E02E3 ; [1] event for the yellow status actor ($04:AD0D): >0 = new state, $FF = taken
wActorVector                 = $7E0182 ; [3] handler address for JumpVector82 (D=$0100: $82); also a long pointer [$82] (bank at $84) to actor frame tables and the DecompressZeroRLE source

; ------------------------------------------------------------------------------
; Kernel / D=$0000 page (wave 9)

wNewTaskBank                 = $7E0005 ; [1] CreateTask (D=0): bank of the new task's entry point (A)
wNewTaskEntry                = $7E0006 ; [2] CreateTask: entry address (X)
wNewTaskCallerSP             = $7E0008 ; [2] CreateTask: caller's S while the new task's stack is built
wTswShadow                   = $7E0026 ; [1] (?) TSW value restored when the wipe/wave HDMA ends (StartWipeHdma tail, ActorProc_3C)
wTextColorBg                 = $7E002B ; [1] (?) bitmap-text colour set with $2C/$2D by each screen init (3/2/1 in the encyclopedia)
wTextColorShadow             = $7E002C ; [1] (?) bitmap-text colour, see wTextColorBg
wTextColor                   = $7E002D ; [1] bitmap-text pen colour for DrawChar (SetBitmaskBytes)
wMenuPalette                 = $7E002E ; [1] tile attribute of normal menu/ticker text (copied to wTextAttr)
wMenuHighlightPalette        = $7E002F ; [1] tile attribute of the highlighted menu item (FlashMenuCursor blinks $2E/$2F)
wTextBoxBorders              = $7E0030 ; [1] nonzero = OpenTextBox draws the box border rows (DrawTextBox*Edge)
wUnused0031                  = $7E0031 ; [1] written, never read: cleared by InitGameState
wSoundSet                    = $7E0032 ; [1] sound set loaded by SoundEntry_LoadSet; $FF = none (GM_MainMenu reloads set 0 when nonzero)
wSfxCommand                  = $7E0038 ; [3] last command sent to APU ports 1-3 (wMusicCommand+1..+3), cleared by InitGameState
wSoundTestValues             = $7E003F ; [5] hidden sound test: five values edited with the pad ($3F-$43; $40-$43 shown as APU port values)
wControlPanelNumbers         = $7E0044 ; [1] control panel: show numbers instead of bars (ControlPanel_ToggleNumbers flips it)
wGraphSlots                  = $7E0045 ; [4] evaluation screen: graph id shown in each of the four slots ($FF free; ToggleGraphSlot)
wCursorTile                  = $7E0049 ; [2] cursor actor ACTOR_TILE (base tile), copied by ActorProc_02_Cursor; set per screen
wCursorAttr                  = $7E004B ; [1] cursor actor ACTOR_ATTR (sprite attr >> 1), set per screen ($18 in the encyclopedia)
wHouseViewMode               = $7E004C ; [1] house screen view (map/graph), read by the scene actors (mower, human, cat)
wHouseGraphView              = $7E004D ; [1] house screen: strength graph view index (House_CycleGraphView)
wEventPopupIndex             = $7E004E ; [1] event popup number (ShowEventPopup: message & $0F); bit 7 = no popup
wPanelOpen                   = $7E004F ; [1] (?) house/control panel popup open; ShowEventPopup tests it for the big popup
wMapTableIndex               = $7E0050 ; [1] (?) per-map table index stored by GM_BuildMap, added in PutNestTerrainTile
wHousePopupStep                = $7E0052 ; [1] (?) house screen state, cleared on entry/exit
wUnused0053                  = $7E0053 ; [1] written, never read: cleared by GM_BuildMap
wHouseBusy                   = $7E0054 ; [1] house screen: nonzero = busy (B refuses to leave); set by FullGameHandler
wSavedGameLoaded             = $7E0055 ; [1] (?) main menu: set when a saved game was loaded (read by GM_BuildMap)
wEncyclopediaTopic           = $7E0056 ; [1] encyclopedia topic/page
wWipeHdmaTable               = $7E0057 ; [$1A] HDMA line tables for the iris wipe / wave effect (StartWipeHdma, ActorProc_3C)
wMouseSpeedTarget            = $7E0073 ; [2] per port: wanted mouse sensitivity (CycleMouseSensitivity)
wMouseSpeedRead              = $7E0075 ; [2] per port: sensitivity read back from the mouse
wMouseDeltaY                 = $7E0077 ; [2] per port: mouse y displacement (sign+magnitude); pad emulation in ReadJoypadMenuKeys
wMouseDeltaX                 = $7E0079 ; [2] per port: mouse x displacement
wMouse2ButtonsPressed                     = $7E007E ; [1] port 2 buttons newly pressed (wMouseButtonsPressed+1); a click there on scenario select unlocks all 8 scenarios
wMouseButtonsPrev            = $7E007F ; [2] per port: buttons of the previous read
wMouseSpeedSetting           = $7E0081 ; [1] Options > mouse speed: number of RotateMouseSpeedBits steps

; ------------------------------------------------------------------------------
; UI thread direct page (D=$0100) (wave 9)

wSpriteScrollX               = $7E0105 ; [2] world x of the screen's left edge for PutOamSprite
wSpriteScrollY               = $7E0107 ; [2] world y of the top edge
wSurfaceScrollX              = $7E010C ; [1] close-up (surface) tile scroll x, 0-$70
wSurfaceScrollY              = $7E010D ; [1] close-up tile scroll y, 0-$34
wBlackNestScrollX            = $7E010E ; [1] black nest view tile scroll x
wBlackNestScrollY            = $7E010F ; [1] black nest view tile scroll y
wRedNestScrollX              = $7E0110 ; [1] red nest view tile scroll x
wRedNestScrollY              = $7E0111 ; [1] red nest view tile scroll y
wScenarioReached             = $7E0112 ; [1] highest scenario unlocked (restored from SRAM; select clamps to it)
wScenario                    = $7E0113 ; [1] scenario chosen in scenario select
wCursorMinX                  = $7E0116 ; [1] cursor bounds (SetCursorLimits*): min x
wCursorMaxX                  = $7E0117 ; [1] max x
wCursorMinY                  = $7E0118 ; [1] min y
wCursorMaxY                  = $7E0119 ; [1] max y
wMenuCursorPrev              = $7E011B ; [1] RunMenu: item highlighted last frame
wMenuItems                   = $7E011C ; [3] RunMenu/SetupMenuBox: long pointer to the item list (count, then text pointers)
wTickerText                  = $7E011F ; [2] ticker: text pointer; [$1F] uses wTickerActive (=1) as the bank byte
wTickerScroll                = $7E0122 ; [1] ticker: scroll position 0-$3F
wTickerSpeed                 = $7E0123 ; [1] ticker: frames per scroll step (reload of wTickerDelay)
wTickerDelay                 = $7E0124 ; [1] ticker: frames left to the next step
wTickerCol                   = $7E0125 ; [1] ticker screen column
wTickerRow                   = $7E0126 ; [1] ticker screen row
wBarMax                      = $7E0127 ; [1] QueueEnergyBar: maximum bar length in tiles
wRandomSeed                  = $7E012A ; [2] Random LCG state (seed*5+1)
wVramWriteListLen            = $7E012C ; [2] write index into wVramWriteList (reset by NmiFlushVramList)
wPaletteQueueLen             = $7E012E ; [2] write index into wPaletteQueue (reset by FlushPaletteQueue)
wActorsEnd                   = $7E0130 ; [2] end of the live actor slots (UpdateActors stops here; TrimActorHighWater)
wOamCursor                   = $7E0132 ; [2] next OAM entry for DrawActorSprite
wOamShadowCursor             = $7E0134 ; [2] next OAM entry for the shadow sprites (from $110)
wOamHighMask                 = $7E0136 ; [1] PutOamSprite: mask of this sprite's 2 bits in the OAM high table
wSpriteX                     = $7E0137 ; [2] sprite argument: world x (also SpawnActor's x)
wSpriteY                     = $7E0139 ; [2] sprite argument: world y
wSpriteTile                  = $7E013B ; [1] sprite argument: tile number (also SpawnActor's kind)
wSpriteTileHigh              = $7E013C ; [1] sprite argument: bit 0 = tile number bit 8
wSpriteAttr                  = $7E013D ; [1] sprite argument: attributes >>1 (vh pp ccc)
wSpriteHalfSize              = $7E013E ; [2] half of the small sprite size (SetObjSizeTable from OBSEL)
wSpriteHalfSizeLarge         = $7E0140 ; [2] half of the large sprite size (used when ACTOR_ATTR bit 7)
wSpriteSize42                = $7E0142 ; [2] (?) third ObjSizeTable value
wSpriteShadowOffset          = $7E0144 ; [1] DrawActorSprite: shadow sprite at +this,+this (0 = none)
wUnused0145                  = $7E0145 ; [1] written, never read: cleared by InitGameState with wSpriteShadowOffset
wYellowCarrySpriteX          = $7E0152 ; [2] second sprite of the yellow ant actor (carried item): x. Was misnamed wViewScrollX
wYellowCarrySpriteY          = $7E0154 ; [2] carried item sprite y. Was misnamed wViewScrollY
wYellowCarrySpriteAttr       = $7E0156 ; [1] carried item sprite attributes; 0 = none
wYellowGfxFrame              = $7E0157 ; [1] yellow ant sprite frame wanted; NmiUploadBgRows uploads its tiles when != wYellowGfxFrameLoaded
wYellowGfxFrameLoaded        = $7E0158 ; [1] frame whose tiles are in VRAM
wSpiderGfxFrame              = $7E0159 ; [1] spider / popup picture frame wanted (NmiUploadTileChunk)
wSpiderGfxFrameLoaded        = $7E015A ; [1] frame fully uploaded; bit 7 = none
wSpiderGfxChunk              = $7E015B ; [1] next of the 4 $200-byte chunks to upload (4 = done)
wDpadCursorSpeed             = $7E0164 ; [1] cursor speed of the pad-emulated mouse (ReadJoypadMenuKeys); 2 in menus
wScratch65                   = $7E0165 ; [2] scratch (QueueEnergyBar fill, OAM text attr, point compare)
wScratch69                   = $7E0169 ; [1] scratch byte (counters, mouse speed steps, targets)
wScratch6A                   = $7E016A ; [1] scratch byte (PutOamSprite: high-table shift)
wScratch6B                   = $7E016B ; [1] scratch byte
wLoopCounter                 = $7E016C ; [1] loop/fade step counter (FadeIn, FlashMenuCursor, MOSAIC step)
wScratch6D                   = $7E016D ; [1] scratch byte (inner loop counter)
wScratch6E                   = $7E016E ; [1] scratch byte (counters: graph points, text box rows)
wScratch6F                   = $7E016F ; [1] scratch byte (glyph row counter, OAM text count)
wScratch70                   = $7E0170 ; [1] scratch byte (glyph column counter, OAM text x)
wScratch71                   = $7E0171 ; [1] scratch byte (OAM text y)
wCurrentMessage              = $7E0172 ; [1] message/choice number being handled (ticker, popups, encyclopedia page, save slot choice)
wTextX                       = $7E0173 ; [1] bitmap text pen x (DrawChar)
wTextY                       = $7E0174 ; [1] bitmap text pen y
wBoxLeft                     = $7E0175 ; [1] text/menu box left column (or left px for PrintWrappedText)
wBoxTop                      = $7E0176 ; [1] box top row
wBoxRight                    = $7E0177 ; [1] box right column
wBoxBottom                   = $7E0178 ; [1] box bottom row
wTextPtr                     = $7E0179 ; [3] long pointer to the string being drawn (also a general long pointer)
wSaveSlotPtr                 = $7E017C ; [3] long pointer into SRAM ($70:7FC0 + slot*$10) for the save menu
wPaletteRowSrc                  = $7E017F ; [3] QueuePaletteRow source pointer (also GM_BuildMap's table pointer)
wActorPtr85                  = $7E0185 ; [3] second long pointer beside wActorVector: sprite attr table / DecompressZeroRLE destination
wTextMapHigh                 = $7E0189 ; [1] high byte ORed into text tilemap entries (TextCursorToVram)
wBigDigitBase                = $7E018A ; [2] tile base of the 2-row big digits (QueueBigDigitsRow)
wTextAttr                    = $7E018C ; [1] tile attribute (palette) of queued text
wTextChar                    = $7E018D ; [1] character being drawn (PrintWrappedText / DrawChar)
wGlyphBitsLeft               = $7E018F ; [1] DrawChar: bits left in wGlyphByte
wTextLines                   = $7E0190 ; [1] PrintWrappedText: lines drawn
wGlyphByte                   = $7E0191 ; [1] DrawChar: current 1bpp font byte
wOverviewColor               = $7E0192 ; [1] overview strip: colour bits of the current pixel pair
wCellX                       = $7E0193 ; [1] house/close-up: cell x being drawn
wCellY                       = $7E0194 ; [1] cell y
wTileCol                     = $7E0195 ; [1] tilemap builders: column 0-15
wTileRow                     = $7E0196 ; [1] tilemap builders: row 0-11
wHexDigitShown               = $7E0197 ; [1] BufferHexNibbleNoLead: nonzero once a digit was printed
wBitmapMode                  = $7E0198 ; [1] bitmap library mode: 0 2bpp, 1 4bpp, 2 8bpp, 3 linear
wSoundTestRepeat             = $7E0199 ; [1] sound test: key repeat delay
wPointBackupX                = $7E019A ; [2] triangle point backup x (SaveCursorPoint); also iris wipe / credits camera work
wPointBackupY                = $7E019C ; [2] triangle point backup y; also Mode 7 / house bar work
wPointX                      = $7E019E ; [2] control panel triangle point x; Mode 7 centre x in cutscenes
wPointY                      = $7E01A0 ; [2] triangle point y; Mode 7 centre y
wMode7Angle                  = $7E01A2 ; [2] (?) Mode 7 rotation/scale parameter (Mode7_SetMatrix; credits cameras)
wRatioA                      = $7E01A4 ; [2] control panel ratio 1 (percent); iris wipe span work
wRatioB                      = $7E01A6 ; [2] ratio 2
wRatioC                      = $7E01A8 ; [2] ratio 3
wRatioBackupA                = $7E01AA ; [2] SaveRatios backup of wRatioA
wRatioBackupB                = $7E01AC ; [2] backup of wRatioB
wRatioBackupC                = $7E01AE ; [2] backup of wRatioC; also Mode 7 scroll
wOverviewStrip               = $7E01B0 ; [1] DrawOverviewStrip: strip 0-7 being rendered
wOverviewDest                = $7E01B1 ; [2] overview strip: bitmap destination pointer ([$B1],y, bank $7E at $B3)
wOverviewDestBank            = $7E01B3 ; [1] bank of wOverviewDest
wOverviewCell128             = $7E01B4 ; [2] overview: CellIndex128 of the current cell
wOverviewCellScent           = $7E01B6 ; [2] overview: CellIndexScent of the current cell
wOverviewCell64              = $7E01B8 ; [2] overview: CellIndex64 of the current cell
wOverviewCellCount           = $7E01BA ; [1] overview: cells left in the group
wOverviewGroupCount          = $7E01BB ; [1] overview: groups left in the pass
wOverviewPassCount           = $7E01BC ; [1] overview: passes left
wOverviewPixelBits           = $7E01BD ; [1] overview: pixel bits for PlotOverviewPixelPair
wMulDivA                       = $7E01BE ; [4] math operand A (Multiply*, Div*, BCD input)
wMulDivB                       = $7E01C2 ; [4] math operand B
wMulDivResult                  = $7E01C6 ; [8] product / quotient / BCD result
wMulDivRemainder               = $7E01CE ; [4] division remainder
wSavedDataBank               = $7E01D2 ; [1] PushDataBank7E / PopDataBank
wPenAddr                     = $7E01D3 ; [2] bitmap pen: buffer address
wPenMask                     = $7E01D5 ; [2] bitmap pen: pixel mask
wPenRowBit                   = $7E01D7 ; [1] bitmap pen: row bit
wLineX                       = $7E01D8 ; [2] line start x
wLineY                       = $7E01DA ; [2] line start y
wLineEndX                    = $7E01E0 ; [2] line end x
wLineEndY                    = $7E01E2 ; [2] line end y
wPenColor                    = $7E01E4 ; [1] pen colour (SetBitmaskBytes)
wPenPlanes                   = $7E01E5 ; [8] $FF for each set bit of the colour, one byte per bit plane
wLineError                   = $7E01F0 ; [1] Bresenham error term
wLineDX                      = $7E01F1 ; [1] |dx|
wLineDY                      = $7E01F2 ; [1] |dy|
wLineStepX                   = $7E01F3 ; [1] x step (+1/-1)
wLineStepY                   = $7E01F4 ; [1] y step (+1/-1)
wHLineLeftMask               = $7E01F5 ; [2] DrawHLine: left edge fill mask
wHLineRightMask              = $7E01F7 ; [2] DrawHLine: right edge fill mask
wHLineFirstByte              = $7E01F9 ; [1] DrawHLine: first byte column
wHLineLastByte               = $7E01FA ; [1] DrawHLine: last byte column
wHLineLeftBit                = $7E01FB ; [1] DrawHLine: x & 7 of the left end
wHLineRightBit               = $7E01FC ; [1] DrawHLine: x & 7 of the right end
wBitmapSavedX                = $7E01FD ; [2] bitmap library: saved X

; ------------------------------------------------------------------------------
; sim page read by the UI (wave 9)

wHumanSpriteFlip                     = $7E0234 ; [2] (?) human state word read by the house human scene actor
wMowerSpriteFlip                     = $7E0244 ; [2] (?) mower state word read by the house mower scene actor
wFoundObjectIndex            = $7E025C ; [2] Find*ObjectAt: index of the object found
wFindObjectId                = $7E025E ; [2] Find*ObjectAt / *_ShowAntInfo: occupant id searched for
wFindObjectLayer             = $7E0260 ; [2] layer searched (1 surface, 2/3 nests)
wFindObjectX                 = $7E0262 ; [2] tile x searched (from wToolTargetX)
wFindObjectY                 = $7E0264 ; [2] tile y searched
wYACmdMode                   = $7E0268 ; [2] yellow ant order mode this step (copied from wClickCommand: 0 walk, 1 go to cell, 3 attack, 4 beg food)
wUnused0269                  = $7E0269 ; [1] written, never read: set by InitGameState
wClickCommand                = $7E026A ; [2] close-up click result passed to the sim (0 = left click)
wToolTargetX                 = $7E0270 ; [2] tool target tile x (SetDigTarget, clamped)
wToolTargetY                 = $7E0272 ; [2] tool target tile y
wToolKind                    = $7E0274 ; [2] tool / dig kind (SetDigTarget A)
wYAStepCount                 = $7E027A ; [2] yellow ant order step counter (energy drain timing)
wToolTarget7C                = $7E027C ; [2] set to $FFFE by SetDigTarget (?)
wCasteWorkers                = $7E027E ; [2] caste share 1 (control panel)
wCasteSoldiers               = $7E0280 ; [2] caste share 2
wCasteBreedersA              = $7E0282 ; [2] caste share 3, half of the third panel ratio
wCasteBreedersB              = $7E0284 ; [2] caste share 3, other half
wCasteAuto                   = $7E0288 ; [1] caste panel Auto flag (SetAutoCasteShares)
wForagerRatio                = $7E028A ; [2] behaviour share: forage (PickDefaultState group 2); triangle ratio C
wDiggerRatio                 = $7E028C ; [2] behaviour share: dig (group 4); triangle ratio B
wCastePanelA                 = $7E0290 ; [2] caste panel copy of wCasteWorkers
wCastePanelB                 = $7E0292 ; [2] caste panel copy of wCasteSoldiers
wCastePanelC                 = $7E0294 ; [2] caste panel: breeders A+B
wRainQueueHead               = $7E029B ; [2] rain splash ring ($0BE0) head
wRainQueueTail               = $7E029D ; [2] rain splash ring tail
wPuffQueueHead               = $7E029F ; [2] cell puff ring ($0BC0) head
wPuffQueueTail               = $7E02A1 ; [2] cell puff ring tail
wFlyAwayQueueHead            = $7E02A3 ; [2] fly-away ring ($0BA0) head
wFlyAwayQueueTail            = $7E02A5 ; [2] fly-away ring tail
wOverviewLayer               = $7E02B2 ; [1] (?) layer of the overview/mini-map (+1 compared with wYellowLayer)
wInCloseUp                  = $7E02B3 ; [1] (?) nonzero while a game is being played (cursor, game over, build map)
wFollowYellowPending         = $7E02B5 ; [1] FollowYellowLayer: switch to Yellow's layer view next frame
wNmiTask4Count               = $7E02B9 ; [2] NMIs that interrupted task slot 4 (no other reader)
wToolPending                 = $7E02C1 ; [2] set to 1 by SetDigTarget (?)
wStompX                      = $7E02E5 ; [2] YACMD $0D (kill ants in an area) x
wStompY                      = $7E02E7 ; [2] area y
wStompW                      = $7E02E9 ; [2] area width
wStompH                      = $7E02EB ; [2] area height

; ------------------------------------------------------------------------------
; buffers (wave 9)

wTextBuffer                  = $7E0B00 ; [$20] text built for QueueText01 (ticker window, save menu, hex)
wFlyAwayQueue                = $7E0BA0 ; [$20] ring of x,y pairs for kind $67 (FlyAwaySprite)
wPuffQueue                   = $7E0BC0 ; [$20] ring of x,y pairs for kind $44 puffs (QueueTileRedraw)
wRainQueue                   = $7E0BE0 ; [$20] ring of rain-drop positions (sim Rain_Tick)
wPaletteQueue                = $7E0F20 ; [$C0] (CGADD, lo, hi) triples flushed to CGRAM by FlushPaletteQueue
wTileBuffer                  = $7E1400 ; [$400] terrain/occupant tilemap staging (Put*Tile, $1400,y)
wShadeBuffer                 = $7E1800 ; [$400] nest shade layer staging (BuildBlackNestShadeLayer)

; ------------------------------------------------------------------------------
; Sound loader work bytes (bank $08 runs with D = caller's X = $0A00, the top of wSoundDirImage; wave 9)

wSpcSrcPtr                   = $7E0AE7 ; [3] long source pointer stepped by the upload loops (LoROM bank step via ror $E8). Was wSpcUploadPtr = $7E00E7 (wrong page)
wSoundListPtr                = $7E0AEA ; [2] pointer into the set's sample / song list (bank $08)
wSoundListCount              = $7E0AEC ; [1] entries left in the list
wSoundDirIndex               = $7E0AED ; [2] offset of the next directory / song-pointer entry in wSoundDirImage
wSampleHeaderIndex           = $7E0AEF ; [2] offset of the next 4 ADSR/gain bytes (stored at wSoundDirImage+$84+x)
wSpcBlockSize                = $7E0AF1 ; [2] byte count of the block being sent
wSpcSequence                 = $7E0AF3 ; [1] IPL transfer sequence byte ($CC to start)
wSoundCodeBank               = $7E0AF4 ; [1] bank of the loader code ($08), base for the sample/song banks
wSongAramEnd                 = $7E0AF5 ; [2] ARAM end of the last song (songs must stay below $3D00)
wSampleAramEnd               = $7E0AF7 ; [2] ARAM end of the last sample
