; Scent menu labels, area-name list and tutorial texts
; ROM $01B18B-$01C777 (file 0x0B18B-0x0C778).


TextTutorial_BlackNest_Pointers: ; $01B18B
	textptr TextTutorial_BlackNest
	textptr TextTutorial_RedNest
	textptr TextTutorial_BTrail
	textptr TextTutorial_RTrail

TextTutorial_BlackNest: ; $01B193
	text "Black Nest      "
	done

TextTutorial_RedNest: ; $01B1A4
	text "Red Nest        "
	done

TextTutorial_BTrail: ; $01B1B5
	text "B.Trail         "
	done

TextTutorial_RTrail: ; $01B1C6
	text "R.Trail         "
	done

TextTutorial_River_Pointers: ; $01B1D7
	textptr TextTutorial_River
	textptr TextTutorial_Road
	textptr TextTutorial_Wood
	textptr TextTutorial_Shrine
	textptr TextTutorial_Room
	textptr TextTutorial_Yard
	textptr TextTutorial_Park
	textptr TextTutorial_Garden
	textptr TextTutorial_Yard
	textptr TextTutorial_Yard
	textptr TextTutorial_Yard
	textptr TextTutorial_Room
	textptr TextTutorial_Room
	textptr TextTutorial_Room
	textptr TextTutorial_Room
	textptr TextTutorial_Room

TextTutorial_River: ; $01B1F7
	text "River           "
	done

TextTutorial_Road: ; $01B208
	text "Road            "
	done

TextTutorial_Wood: ; $01B219
	text "Wood            "
	done

TextTutorial_Shrine: ; $01B22A
	text "Shrine          "
	done

TextTutorial_Room: ; $01B23B
	text "Room            "
	done

TextTutorial_Yard: ; $01B24C
	text "Yard            "
	done

TextTutorial_Park: ; $01B25D
	text "Park            "
	done

TextTutorial_Garden: ; $01B26E
	text "Garden          "
	done

TextTutorial_WelcomeToSimantFollow: ; $01B27F
	text "Welcome to SimAnt!"
	line "Follow the instructions"
	line "on the screen to learn"
	line "how to be a proper bug."
	line
	line "NOTE: (left) and (right)"
	line "refer to mouse buttons."
	line "Ignore them if you"
	line "don't have a mouse."
	done

TextTutorial_InSimantYouLead: ; $01B332
	text "In SimAnt, you lead,"
	line "teach and control"
	line "your colony by control-"
	line "ling the Yellow Ant."
	line "Let's learn how..."
	done

TextTutorial_RightNowTheYellow: ; $01B399
	text "Right now, the Yellow"
	line "Ant is underground."
	line
	line "Place the hand cursor"
	line "on a spot where there"
	line "is no tunnel and press"
	line "the A(left) button."
	done

TextTutorial_DidYouDigIt: ; $01B41B
	text "Did you dig it?"
	line "Go ahead and dig"
	line "a little more."
	done

TextTutorial_LetSSeeWhat: ; $01B44B
	text "Let's see what's up..."
	line "on the surface. Place"
	line "the hand on the nest"
	line "exit near the top of"
	line "the screen, and press"
	line "the A(left) button."
	done

TextTutorial_ThisIsAClose: ; $01B4CC
	text "This is a close-up"
	line "of the surface."
	done

TextTutorial_ToMakeTheYellow: ; $01B4EF
	text "To make the Yellow Ant"
	line "walk, place the hand"
	line "where you want the ant"
	line "to go and press the"
	line "A(left) button."
	done

TextTutorial_OneOfTheMost: ; $01B556
	text "One of the most"
	line "important things the"
	line "Yellow Ant does is find"
	line "food for the colony."
	line "Let's find some."
	done

TextTutorial_SelectTheTopIcon: ; $01B5B9
	text "Select the top icon"
	line "on the left side of"
	line "the screen."
	line "Then select"
	line "Surface Overview"
	line "from the submenu."
	done

TextTutorial_ThisIsTheSurface: ; $01B61C
	text "This is the surface"
	line "overview. The green"
	line "dots are food."
	line "The yellow dot "
	line "is the Yellow Ant. The"
	line "red square outlines the"
	line "area shown in the"
	line "Close-up view."
	done

TextTutorial_PlaceTheHandOn: ; $01B6B3
	text "Place the hand on the"
	line "food and press the"
	line "A(left) button."
	line
	line "The red square will"
	line "move to the food."
	done

TextTutorial_SelectTheIconIn: ; $01B713
	text "Select the icon in"
	line "the upper-left"
	line "corner of the screen,"
	line "then select"
	line "Surface Close-up"
	line "from the submenu."
	done

TextTutorial_WeReBackIn: ; $01B77A
	text "We're back in Close-up"
	line "view. Place the hand"
	line "on some food and press"
	line "the A(left) button. The"
	line "Yellow Ant will walk"
	line "toward the food."
	done

TextTutorial_ByNowTheYellow: ; $01B7FB
	text "By now the Yellow Ant"
	line "is probably hungry."
	line "Place the hand on some"
	line "food and press the"
	line "B(right) button."
	done

TextTutorial_TheYellowAntAte: ; $01B860
	text "The Yellow Ant ate and"
	line "regained its strength."
	line "Always keep an eye on"
	line "the strength gauge in"
	line "the lower-left corner"
	line "of the screen."
	done

TextTutorial_LetSBringSome: ; $01B8DF
	text "Let's bring some food"
	line "back to the nest."
	line
	line "Place the hand on "
	line "some food and press"
	line "the B(right) button."
	done

TextTutorial_ThisTimeTheYellow: ; $01B944
	text "This time the Yellow"
	line "Ant picked up the food."
	line "It will only eat when"
	line "it is weak."
	done

TextTutorial_ToTakeTheFood: ; $01B993
	text "To take the food back"
	line "to the nest, move the"
	line "hand to the nest"
	line "entrance, to your left."
	done

TextTutorial_WhenYouFindThe: ; $01B9E8
	text "When you find the nest"
	line "place the hand over the"
	line "hole and press the"
	line "A(left) button to"
	line "enter."
	done

TextTutorial_OnceInsideTheNest: ; $01BA43
	text "Once inside the nest,"
	line "place the hand where"
	line "you want to put the food"
	line "and press the B(right)"
	line "button."
	done

TextTutorial_NowLetSGo: ; $01BAA6
	text "Now let's go back to"
	line "the surface and try a"
	line "few more things."
	done

TextTutorial_FindASmallPebble: ; $01BAE2
	text "Find a small pebble."
	line "Place the hand on it,"
	line "then press the B(left)"
	line "button."
	line "The Yellow Ant will"
	line "pick up the pebble."
	done

TextTutorial_ToPutThePebble: ; $01BB54
	text "To put the pebble down,"
	line "place the hand where"
	line "you want to put it,"
	line "then press the B(right)"
	line "button."
	done

TextTutorial_YouCanUsePebbles: ; $01BBB5
	text "You can use pebbles to"
	line "build protective walls"
	line "and block entrances to"
	line "nests or ant lion"
	line "holes."
	done

TextTutorial_NowPlaceTheHand: ; $01BC13
	text "Now place the hand"
	line "over the Yellow Ant"
	line "and press the B(right)"
	line "button. Select"
	line "Recruit 10 from the"
	line "submenu."
	done

TextTutorial_TenBlackAntsWill: ; $01BC7D
	text "Ten black ants will"
	line "rush to the Yellow"
	line "Ant's side, ready to"
	line "follow it anywhere."
	done

TextTutorial_MoveTheYellowAnt: ; $01BCCD
	text "Move the Yellow Ant"
	line "around, to see that"
	line "the others follow."
	done

TextTutorial_SelectTheTopIcon2: ; $01BD08
	text "Select the top icon from"
	line "the menu again and go"
	line "back to"
	line "Surface Overview."
	done

TextTutorial_NextSelectTheFifth: ; $01BD51
	text "Next, select the fifth"
	line "icon from the left."
	line
	line "Select House from"
	line "the submenu."
	done

TextTutorial_TheFlashingSquareIs: ; $01BD9C
	text "The flashing square is"
	line "the part of the garden"
	line "that you saw in the"
	line "Surface overview."
	done

TextTutorial_EachOfTheSquares: ; $01BDF0
	text "Each of the squares is"
	line "another land to conquer,"
	line "another place to"
	line "battle the red ants."
	done

TextTutorial_PlaceTheHandOn2: ; $01BE46
	text "Place the hand on the"
	line "leftmost icon at the top"
	line "of the screen and press"
	line "the A(left) button to"
	line "see inside the house."
	done

TextTutorial_InAFullGame: ; $01BEB9
	text "In a Full Game your goal"
	line "is to defeat the red"
	line "ants in each section of"
	line "the yard and drive the"
	line "humans out of the house."
	line "To expand into new"
	line "areas, you must build up"
	line "a black ant population"
	line "of 100, with 20 winged"
	line "ants."
	line "The winged ants will go"
	line "on a mating flight and"
	line "the new queens will land"
	line "in new areas."
	done

TextTutorial_LetSGoBack: ; $01BFE5
	text "Let's go back to the"
	line "surface. Select the"
	line "Exit icon."
	done

TextTutorial_BesidesLeadingThereAre: ; $01C019
	text "Besides leading, there"
	line "are other ways to con-"
	line "trol your ants."
	done

TextTutorial_SelectTheThirdIcon: ; $01C057
	text "Select the third icon"
	line "from the left, then "
	line "select Behavior from"
	line "the submenu."
	done

TextTutorial_ThisIsTheBehavior: ; $01C0A4
	text "This is the Behavior"
	line "Control Panel.  Here you"
	line "can control the types"
	line "of jobs your ants do."
	line "Select the icon that"
	line "says Manual with the"
	line "A(left) button."
	done

TextTutorial_NowPlaceTheHand2: ; $01C138
	text "Now place the hand on"
	line "the cross inside the"
	line "triangle. Press the"
	line "A(left) button and move"
	line "the cross."
	line
	line "Notice that the number"
	line "of ants doing each job"
	line "(behavior) changes."
	done

TextTutorial_SelectingTheAutoIcon: ; $01C1DD
	text "Selecting the Auto icon"
	line "puts Behavior in Auto-"
	line "matic mode. It will"
	line "adjust the behaviors for"
	line "you depending on the"
	line "situation."
	done

TextTutorial_SelectingTheManualIcon: ; $01C259
	text "Selecting the Manual"
	line "icon lets you adjust"
	line "your own ants'"
	line "behavior."
	done

TextTutorial_LetSReturnTo: ; $01C29C
	text "Let's return to the"
	line "game. Select the Exit"
	line "icon."
	done

TextTutorial_YouCanAlsoControl: ; $01C2CC
	text "You can also control"
	line "what types of ants"
	line "will be born in your"
	line "colony."
	done

TextTutorial_SelectTheThirdIcon2: ; $01C311
	text "Select the third icon"
	line "from the left, then"
	line "select Caste from the"
	line "submenu."
	done

TextTutorial_ThisIsTheCaste: ; $01C35A
	text "This is the Caste"
	line "Control Panel. Here you"
	line "can control how many of"
	line "the ants born in your"
	line "colony will be workers,"
	line "soldiers or breeders."
	done

TextTutorial_ThisControlPanelWorks: ; $01C3E0
	text "This control panel works"
	line "the same way as the"
	line "Behavior Control Panel."
	done

TextTutorial_SelectExitToReturn: ; $01C425
	text "Select Exit to return"
	line "to the game."
	done

TextTutorial_SelectTheIconIn2: ; $01C448
	text "Select the icon in the"
	line "top-left corner of the"
	line "screen, then select"
	line "Surface Close-up from"
	line "the submenu."
	done

TextTutorial_LetSTryAn: ; $01C4AD
	text "Let's try an attack on"
	line "the red ant nest."
	done

TextTutorial_PlaceTheHandOver: ; $01C4D6
	text "Place the hand over the"
	line "Yellow Ant and press the"
	line "B(right) button. Select"
	line "Recruit 10 from the"
	line "submenu. Do it again."
	line "Do it three more times."
	done

TextTutorial_YouHaveJustRecruited: ; $01C561
	text "You have just recruited"
	line "an army of 50 obedient"
	line "black ants, ready to"
	line "follow you anywhere."
	done

TextTutorial_MoveTheYellowAnt2: ; $01C5BA
	text "Move the Yellow Ant"
	line "toward the red ant"
	line "nest. The red ants will"
	line "attack as you approach."
	line "Remember, the Yellow Ant"
	line "is the general--let the"
	line "workers and soldiers do"
	line "most of the fighting."
	done

TextTutorial_YouHaveLocatedThe: ; $01C670
	text "You have located the"
	line "red ants' nest."
	line "Attack!!"
	done

TextTutorial_YourAttackDidnT: ; $01C69E
	text "Your attack didn't"
	line "succeed this time, but"
	line "you'll have another"
	line "chance soon."
	done

TextTutorial_ThisIsTheEnd: ; $01C6E9
	text "This is the end of the"
	line "SimAnt Tutorial."
	line
	line "If you missed anything,"
	line "you can repeat it, or"
	line "read the manual."
	line
	line "We hope you enjoy your"
	line "life as a bug!"
	done

TextTutorial_End: ; $01C778 (end of the texts; also used as an empty entry)
