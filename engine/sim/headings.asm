; engine/sim/headings.asm -- heading delta tables

; Per-heading x step, indexed by heading*2 (0 N,1 NE,2 E,3 SE,4 S,5 SW,6 W,7 NW); entry 8 is 0,0 padding.
HeadingDX:
        .word   $0000, $0001, $0001, $0001, $0000, $FFFF, $FFFF, $FFFF, $0000

; Per-heading y step, same indexing as HeadingDX.
HeadingDY:
        .word   $FFFF, $FFFF, $0000, $0001, $0001, $0001, $0000, $FFFF, $0000

; x step indexed by DirToTarget result*2 (0 = no move, 1 N .. 8 NW).
DirDX:
        .word   $0000, $0000, $0001, $0001, $0001, $0000, $FFFF, $FFFF, $FFFF

; y step indexed by DirToTarget result*2 (0 = no move, 1 N .. 8 NW).
DirDY:
        .word   $0000, $FFFF, $FFFF, $0000, $0001, $0001, $0001, $0000, $FFFF

; Heading offsets tried in order when the preferred heading is blocked: 0,+1,-1,+2,-2,+3,-3,+4.
HeadingTryOffsets:
        .word   $0000, $0001, $FFFF, $0002, $FFFE, $0003, $FFFD, $0004
