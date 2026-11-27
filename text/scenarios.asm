; Scenario select descriptions (pointer table + texts)
; ROM $019C20-$019FB3 (file 0x09C20-0x09FB4).


TextScenario_ByTheRiverThis_Pointers: ; $019C20
	textptr TextScenario_ByTheRiverThis
	textptr TextScenario_OnTheRoadIt
	textptr TextScenario_InTheWoodsGet
	textptr TextScenario_UnderThePorchThere
	textptr TextScenario_InTheHouseYou
	textptr TextScenario_InTheYardThere
	textptr TextScenario_InTheParkThe
	textptr TextScenario_InTheGardenMany

TextScenario_ByTheRiverThis: ; $019C30
	text "By the River"
	line "This is a dangerous area."
	line "Many ants will get lost. Use"
	line "the Yellow Ant to call and"
	line "release help as needed."
	done

TextScenario_OnTheRoadIt: ; $019CA7
	text "On the Road"
	line "It's the middle of summer"
	line "and it's really hot! Ants"
	line "will lose energy quickly,"
	line "so watch your food supply!"
	done

TextScenario_InTheWoodsGet: ; $019D1C
	text "In the Woods"
	line "Get ready for winter!"
	line "You need to stock up on"
	line "food so you can survive"
	line "the barren months."
	done

TextScenario_UnderThePorchThere: ; $019D82
	text "Under the Porch"
	line "There are children playing"
	line "nearby--and their feet can"
	line "squash you! Be careful while"
	line "crossing the bricks!"
	done

TextScenario_InTheHouseYou: ; $019DFA
	text "In the House"
	line "You'll be building your nest"
	line "in a human's house. There is"
	line "also a new danger here--"
	line "the pet cat!"
	done

TextScenario_InTheYardThere: ; $019E67
	text "In the Yard"
	line "There's been a lot of rain"
	line "recently. Your trails will"
	line "soon wash away, so be sure"
	line "to make new ones."
	done

TextScenario_InTheParkThe: ; $019ED6
	text "In the Park"
	line "The long winter has ended"
	line "and spring is here!"
	line "Start by collecting the"
	line "food that has fallen in"
	line "the sandbox."
	done

TextScenario_InTheGardenMany: ; $019F4D
	text "In the Garden"
	line "Many ants may get lost"
	line "among the flowers."
	line "Use the Yellow Ant to guide"
	line "them along safely."
	done
