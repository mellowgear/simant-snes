; constants/message_constants.asm -- PostMessage ($02:F65A) codes
; ShowMessage $00:DFCD dispatches on (code>>4)&~1: $20-$3F text boxes ($00:E026), $40-$4F picture popups.
; Text constants proper live in text/ (agent C).

MSG_CHANGE          = $21
MSG_FED_BY_NESTMATE = $26
MSG_REGAINED_STRENGTH = $27
MSG_FULLGAME_WIN    = $29
MSG_RED_QUEEN_DESTROYED = $2B
MSG_CANT_DIG        = $3C

EVENT_POPUP         = $40       ; code = EVENT_POPUP | event
EVENT_BATTLE        = $40
EVENT_REBORN        = $41
EVENT_ANTLION       = $42
EVENT_SPIDER_ATE_YA = $43
EVENT_DROWNED       = $44
EVENT_MOWER         = $45
EVENT_STEPPED_ON    = $46
EVENT_OUTLET        = $47
EVENT_CATERPILLAR   = $48
EVENT_SPIDER_KILLED = $49
EVENT_RAIN          = $4A
EVENT_MATING_FLIGHT = $4B
EVENT_YA_BORN       = $4C
EVENT_STARVED       = $4D

MESSAGE_QUEUE_SIZE  = 32
