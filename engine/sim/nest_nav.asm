; engine/sim/nest_nav.asm -- food, eggs, distance and nest navigation helpers

; Takes one unit from the food pile at tile (X,Y) in wSurfaceTerrain: $48 reverts to ground, $49-$4B
; decrement. Decrements wSurfaceFood. The DropFood routine follows (<$48 -> $48, else inc up to $4B).
TakeFood:
        phx
        phy
        pha
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        sta     $01,s
        cmp     #TERRAIN_FOOD
        bne     TakeFood_NotLastUnit
        phx
        txy
        jsl     RevertToGround
        plx
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        bra     TakeFood_Taken
        ; (the block after this bra is unreachable: an older pile encoding)
TakeFood_NotLastUnit:  sep     #$20
        .a8
        dec     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        bra     TakeFood_Taken
        lda     $01,s
        and     #$0003
        bne     TakeFood_DecPile
        lda     $01,s
        sec
        sbc     #$0018
        lsr     a
        lsr     a
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        bra     TakeFood_Taken
TakeFood_DecPile:
        sep     #$20
        .a8
        dec     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
TakeFood_Taken:  lda     a:ABS16(wSurfaceFood)
        beq     TakeFood_Done
        dec     a:ABS16(wSurfaceFood)
TakeFood_Done:  ply
        ply
        ply
        rtl
Surface_DropFood:
        phx
        phy
        pha
        jsl     MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        sta     $01,s
        lda     $01,s
        cmp     #TERRAIN_FOOD_FULL
        bcs     Surface_DropFood_Full
        cmp     #TERRAIN_FOOD
        bcs     Surface_DropFood_AddToPile
        sep     #$20
        .a8
        lda     #$48
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        bra     Surface_DropFood_Dropped
Surface_DropFood_AddToPile:  sep     #$20
        .a8
        inc     a:ABS16(wSurfaceTerrain),x
        rep     #$20
Surface_DropFood_Dropped:  .a16
        inc     a:ABS16(wSurfaceFood)
        lda     #$0001
        bra     Surface_DropFood_Done
Surface_DropFood_Full:  lda     #$0000
Surface_DropFood_Done:  ply
        ply
        ply
        rtl
; Lays an egg in the black nest next to the queen if the cell is free (wBlackNestOccupancy): adds an
; egg creature via NestB_Add. The red variant (NestC_Add, wRedNestOccupancy) follows.
Queen_LayEgg:
        phx
        phy
        pha
        lda     a:ABS16(wBlackNestCount)
        cmp     #NUM_NEST_SLOTS
        bcs     Queen_LayEgg_Done
        jsl     InNestBounds
        cmp     #$0000
        beq     Queen_LayEgg_Done
        lda     $05,s
        tax
        lda     $03,s
        tay
        ; carve the cell, add an egg (state 8) with flags A, mark the cell
        jsl     NestB_DigCell
        lda     $05,s
        sta     a:ABS16(wNestAddX)
        lda     $03,s
        sta     a:ABS16(wNestAddY)
        lda     $01,s
        sta     a:ABS16(wNestAddFlags)
        lda     #$0008
        sta     a:ABS16(wNestAddState)
        stz     a:ABS16(wNestAddAux)
        jsl     NestB_Add
        lda     $05,s
        tax
        lda     $03,s
        tay
        jsl     MapIndex64
        lda     $01,s
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
Queen_LayEgg_Done:  .a16
        ply
        ply
        ply
        rtl
; Red twin of Queen_LayEgg.
Queen_LayEggRed:
        phx
        phy
        pha
        lda     a:ABS16(wRedNestCount)
        cmp     #NUM_NEST_SLOTS
        bcs     Queen_LayEggRed_Done
        jsl     InNestBounds
        cmp     #$0000
        beq     Queen_LayEggRed_Done
        lda     $05,s
        tax
        lda     $03,s
        tay
        jsl     NestC_DigCell
        lda     $05,s
        sta     a:ABS16(wNestAddX)
        lda     $03,s
        sta     a:ABS16(wNestAddY)
        lda     $01,s
        sta     a:ABS16(wNestAddFlags)
        lda     #$0008
        sta     a:ABS16(wNestAddState)
        stz     a:ABS16(wNestAddAux)
        jsl     NestC_Add
        lda     $05,s
        tax
        lda     $03,s
        tay
        jsl     MapIndex64
        lda     $01,s
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestOccupancy),x
        rep     #$20
Queen_LayEggRed_Done:  .a16
        ply
        ply
        ply
        rtl
; Direction from point (wDirFromX,wDirFromY) to (wDirToX,wDirToY): returns 0 if equal, else heading+1 (1 N .. 8 NW)
; from the signs of dx,dy only.
DirToTarget:
        lda     a:ABS16(wDirToX)
        sec
        sbc     a:ABS16(wDirFromX)
        tax
        lda     a:ABS16(wDirToY)
        sec
        sbc     a:ABS16(wDirFromY)
        tay
        cpx     #$0000
        bne     DirToTarget_DxNonZero
        cpy     #$0000
        bne     DirToTarget_DxZeroDyNonZero
        lda     #$0000
        bra     DirToTarget_Done
DirToTarget_DxZeroDyNonZero:  cpy     #$0000
        bpl     DirToTarget_DxZeroDyPos
        lda     #$0001
        bra     DirToTarget_Done
DirToTarget_DxZeroDyPos:  lda     #$0005
        bra     DirToTarget_Done
DirToTarget_DxNonZero:  cpx     #$0000
        bmi     DirToTarget_DxNeg
        cpy     #$0000
        bpl     DirToTarget_DxPosDyNonNeg
        lda     #$0002
        bra     DirToTarget_Done
DirToTarget_DxPosDyNonNeg:  cpy     #$0000
        bne     DirToTarget_DxPosDyPos
        lda     #$0003
        bra     DirToTarget_Done
DirToTarget_DxPosDyPos:  lda     #$0004
        bra     DirToTarget_Done
DirToTarget_DxNeg:  cpy     #$0000
        bmi     DirToTarget_DxNegDyNonPos
        beq     DirToTarget_DxNegDyNonPos
        lda     #$0006
        bra     DirToTarget_Done
DirToTarget_DxNegDyNonPos:  cpy     #$0000
        bne     DirToTarget_DxNegDyNeg
        lda     #$0007
        bra     DirToTarget_Done
DirToTarget_DxNegDyNeg:  lda     #$0008
DirToTarget_Done:  rtl
; Squared distance between (wDirFromX,wDirFromY) and (wDirToX,wDirToY): |dx|^2 + |dy|^2 via Mul16x16.
; A bounds test for nest coordinates (x 0-63, y 2-63) follows.
DistSq: lda     a:ABS16(wDirFromX)
        sec
        sbc     a:ABS16(wDirToX)
        cmp     #$0000
        bpl     DistSq_DxAbs
        eor     #$FFFF
        inc     a
DistSq_DxAbs:  sta     a:ABS16(wMathA)
        sta     a:ABS16(wMathB)
        jsl     Mul16x16
        lda     a:ABS16(wMathProduct)
        pha
        lda     a:ABS16(wDirFromY)
        sec
        sbc     a:ABS16(wDirToY)
        cmp     #$0000
        bpl     DistSq_DyAbs
        eor     #$FFFF
        inc     a
DistSq_DyAbs:  sta     a:ABS16(wMathA)
        sta     a:ABS16(wMathB)
        jsl     Mul16x16
        pla
        clc
        adc     a:ABS16(wMathProduct)
        rtl
; X/Y = nest tile: A = 1 when 0 <= x <= $3F and 1 < y <= $3F, else 0.
InNestBounds:
        cpx     #$0000
        bmi     InNestBounds_Out
        cpy     #$0001
        beq     InNestBounds_Out
        bcc     InNestBounds_Out
        cpx     #$003F
        beq     InNestBounds_XOk
        bcs     InNestBounds_Out
InNestBounds_XOk:  cpy     #$003F
        beq     InNestBounds_In
        bcs     InNestBounds_Out
InNestBounds_In:  lda     #$0001
        rtl
InNestBounds_Out:  lda     #$0000
        rtl
; Returns nonzero if A is a diggable nest dirt tile ($20-$2E).
IsSoilTile:
        cmp     #$0020
        bcc     IsSoilTile_NotSoil
        cmp     #$002E
        beq     IsSoilTile_Soil
        bcs     IsSoilTile_NotSoil
IsSoilTile_Soil:  lda     #$0001
        rtl
IsSoilTile_NotSoil:  lda     #$0000
        rtl
; Nest navigation: chooses a heading over the exit gradient (wBlackNestExitGradient / red), "up" to the
; highest neighbour without stepping straight back.
Nest_FindDir:
        sta     a:ABS16(wNestFindDirArgA)
        stx     a:ABS16(wNestFindDirArgX)
        sty     a:ABS16(wNestFindDirArgY)
        cpy     #$0001
        bne     Nest_FindDir_Scan
        lda     #$0001
        jmp     Nest_FindDir_Done

        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0001
        asl     a
        asl     a
        clc
        adc     #$0003
        jmp     Nest_FindDir_Done
        ; scan 8 neighbours for the highest gradient, skipping the way back; returns heading+1
Nest_FindDir_Scan:  lda     a:ABS16(wNestFindDirArgA)
        eor     #$0004
        sta     a:ABS16(wNestFindDirTempBackHeading)
        stz     a:ABS16(wNestFindDirTempBestDir)
        stz     a:ABS16(wNestFindDirTempBestGradient)
        stz     a:ABS16(wNestFindDirTempHeading)
Nest_FindDir_Loop:  lda     a:ABS16(wNestFindDirTempHeading)
        cmp     #$0008
        beq     Nest_FindDir_ScanDone
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestFindDirArgX)
        sta     a:ABS16(wNestFindDirTempX)
        cmp     #$0000
        bmi     Nest_FindDir_NextHeading
        cmp     #$003F
        beq     Nest_FindDir_XOk
        bcs     Nest_FindDir_NextHeading
Nest_FindDir_XOk:  lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestFindDirArgY)
        sta     a:ABS16(wNestFindDirTempY)
        cmp     #$0000
        bmi     Nest_FindDir_NextHeading
        cmp     #$003F
        beq     Nest_FindDir_YOk
        bcs     Nest_FindDir_NextHeading
Nest_FindDir_YOk:  ldx     a:ABS16(wNestFindDirTempX)
        ldy     a:ABS16(wNestFindDirTempY)
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestExitGradient),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestFindDirTempGradient)
        cmp     a:ABS16(wNestFindDirTempBestGradient)
        beq     Nest_FindDir_NextHeading
        bcc     Nest_FindDir_NextHeading
        lda     a:ABS16(wNestFindDirTempHeading)
        cmp     a:ABS16(wNestFindDirTempBackHeading)
        beq     Nest_FindDir_NextHeading
        lda     a:ABS16(wNestFindDirTempGradient)
        sta     a:ABS16(wNestFindDirTempBestGradient)
        lda     a:ABS16(wNestFindDirTempHeading)
        inc     a
        sta     a:ABS16(wNestFindDirTempBestDir)
Nest_FindDir_NextHeading:  inc     a:ABS16(wNestFindDirTempHeading)
        bra     Nest_FindDir_Loop
Nest_FindDir_ScanDone:  lda     a:ABS16(wNestFindDirTempBestDir)
Nest_FindDir_Done:  rtl
; Red twin of Nest_FindDir. At row 1 it returns 1 (up) only on the \$18 exit tile, else 3 or 7 at random;
; the black version always returns 1 there (its random branch is unreachable).
NestC_FindDir:
        sta     a:ABS16(wNestFindDirArgA)
        stx     a:ABS16(wNestFindDirArgX)
        sty     a:ABS16(wNestFindDirArgY)
        cpy     #$0001
        bne     NestC_FindDir_Scan
        ldx     a:ABS16(wNestFindDirArgX)
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0018
        bne     NestC_FindDir_RandomDir
        lda     #$0001
        jmp     NestC_FindDir_Done

        ; not the exit: 3 or 7 (east or west, as heading+1)
NestC_FindDir_RandomDir:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0001
        asl     a
        asl     a
        clc
        adc     #$0003
        jmp     NestC_FindDir_Done

NestC_FindDir_Scan:  lda     a:ABS16(wNestFindDirArgA)
        eor     #$0004
        sta     a:ABS16(wNestFindDirTempBackHeading)
        stz     a:ABS16(wNestFindDirTempBestDir)
        stz     a:ABS16(wNestFindDirTempBestGradient)
        stz     a:ABS16(wNestFindDirTempHeading)
NestC_FindDir_Loop:  lda     a:ABS16(wNestFindDirTempHeading)
        cmp     #$0008
        beq     NestC_FindDir_ScanDone
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestFindDirArgX)
        sta     a:ABS16(wNestFindDirTempX)
        cmp     #$0000
        bmi     NestC_FindDir_NextHeading
        cmp     #$003F
        beq     NestC_FindDir_XOk
        bcs     NestC_FindDir_NextHeading
NestC_FindDir_XOk:  lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestFindDirArgY)
        sta     a:ABS16(wNestFindDirTempY)
        cmp     #$0000
        bmi     NestC_FindDir_NextHeading
        cmp     #$003F
        beq     NestC_FindDir_YOk
        bcs     NestC_FindDir_NextHeading
NestC_FindDir_YOk:  ldx     a:ABS16(wNestFindDirTempX)
        ldy     a:ABS16(wNestFindDirTempY)
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestExitGradient),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestFindDirTempGradient)
        cmp     a:ABS16(wNestFindDirTempBestGradient)
        beq     NestC_FindDir_NextHeading
        bcc     NestC_FindDir_NextHeading
        lda     a:ABS16(wNestFindDirTempHeading)
        cmp     a:ABS16(wNestFindDirTempBackHeading)
        beq     NestC_FindDir_NextHeading
        lda     a:ABS16(wNestFindDirTempGradient)
        sta     a:ABS16(wNestFindDirTempBestGradient)
        lda     a:ABS16(wNestFindDirTempHeading)
        inc     a
        sta     a:ABS16(wNestFindDirTempBestDir)
NestC_FindDir_NextHeading:  inc     a:ABS16(wNestFindDirTempHeading)
        bra     NestC_FindDir_Loop
NestC_FindDir_ScanDone:  lda     a:ABS16(wNestFindDirTempBestDir)
NestC_FindDir_Done:  rtl
; Nest navigation helpers on the exit gradient: "down" to the lowest nonzero neighbour (ties by a coin
; flip) and the matching "up" variants.
Nest_FollowGradient:
        sta     a:ABS16(wNestFindDirArgA)
        stx     a:ABS16(wNestFindDirArgX)
        sty     a:ABS16(wNestFindDirArgY)
        eor     #$0004
        sta     a:ABS16(wNestFindDirTempBackHeading)
        lda     #$FFFF
        sta     a:ABS16(wNestFindDirTempBestDir)
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestExitGradient),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestFollowGradientTempBest)
        lda     #$0000
        sta     a:ABS16(wNestFindDirTempHeading)
Nest_FollowGradient_Loop:  lda     a:ABS16(wNestFindDirTempHeading)
        cmp     #$0008
        bne     Nest_FollowGradient_CheckHeading
        jmp     Nest_FollowGradient_ScanDone

Nest_FollowGradient_CheckHeading:  cmp     a:ABS16(wNestFindDirTempBackHeading)
        beq     Nest_FollowGradient_NextHeading
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestFindDirArgX)
        sta     a:ABS16(wNestFindDirTempX)
        cmp     #$0000
        bmi     Nest_FollowGradient_NextHeading
        cmp     #$003F
        beq     Nest_FollowGradient_XOk
        bcs     Nest_FollowGradient_NextHeading
Nest_FollowGradient_XOk:  lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestFindDirArgY)
        sta     a:ABS16(wNestFindDirTempY)
        cmp     #$0000
        bmi     Nest_FollowGradient_NextHeading
        cmp     #$003F
        beq     Nest_FollowGradient_YOk
        bcs     Nest_FollowGradient_NextHeading
Nest_FollowGradient_YOk:  ldx     a:ABS16(wNestFindDirTempX)
        ldy     a:ABS16(wNestFindDirTempY)
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestExitGradient),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestFindDirTempGradient)
        cmp     #$0000
        beq     Nest_FollowGradient_NextHeading
        cmp     a:ABS16(wNestFollowGradientTempBest)
        beq     Nest_FollowGradient_NotLower
        bcs     Nest_FollowGradient_NextHeading
Nest_FollowGradient_NotLower:  beq     Nest_FollowGradient_Tie
        lda     a:ABS16(wNestFindDirTempGradient)
        sta     a:ABS16(wNestFollowGradientTempBest)
        lda     a:ABS16(wNestFindDirTempHeading)
        sta     a:ABS16(wNestFindDirTempBestDir)
        bra     Nest_FollowGradient_NextHeading
Nest_FollowGradient_Tie:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0001
        beq     Nest_FollowGradient_NextHeading
        lda     a:ABS16(wNestFindDirTempGradient)
        sta     a:ABS16(wNestFollowGradientTempBest)
        lda     a:ABS16(wNestFindDirTempHeading)
        sta     a:ABS16(wNestFindDirTempBestDir)
Nest_FollowGradient_NextHeading:  inc     a:ABS16(wNestFindDirTempHeading)
        jmp     Nest_FollowGradient_Loop

Nest_FollowGradient_ScanDone:  lda     a:ABS16(wNestFindDirTempBestDir)
        rtl
; Red-nest twin of Nest_FollowGradient.
NestC_FollowGradient:
        sta     a:ABS16(wNestFindDirArgA)
        stx     a:ABS16(wNestFindDirArgX)
        sty     a:ABS16(wNestFindDirArgY)
        eor     #$0004
        sta     a:ABS16(wNestFindDirTempBackHeading)
        lda     #$FFFF
        sta     a:ABS16(wNestFindDirTempBestDir)
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestExitGradient),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestFollowGradientTempBest)
        lda     #$0000
        sta     a:ABS16(wNestFindDirTempHeading)
NestC_FollowGradient_Loop:  lda     a:ABS16(wNestFindDirTempHeading)
        cmp     #$0008
        bne     NestC_FollowGradient_CheckHeading
        jmp     NestC_FollowGradient_ScanDone

NestC_FollowGradient_CheckHeading:  cmp     a:ABS16(wNestFindDirTempBackHeading)
        beq     NestC_FollowGradient_NextHeading
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wNestFindDirArgX)
        sta     a:ABS16(wNestFindDirTempX)
        cmp     #$0000
        bmi     NestC_FollowGradient_NextHeading
        cmp     #$003F
        beq     NestC_FollowGradient_XOk
        bcs     NestC_FollowGradient_NextHeading
NestC_FollowGradient_XOk:  lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wNestFindDirArgY)
        sta     a:ABS16(wNestFindDirTempY)
        cmp     #$0000
        bmi     NestC_FollowGradient_NextHeading
        cmp     #$003F
        beq     NestC_FollowGradient_YOk
        bcs     NestC_FollowGradient_NextHeading
NestC_FollowGradient_YOk:  ldx     a:ABS16(wNestFindDirTempX)
        ldy     a:ABS16(wNestFindDirTempY)
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestExitGradient),x
        rep     #$20
        .a16
        sta     a:ABS16(wNestFindDirTempGradient)
        cmp     #$0000
        beq     NestC_FollowGradient_NextHeading
        cmp     a:ABS16(wNestFollowGradientTempBest)
        beq     NestC_FollowGradient_NotLower
        bcs     NestC_FollowGradient_NextHeading
NestC_FollowGradient_NotLower:  beq     NestC_FollowGradient_Tie
        lda     a:ABS16(wNestFindDirTempGradient)
        sta     a:ABS16(wNestFollowGradientTempBest)
        lda     a:ABS16(wNestFindDirTempHeading)
        sta     a:ABS16(wNestFindDirTempBestDir)
        bra     NestC_FollowGradient_NextHeading
NestC_FollowGradient_Tie:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0001
        beq     NestC_FollowGradient_NextHeading
        lda     a:ABS16(wNestFindDirTempGradient)
        sta     a:ABS16(wNestFollowGradientTempBest)
        lda     a:ABS16(wNestFindDirTempHeading)
        sta     a:ABS16(wNestFindDirTempBestDir)
NestC_FollowGradient_NextHeading:  inc     a:ABS16(wNestFindDirTempHeading)
        jmp     NestC_FollowGradient_Loop

NestC_FollowGradient_ScanDone:  lda     a:ABS16(wNestFindDirTempBestDir)
        rtl
; A = layer, X,Y = tile: if that layer is the one on screen (wOverviewKind) and the 16px tile is
; inside the 256x192 view (scroll at $0105/$0107), queues (x,y) in the 16-entry ring at $0BC0 (index $9F).
QueueTileRedraw:
        sep     #$20
        .a8
        cmp     z:SIMDP(wOverviewKind)
        rep     #$20
        .a16
        beq     QueueTileRedraw_ShownLayer
        rtl
QueueTileRedraw_ShownLayer:  txa
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0008
        sec
        sbc     f:$0105
        cmp     #$0100
        bcc     QueueTileRedraw_XOnScreen
        rtl
QueueTileRedraw_XOnScreen:  tya
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0008
        sec
        sbc     f:$0107
        cmp     #$00C0
        bcc     QueueTileRedraw_Queue
        rtl
QueueTileRedraw_Queue:
        sep     #$20
        .a8
        txa
        ldx     z:$9F
        sta     f:$000BC0,x
        inx
        tya
        sta     f:$000BC0,x
        inx
        rep     #$20
        .a16
        txa
        and     #$001F
        sta     z:$9F
        rtl
