; UI actor (sprite object) system: UpdateActors, SpawnActor, ActorHandlerTable.
; Run the handler of every live actor record ($0600 up to wActorsEnd, ACTOR_SIZE bytes each) with X = the
; record and DB = $04, then trim wActorsEnd. Called once per frame (from the NMI task).
UpdateActors:
        phb
        lda     #$04
        pha
        plb
        ldx     #$0600
        bra     @Skip2
@Loop:  lda     a:ACTOR_KIND,x
        beq     @Skip
        xba
        lda     #$00
        xba
        asl     a
        tay
        rep     #$20
        .a16
        lda     ActorHandlerTable,y
        sta     z:UIDP(wActorVector)
        sep     #$20
        .a8
        jsr     JumpVector82
@Skip:  rep     #$20
        .a16
        txa
        clc
        adc     #$0014
        tax
        sep     #$20
@Skip2:  .a8
        cpx     z:UIDP(wActorsEnd)
        bcc     @Loop
        jsr     TrimActorHighWater
        plb
        rtl
; In: X = wActorsEnd. Lower wActorsEnd past trailing free slots (never below $0600).
TrimActorHighWater:  rep     #$20
@Loop:  .a16
        txa
        sec
        sbc     #$0014
        tax
        cpx     #$05EC
        beq     @Skip
        sep     #$20
        .a8
        lda     a:ACTOR_KIND,x
        rep     #$20
        .a16
        beq     @Loop
@Skip:  txa
        clc
        adc     #$0014
        tax
        stx     z:UIDP(wActorsEnd)
        sep     #$20
        .a8
        rts

; ----------------------------------------------------------------------------
; Free all actors (wActorsEnd = $0600; the records themselves are not cleared).
ResetActorSlots:
        ldy     #$0600
        sty     z:UIDP(wActorsEnd)
        rtl
; ----------------------------------------------------------------------------
; Put a new actor of kind A at (X, Y) in the first free slot ($0600-$0AFF). Clears height, state, frame
; and timer; sets ACTOR_ATTR/ACTOR_TILE from SpriteKindAttrs/Ptrs[kind]; raises wActorsEnd if needed.
; Out: X = the record. If all 64 slots are full nothing is spawned and X = $0B00.
; Uses wSpriteX/Y/Tile as scratch.
SpawnActor:
        stx     z:UIDP(wSpriteX)
        sty     z:UIDP(wSpriteY)
        sta     z:UIDP(wSpriteTile)
        ldx     #$0600
@Loop:  cpx     #$0AFF
        bcs     @Return
        cpx     z:UIDP(wActorsEnd)
        bcs     @Skip
        lda     a:ACTOR_KIND,x
        beq     @Skip
        rep     #$20
        .a16
        txa
        clc
        adc     #$0014
        tax
        sep     #$20
        .a8
        bra     @Loop
@Skip:  rep     #$20
        .a16
        lda     z:UIDP(wSpriteX)
        sta     a:ACTOR_X,x
        lda     z:UIDP(wSpriteY)
        sta     a:ACTOR_Y,x
        sep     #$20
        .a8
        lda     z:UIDP(wSpriteTile)
        sta     a:ACTOR_KIND,x
        stz     a:ACTOR_HEIGHT,x
        stz     a:ACTOR_STATE,x
        stz     a:ACTOR_FRAME,x
        stz     a:ACTOR_TIMER,x
        txy
        lda     #$00
        xba
        lda     z:UIDP(wSpriteTile)
        tax
        lda     SpriteKindAttrs,x
        sta     ACTOR_ATTR,y
        rep     #$20
        .a16
        txa
        asl     a
        tax
        lda     SpriteKindTiles,x
        sta     ACTOR_TILE,y
        sep     #$20
        .a8
        tyx
        cpx     z:UIDP(wActorsEnd)
        bcc     @Return
        rep     #$20
        .a16
        txa
        clc
        adc     #$0014
        sta     z:UIDP(wActorsEnd)
        sep     #$20
@Return:  .a8
        rtl
; Actor handlers, indexed by ACTOR_KIND (word table; called with X = actor record, D=$0100).
ActorHandlerTable:
        .addr   ActorProc_00_None ; $00
        .addr   ActorProc_01_CutsceneSkip ; $01
        .addr   ActorProc_02_Cursor ; $02
        .addr   ActorProc_03_SurfaceOverviewFrame ; $03
        .addr   ActorProc_04_BlackNestOverviewFrame ; $04
        .addr   ActorProc_05_RedNestOverviewFrame ; $05
        .addr   ActorProc_06_SurfaceMiniMap ; $06
        .addr   ActorProc_07_BlackNestMiniMap ; $07
        .addr   ActorProc_08_RedNestMiniMap ; $08
        .addr   ActorProc_09_SmallBubble ; $09
        .addr   ActorProc_0A_RainbowBubble ; $0A
        .addr   ActorProc_0B_BigBubble ; $0B
        .addr   ActorProc_0C_ButterflyShadowed ; $0C
        .addr   ActorProc_0D_UnusedBigFlyer ; $0D
        .addr   ActorProc_0E_UnusedCrawler ; $0E
        .addr   ActorProc_0F_Beetle ; $0F
        .addr   ActorProc_10_Butterfly ; $10
        .addr   ActorProc_11_Hornet ; $11
        .addr   ActorProc_12_StinkBug ; $12
        .addr   ActorProc_12_StinkBug ; $13
        .addr   ActorProc_14_ScentEraser ; $14
        .addr   ActorProc_10_Butterfly ; $15
        .addr   ActorProc_0A_RainbowBubble ; $16
        .addr   ActorProc_17_Firefly ; $17
        .addr   ActorProc_18_MatingFlightAnt ; $18
        .addr   ActorProc_19_MatingFlightMale ; $19
        .addr   ActorProc_1A_MatingFlightClouds ; $1A
        .addr   ActorProc_1B_Cockroach ; $1B
        .addr   ActorProc_1C_HouseBug ; $1C
        .addr   ActorProc_1D_YellowAnt ; $1D
        .addr   ActorProc_1E_Spider ; $1E
        .addr   ActorProc_1F_OverviewSpider ; $1F
        .addr   ActorProc_20_PanelColourCycle ; $20
        .addr   ActorProc_21_CastePanelSoldiers ; $21
        .addr   ActorProc_22_CastePanelWorkers ; $22
        .addr   ActorProc_23_CastePanelBreeders ; $23
        .addr   ActorProc_24_BehaviorPanelForagers ; $24
        .addr   ActorProc_25_BehaviorPanelDiggers ; $25
        .addr   ActorProc_26_BehaviorPanelNurse ; $26
        .addr   ActorProc_27_BehaviorModeOn ; $27
        .addr   ActorProc_28_CasteModeOn ; $28
        .addr   ActorProc_29_BehaviorModeOff ; $29
        .addr   ActorProc_2A_CasteModeOff ; $2A
        .addr   ActorProc_2B_PanelExitButton ; $2B
        .addr   ActorProc_2C_PanelSlider ; $2C
        .addr   ActorProc_2D_MenuHotspots ; $2D
        .addr   ActorProc_2E_MowerScene ; $2E
        .addr   ActorProc_2F_HumanScene ; $2F
        .addr   ActorProc_30_HouseSectionCursor ; $30
        .addr   ActorProc_31_HouseIcon ; $31
        .addr   ActorProc_32_ViewIcon ; $32
        .addr   ActorProc_33_RainSplash ; $33
        .addr   ActorProc_34_RainSplashQueue ; $34
        .addr   ActorProc_35_Antlion ; $35
        .addr   ActorProc_36_EventPopup ; $36
        .addr   ActorProc_37_Map0PaletteCycle ; $37
        .addr   ActorProc_38_HouseRainDrop ; $38
        .addr   ActorProc_39_HouseRainSpawner ; $39
        .addr   ActorProc_3A_HouseCat ; $3A
        .addr   ActorProc_3B_HouseBird ; $3B
        .addr   ActorProc_3C_WaveHdma ; $3C
        .addr   ActorProc_3D_Footsteps ; $3D
        .addr   ActorProc_3E_Footprint ; $3E
        .addr   ActorProc_3F_ScenarioBox ; $3F
        .addr   ActorProc_40_ScenarioCursor ; $40
        .addr   ActorProc_41_Stomper ; $41
        .addr   ActorProc_42_ShoePrint ; $42
        .addr   ActorProc_43_HouseNestMarker ; $43
        .addr   ActorProc_44_CellPuff ; $44
        .addr   ActorProc_45_CellPuffQueue ; $45
        .addr   ActorProc_46_OverviewRainDrop ; $46
        .addr   ActorProc_47_OverviewRainSpawner ; $47
        .addr   ActorProc_48_MowerCloseUp ; $48
        .addr   ActorProc_49_MowerOverview ; $49
        .addr   ActorProc_4A_MowerOverviewEngine ; $4A
        .addr   ActorProc_4B_HumanHand ; $4B
        .addr   ActorProc_4C_WinWingedAnt ; $4C
        .addr   ActorProc_4D_EndingHouseDarken ; $4D
        .addr   ActorProc_4E_HaHaController ; $4E
        .addr   ActorProc_4F_HaHaGiantAntA ; $4F
        .addr   ActorProc_50_HaHaGiantAntB ; $50
        .addr   ActorProc_51_EndingFleeingMan ; $51
        .addr   ActorProc_52_EndingFleeingWoman ; $52
        .addr   ActorProc_53_EndingFleeingBoy ; $53
        .addr   ActorProc_54_EndingFleeingDog ; $54
        .addr   ActorProc_55_EndingBushes ; $55
        .addr   ActorProc_56_SaveAnim ; $56
        .addr   ActorProc_57_Mode7Zoom ; $57
        .addr   ActorProc_58_WinGiantAnt ; $58
        .addr   ActorProc_59_SaveProgressBar ; $59
        .addr   ActorProc_5A_SunburstAntA ; $5A
        .addr   ActorProc_5B_SunburstAntB ; $5B
        .addr   ActorProc_5C_StoryWorkerA ; $5C
        .addr   ActorProc_5D_StoryWorkerB ; $5D
        .addr   ActorProc_5E_StoryWingedAnt ; $5E
        .addr   ActorProc_5F_WingedMales ; $5F
        .addr   ActorProc_60_LandingQueen ; $60
        .addr   ActorProc_61_QueenShedsWings ; $61
        .addr   ActorProc_62_Mode7Refresh ; $62
        .addr   ActorProc_63_TitleFlyingAnt ; $63
        .addr   ActorProc_64_WingZoomMode7 ; $64
        .addr   ActorProc_65_OamText ; $65
        .addr   ActorProc_66_FlyAwayQueue ; $66
        .addr   ActorProc_67_FlyAwayBreeder ; $67
        .addr   ActorProc_68_SmokeSpawner ; $68
        .addr   ActorProc_69_SmokePuff ; $69
        .addr   ActorProc_6A_ColorFade ; $6A
        .addr   ActorProc_6B_CreditsCam1 ; $6B
        .addr   ActorProc_6C_CreditsCam2 ; $6C
        .addr   ActorProc_6D_CreditsCam3 ; $6D
        .addr   ActorProc_6E_CreditsCam4 ; $6E
        .addr   ActorProc_6F_CreditsCam5 ; $6F
        .addr   ActorProc_70_CreditsCam6 ; $70
        .addr   ActorProc_71_CreditsCam7 ; $71
        .addr   ActorProc_72_TheEndLetters ; $72
        .addr   ActorProc_73_TheEndText ; $73
        .addr   ActorProc_74_WinHorizonBand ; $74
