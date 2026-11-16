; Front-end cutscenes run as game modes (bank $00): Maxis logo, title, opening story ($04-$15),
; scenario win ($30-$35), Full Game ending ($36-$3B), lose ($3C-$3D), autumn, credits, The End ($3E-$43).
; Pattern: an _Init mode loads graphics with the screen off, spawns the scene's actors, fades in and
; steps wMainMode; the next mode shows captions / waits on wClockSeconds, fades out and steps again.
; The actors (engine/ui/actor_procs_*) animate the scene; ACTOR_KIND_CUTSCENE_SKIP lets a button skip it.

; ----------------------------------------------------------------------------
; mode $02: title screen (mountains, SimAnt logo, title ant); colour math adds BG3 (?) for the glow.
GM_Title_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     InitCutscenePpu
        lda     #^TitleMountainsGfx
        ldy     #.loword(TitleMountainsGfx)
        jsr     Decompress
        ldx     #$4000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^TitleMountainsTilemap
        ldy     #.loword(TitleMountainsTilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7000
        jsr     DmaToVram
        lda     #^TitleSimantLogoGfx
        ldy     #.loword(TitleSimantLogoGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$2000
        jsr     DmaToVram
        lda     #^TitleLogoTilemap
        ldy     #.loword(TitleLogoTilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7800
        jsr     DmaToVram
        lda     #^TitleTitleAntGfx
        ldy     #.loword(TitleTitleAntGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^TitlePalette
        ldy     #.loword(TitlePalette)
        jsr     DmaPalette512
        lda     #$02
        sta     CGWSEL
        lda     #$61
        sta     CGADSUB
        lda     #$15
        sta     TM
        lda     #$00
        sta     TS
        jsr     EnableNmi
        jsr     FadeIn
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $03: hold the title 4 s, fade out, next mode.
GM_Title_Wait:  lda     #$04
        jsr     WaitSeconds
        jsr     FadeOut
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $00: Maxis logo: reset APU ports, load the logo and font, fade in
GM_MaxisLogo_Init:  stz     APUIO0
        stz     APUIO1
        stz     APUIO2
        stz     APUIO3
        lda     #$04
        jsr     WaitFrames
        jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     InitCutscenePpu
        lda     #^TitleMaxisLogoGfx
        ldy     #.loword(TitleMaxisLogoGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^TilemapsMaxisLogoTilemap
        ldy     #.loword(TilemapsMaxisLogoTilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7000
        jsr     DmaToVram
        lda     #^FontGfx
        ldy     #.loword(FontGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$6000
        jsr     DmaToVram
        lda     #$00
        ldx     #$7400
        jsr     FillTilemapByte
        lda     #^MaxisLogoPalette
        ldy     #.loword(MaxisLogoPalette)
        jsr     DmaPalette512
        jsr     EnableNmi
        jsr     FadeIn
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $01: hold the Maxis logo until wClockSeconds = 4, fade out, next mode.
GM_MaxisLogo_FadeOut:  jsr     WaitFrame
        lda     z:UIDP(wClockSeconds)
        cmp     #$04
        bne     GM_MaxisLogo_FadeOut
        jsr     FadeOut
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $32: mating flight over the clouds: Mode 7 ground (WinMatingFlightGfx) with HDMA on M7A/M7D
; (perspective) and COLDATA (sky gradient); actors: flying ant, male, clouds.
GM_ScenarioWon_MatingFlight_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     InitCutscenePpu
        lda     #$07
        sta     BGMODE
        lda     #$00
        sta     M7SEL
        lda     #^TitleTitleAntGfx
        ldy     #.loword(TitleTitleAntGfx)
        jsr     Decompress
        ldy     #.loword(WinCloudsGfx)
        sty     a:ABS16(wDecompSource)
        lda     #^WinCloudsGfx
        sta     a:ABS16(wDecompSource+2)
        ldy     #$4000
        sty     a:ABS16(wDecompDest)
        lda     #$7E
        sta     a:ABS16(wDecompDest+2)
        jsl     Far_LzssDecompressUnchecked
        ldx     #$4000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^WinMatingFlightGfx
        ldy     #.loword(WinMatingFlightGfx)
        jsr     Decompress
        jsr     ExpandMode7Buffer
        ldx     #$8000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^MatingFlightPalette
        ldy     #.loword(MatingFlightPalette)
        jsr     DmaPalette512
        stz     z:UIDP(wMode7Angle)
        ldy     #$0040
        sty     z:UIDP(wPointX)
        sty     z:UIDP(wPointY)
        lda     #$40
        sta     M7X
        lda     #$00
        sta     M7X
        lda     #$40
        sta     M7Y
        lda     #$00
        sta     M7Y
        stz     M7B
        stz     M7B
        stz     M7C
        stz     M7C
        ldy     #$FF90
        sty     z:UIDP(wBG1VOfsShadow)
        ldy     #$0020
        sty     z:UIDP(wBG1HOfsShadow)
        ldx     #$00A0
        ldy     #$00A0
        lda     #ACTOR_KIND_MATING_FLIGHT_ANT
        jsl     SpawnActor
        ldx     #$00E0
        ldy     #$00A0
        lda     #ACTOR_KIND_MATING_FLIGHT_MALE
        jsl     SpawnActor
        ldx     #$0000
        ldy     #$0000
        lda     #ACTOR_KIND_MATING_FLIGHT_CLOUDS
        jsl     SpawnActor
        lda     #$00
        sta     CGWSEL
        lda     #$7F
        sta     CGADSUB
        jsr     SetupMatingFlightHdma
        jsr     EnableNmi
        jsr     FadeIn
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $33: scroll BG1 up and move the Mode 7 centre (M7Y = wPointY) one px a frame for 10 s, fade out.
GM_ScenarioWon_MatingFlight:  jsr     WaitFrame
        lda     z:UIDP(wBG1VOfsShadow)
        bne     @noBorrow
        dec     z:UIDP(wBG1VOfsShadow+1)
@noBorrow:  dec     z:UIDP(wBG1VOfsShadow)
        lda     z:UIDP(wPointY)
        bne     @noBorrow2
        dec     z:UIDP(wPointY+1)
@noBorrow2:  dec     z:UIDP(wPointY)
        lda     z:UIDP(wPointY)
        sta     M7Y
        lda     z:UIDP(wPointY+1)
        sta     M7Y
        lda     z:UIDP(wClockSeconds)
        cmp     #$0A
        bcc     GM_ScenarioWon_MatingFlight
        jsr     FadeOut
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; HDMA channels 1-3: M7A and M7D (2 regs write-twice) and COLDATA, tables in bank $01.
SetupMatingFlightHdma:  stz     HDMAEN
        lda     #$02
        sta     DMAP1
        lda     #$1B
        sta     BBAD1
        ldx     #.loword(MatingFlightM7AHdma)
        stx     A1TL1
        lda     #^MatingFlightM7AHdma
        sta     A1B1
        sta     DASB1
        lda     #$02
        sta     DMAP2
        lda     #$1E
        sta     BBAD2
        ldx     #.loword(MatingFlightM7DHdma)
        stx     A1TL2
        lda     #^MatingFlightM7DHdma
        sta     A1B2
        sta     DASB2
        lda     #$00
        sta     DMAP3
        lda     #$32
        sta     BBAD3
        ldx     #.loword(MatingFlightColdataHdma)
        stx     A1TL3
        lda     #^MatingFlightColdataHdma
        sta     A1B3
        sta     DASB3
        lda     #$0E
        sta     HDMAEN
        rts

; ----------------------------------------------------------------------------
; mode $0C: title backdrop (BG1 and BG2 scrolled 32 px down) for the flying-ant part of the story.
GM_Story_TitleAnt_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     InitCutscenePpu
        lda     #^TitleMountainsGfx
        ldy     #.loword(TitleMountainsGfx)
        jsr     Decompress
        ldx     #$4000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^TitleMountainsTilemap
        ldy     #.loword(TitleMountainsTilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7000
        jsr     DmaToVram
        lda     #^TitleSimantLogoGfx
        ldy     #.loword(TitleSimantLogoGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$2000
        jsr     DmaToVram
        lda     #^TitleLogoTilemap
        ldy     #.loword(TitleLogoTilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7800
        jsr     DmaToVram
        lda     #^TitleTitleAntGfx
        ldy     #.loword(TitleTitleAntGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^TitlePalette
        ldy     #.loword(TitlePalette)
        jsr     DmaPalette512
        ldy     #$0020
        sty     z:UIDP(wBG1VOfsShadow)
        sty     z:UIDP(wBG2VOfsShadow)
        lda     #$02
        sta     CGWSEL
        lda     #$61
        sta     CGADSUB
        lda     #$11
        sta     TM
        lda     #$00
        sta     TS
        lda     #ACTOR_KIND_CUTSCENE_SKIP
        jsl     SpawnActor
        jsr     EnableNmi
        jsr     FadeIn
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $0D: pan the backdrop up 32 px (one px per 3 frames), launch the title flying ant, then fade
; the logo layer in via TS (?).
GM_Story_TitleAnt:  lda     #$02
        jsr     WaitSeconds
        lda     #$1F
        sta     z:UIDP(wLoopCounter)
@panLoop:  jsr     WaitFrame
        jsr     WaitFrame
        jsr     WaitFrame
        lda     z:UIDP(wBG1VOfsShadow)
        bne     @noBorrow
        dec     z:UIDP(wBG1VOfsShadow+1)
@noBorrow:  dec     z:UIDP(wBG1VOfsShadow)
        lda     z:UIDP(wBG2VOfsShadow)
        bne     @noBorrow2
        dec     z:UIDP(wBG2VOfsShadow+1)
@noBorrow2:  dec     z:UIDP(wBG2VOfsShadow)
        dec     z:UIDP(wLoopCounter)
        bpl     @panLoop
        ldx     #$00F0
        ldy     #$00B0
        lda     #ACTOR_KIND_TITLE_FLYING_ANT
        jsl     SpawnActor
        lda     #$03
        jsr     WaitSeconds
        lda     #$0C
        sta     TS
        lda     #$1E
        jsr     WaitFrameOffset
        lda     #$00
        sta     TS
        lda     #$15
        sta     TM
        lda     #$1E
        jsr     WaitFrameOffset
        lda     #$03
        jsr     WaitSeconds
        jsr     FadeOut
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $30-$35: scenario-won cutscene, a mating flight ("MARRIGE" in the debug menu, from Japanese kekkon hikou, nuptial flight): giant ant over the yard (mode 7)
GM_ScenarioWon_Init:  stz     APUIO0
        stz     APUIO1
        stz     APUIO2
        stz     APUIO3
        lda     #$04
        jsr     WaitFrames
        jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        lda     #$00
        sta     a:ABS16(wSoundSet)
        ldx     #$0A00
        jsl     SoundEntry_LoadSet
        jsr     InitCutscenePpu
        lda     #$06
        jsl     f:PlayMusic
        lda     #$07
        sta     BGMODE
        lda     #$80
        sta     M7SEL
        stz     z:UIDP(wMode7Angle)
        ldy     #$0080
        sty     z:UIDP(wPointX)
        ldy     #$0040
        sty     z:UIDP(wPointY)
        lda     #^IntroYardMode7Gfx
        ldy     #.loword(IntroYardMode7Gfx)
        jsr     Decompress
        ldx     #$8000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^WinGiantAntGfx
        ldy     #.loword(WinGiantAntGfx)
        jsr     Decompress
        ldy     #.loword(WinGiantAntWingsGfx)
        sty     a:ABS16(wDecompSource)
        lda     #^WinGiantAntWingsGfx
        sta     a:ABS16(wDecompSource+2)
        ldy     #$4000
        sty     a:ABS16(wDecompDest)
        lda     #$7E
        sta     a:ABS16(wDecompDest+2)
        jsl     Far_LzssDecompressUnchecked
        ldx     #$4000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^YardFlightPalette
        ldy     #.loword(YardFlightPalette)
        jsr     DmaPalette512
        ldy     #$0080
        sty     z:UIDP(wRatioA)
        ldy     #$0080
        sty     z:UIDP(wRatioB)
        ldy     #$0100
        sty     z:UIDP(wRatioC)
        jsl     f:Mode7_SetZoom
        jsl     f:Mode7_SetMatrix
        lda     #ACTOR_KIND_MODE7_ZOOM
        jsl     SpawnActor
        ldx     #$0080
        ldy     #$00C0
        lda     #ACTOR_KIND_WIN_GIANT_ANT
        jsl     SpawnActor
        ldx     #$0010
        ldy     #$FFF8
        lda     #ACTOR_KIND_WIN_HORIZON_BAND
        jsl     SpawnActor
        jsr     EnableNmi
        jsr     FadeIn
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $31: zoom (wRatioC += 6 a frame) until wClockSeconds = 5, fade out.
GM_ScenarioWon_FadeOut:  jsr     WaitFrame
        rep     #$20
        .a16
        lda     z:UIDP(wRatioC)
        clc
        adc     #$0006
        sta     z:UIDP(wRatioC)
        sep     #$20
        .a8
        lda     z:UIDP(wClockSeconds)
        cmp     #$05
        bne     GM_ScenarioWon_FadeOut
        jsr     FadeOut
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $06: sunburst + grass ants scene, with caption graphics; spawns the two sunburst ants.
GM_Story_Sunburst_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     InitCutscenePpu
        lda     #^IntroSunburstGfx
        ldy     #.loword(IntroSunburstGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^IntroSunburstTilemap
        ldy     #.loword(IntroSunburstTilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7000
        jsr     DmaToVram
        jsr     LoadCaptionGfx
        lda     #^IntroGrassAntsGfx
        ldy     #.loword(IntroGrassAntsGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^IntroAntSilhouettesGfx
        ldy     #.loword(IntroAntSilhouettesGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$5000
        jsr     DmaToVram
        lda     #^StorySunburstPalette
        ldy     #.loword(StorySunburstPalette)
        jsr     DmaPalette512
        ldx     #$0020
        ldy     #$0040
        lda     #ACTOR_KIND_SUNBURST_ANT_A
        jsl     SpawnActor
        ldx     #$00E0
        ldy     #$0040
        lda     #ACTOR_KIND_SUNBURST_ANT_B
        jsl     SpawnActor
        lda     #ACTOR_KIND_CUTSCENE_SKIP
        jsl     SpawnActor
        jsr     EnableNmi
        jsr     FadeIn
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $07: "For months the workers...", "All this time...", "Now the winged ants..."
GM_Story_Workers:  lda     #$04
        jsr     WaitSeconds
        lda     #$03
        ldy     #.loword(TextEnding_ForMonthsTheWorkers)
        jsr     ShowCaptionWaitSeconds
        jsl     ResetActorSlots
        ldx     #$FFC0
        ldy     #$005F
        lda     #ACTOR_KIND_STORY_WORKER_A
        jsl     SpawnActor
        lda     #ACTOR_KIND_CUTSCENE_SKIP
        jsl     SpawnActor
        lda     #$02
        jsr     WaitSeconds
        lda     #$04
        ldy     #.loword(TextEnding_AllThisTimeThe)
        jsr     ShowCaptionWaitSeconds
        jsl     ResetActorSlots
        ldx     #$0140
        ldy     #$005F
        lda     #ACTOR_KIND_STORY_WORKER_B
        jsl     SpawnActor
        lda     #ACTOR_KIND_CUTSCENE_SKIP
        jsl     SpawnActor
        lda     #$02
        jsr     WaitSeconds
        lda     #$04
        ldy     #.loword(TextEnding_NowTheWingedAnts)
        jsr     ShowCaptionWaitSeconds
        jsr     FadeOut
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $04: opening story: sound set 0, grass scene, music 2.
GM_Story_Init:  stz     APUIO0
        stz     APUIO1
        stz     APUIO2
        stz     APUIO3
        lda     #$04
        jsr     WaitFrames
        jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        lda     #$00
        sta     a:ABS16(wSoundSet)
        ldx     #$0A00
        jsl     SoundEntry_LoadSet
        jsr     LoadStoryGrassScene
        lda     #$02
        jsl     f:PlayMusic
        jsr     EnableNmi
        jsr     FadeIn
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $05: "It is early summer..."
GM_Story_EarlySummer:  lda     #$03
        jsr     WaitSeconds
        lda     #$05
        ldy     #.loword(TextEnding_ItIsEarlySummer)
        jsr     ShowCaptionWaitSeconds
        jsr     FadeOut
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $08: grass scene with the story winged ant.
GM_Story_Scene_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     LoadStoryGrassScene
        ldx     #$0088
        ldy     #$0098
        lda     #ACTOR_KIND_STORY_WINGED_ANT
        jsl     SpawnActor
        jsr     EnableNmi
        jsr     FadeIn
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $09: "Fly away and start..."
GM_Story_FlyAway:  lda     #$03
        jsr     WaitSeconds
        lda     #$05
        ldy     #.loword(TextEnding_FlyAwayAndStart)
        jsr     ShowCaptionWaitSeconds
        jsr     FadeOut
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; Grass scene for the story (IntroGrass gfx/tilemap, grass ants, captions, palette) and a skip actor.
; Screen must be off.
LoadStoryGrassScene:  jsr     InitCutscenePpu
        lda     #^IntroGrassGfx
        ldy     #.loword(IntroGrassGfx)
        jsr     Decompress
        ldx     #$4000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^IntroGrassTilemap
        ldy     #.loword(IntroGrassTilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7000
        jsr     DmaToVram
        jsr     LoadCaptionGfx
        lda     #^IntroGrassAntsGfx
        ldy     #.loword(IntroGrassAntsGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^StoryGrassPalette
        ldy     #.loword(StoryGrassPalette)
        jsr     DmaPalette512
        lda     #ACTOR_KIND_CUTSCENE_SKIP
        jsl     SpawnActor
        rts

; ----------------------------------------------------------------------------
; mode $0A: sunburst with winged ants (colour math: subtract (?) on BG1/2/3).
GM_Story_WingedAnts_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     InitCutscenePpu
        lda     #$00
        sta     CGWSEL
        lda     #$31
        sta     CGADSUB
        lda     #$17
        sta     TM
        lda     #^IntroSunburstGfx
        ldy     #.loword(IntroSunburstGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^IntroSunburstTilemap
        ldy     #.loword(IntroSunburstTilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7000
        jsr     DmaToVram
        jsr     LoadCaptionGfx
        lda     #^IntroWingedAntsGfx
        ldy     #.loword(IntroWingedAntsGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^StorySunburstPalette
        ldy     #.loword(StorySunburstPalette)
        jsr     DmaPalette512
        lda     #ACTOR_KIND_CUTSCENE_SKIP
        jsl     SpawnActor
        jsr     EnableNmi
        jsr     FadeIn
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $0B: "The winged males and..."
GM_Story_WingedMales:  lda     #$01
        jsr     WaitSeconds
        lda     #$02
        ldy     #.loword(TextEnding_TheWingedMalesAnd)
        jsr     ShowCaptionWaitSeconds
        ldx     #$0000
        ldy     #$00A0
        lda     #ACTOR_KIND_WINGED_MALES
        jsl     SpawnActor
        lda     #$01
        jsr     WaitSeconds
        lda     #ACTOR_KIND_COLOR_FADE
        jsl     SpawnActor
        lda     #$02
        jsr     WaitSeconds
        jsr     FadeOut
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $0E: Mode 7 yard flight (IntroYardMode7Gfx); title ant and clouds to VRAM $4000; zoom actor,
; mating-flight ant.
GM_Story_YardFlight_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     InitCutscenePpu
        lda     #$07
        sta     BGMODE
        lda     #$80
        sta     M7SEL
        stz     z:UIDP(wMode7Angle)
        ldy     #$0080
        sty     z:UIDP(wPointX)
        ldy     #$0040
        sty     z:UIDP(wPointY)
        lda     #^IntroYardMode7Gfx
        ldy     #.loword(IntroYardMode7Gfx)
        jsr     Decompress
        ldx     #$8000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^TitleTitleAntGfx
        ldy     #.loword(TitleTitleAntGfx)
        jsr     Decompress
        ldy     #.loword(WinCloudsGfx)
        sty     a:ABS16(wDecompSource)
        lda     #^WinCloudsGfx
        sta     a:ABS16(wDecompSource+2)
        ldy     #$4000
        sty     a:ABS16(wDecompDest)
        lda     #$7E
        sta     a:ABS16(wDecompDest+2)
        jsl     Far_LzssDecompressUnchecked
        ldx     #$4000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^YardFlightPalette
        ldy     #.loword(YardFlightPalette)
        jsr     DmaPalette512
        ldy     #$0080
        sty     z:UIDP(wRatioA)
        ldy     #$0080
        sty     z:UIDP(wRatioB)
        ldy     #$07F0
        sty     z:UIDP(wRatioC)
        jsl     f:Mode7_SetZoom
        jsl     f:Mode7_SetMatrix
        lda     #ACTOR_KIND_MODE7_ZOOM
        jsl     SpawnActor
        ldx     #$00A0
        ldy     #$00A0
        lda     #ACTOR_KIND_MATING_FLIGHT_ANT
        jsl     SpawnActor
        lda     #ACTOR_KIND_CUTSCENE_SKIP
        jsl     SpawnActor
        jsr     EnableNmi
        lda     #$28
        jsr     WaitFrames
        jsr     FadeIn
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $0F: zoom in (wRatioC -= 6 a frame) until wClockSeconds = 6, fade out.
GM_Story_YardFlight:  jsr     WaitFrame
        rep     #$20
        .a16
        lda     z:UIDP(wRatioC)
        sec
        sbc     #$0006
        sta     z:UIDP(wRatioC)
        sep     #$20
        .a8
        lda     z:UIDP(wClockSeconds)
        cmp     #$06
        bne     GM_Story_YardFlight
        jsr     FadeOut
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $34: scenario won, winged-ant picture with captions.
GM_ScenarioWon_WingedAnt_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     InitCutscenePpu
        lda     #^WinGrassGfx
        ldy     #.loword(WinGrassGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^WinGrassTilemap
        ldy     #.loword(WinGrassTilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7000
        jsr     DmaToVram
        jsr     LoadCaptionGfx
        lda     #^WinWingedAntGfx
        ldy     #.loword(WinWingedAntGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^WingedAntPalette
        ldy     #.loword(WingedAntPalette)
        jsr     DmaPalette512
        ldx     #$00F8
        ldy     #$FFC0
        lda     #ACTOR_KIND_WIN_WINGED_ANT
        jsl     SpawnActor
        jsr     EnableNmi
        jsr     FadeIn
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $35: then mode $17
GM_ScenarioWon_WingedAnt:  lda     #$05
        jsr     WaitSeconds
        jsr     FadeOut
        lda     #$17
        sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $12: Mode 7 wing picture drawn into the linear bitmap (wBitmapMode 3); zoom actor and OAM text.
GM_Story_WingZoom_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     InitCutscenePpu
        lda     #$07
        sta     BGMODE
        lda     #$03
        sta     z:UIDP(wBitmapMode)
        lda     #$80
        sta     M7SEL
        stz     z:UIDP(wMode7Angle)
        ldy     #$0040
        sty     z:UIDP(wPointX)
        ldy     #$0040
        sty     z:UIDP(wPointY)
        jsl     PushDataBank7E
        jsl     ClearBitmapBuffer
        jsl     PopDataBank
        ldx     #$8000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^IntroWingMode7Gfx
        ldy     #.loword(IntroWingMode7Gfx)
        jsr     Decompress
        ldx     #$8000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^WingZoomPalette
        ldy     #.loword(WingZoomPalette)
        jsr     DmaPalette512
        ldy     #$0000
        sty     z:UIDP(wRatioA)
        ldy     #$0080
        sty     z:UIDP(wRatioB)
        ldy     #$0800
        sty     z:UIDP(wRatioC)
        jsl     f:Mode7_UpdateView
        jsl     f:Mode7_SetMatrix
        lda     #ACTOR_KIND_WING_ZOOM_MODE7
        jsl     SpawnActor
        lda     #ACTOR_KIND_OAM_TEXT
        jsl     SpawnActor
        lda     #ACTOR_KIND_CUTSCENE_SKIP
        jsl     SpawnActor
        jsr     EnableNmi
        jsr     FadeIn
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $13: rotate (wMode7Angle +1 a frame) and scroll BG1 one px per 4 frames for 10 s, fade out.
GM_Story_WingZoom:  jsr     WaitFrame
        lda     z:UIDP(wFrameCounter)
        and     #$03
        bne     @skipScroll
        lda     z:UIDP(wBG1VOfsShadow)
        bne     @noBorrow
        dec     z:UIDP(wBG1VOfsShadow+1)
@noBorrow:  dec     z:UIDP(wBG1VOfsShadow)
@skipScroll:  inc     z:UIDP(wMode7Angle)
        lda     z:UIDP(wClockSeconds)
        cmp     #$0A
        bne     GM_Story_WingZoom
        jsr     FadeOut
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $10: soil scene for the landing.
GM_Story_Landing_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     LoadStorySoilScene
        jsr     EnableNmi
        jsr     FadeIn
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $11: "Soon after the flight...", "The female lands...", "Her wings fall off..."
GM_Story_Landing:  lda     #$04
        ldy     #.loword(TextEnding_SoonAfterTheFlight)
        jsr     ShowCaptionWaitSeconds
        ldx     #$00E0
        ldy     #$0020
        lda     #ACTOR_KIND_LANDING_QUEEN
        jsl     SpawnActor
        lda     #$03
        ldy     #.loword(TextEnding_TheFemaleLandsNever)
        jsr     ShowCaptionWaitSeconds
        lda     #$03
        ldy     #.loword(TextEnding_HerWingsFallOff)
        jsr     ShowCaptionWaitSeconds
        jsr     FadeOut
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $14: soil scene with the queen shedding her wings.
GM_Story_Colony_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     LoadStorySoilScene
        ldx     #$0080
        ldy     #$0080
        lda     #ACTOR_KIND_QUEEN_SHEDS_WINGS
        jsl     SpawnActor
        jsr     EnableNmi
        jsr     FadeIn
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $15: "Few ant colonies last..."; back to mode 0 (the attract loop restarts at the Maxis logo).
GM_Story_FewColoniesLast:  lda     #$01
        jsr     WaitSeconds
        lda     #$08
        ldy     #.loword(TextEnding_FewAntColoniesLast)
        jsr     ShowCaptionWaitSeconds
        jsr     FadeOut
        stz     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; Soil scene (IntroSoil gfx/tilemap, queen, captions, palette) and a skip actor. Screen must be off.
LoadStorySoilScene:  jsr     InitCutscenePpu
        lda     #^IntroSoilGfx
        ldy     #.loword(IntroSoilGfx)
        jsr     Decompress
        ldx     #$4000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^IntroSoilTilemap
        ldy     #.loword(IntroSoilTilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7000
        jsr     DmaToVram
        jsr     LoadCaptionGfx
        lda     #^IntroQueenGfx
        ldy     #.loword(IntroQueenGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^StorySoilPalette
        ldy     #.loword(StorySoilPalette)
        jsr     DmaPalette512
        lda     #ACTOR_KIND_CUTSCENE_SKIP
        jsl     SpawnActor
        rts

; ----------------------------------------------------------------------------
; mode $36: Full Game ending (ants take over the house): clouds/house, fleeing humans
GM_Ending_Init:  stz     APUIO0
        stz     APUIO1
        stz     APUIO2
        stz     APUIO3
        lda     #$04
        jsr     WaitFrames
        jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        lda     #$0B
        sta     a:ABS16(wSoundSet)
        ldx     #$0A00
        jsl     SoundEntry_LoadSet
        jsr     InitCutscenePpu
        lda     #$06
        jsl     f:PlayMusic
        lda     #^EndingFenceYardGfx
        ldy     #.loword(EndingFenceYardGfx)
        jsr     Decompress
        ldx     #$4000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^Ending1Tilemap
        ldy     #.loword(Ending1Tilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7000
        jsr     DmaToVram
        jsr     LoadCaptionAltGfx
        lda     #^EndingFleeingHumansGfx
        ldy     #.loword(EndingFleeingHumansGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^EndingFenceYardBushesGfx
        ldy     #.loword(EndingFenceYardBushesGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$5000
        jsr     DmaToVram
        lda     #^EndingPalette
        ldy     #.loword(EndingPalette)
        jsr     DmaPalette512
        ldx     #$0030
        ldy     #$0090
        lda     #ACTOR_KIND_ENDING_BUSHES
        jsl     SpawnActor
        ldx     #$0010
        ldy     #$0090
        lda     #ACTOR_KIND_ENDING_FLEEING_DOG
        jsl     SpawnActor
        ldx     #$0010
        ldy     #$0090
        lda     #ACTOR_KIND_ENDING_FLEEING_BOY
        jsl     SpawnActor
        ldx     #$0010
        ldy     #$0090
        lda     #ACTOR_KIND_ENDING_FLEEING_WOMAN
        jsl     SpawnActor
        ldx     #$0010
        ldy     #$0090
        lda     #ACTOR_KIND_ENDING_FLEEING_MAN
        jsl     SpawnActor
        jsr     EnableNmi
        jsr     FadeIn
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $37: "Yuck, ants!", "They've taken over..."
GM_Ending_YuckAnts:  lda     #$01
        jsr     WaitSeconds
        lda     #$01
        ldy     #.loword(TextEnding_YuckAnts)
        jsr     ShowCaptionWaitSeconds
        lda     #$04
        ldy     #.loword(TextEnding_TheyVeTakenOver)
        jsr     ShowCaptionWaitSeconds
        jsr     FadeOut
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $38: house at dusk; the house-darken actor dims it. Note it steps wMainMode before fading in.
GM_Ending_Flames_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     InitCutscenePpu
        lda     #$02
        sta     CGWSEL
        lda     #$41
        sta     CGADSUB
        lda     #$07
        sta     TM
        lda     #$10
        sta     TS
        lda     #^EndingHouseOnHillGfx
        ldy     #.loword(EndingHouseOnHillGfx)
        jsr     Decompress
        ldx     #$3000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^Ending2Tilemap
        ldy     #.loword(Ending2Tilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7000
        jsr     DmaToVram
        jsr     LoadCaptionAltGfx
        lda     #^EndingHouseDarkenMasksSmallGfx
        ldy     #.loword(EndingHouseDarkenMasksSmallGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^EndingHouseDarkenMasksGfx
        ldy     #.loword(EndingHouseDarkenMasksGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$5000
        jsr     DmaToVram
        lda     #^EndingFlamesPalette
        ldy     #.loword(EndingFlamesPalette)
        jsr     DmaPalette512
        ldx     #$0078
        ldy     #$0080
        lda     #ACTOR_KIND_ENDING_HOUSE_DARKEN
        jsl     SpawnActor
        inc     z:UIDP(wMainMode)
        jsr     EnableNmi
        jsr     FadeIn
        rts

; ----------------------------------------------------------------------------
; mode $39: "We did it!", "We drove them out..."
GM_Ending_WeDidIt:  lda     #$07
        jsr     WaitSeconds
        lda     #$01
        ldy     #.loword(TextEnding_WeDidIt)
        jsr     ShowCaptionWaitSeconds
        lda     #$04
        ldy     #.loword(TextEnding_WeDroveThemOut)
        jsr     ShowCaptionWaitSeconds
        jsr     FadeOut
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $3A: giant ants scene (mosaic fade in) for the Full Game ending.
GM_Ending_Palette:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     LoadGiantAntsScene
        lda     #$1E
        ldy     #$F200
        jsr     DmaPalette512
        jsr     EnableNmi
        jsr     FadeInMosaic
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $3B: "No one can stop...", "This will be a..."; then mode $40
GM_Ending_NoOneCanStop:  lda     #$04
        jsr     WaitSeconds
        lda     #$02
        ldy     #.loword(TextEnding_NoOneCanStop)
        jsr     ShowCaptionWaitSeconds
        lda     #$04
        ldy     #.loword(TextEnding_ThisWillBeA)
        jsr     ShowCaptionWaitSeconds
        jsr     StopMusicAndFadeOutMosaic
        lda     #$40
        sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $3C: lose: giant ants scene, music 4, mosaic fade in.
GM_Lose_Init:  stz     APUIO0
        stz     APUIO1
        stz     APUIO2
        stz     APUIO3
        lda     #$04
        jsr     WaitFrames
        jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        lda     #$00
        sta     a:ABS16(wSoundSet)
        ldx     #$0A00
        jsl     SoundEntry_LoadSet
        jsr     LoadGiantAntsScene
        lda     #ACTOR_KIND_CUTSCENE_SKIP
        jsl     SpawnActor
        lda     #$04
        jsl     f:PlayMusic
        lda     #$1E
        ldy     #$F000
        jsr     DmaPalette512
        jsr     EnableNmi
        jsr     FadeInMosaic
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $3D: "Ha ha ha ha"; back to the main menu
GM_Lose_HaHaHa:  lda     #$05
        jsr     WaitSeconds
        lda     #$08
        ldy     #.loword(TextEnding_HaHaHaHa)
        jsr     ShowCaptionWaitSeconds
        jsr     StopMusicAndFadeOutMosaic
        lda     #$16
        sta     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; Giant ants scene (ant swarm, Ending3 tilemap, giant ants front/back, captions) and its three
; "ha ha" actors. Caller loads the palette. Screen must be off.
LoadGiantAntsScene:  jsr     InitCutscenePpu
        lda     #^EndingAntSwarmGfx
        ldy     #.loword(EndingAntSwarmGfx)
        jsr     Decompress
        ldx     #$4000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^Ending3Tilemap
        ldy     #.loword(Ending3Tilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7000
        jsr     DmaToVram
        jsr     LoadCaptionGfx
        lda     #^EndingGiantAntsGfx
        ldy     #.loword(EndingGiantAntsGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^EndingGiantAntsFrontGfx
        ldy     #.loword(EndingGiantAntsFrontGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$5000
        jsr     DmaToVram
        lda     #ACTOR_KIND_HA_HA_CONTROLLER
        jsl     SpawnActor
        ldx     #$00C0
        ldy     #$0040
        lda     #ACTOR_KIND_HA_HA_GIANT_ANT_A
        jsl     SpawnActor
        ldx     #$0040
        ldy     #$00C0
        lda     #ACTOR_KIND_HA_HA_GIANT_ANT_B
        jsl     SpawnActor
        rts

; ----------------------------------------------------------------------------
; mode $3E: sky landscape with smoke
GM_Autumn_Init:  stz     APUIO0
        stz     APUIO1
        stz     APUIO2
        stz     APUIO3
        lda     #$04
        jsr     WaitFrames
        jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        lda     #$0B
        sta     a:ABS16(wSoundSet)
        ldx     #$0A00
        jsl     SoundEntry_LoadSet
        jsr     InitCutscenePpu
        lda     #$04
        jsl     f:PlayMusic
        lda     #$62
        sta     OBSEL
        lda     #^EndingWinterNightGfx
        ldy     #.loword(EndingWinterNightGfx)
        jsr     Decompress
        ldx     #$4000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^Ending4Tilemap
        ldy     #.loword(Ending4Tilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7000
        jsr     DmaToVram
        jsr     LoadCaptionGfx
        lda     #^EndingFallingSnowGfx
        ldy     #.loword(EndingFallingSnowGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^AutumnPalette
        ldy     #.loword(AutumnPalette)
        jsr     DmaPalette512
        ldy     #$FFE0
        sty     z:UIDP(wBG1VOfsShadow)
        sty     z:UIDP(wSpriteScrollY)
        lda     #ACTOR_KIND_SMOKE_SPAWNER
        jsl     SpawnActor
        jsr     EnableNmi
        jsr     FadeIn
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $3F: "Autumn has ended", "And winter has arrived", "The ants have finished..."
GM_Autumn:  lda     #$01
        jsr     WaitSeconds
        lda     #$02
        ldy     #.loword(TextEnding_AutumnHasEnded)
        jsr     ShowCaptionWaitSeconds
        lda     #$02
        ldy     #.loword(TextEnding_AndWinterHasArrived)
        jsr     ShowCaptionWaitSeconds
        stz     z:UIDP(wLoopCounter)
@scrollLoop:  jsr     WaitFrame
        jsr     WaitFrame
        jsr     WaitFrame
        inc     z:UIDP(wBG1VOfsShadow)
        bne     @noCarry
        inc     z:UIDP(wBG1VOfsShadow+1)
@noCarry:  inc     z:UIDP(wSpriteScrollY)
        bne     @noCarry2
        inc     z:UIDP(wSpriteScrollY+1)
@noCarry2:  inc     z:UIDP(wLoopCounter)
        lda     z:UIDP(wLoopCounter)
        cmp     #$80
        bne     @scrollLoop
        lda     #$05
        ldy     #.loword(TextEnding_TheAntsHaveFinished)
        jsr     ShowCaptionWaitSeconds
        jsr     StopMusicAndFadeOut
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $40: credits: Mode 7 (wBitmapMode 3) text pages, music 2; wCurrentMessage = page counter.
GM_Credits_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     ResetPpuState
        lda     #$01
        sta     TM
        jsr     SetBgMapAddrs
        lda     #$A2
        sta     OBSEL
        jsr     SetObjSizeTable
        lda     #$07
        sta     BGMODE
        lda     #$03
        sta     z:UIDP(wBitmapMode)
        lda     #^AutumnPalette
        ldy     #.loword(AutumnPalette)
        jsr     DmaPalette512
        ldy     #$0040
        sty     z:UIDP(wPointX)
        ldy     #$0040
        sty     z:UIDP(wPointY)
        stz     z:UIDP(wCurrentMessage)
        jsr     EnableNmi
        lda     #$02
        jsl     f:PlayMusic
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $41: the 24 credit pages in order, then next mode.
GM_Credits:  ldy     #.loword(TextEnding_Credits)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_OriginalGameDesignWill)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_ProducerDonWalters)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_ProductManagerBeckieO)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_LeadTesterRogerJohnsen)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_TestingSupervisorAlanBarton)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_AdditionalTestingMannyGranil)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_ArtDirectorJennyMartin)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_ArtworkSusieGreene)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_DocumentationMichaelBremer)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_DocumentationDesignLayoutVer)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_ContributionsToTheManual)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_PublicRelationsLoisTilles)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_ConversionTomcatSystems)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_ProgrammersRyouichiOokuboTak)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_SoundProgrammerKazunariMimur)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_ComposerTakaneOokubo)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_GraphicDesignKenKasahara)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_GraphicDesignYuichiroKomoriy)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_SpecialThanksJeffBraun)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_SpecialThanksKimVincent)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_SpecialThanksSamPoole)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_SpecialThanksMikePerry)
        jsr     ShowCreditsPage
        ldy     #.loword(TextEnding_SpecialThanksKojiHiguchi)
        jsr     ShowCreditsPage
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; Y = text (bank $01). Screen off, clear the bitmap, print the page in colour wCurrentMessage+1 with
; width $7F, spawn camera actor CreditsCameraKinds[wCurrentMessage] (cycles through 7) and wait until
; it has freed itself. Steps wCurrentMessage mod 7.
ShowCreditsPage:  phy
        jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        lda     z:UIDP(wCurrentMessage)
        inc     a
        sta     a:ABS16(wTextColor)
        jsr     ClearBuffer7E2000
        ldx     #$0000
        ply
        lda     #$7F
        jsl     PrintWrappedText
        ldx     #$8000
        ldy     #$0000
        jsr     DmaToVram
        lda     #$00
        xba
        lda     z:UIDP(wCurrentMessage)
        tay
        lda     CreditsCameraKinds,y
        jsl     SpawnActor
        jsr     EnableNmi
        jsr     WaitActorsGone
        inc     z:UIDP(wCurrentMessage)
        lda     z:UIDP(wCurrentMessage)
        cmp     #$07
        bcc     @done
        stz     z:UIDP(wCurrentMessage)
@done:  rts

; ----------------------------------------------------------------------------
CreditsCameraKinds:
        .byte   ACTOR_KIND_CREDITS_CAM1
        .byte   ACTOR_KIND_CREDITS_CAM2
        .byte   ACTOR_KIND_CREDITS_CAM3
        .byte   ACTOR_KIND_CREDITS_CAM4
        .byte   ACTOR_KIND_CREDITS_CAM5
        .byte   ACTOR_KIND_CREDITS_CAM6
        .byte   ACTOR_KIND_CREDITS_CAM7
; mode $42: title backdrop, forest, "The End"
GM_TheEnd_Init:  jsr     DisableNmi
        lda     #$80
        sta     INIDISP
        jsr     InitCutscenePpu
        lda     #$06
        sta     BG34NBA
        lda     #$72
        sta     BG1SC
        lda     #^TitleMountainsGfx
        ldy     #.loword(TitleMountainsGfx)
        jsr     Decompress
        ldx     #$4000
        ldy     #$0000
        jsr     DmaToVram
        lda     #^TitleMountainsTilemap
        ldy     #.loword(TitleMountainsTilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7000
        jsr     DmaToVram
        lda     #^EndingTheEndForestGfx
        ldy     #.loword(EndingTheEndForestGfx)
        jsr     Decompress
        ldx     #$4000
        ldy     #$2000
        jsr     DmaToVram
        lda     #^EndingTheEndForestMapGfx
        ldy     #.loword(EndingTheEndForestMapGfx)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7400
        jsr     DmaToVram
        lda     #^TitleSimantLogoGfx
        ldy     #.loword(TitleSimantLogoGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$6000
        jsr     DmaToVram
        lda     #^TitleLogoTilemap
        ldy     #.loword(TitleLogoTilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7800
        jsr     DmaToVram
        lda     #^EndingTheEndGfx
        ldy     #.loword(EndingTheEndGfx)
        jsr     Decompress
        ldx     #$2000
        ldy     #$4000
        jsr     DmaToVram
        lda     #^TitlePalette
        ldy     #.loword(TitlePalette)
        jsr     DmaPalette512
        lda     #$02
        sta     CGWSEL
        lda     #$61
        sta     CGADSUB
        lda     #$15
        sta     TM
        lda     #$00
        sta     TS
        lda     #ACTOR_KIND_THE_END_TEXT
        jsl     SpawnActor
        jsr     EnableNmi
        jsr     FadeIn
        inc     z:UIDP(wMainMode)
        rts

; ----------------------------------------------------------------------------
; mode $43: blend the forest in and out (TS), scroll up 128+30 px, then "THE END" letters; hangs here
; for good (reset to leave).
GM_TheEnd:  lda     #$05
        jsr     WaitSeconds
        lda     #$11
        sta     TM
        lda     #$0C
        sta     TS
        lda     #$1E
        jsr     WaitFrameOffset
        lda     #$00
        sta     TS
        lda     #$1E
        jsr     WaitFrameOffset
        lda     #$7F
        jsr     ScrollBG1Slowly
        lda     #$1E
        jsr     ScrollBG1Slowly
        lda     #$03
        jsr     WaitSeconds
        ldx     #$0098
        ldy     #$00C0
        lda     #ACTOR_KIND_THE_END_LETTERS
        jsl     SpawnActor
TheEnd_Hang:  bra     TheEnd_Hang
; A = count-1: scroll BG1 up one px per 3 frames, A+1 times. Uses wLoopCounter.
ScrollBG1Slowly:  sta     z:UIDP(wLoopCounter)
@loop:  jsr     WaitFrame
        jsr     WaitFrame
        jsr     WaitFrame
        inc     z:UIDP(wBG1VOfsShadow)
        bne     @noCarry
        inc     z:UIDP(wBG1VOfsShadow+1)
@noCarry:  dec     z:UIDP(wLoopCounter)
        bpl     @loop
        rts

