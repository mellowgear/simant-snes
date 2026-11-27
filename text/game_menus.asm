; In-game pull-down menus: recruit, dig/lay eggs, map views, scents, panels, save, options, speed
; ROM $0186E8-$0189C4 (file 0x086E8-0x089C5).


MenuGameMenu_Recruit5: ; $0186E8
	.byte 5 ; number of entries
	textptr TextGameMenu_Recruit5
	textptr TextGameMenu_Recruit10
	textptr TextGameMenu_RecruitAll
	textptr TextGameMenu_Release12
	textptr TextGameMenu_ReleaseAll

TextGameMenu_Recruit5: ; $0186F3
	text "Recruit 5  "
	done

TextGameMenu_Recruit10: ; $0186FF
	text "Recruit 10 "
	done

TextGameMenu_RecruitAll: ; $01870B
	text "Recruit All"
	done

TextGameMenu_Release12: ; $018717
	text "Release 1/2"
	done

TextGameMenu_ReleaseAll: ; $018723
	text "Release All"
	done

MenuGameMenu_DigNewNest: ; $01872F
	.byte 2 ; number of entries
	textptr TextGameMenu_DigNewNest
	textptr TextGameMenu_LayEggs

TextGameMenu_DigNewNest: ; $018734
	text "Dig New Nest"
	done

TextGameMenu_LayEggs: ; $018741
	text "Lay Eggs"
	done

MenuGameMenu_LayEggs2: ; $01874A
	.byte 1 ; number of entries
	textptr TextGameMenu_LayEggs2

TextGameMenu_LayEggs2: ; $01874D
	text "Lay Eggs"
	done

MenuGameMenu_SurfaceOverview: ; $018756
	.byte 6 ; number of entries
	textptr TextGameMenu_SurfaceOverview
	textptr TextGameMenu_BNestOverview
	textptr TextGameMenu_RNestOverview
	textptr TextGameMenu_SurfaceCloseUp
	textptr TextGameMenu_BNestCloseUp
	textptr TextGameMenu_RNestCloseUp

TextGameMenu_SurfaceOverview: ; $018763
	text "Surface Overview"
	done

TextGameMenu_BNestOverview: ; $018774
	text "B. Nest Overview"
	done

TextGameMenu_RNestOverview: ; $018785
	text "R. Nest Overview"
	done

TextGameMenu_SurfaceCloseUp: ; $018796
	text "Surface Close-up"
	done

TextGameMenu_BNestCloseUp: ; $0187A7
	text "B. Nest Close-up"
	done

TextGameMenu_RNestCloseUp: ; $0187B8
	text "R. Nest Close-up"
	done

MenuGameMenu_HideScent: ; $0187C9
	.byte 5 ; number of entries
	textptr TextGameMenu_HideScent
	textptr TextGameMenu_BlackNest
	textptr TextGameMenu_RedNest
	textptr TextGameMenu_BlackTrail
	textptr TextGameMenu_RedTrail

TextGameMenu_HideScent: ; $0187D4
	text "Hide Scent"
	done

TextGameMenu_BlackNest: ; $0187DF
	text "Black Nest"
	done

TextGameMenu_RedNest: ; $0187EA
	text "Red Nest"
	done

TextGameMenu_BlackTrail: ; $0187F3
	text "Black Trail"
	done

TextGameMenu_RedTrail: ; $0187FF
	text "Red Trail"
	done

MenuGameMenu_Behavior: ; $018809
	.byte 2 ; number of entries
	textptr TextGameMenu_Behavior
	textptr TextGameMenu_Caste

TextGameMenu_Behavior: ; $01880E
	text "Behavior"
	done

TextGameMenu_Caste: ; $018817
	text "Caste"
	done

MenuGameMenu_SaveGame: ; $01881D
	.byte 2 ; number of entries
	textptr TextGameMenu_SaveGame
	textptr TextGameMenu_MainMenu

TextGameMenu_SaveGame: ; $018822
	text "Save Game"
	done

TextGameMenu_MainMenu: ; $01882C
	text "Main Menu"
	done

MenuGameMenu_Yes: ; $018836
	.byte 2 ; number of entries
	textptr TextGameMenu_Yes
	textptr TextGameMenu_No

TextGameMenu_Yes: ; $01883B
	text "Yes"
	done

TextGameMenu_No: ; $01883F
	text "No "
	done

TextGameMenu_SavingPleaseWait: ; $018843
	text "Saving."
	line "Please wait."
	line
	line
	done
; $01885A
	.byte $F7, $F7, $F7, $F7, $F7, $F7, $F7, $F7, $F7, $F7, $F7, $F7, $F7

TextGameMenu_8867: ; $018867
	done

TextGameMenu_SaveDataIsToo: ; $018868
	text "Save data"
	line "is too big."
	line "Summarize?"
	done

MenuGameMenu_Yes2: ; $018889
	.byte 2 ; number of entries
	textptr TextGameMenu_Yes2
	textptr TextGameMenu_No2

TextGameMenu_Yes2: ; $01888E
	text "Yes"
	done

TextGameMenu_No2: ; $018892
	text "No "
	done

TextGameMenu_SorryCanTSave: ; $018896
	text "Sorry,"
	line "can't save."
	done

TextGameMenu_CanTSaveDuring: ; $0188A9
	text "Can't save"
	line "during game."
	done

TextGameMenu_CanTSaveNow: ; $0188C1
	text "can't save"
	line "now.      "
	done

MenuGameMenu_ExitToMenu: ; $0188D7
	.byte 2 ; number of entries
	textptr TextGameMenu_ExitToMenu
	textptr TextGameMenu_ReturnToGame

TextGameMenu_ExitToMenu: ; $0188DC
	text "Exit to Menu"
	done

TextGameMenu_ReturnToGame: ; $0188E9
	text "Return to Game"
	done

MenuGameMenu_House: ; $0188F8
	.byte 3 ; number of entries
	textptr TextGameMenu_House
	textptr TextGameMenu_History
	textptr TextGameMenu_Status

TextGameMenu_House: ; $0188FF
	text "House  "
	done

TextGameMenu_History: ; $018907
	text "History"
	done

TextGameMenu_Status: ; $01890F
	text "Status "
	done

MenuGameMenu_History2: ; $018917
	.byte 2 ; number of entries
	textptr TextGameMenu_History2
	textptr TextGameMenu_Status2

TextGameMenu_History2: ; $01891C
	text "History"
	done

TextGameMenu_Status2: ; $018924
	text "Status "
	done

MenuGameMenu_Sound: ; $01892C
	.byte 3 ; number of entries
	textptr TextGameMenu_Sound
	textptr TextGameMenu_Mouse
	textptr TextGameMenu_Speed

TextGameMenu_Sound: ; $018933
	text "Sound"
	done

TextGameMenu_Mouse: ; $018939
	text "Mouse"
	done

TextGameMenu_Speed: ; $01893F
	text "Speed"
	done

MenuGameMenu_Music: ; $018945
	.byte 2 ; number of entries
	textptr TextGameMenu_Music
	textptr TextGameMenu_Sfx

TextGameMenu_Music: ; $01894A
	text "Music"
	done

TextGameMenu_Sfx: ; $018950
	text "SFX"
	done

MenuGameMenu_Off: ; $018954
	.byte 2 ; number of entries
	textptr TextGameMenu_Off
	textptr TextGameMenu_On

TextGameMenu_Off: ; $018959
	text "OFF"
	done

TextGameMenu_On: ; $01895D
	text "ON "
	done

MenuGameMenu_Slow: ; $018961
	.byte 3 ; number of entries
	textptr TextGameMenu_Slow
	textptr TextGameMenu_Normal
	textptr TextGameMenu_Fast

TextGameMenu_Slow: ; $018968
	text "Slow  "
	done

TextGameMenu_Normal: ; $01896F
	text "Normal"
	done

TextGameMenu_Fast: ; $018976
	text "Fast  "
	done

MenuGameMenu_Fast2: ; $01897D
	.byte 4 ; number of entries
	textptr TextGameMenu_Fast2
	textptr TextGameMenu_Normal2
	textptr TextGameMenu_Slow2
	textptr TextGameMenu_Pause

TextGameMenu_Fast2: ; $018986
	text "Fast  "
	done

TextGameMenu_Normal2: ; $01898D
	text "Normal"
	done

TextGameMenu_Slow2: ; $018994
	text "Slow  "
	done

TextGameMenu_Pause: ; $01899B
	text "Pause"
	done

TextGameMenu_Fast3_Pointers: ; $0189A1
	textptr TextGameMenu_Fast3
	textptr TextGameMenu_Normal3
	textptr TextGameMenu_Slow3
	textptr TextGameMenu_Pause2

TextGameMenu_Fast3: ; $0189A9
	text "Fast  "
	done

TextGameMenu_Normal3: ; $0189B0
	text "Normal"
	done

TextGameMenu_Slow3: ; $0189B7
	text "Slow  "
	done

TextGameMenu_Pause2: ; $0189BE
	text "Pause "
	done
