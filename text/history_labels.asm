; History/graph screen labels
; ROM $019BAC-$019C03 (file 0x09BAC-0x09C04).


TextHistory_BPop: ; $019BAC
	text "B.Pop "
	done

TextHistory_RPop: ; $019BB3
	text "R.Pop "
	done

TextHistory_BFood: ; $019BBA
	text "B.Food"
	done

TextHistory_RFood: ; $019BC1
	text "R.Food"
	done

TextHistory_BHlth: ; $019BC8
	text "B.Hlth"
	done

TextHistory_RHlth: ; $019BCF
	text "R.Hlth"
	done

TextHistory_Food: ; $019BD6
	text "Food  "
	done

TextHistory_Eaten: ; $019BDD
	text "Eaten "
	done

TextHistory_Starve: ; $019BE4
	text "Starve"
	done

TextHistory_Killed: ; $019BEB
	text "Killed"
	done

TextHistory_9BF2: ; $019BF2
	text "      "
	done

TextHistory_Exit: ; $019BF9
	text "EXIT  "
	done
ScenarioIconX: ; $019C00 (not a string: read as a table together with ScenarioIconY)
	.byte "  ``"
