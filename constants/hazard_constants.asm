; constants/hazard_constants.asm -- spider, antlion, mower, caterpillar, rain

SPIDER_WANDER  = 0
SPIDER_STALK   = 1
SPIDER_CHASE   = 2
SPIDER_EAT     = 3
SPIDER_FLEE    = 4
SPIDER_DYING   = 5
SPIDER_VICTIM_YELLOW = $FFFF
SPIDER_VICTIM_NONE   = $FFFE

ANTLION_IDLE   = 0
ANTLION_MOUTH  = 1
ANTLION_CLOSE  = 2
MAX_ANTLIONS   = 6             ; arrays; live count capped at 5 (bug)

MOWER_DRIVE    = 1
MOWER_TO_SHED  = 2
MOWER_MOW      = 3
MOWER_RETURN   = 4
MOWER_PARKED   = 5

NUM_SNAILS        = 3
CATERPILLAR_LENGTH = 6
NUM_RAIN_DROPS    = 100
