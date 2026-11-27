; Window frames, panel labels, popup messages (with/without picture) and status ticker
; ROM $019FC2-$01B18A (file 0x09FC2-0x0B18B).


TextPopup_FrameTopWide: ; $019FC2
	text {TX_BOX_TOP_LEFT, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP_RIGHT}
	done

TextPopup_FrameMiddleWide: ; $019FD5
	text {TX_BOX_LEFT, "                ", TX_BOX_RIGHT}
	done

TextPopup_FrameBottomWide: ; $019FE8
	text {TX_BOX_BOTTOM_LEFT, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM_RIGHT}
	done

TextPopup_FrameTop: ; $019FFB
	text {TX_BOX_TOP_LEFT, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP, TX_BOX_TOP_RIGHT}
	done

TextPopup_House: ; $01A008
	text {TX_BOX_LEFT, "House     ", TX_BOX_RIGHT}
	done

TextPopup_BArea: ; $01A015
	text {TX_BOX_LEFT, "B.Area    ", TX_BOX_RIGHT}
	done

TextPopup_RArea: ; $01A022
	text {TX_BOX_LEFT, "R.Area    ", TX_BOX_RIGHT}
	done

TextPopup_FrameBottom: ; $01A02F
	text {TX_BOX_BOTTOM_LEFT, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM, TX_BOX_BOTTOM_RIGHT}
	done

TextPopup_A03C: ; $01A03C
	text
	line
	done

TextPopup_SurfaceOverview: ; $01A03E
	text "Surface    "
	line "Overview   "
	done

TextPopup_NestOverview: ; $01A056
	text "Nest       "
	line "Overview   "
	done

TextPopup_BlackAntsNestScent: ; $01A06E
	text "Black Ants "
	line "Nest Scent "
	done

TextPopup_RedAntsNestScent: ; $01A086
	text "Red Ants   "
	line "Nest Scent "
	done

TextPopup_BlackAntsTrailScent: ; $01A09E
	text "Black Ants "
	line "Trail Scent"
	done

TextPopup_RedAntsTrailScent: ; $01A0B6
	text "Red Ants   "
	line "Trail Scent"
	done

TextPopup_BAntsRAnts: ; $01A0CE
	text "          B.Ants      R.Ants"
	line "Pupae  "
	line "Worker "
	line "Soldier"
	line "Winged "
	line
	done

TextPopup_TRAI: ; $01A10C
	tilemap $2C, " TRAIL   "
	line
	done

TextPopup_A120: ; $01A120
	text
	line
	done

TextPopup_WEAK: ; $01A122
	tilemap $2C, "  WEAK "
	tilemap $24, "[["
	.byte $5C, $24
	.byte $5C, $24
	tilemap $24, "]]^^{{||}}~~"
	tilemap $2C, " STRONG"
	line
	done

TextPopup_A160: ; $01A160
	tilemap $2C, "       "
	tilemap $24, "[["
	.byte $5C, $24
	.byte $5C, $24
	tilemap $24, "]]^^{{||}}~~"
	line
	done

TextPopup_A190: ; $01A190
	text
	line
	done

TextPopup_A192: ; $01A192
	text
	line
	done

TextPopup_A194: ; $01A194
	done

TextPopup_A195: ; $01A195
	done

MenuPopup_Worker: ; $01A196
	.byte 3 ; number of entries
	textptr TextPopup_Worker
	textptr TextPopup_Soldier
	textptr TextPopup_Breeder

TextPopup_Worker: ; $01A19D
	text "Worker"
	done

TextPopup_Soldier: ; $01A1A4
	text "Soldier"
	done

TextPopup_Breeder: ; $01A1AC
	text "Breeder"
	done

TextPopup_PleaseSelectAnotherArea: ; $01A1B4
	text "Please select"
	line "another area."
	done

TextPopup_Change: ; $01A1D0
	text "Change!"
	done

TextPopup_TheBlackQueenIs: ; $01A1D8
	text "The Black Queen"
	line "is dead. Red Ants"
	line "have taken over"
	line "this area."
	done

TextPopup_TheYellowAntWas: ; $01A215
	text "The Yellow Ant"
	line "was fed by its"
	line "nestmate"
	done

TextPopup_TheYellowAntRegained: ; $01A23C
	text "The Yellow Ant"
	line "regained its"
	line "strength."
	done

TextPopup_AllBlackColoniesHave: ; $01A262
	text "All black colonies"
	line "have been"
	line "destroyed."
	done

TextPopup_AllRedColoniesHave: ; $01A28A
	text "All red colonies"
	line "have been"
	line "destroyed."
	done

TextPopup_RedAntsHaveTaken: ; $01A2B0
	text "Red ants have"
	line "taken over this"
	line "area and killed"
	line "your queen."
	line "The Yellow Ant"
	line "will move to"
	line "another area."
	done

TextPopup_TheRedQueenHas: ; $01A314
	text "The Red Queen has"
	line "been destroyed."
	line "Black ants rule"
	line "this area!"
	done

TextPopup_TheYellowAntHas: ; $01A351
	text "The Yellow Ant has"
	line "just lost its last"
	line "life."
	line "This game is over."
	done

TextPopup_CongratulationsYouConqueredT: ; $01A390
	text "Congratulations!"
	line " "
	line "You conquered the"
	line "entire yard."
	line " "
	line "You defeated the"
	line "red ants and drove"
	line "out the humans."
	line "Life is good,"
	line "if you're a bug!"
	done

TextPopup_GameOverThereIs: ; $01A417
	text "Game Over."
	line
	line "There is no area"
	line "within the"
	line "garden for you."
	line "You lost."
	done

TextPopup_CongratulationsSaveYourGame: ; $01A459
	text "Congratulations."
	line
	line "Save your game"
	line "before you go to"
	line "the next scenario."
	done

TextPopup_YouReASquashed: ; $01A49E
	text "You're a"
	line "squashed bug."
	line "But try again!"
	line "Successful"
	line "buginess"
	line "requires"
	line "practice."
	done

TextPopup_CongratulationsYouHaveCleare: ; $01A4EB
	text "Congratulations!"
	line " "
	line "You have cleared"
	line "all of the "
	line "scenarios."
	line "The ants will now"
	line "hibernate until"
	line "spring."
	done

TextPopup_YouCanOnlyEnter: ; $01A550
	text "You can only"
	line "enter areas"
	line "with black ant"
	line "colonies."
	line "You can't go"
	line "there."
	done

TextPopup_YouCanTDig: ; $01A596
	text "You can't"
	line "dig there."
	done

TextPopup_TheYellowAntWas2: ; $01A5AB
	text {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " The Yellow"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " Ant was"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " defeated in"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " battle by"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " red ants."}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	done

TextPopup_TheYellowAntWas3: ; $01A631
	text "The Yellow"
	line "Ant was"
	line "beaten in"
	line "battle by"
	line "red ants."
	done

TextPopup_TheYellowAntIs: ; $01A662
	text {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " The Yellow"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " Ant is"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " reborn."}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " Back"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " to work!"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	done

TextPopup_TheYellowAntIs2: ; $01A6DD
	text "The Yellow"
	line "Ant is"
	line "reborn."
	line "Back"
	line "to work!"
	done

TextPopup_TheYellowAntWas4: ; $01A705
	text {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " The Yellow"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " Ant was"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " chomped up"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " by an"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " antlion."}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	done

TextPopup_TheYellowAntWas5: ; $01A785
	text "The Yellow"
	line "Ant was"
	line "chomped up"
	line "by an"
	line "antlion."
	done

TextPopup_TheYellowAntJust: ; $01A7B2
	text {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " The Yellow"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " Ant just"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " became a"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " spider's"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " lunch."}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	done

TextPopup_TheYellowAntJust2: ; $01A832
	text "The Yellow"
	line "Ant just"
	line "became a"
	line "spider's"
	line "lunch."
	done

TextPopup_OooopAntsCanT: ; $01A85F
	text {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " Oooop! Ants"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " can't swim!"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " The Yellow"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " Ant just"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " drowned."}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	done

TextPopup_OooopAntsCanT2: ; $01A8E7
	text "Oooop! Ants"
	line "can't swim!"
	line "The Yellow"
	line "Ant just"
	line "drowned."
	done

TextPopup_TheYellowAntWas6: ; $01A91C
	text {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " The Yellow"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " Ant was"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " just mowed"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " down in its"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " prime (by a"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " lawnmower)."}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	done

TextPopup_TheYellowAntWas7: ; $01A9B0
	text "The Yellow"
	line "Ant was"
	line "just mowed"
	line "down in its"
	line "prime (by a"
	line "lawnmower)."
	done

TextPopup_OuchABigClumsy: ; $01A9F2
	text {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " OUCH! A big"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " clumsy"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " mammal just"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " stepped on"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " the Yellow"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " Ant!"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	done

TextPopup_OuchABigClumsy2: ; $01AA7E
	text "OUCH! A big"
	line "clumsy"
	line "mammal just"
	line "stepped on"
	line "the Yellow"
	line "Ant!"
	done

TextPopup_BzzzztDidnTYour: ; $01AAB8
	text {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " BZZZZT!"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " Didn't your"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " mom ever"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " tell you"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " not to"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " walk into"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " electrical"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " sockets?"}
	done

TextPopup_BzzzztDidnTYour2: ; $01AB53
	text "BZZZZT!"
	line "Didn't your"
	line "mom ever"
	line "tell you"
	line "not to"
	line "walk into"
	line "electrical"
	line "sockets?"
	done

TextPopup_TheCaterPillarWas: ; $01AB9E
	text {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " The cater-"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " pillar was"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " attacked "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " and"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " defeated by"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " the ants."}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " Yum, yum."}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	done

TextPopup_TheCaterPillarWas2: ; $01AC33
	text "The cater-"
	line "pillar was"
	line "attacked"
	line "and"
	line "defeated by"
	line "the ants."
	line "Yum, yum."
	done

TextPopup_TheAntsDestroyedThe: ; $01AC76
	text {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " The ants"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " destroyed"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " the evil"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " spider! To"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " the victor"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " goes lunch!"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " Who wants"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " a leg?"}
	done

TextPopup_TheAntsDestroyedThe2: ; $01AD15
	text "The ants"
	line "destroyed"
	line "the evil"
	line "spider! To"
	line "the victor"
	line "goes lunch!"
	line "Who wants"
	line "a leg?"
	done

TextPopup_ItIsAboutTo: ; $01AD64
	text {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " It is about"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " to rain."}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " The rain"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " will wash"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " away both"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " nest and"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " trail"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " scents."}
	done

TextPopup_ItIsAboutTo2: ; $01ADFD
	text "It is about"
	line "to rain."
	line "The rain"
	line "will wash"
	line "away both"
	line "nest and"
	line "trail"
	line "scents."
	done

TextPopup_TheWingedAntsHave: ; $01AE46
	text {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " The winged"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " ants have"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " begun their"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " mating"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " flight!"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	done

TextPopup_TheWingedAntsHave2: ; $01AEC9
	text "The winged"
	line "ants have"
	line "begun their"
	line "mating"
	line "flight!"
	done

TextPopup_AYellowAntIs: ; $01AEF9
	text {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " A Yellow"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " Ant is"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " born. Take"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " control of"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " it and"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " lead the"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " black ants"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " to victory."}
	done

TextPopup_AYellowAntIs2: ; $01AF96
	text "A Yellow"
	line "Ant is"
	line "born. Take"
	line "control of"
	line "it and"
	line "lead the"
	line "black ants"
	line "to victory."
	done

TextPopup_TheYellowAntStarved: ; $01AFE3
	text {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " The Yellow"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " Ant starved"}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " to death."}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	line {" ", TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, TX_BLANK, " "}
	done

TextPopup_TheYellowAntStarved2: ; $01B059
	text "The Yellow"
	line "Ant starved"
	line "to death."
	done

TextPopup_TheYellowAntIs3: ; $01B07A
	text "The Yellow Ant is HUNGRY!!!     The colony needs more food!     The nest is too crowded! Dig!   The red ants are attacking!     Feed the queen! She's hungry.   Yuck! A human is coming! Hide!  Press B and select Dig New Nest.Press B and select Lay Eggs.          PAUSE     "
	done
