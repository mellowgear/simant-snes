; engine/sim/steering.asm -- surface steering

; State-2 steering: climbs the own colony's trail (wBlackTrailScent / wRedTrailScent) over the 8 neighbour
; cells; edge -> inward heading; max 0 -> random walk; returns $FFFF when the current cell beats all.
; In: wSteerAntX/Y/Heading, wSteerIsRed. Out: A = new heading 0-7.
Steer_FollowFoodTrail:
        lda     a:ABS16(wSteerAntX)
        bne     Steer_FollowFoodTrail_NotLeftEdge
        lda     a:ABS16(wSteerAntY)
        bne     Steer_FollowFoodTrail_LeftEdgeNotTop
        lda     #$0003
        jmp     Steer_FollowFoodTrail_Done

Steer_FollowFoodTrail_LeftEdgeNotTop:  cmp     #$003F
        bne     Steer_FollowFoodTrail_LeftEdgeMid
        lda     #$0001
        jmp     Steer_FollowFoodTrail_Done

Steer_FollowFoodTrail_LeftEdgeMid:  lda     #$0003
        jsl     Rand
        inc     a
        jmp     Steer_FollowFoodTrail_Done

Steer_FollowFoodTrail_NotLeftEdge:  lda     a:ABS16(wSteerAntY)
        bne     Steer_FollowFoodTrail_NotTopEdge
        lda     a:ABS16(wSteerAntX)
        cmp     #$007F
        bne     Steer_FollowFoodTrail_TopEdgeMid
        lda     #$0005
        jmp     Steer_FollowFoodTrail_Done

Steer_FollowFoodTrail_TopEdgeMid:  lda     #$0003
        jsl     Rand
        adc     #$0003
        jmp     Steer_FollowFoodTrail_Done

Steer_FollowFoodTrail_NotTopEdge:  lda     a:ABS16(wSteerAntX)
        cmp     #$007F
        bne     Steer_FollowFoodTrail_NotRightEdge
        lda     a:ABS16(wSteerAntY)
        cmp     #$003F
        bne     Steer_FollowFoodTrail_RightEdgeMid
        lda     #$0007
        jmp     Steer_FollowFoodTrail_Done

Steer_FollowFoodTrail_RightEdgeMid:  lda     #$0003
        jsl     Rand
        adc     #$0005
        jmp     Steer_FollowFoodTrail_Done

Steer_FollowFoodTrail_NotRightEdge:  lda     a:ABS16(wSteerAntY)
        cmp     #$003F
        bne     Steer_FollowFoodTrail_Interior
        lda     #$0003
        jsl     Rand
        adc     #$0007
        and     #$0007
        jmp     Steer_FollowFoodTrail_Done

Steer_FollowFoodTrail_Interior:  lda     a:ABS16(wSteerAntX)
        lsr     a
        sta     a:ABS16(wSteerHalfX)
        tax
        lda     a:ABS16(wSteerAntY)
        lsr     a
        sta     a:ABS16(wSteerHalfY)
        tay
        jsl     MapIndex64
        lda     a:ABS16(wSteerAntFlags)
        and     #$0080
        sta     a:ABS16(wSteerIsRed)
        beq     Steer_FollowFoodTrail_BlackColony
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedTrailScent),x
        rep     #$20
        .a16
        bra     Steer_FollowFoodTrail_StartScan
Steer_FollowFoodTrail_BlackColony:  sep     #$20
        .a8
        lda     a:ABS16(wBlackTrailScent),x
        rep     #$20
Steer_FollowFoodTrail_StartScan:  .a16
        sta     a:ABS16(wSteerTrailHere)
        stz     a:ABS16(wSteerBestScent)
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        sta     a:ABS16(wSteerBestDir)
        stz     a:ABS16(wSteerDirIndex)
Steer_FollowFoodTrail_ScanLoop:  lda     a:ABS16(wSteerDirIndex)
        cmp     #$0008
        beq     Steer_FollowFoodTrail_ScanDone
        asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wSteerHalfY)
        and     #$001F
        sta     a:ABS16(wSteerScanY)
        tay
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wSteerHalfX)
        and     #$003F
        sta     a:ABS16(wSteerScanX)
        tax
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSteerIsRed)
        beq     Steer_FollowFoodTrail_BlackTrail
        lda     a:ABS16(wRedTrailScent),x
        bra     Steer_FollowFoodTrail_HaveScent
Steer_FollowFoodTrail_BlackTrail:  lda     a:ABS16(wBlackTrailScent),x
Steer_FollowFoodTrail_HaveScent:  rep     #$20
        .a16
        cmp     a:ABS16(wSteerBestScent)
        beq     Steer_FollowFoodTrail_NotStronger
        bcc     Steer_FollowFoodTrail_NotStronger
        sta     a:ABS16(wSteerBestScent)
        lda     a:ABS16(wSteerDirIndex)
        sta     a:ABS16(wSteerBestDir)
Steer_FollowFoodTrail_NotStronger:  inc     a:ABS16(wSteerDirIndex)
        bra     Steer_FollowFoodTrail_ScanLoop
Steer_FollowFoodTrail_ScanDone:  lda     a:ABS16(wSteerBestScent)
        beq     Steer_FollowFoodTrail_NoTrail
        bmi     Steer_FollowFoodTrail_NoTrail
        cmp     a:ABS16(wSteerTrailHere)
        bcs     Steer_FollowFoodTrail_TurnTowardBest
        lda     #$FFFF
        bra     Steer_FollowFoodTrail_Done
Steer_FollowFoodTrail_TurnTowardBest:  ldx     a:ABS16(wSteerAntHeading)
        ldy     a:ABS16(wSteerBestDir)
        jsl     TurnToward
        bra     Steer_FollowFoodTrail_Done
Steer_FollowFoodTrail_NoTrail:  ldx     a:ABS16(wSteerAntHeading)
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        tay
        jsl     TurnToward
Steer_FollowFoodTrail_Done:  rtl
; Go-home steering: EdgeBounce; 1/4 random; else climbs own nest scent (wBlackNestScent / wRedNestScent),
; or, if the cell is 0, heads for wBlack/RedNestEntranceX/Y via DirToTarget (3/4 of the time).
; In: wSteerAntX/Y/Heading/Flags (colony bit picks the layer). Out: A = new heading.
; The scent scan uses the 64x32 grid (x/2, y/2).
Steer_Home:
        lda     a:ABS16(wSteerAntX)
        lsr     a
        sta     a:ABS16(wSteerHalfX)
        lda     a:ABS16(wSteerAntY)
        lsr     a
        sta     a:ABS16(wSteerHalfY)
        lda     a:ABS16(wSteerAntFlags)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wSteerIsRed)
        ldx     a:ABS16(wSteerAntX)
        ldy     a:ABS16(wSteerAntY)
        jsl     EdgeBounce
        sta     a:ABS16(wSteerDirIndex)
        cmp     #$0000
        beq     Steer_Home_NoEdge
        dec     a
        and     #$0007
        jmp     Steer_Home_Done

Steer_Home_NoEdge:  lda     #$0004
        jsl     Rand
        cmp     #$0000
        bne     Steer_Home_FollowScent
        jmp     Steer_Home_NoScent

Steer_Home_FollowScent:  ldx     a:ABS16(wSteerHalfX)
        ldy     a:ABS16(wSteerHalfY)
        jsl     MapIndex64
        lda     a:ABS16(wSteerIsRed)
        beq     Steer_Home_BlackColony
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestScent),x
        rep     #$20
        .a16
        bra     Steer_Home_HaveScent
Steer_Home_BlackColony:  lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestScent),x
        rep     #$20
Steer_Home_HaveScent:  .a16
        sta     a:ABS16(wSteerHomeValue)
        cmp     #$0000
        bne     Steer_Home_StartScan
        jmp     Steer_Home_NoScent

Steer_Home_StartScan:  stz     a:ABS16(wSteerBestScent)
        stz     a:ABS16(wSteerBestDir)
        stz     a:ABS16(wSteerDirIndex)
Steer_Home_ScanLoop:  lda     a:ABS16(wSteerDirIndex)
        cmp     #$0008
        beq     Steer_Home_ScanDone
        asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wSteerHalfY)
        and     #$001F
        sta     a:ABS16(wSteerScanY)
        tay
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wSteerHalfX)
        and     #$003F
        sta     a:ABS16(wSteerScanX)
        tax
        jsl     MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSteerIsRed)
        beq     Steer_Home_BlackScent
        lda     a:ABS16(wRedNestScent),x
        bra     Steer_Home_HaveCellScent
Steer_Home_BlackScent:  lda     a:ABS16(wBlackNestScent),x
Steer_Home_HaveCellScent:  rep     #$20
        .a16
        cmp     a:ABS16(wSteerBestScent)
        beq     Steer_Home_NotStronger
        bcc     Steer_Home_NotStronger
        sta     a:ABS16(wSteerBestScent)
        lda     a:ABS16(wSteerDirIndex)
        sta     a:ABS16(wSteerBestDir)
Steer_Home_NotStronger:  inc     a:ABS16(wSteerDirIndex)
        bra     Steer_Home_ScanLoop
Steer_Home_ScanDone:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0001
        beq     Steer_Home_KeepHeading
        ldx     a:ABS16(wSteerAntHeading)
        ldy     a:ABS16(wSteerBestDir)
        jsl     TurnToward
        bra     Steer_Home_TurnTowardBest
Steer_Home_KeepHeading:  lda     a:ABS16(wSteerAntHeading)
Steer_Home_TurnTowardBest:  tax
        ldy     a:ABS16(wSteerBestDir)
        jsl     TurnToward
        jmp     Steer_Home_Done

Steer_Home_NoScent:  lda     a:ABS16(wSteerIsRed)
        beq     Steer_Home_BlackEntrance
        lda     a:ABS16(wSteerAntX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wSteerAntY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wRedNestEntranceX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wRedNestEntranceY)
        sta     a:ABS16(wDirToY)
        jsl     DirToTarget
        sta     a:ABS16(wSteerHomeValue)
        cmp     #$0000
        beq     Steer_Home_TurnRandom
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0003
        beq     Steer_Home_TurnRandom
        ldx     a:ABS16(wSteerAntHeading)
        ldy     a:ABS16(wSteerHomeValue)
        dey
        bra     Steer_Home_TurnRed
Steer_Home_TurnRandom:  ldx     a:ABS16(wSteerAntHeading)
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        tay
Steer_Home_TurnRed:  jsl     TurnToward
        bra     Steer_Home_Done
Steer_Home_BlackEntrance:  lda     a:ABS16(wSteerAntX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wSteerAntY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wBlackNestEntranceX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wBlackNestEntranceY)
        sta     a:ABS16(wDirToY)
        jsl     DirToTarget
        sta     a:ABS16(wSteerHomeValue)
        cmp     #$0000
        beq     Steer_Home_TurnRandomB
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0003
        beq     Steer_Home_TurnRandom
        ldx     a:ABS16(wSteerAntHeading)
        ldy     a:ABS16(wSteerHomeValue)
        dey
        bra     Steer_Home_TurnBlack
Steer_Home_TurnRandomB:  ldx     a:ABS16(wSteerAntHeading)
        lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        tay
Steer_Home_TurnBlack:  jsl     TurnToward
Steer_Home_Done:  rtl
; Random-walk steering: EdgeBounce, else one 45-degree TurnToward step toward a Rand(8) heading.
Steer_Wander:
        pha
        jsl     EdgeBounce
        cmp     #$0000
        beq     Steer_Wander_NoEdge
        dec     a
        and     #$0007
        bra     Steer_Wander_Done
Steer_Wander_NoEdge:  lda     $01,s
        tax
        lda     #$0008
        jsl     Rand
        tay
        jsl     TurnToward
Steer_Wander_Done:  ply
        rtl
; State-6 steering for black recruits by the yellow ant's layer (wYellowLayer): 1 surface -> toward the
; rally point wBlackRallyX/68, 2 black nest -> Steer_Home, 3 red nest -> Steer_Home with wSteerAntFlags = $80 (red).
Steer_Command_Black:
        sta     a:ABS16(wSteerCommandBlackArgA)
        stx     a:ABS16(wSteerCommandBlackArgX)
        sty     a:ABS16(wSteerCommandBlackArgY)
        jsl     EdgeBounce
        sta     a:ABS16(wNestCheckBehindArgA)
        cmp     #$0000
        beq     Steer_Command_Black_NoEdge
        dec     a
        and     #$0007
        jmp     Steer_Command_Black_Done

Steer_Command_Black_NoEdge:  lda     z:SIMDP(wYellowLayer)
        cmp     #$0001
        beq     Steer_Command_Black_YellowLayer1
        jmp     Steer_Command_Black_NotLayer1

Steer_Command_Black_YellowLayer1:  lda     a:ABS16(wSpiderNearYellow)
        cmp     #$0001
        bne     Steer_Command_Black_NotEE64Mode1
        lda     a:ABS16(wSteerCommandBlackArgX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wSteerCommandBlackArgY)
        sta     a:ABS16(wDirFromY)
        lda     z:SIMDP(wSpiderPixelX)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wDirToX)
        lda     z:SIMDP(wSpiderPixelY)
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     a:ABS16(wDirToY)
        jsl     DirToTarget
        sta     a:ABS16(wNestCheckBehindArgA)
        jmp     Steer_Command_Black_TurnToHeading

Steer_Command_Black_NotEE64Mode1:  lda     a:ABS16(wSteerCommandBlackArgX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wSteerCommandBlackArgY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wBlackRallyX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wBlackRallyY)
        sta     a:ABS16(wDirToY)
        jsl     DistSq
        sta     a:ABS16(wNestCheckBehindX)
        lda     a:ABS16(wBlackRecruitTally)
        lsr     a
        cmp     f:$01
        bcs     Steer_Command_Black_RandomHeading
        lda     a:ABS16(wSteerCommandBlackArgX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wSteerCommandBlackArgY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wBlackRallyX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wBlackRallyY)
        sta     a:ABS16(wDirToY)
        jsl     DirToTarget
        bra     Steer_Command_Black_SetHeading
Steer_Command_Black_RandomHeading:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        inc     a
Steer_Command_Black_SetHeading:  sta     a:ABS16(wNestCheckBehindArgA)
        bra     Steer_Command_Black_TurnToHeading
Steer_Command_Black_NotLayer1:  cmp     #$0002
        bne     Steer_Command_Black_NotLayer2
        lda     a:ABS16(wSteerCommandBlackArgX)
        sta     a:ABS16(wSteerAntX)
        lda     a:ABS16(wSteerCommandBlackArgY)
        sta     a:ABS16(wSteerAntY)
        lda     a:ABS16(wSteerCommandBlackArgA)
        sta     a:ABS16(wSteerAntHeading)
        stz     a:ABS16(wSteerAntFlags)
        jsl     Steer_Home
        bra     Steer_Command_Black_Done
Steer_Command_Black_NotLayer2:  cmp     #$0003
        bne     Steer_Command_Black_Done
        lda     a:ABS16(wSteerCommandBlackArgX)
        sta     a:ABS16(wSteerAntX)
        lda     a:ABS16(wSteerCommandBlackArgY)
        sta     a:ABS16(wSteerAntY)
        lda     a:ABS16(wSteerCommandBlackArgA)
        sta     a:ABS16(wSteerAntHeading)
        lda     #$0080
        sta     a:ABS16(wSteerAntFlags)
        jsl     Steer_Home
        bra     Steer_Command_Black_Done
Steer_Command_Black_TurnToHeading:  lda     a:ABS16(wNestCheckBehindArgA)
        beq     Steer_Command_Black_KeepHeading
        ldx     a:ABS16(wSteerCommandBlackArgA)
        ldy     a:ABS16(wNestCheckBehindArgA)
        dey
        jsl     TurnToward
        bra     Steer_Command_Black_Done
Steer_Command_Black_KeepHeading:  lda     a:ABS16(wSteerCommandBlackArgA)
Steer_Command_Black_Done:  rtl
; State-6 steering for red ants: toward wRedLeaderX/wRedLeaderY (DirToTarget/DistSq), else Steer_Home.
Steer_Command_Red:
        sta     a:ABS16(wSteerCommandBlackArgA)
        stx     a:ABS16(wSteerCommandBlackArgX)
        sty     a:ABS16(wSteerCommandBlackArgY)
        jsl     EdgeBounce
        sta     a:ABS16(wNestCheckBehindArgA)
        cmp     #$0000
        beq     Steer_Command_Red_NoEdge
        dec     a
        and     #$0007
        jmp     Steer_Command_Red_Done

Steer_Command_Red_NoEdge:  lda     a:ABS16(wSteerRedLeaderFlag)
        cmp     #$0001
        bne     Steer_Command_Red_NotMode1
        lda     a:ABS16(wSteerCommandBlackArgX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wSteerCommandBlackArgY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wRedLeaderX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wRedLeaderY)
        sta     a:ABS16(wDirToY)
        jsl     DistSq
        sta     a:ABS16(wNestCheckBehindX)
        lda     a:ABS16(wRedRecruitTally)
        lsr     a
        cmp     f:$01
        bcs     Steer_Command_Red_RandomHeading
        lda     a:ABS16(wSteerCommandBlackArgX)
        sta     a:ABS16(wDirFromX)
        lda     a:ABS16(wSteerCommandBlackArgY)
        sta     a:ABS16(wDirFromY)
        lda     a:ABS16(wRedLeaderX)
        sta     a:ABS16(wDirToX)
        lda     a:ABS16(wRedLeaderY)
        sta     a:ABS16(wDirToY)
        jsl     DirToTarget
        bra     Steer_Command_Red_SetHeading
Steer_Command_Red_RandomHeading:  lda     f:LOWRAM(wFrameCounter)
        lsr     a
        and     #$0007
        inc     a
Steer_Command_Red_SetHeading:  sta     a:ABS16(wNestCheckBehindArgA)
        bra     Steer_Command_Red_TurnToHeading
Steer_Command_Red_NotMode1:  cmp     #$0002
        bne     Steer_Command_Red_NotMode2
        lda     a:ABS16(wSteerCommandBlackArgX)
        sta     a:ABS16(wSteerAntX)
        lda     a:ABS16(wSteerCommandBlackArgY)
        sta     a:ABS16(wSteerAntY)
        lda     a:ABS16(wSteerCommandBlackArgA)
        sta     a:ABS16(wSteerAntHeading)
        stz     a:ABS16(wSteerAntFlags)
        jsl     Steer_Home
        bra     Steer_Command_Red_Done
Steer_Command_Red_NotMode2:  cmp     #$0003
        bne     Steer_Command_Red_Done
        lda     a:ABS16(wSteerCommandBlackArgX)
        sta     a:ABS16(wSteerAntX)
        lda     a:ABS16(wSteerCommandBlackArgY)
        sta     a:ABS16(wSteerAntY)
        lda     a:ABS16(wSteerCommandBlackArgA)
        sta     a:ABS16(wSteerAntHeading)
        lda     #$0080
        sta     a:ABS16(wSteerAntFlags)
        jsl     Steer_Home
        bra     Steer_Command_Red_Done
Steer_Command_Red_TurnToHeading:  lda     a:ABS16(wNestCheckBehindArgA)
        beq     Steer_Command_Red_KeepHeading
        ldx     a:ABS16(wSteerCommandBlackArgA)
        ldy     a:ABS16(wNestCheckBehindArgA)
        dey
        jsl     TurnToward
        bra     Steer_Command_Red_Done
Steer_Command_Red_KeepHeading:  lda     a:ABS16(wSteerCommandBlackArgA)
Steer_Command_Red_Done:  rtl
; At the map edge (x 0/127, y 0/63) returns a random heading pointing inward; otherwise reports no edge.
EdgeBounce:
        lda     #$0003
        jsl     Rand
        cpx     #$0000
        bne     EdgeBounce_NotLeft
        cpy     #$0000
        bne     EdgeBounce_LeftNotTop
        clc
        adc     #$0003
        bra     EdgeBounce_Done
EdgeBounce_LeftNotTop:  cpy     #$003F
        bne     EdgeBounce_LeftMid
        inc     a
        bra     EdgeBounce_Done
EdgeBounce_LeftMid:  lda     #$0005
        jsl     Rand
        inc     a
        bra     EdgeBounce_Done
EdgeBounce_NotLeft:  cpy     #$0000
        bne     EdgeBounce_NotTop
        cpx     #$007F
        bne     EdgeBounce_TopMid
        clc
        adc     #$0005
        bra     EdgeBounce_Done
EdgeBounce_TopMid:  lda     #$0005
        jsl     Rand
        adc     #$0003
        bra     EdgeBounce_Done
EdgeBounce_NotTop:  cpx     #$007F
        bne     EdgeBounce_NotRight
        cpy     #$003F
        bne     EdgeBounce_RightMid
        clc
        adc     #$0007
        bra     EdgeBounce_Done
EdgeBounce_RightMid:  lda     #$0005
        jsl     Rand
        adc     #$0005
        bra     EdgeBounce_Done
EdgeBounce_NotRight:  cpy     #$003F
        bne     EdgeBounce_NoEdge
        lda     #$0005
        jsl     Rand
        adc     #$0007
        bra     EdgeBounce_Done
EdgeBounce_NoEdge:  lda     #$0000
EdgeBounce_Done:  rtl
; Turns heading one 45-degree step toward a desired heading: new = TurnTowardTab[cur*8 + desired].
TurnToward:
        txa
        asl     a
        asl     a
        asl     a
        pha
        tya
        clc
        adc     $01,s
        asl     a
        tax
        lda     f:TurnTowardTab,x
        ply
        rtl
; 8x8 turn table for TurnToward, row = current heading, column = desired: one 45-degree step
; toward it; an exactly opposite target turns one step (row 0 picks 7, row 4 picks 3).
TurnTowardTab:
        .word   $0000, $0001, $0001, $0001, $0007, $0007, $0007, $0007
        .word   $0000, $0001, $0002, $0002, $0002, $0002, $0000, $0000
        .word   $0001, $0001, $0002, $0003, $0003, $0003, $0003, $0001
        .word   $0002, $0002, $0002, $0003, $0004, $0004, $0004, $0004
        .word   $0003, $0003, $0003, $0003, $0004, $0005, $0005, $0005
        .word   $0006, $0006, $0004, $0004, $0004, $0005, $0006, $0006
        .word   $0007, $0007, $0007, $0005, $0005, $0005, $0006, $0007
        .word   $0000, $0000, $0000, $0000, $0006, $0006, $0006, $0007
