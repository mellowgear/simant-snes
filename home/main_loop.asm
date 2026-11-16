; ResetMain, MainLoop and GameModeTable: the front end runs one handler per frame, indexed by wMainMode
; (D=$0100, so `lda $0B` / `sta $0B` in the handlers is wMainMode).

; ----------------------------------------------------------------------------
; Second half of reset (from Reset, D=$0000, SP=$03FF). Makes MainLoop task slot 2 (stack
; $04FF), then InitGameState and enables NMI. The reset code itself becomes slot 0: its SP is
; saved by the first NMI and never resumed, so IdleForever only spins until then.
; Slot 4 (SimThread) is added later by the play views; with both active, NMI alternates
; the two tasks every frame.
ResetMain:
        ldy     #$0002
        sty     z:DP0(wTaskCount)
        lda     #$00
        ldx     #.loword(MainLoop)
        jsr     CreateTask
        lda     #$01
        xba
        lda     #$00
        tcd
        cli
        jsr     InitGameState
        jsr     EnableNmi
; reset tail: spin forever, game runs from NMI
IdleForever:  bra     IdleForever
; Task 2: forever call GameModeTable[wMainMode]. Each handler returns (or waits for NMI
; inside, see wait.asm); modes advance by writing wMainMode.
MainLoop:
        lda     z:UIDP(wMainMode)
        xba
        lda     #$00
        xba
        asl     a
        tax
        jsr     (GameModeTable,x)
        bra     MainLoop
GameModeTable:
        .addr   GM_MaxisLogo_Init
        .addr   GM_MaxisLogo_FadeOut
        .addr   GM_Title_Init
        .addr   GM_Title_Wait
        .addr   GM_Story_Init
        .addr   GM_Story_EarlySummer
        .addr   GM_Story_Sunburst_Init
        .addr   GM_Story_Workers
        .addr   GM_Story_Scene_Init
        .addr   GM_Story_FlyAway
        .addr   GM_Story_WingedAnts_Init
        .addr   GM_Story_WingedMales
        .addr   GM_Story_TitleAnt_Init
        .addr   GM_Story_TitleAnt
        .addr   GM_Story_YardFlight_Init
        .addr   GM_Story_YardFlight
        .addr   GM_Story_Landing_Init
        .addr   GM_Story_Landing
        .addr   GM_Story_WingZoom_Init
        .addr   GM_Story_WingZoom
        .addr   GM_Story_Colony_Init
        .addr   GM_Story_FewColoniesLast
        .addr   GM_MainMenu
        .addr   GM_ScenarioSelect_Init
        .addr   GM_ScenarioSelect
        .addr   GM_NewGame
        .addr   GM_BuildMap
        .addr   GM_MapView_Init
        .addr   GM_MapView
        .addr   GM_CloseUp_Init
        .addr   GM_CloseUp
        .addr   GM_NestViewA_Init
        .addr   GM_NestViewA
        .addr   GM_NestViewB_Init
        .addr   GM_NestViewB
        .addr   GM_GameOver
        .addr   GM_ControlPanel_Init
        .addr   GM_ControlPanel
        .addr   GM_ControlPanel_Init
        .addr   GM_ControlPanel
        .addr   GM_House_Init
        .addr   GM_House
        .addr   GM_Evaluation_Init
        .addr   GM_Evaluation
        .addr   GM_Status_Init
        .addr   GM_Status
        .addr   GM_Encyclopedia_Init
        .addr   GM_Encyclopedia
        .addr   GM_ScenarioWon_Init
        .addr   GM_ScenarioWon_FadeOut
        .addr   GM_ScenarioWon_MatingFlight_Init
        .addr   GM_ScenarioWon_MatingFlight
        .addr   GM_ScenarioWon_WingedAnt_Init
        .addr   GM_ScenarioWon_WingedAnt
        .addr   GM_Ending_Init
        .addr   GM_Ending_YuckAnts
        .addr   GM_Ending_Flames_Init
        .addr   GM_Ending_WeDidIt
        .addr   GM_Ending_Palette
        .addr   GM_Ending_NoOneCanStop
        .addr   GM_Lose_Init
        .addr   GM_Lose_HaHaHa
        .addr   GM_Autumn_Init
        .addr   GM_Autumn
        .addr   GM_Credits_Init
        .addr   GM_Credits
        .addr   GM_TheEnd_Init
        .addr   GM_TheEnd
        .addr   GM_SoundTest
