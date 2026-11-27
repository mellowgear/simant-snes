; Title screen menus: main menu, scenario-end menu, save slot menu
; ROM $0180A2-$018142 (file 0x080A2-0x08143).


MenuMainMenu_FullGame: ; $0180A2
	.byte 5 ; number of entries
	textptr TextMainMenu_FullGame
	textptr TextMainMenu_ScenarioGame
	textptr TextMainMenu_SavedGame
	textptr TextMainMenu_Tutorial
	textptr TextMainMenu_AntInformation

TextMainMenu_FullGame: ; $0180AD
	text "FULL GAME"
	done

TextMainMenu_ScenarioGame: ; $0180B7
	text "SCENARIO GAME"
	done

TextMainMenu_SavedGame: ; $0180C5
	text "SAVED GAME"
	done

TextMainMenu_Tutorial: ; $0180D0
	text "TUTORIAL"
	done

TextMainMenu_AntInformation: ; $0180D9
	text "ANT INFORMATION"
	done

MenuMainMenu_Marrige: ; $0180E9
	.byte 5 ; number of entries
	textptr TextMainMenu_Marrige
	textptr TextMainMenu_FullEnd
	textptr TextMainMenu_ScenarioEnd
	textptr TextMainMenu_GameOver
	textptr TextMainMenu_Sound

TextMainMenu_Marrige: ; $0180F4
	text "MARRIGE"
	done

TextMainMenu_FullEnd: ; $0180FC
	text "FULL END"
	done

TextMainMenu_ScenarioEnd: ; $018105
	text "SCENARIO END"
	done

TextMainMenu_GameOver: ; $018112
	text "GAME OVER"
	done

TextMainMenu_Sound: ; $01811C
	text "SOUND"
	done

MenuMainMenu_Play: ; $018122
	.byte 2 ; number of entries
	textptr TextMainMenu_Play
	textptr TextMainMenu_Erase

TextMainMenu_Play: ; $018127
	text "Play"
	done

TextMainMenu_Erase: ; $01812C
	text "Erase"
	done

TextMainMenu_NoData: ; $018132
	text "No data"
	done

TextMainMenu_BanData: ; $01813A
	text "BaN data"
	done
