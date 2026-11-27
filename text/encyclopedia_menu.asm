; Encyclopedia topic list, debug font test, save-slot strings and debug sound test
; ROM $0189E7-$018C1C (file 0x089E7-0x08C1D).


TextMisc_89E7: ; $0189E7
	text "                 "
	done

TextMisc_Introduction: ; $0189F9
	text "  Introduction   "
	done

TextMisc_AntLife: ; $018A0B
	text "  Ant Life       "
	done

TextMisc_AntsAtHome: ; $018A1D
	text "  Ants at Home   "
	done

TextMisc_AntsRelatives: ; $018A2F
	text "  Ants&Relatives "
	done

TextMisc_SimantStrategy: ; $018A41
	text "  SimAnt Strategy"
	done

TextMisc_Exit: ; $018A53
	text "  EXIT           "
	done

TextMisc_8A65: ; $018A65
	text {TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK}
	done

TextMisc_8A77: ; $018A77
	text {TX_BLANK, TX_BLANK, $01, $02, $03, $04, $05, TX_BOX_TOP, TX_BOX_BOTTOM, TX_BOX_LEFT, TX_BOX_RIGHT, TX_BOX_TOP_LEFT, TX_BOX_BOTTOM_LEFT, TX_BOX_TOP_RIGHT, TX_BOX_BOTTOM_RIGHT, $0E, $0F}
	done

TextMisc_8A89: ; $018A89
	text {TX_BLANK, $10, $11, $12, $13, $14, $15, $16, $17, $18, $19, $1A, $1B, $1C, $1D, $1E, $1F}
	done

TextMisc_8A9B: ; $018A9B
	text {TX_BLANK, " !", TX_QUOTE_OPEN, "#$%&'()*+,-./"}
	done

TextMisc__0123456789: ; $018AAD
	text {TX_BLANK, "0123456789:;<=>?"}
	done

TextMisc_Abcdefghijklmno: ; $018ABF
	text {TX_BLANK, "@ABCDEFGHIJKLMNO"}
	done

TextMisc_Pqrstuvwxyz: ; $018AD1
	text {TX_BLANK, "PQRSTUVWXYZ[", $5C, "]^_"}
	done

TextMisc_Abcdefghijklmno2: ; $018AE3
	text {TX_BLANK, "`abcdefghijklmno"}
	done

TextMisc_Pqrstuvwxyz2: ; $018AF5
	text {TX_BLANK, "pqrstuvwxyz{|}~", $7F}
	done

TextMisc_8B07: ; $018B07
	text {TX_BLANK, $80, $81, $82, $83, $84, $85, $86, $87, $88, $89, $8A, $8B, $8C, $8D, $8E, $8F}
	done

TextMisc_8B19: ; $018B19
	text {TX_BLANK, $90, $91, $92, $93, $94, $95, $96, $97, $98, $99, $9A, $9B, $9C, $9D, $9E, $9F}
	done

TextMisc_8B2B: ; $018B2B
	text {TX_BLANK, $A0, $A1, $A2, $A3, $A4, $A5, $A6, $A7, $A8, $A9, $AA, $AB, $AC, $AD, $AE, $AF}
	done

TextMisc_8B3D: ; $018B3D
	text {TX_BLANK, $B0, $B1, $B2, $B3, $B4, $B5, $B6, $B7, $B8, $B9, $BA, $BB, $BC, $BD, $BE, $BF}
	done

TextMisc_WhyAreYouHere: ; $018B4F
	text "Why are"
	line "you here?"
	done

TextMisc_NoSave: ; $018B61
	text "No save?"
	done

MenuMisc_Yes: ; $018B6A
	.byte 2 ; number of entries
	textptr TextMisc_Yes
	textptr TextMisc_No

TextMisc_Yes: ; $018B6F
	text "Yes"
	done

TextMisc_No: ; $018B73
	text "No "
	done

TextMisc_ScenarioGameLevel: ; $018B77
	text "SCENARIO GAME LEVEL "
	done

TextMisc_FullGame: ; $018B8C
	text "FULL GAME            "
	done

TextMisc_NoGameSavedHere: ; $018BA2
	text "NO GAME SAVED HERE   "
	done

TextMisc_Dobby: ; $018BB8
	text "DOBBY"
	done

TextMisc_Durry: ; $018BBE
	text "DURRY"
	done

TextMisc_ApuPort0ApuPort1: ; $018BC4
	text "APU port0"
	line "APU port1"
	line "APU port2"
	line "APU port3"
	line "Load SND "
	done

TextMisc_8BF6: ; $018BF6
	text "  "
	done

TextMisc_NoteData: ; $018BF9
	text "NOTE DATA"
	line
	done

TextMisc_WaveData: ; $018C04
	text
	line "WAVE DATA"
	line
	done

TextMisc_BytesLeft: ; $018C10
	text
	line "bytes left."
	done
