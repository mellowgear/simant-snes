; engine/hazards/antlions.asm -- ant lions

; Creates an antlion for each in-bounds (x,y) pair in wAntlionLevelTable; resets wAntlionCount,
; wAntlionClosedCount.
Antlion_InitFromLevel:
        pha
        stz     a:ABS16(wAntlionCount)
        stz     a:ABS16(wAntlionClosedCount)
        lda     #$0000
        sta     $01,s
@loop:  lda     $01,s
        cmp     #$0018
        beq     @done
        tax
        lda     a:ABS16(wAntlionLevelTable+2),x
        tay
        lda     a:ABS16(wAntlionLevelTable),x
        tax
        jsl     InMapBounds
        beq     @next
        jsl     Antlion_Create
@next:  lda     $01,s
        clc
        adc     #$0004
        sta     $01,s
        bra     @loop
@done:  pla
        rtl
; Ring tile offsets for the 3x3 pit ($30+{1,2,4,7,6,5,3,0}).
AntlionPitRingTiles:
        .word   $0001, $0002, $0004, $0007, $0006, $0005, $0003, $0000
; Draws a pit (centre $38, ring tiles) and appends wAntlionX/Y/State/Timer/Size.
; Bug: 6th antlion never counted/ticked (docs/bugs_and_glitches.md)
Antlion_Create:
        lda     #$0001
        sta     a:ABS16(wCellTerrainLayer)
        stx     a:ABS16(wAntlionCreateX)
        stx     a:ABS16(wCellTerrainX)
        sty     a:ABS16(wAntlionCreateY)
        sty     a:ABS16(wCellTerrainY)
        lda     #$0038
        sta     a:ABS16(wCellTerrainTile)
        jsl     Cell_SetTerrain
        lda     #$0000
        sta     a:ABS16(wAntlionCreateRingIndex)
@ring_loop:  lda     a:ABS16(wAntlionCreateRingIndex)
        cmp     #$0008
        beq     @append
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:ABS16(wAntlionCreateX)
        sta     a:ABS16(wAntlionCreateRingX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:ABS16(wAntlionCreateY)
        sta     a:ABS16(wAntlionCreateRingY)
        tay
        ldx     a:ABS16(wAntlionCreateRingX)
        lda     #$0001
        jsl     Cell_IsOpen
        cmp     #$0000
        beq     @next_ring
        lda     #$0001
        sta     a:ABS16(wCellTerrainLayer)
        lda     a:ABS16(wAntlionCreateRingX)
        sta     a:ABS16(wCellTerrainX)
        lda     a:ABS16(wAntlionCreateRingY)
        sta     a:ABS16(wCellTerrainY)
        lda     a:ABS16(wAntlionCreateRingIndex)
        asl     a
        tax
        lda     f:AntlionPitRingTiles,x
        clc
        adc     #$0030
        sta     a:ABS16(wCellTerrainTile)
        jsl     Cell_SetTerrain
@next_ring:  inc     a:ABS16(wAntlionCreateRingIndex)
        bra     @ring_loop
@append:  lda     a:ABS16(wAntlionCount)
        asl     a
        tax
        lda     a:ABS16(wAntlionCreateX)
        sta     a:ABS16(wAntlionX),x
        lda     a:ABS16(wAntlionCreateY)
        sta     a:ABS16(wAntlionY),x
        stz     a:ABS16(wAntlionState),x
        stz     a:ABS16(wAntlionTimer),x
        stz     a:ABS16(wAntlionSize),x
        lda     a:ABS16(wAntlionCount)
        cmp     #$0005
        bcs     @done
        inc     a
        sta     a:ABS16(wAntlionCount)
@done:  rtl
; Per pit by wAntlionState: 0 idle (covered -> 1/512 relocate; else Antlion_Hunt), 1 Antlion_StateMouth,
; 2 Antlion_StateClose.
Antlion_TickAll:
        lda     #$0000
        sta     a:ABS16(wAntlionIndex)
Antlion_TickAll_PitLoop:  lda     a:ABS16(wAntlionIndex)
        cmp     a:ABS16(wAntlionCount)
        bcc     @dispatch
        jmp     Antlion_StateClose_NextPit_Done

; ----------------------------------------------------------------------------
@dispatch:  asl     a
        tax
        lda     a:ABS16(wAntlionState),x
        lda     a:ABS16(wAntlionState),x
        beq     @idle
        jmp     Antlion_StateMouth

; ----------------------------------------------------------------------------
@idle:  lda     a:ABS16(wAntlionY),x
        sta     a:ABS16(wAntlionTempPitY)
        tay
        lda     a:ABS16(wAntlionX),x
        sta     a:ABS16(wAntlionTempPitX)
        tax
        lda     #$0001
        jsl     Cell_GetTerrain
        sta     a:ABS16(wAntlionTempCell)
        tax
        lda     #$0001
        jsl     Tile_IsPebble
        cmp     #$0000
        bne     @covered
        ldx     a:ABS16(wAntlionTempCell)
        lda     #$0001
        jsl     Tile_IsFood
        cmp     #$0000
        bne     @covered
        jmp     Antlion_Hunt

; ----------------------------------------------------------------------------
@covered:  lda     #$0200
        jsl     ::Bank02::Rand
        beq     @relocate
        jmp     @exit_loop

; ----------------------------------------------------------------------------
@relocate:  lda     #$0008
        jsl     ::Bank02::Rand
        sta     a:ABS16(wAntlionTempHeading)
        lda     #$0000
        sta     a:ABS16(wAntlionTempCounter)
@relocate_loop:  lda     a:ABS16(wAntlionTempCounter)
        cmp     #$0008
        beq     @relocate_done
        lda     a:ABS16(wAntlionTempHeading)
        asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        asl     a
        clc
        adc     a:ABS16(wAntlionTempPitY)
        sta     a:ABS16(wAntlionTempY)
        tay
        lda     f:::Bank02::HeadingDX,x
        asl     a
        clc
        adc     a:ABS16(wAntlionTempPitX)
        sta     a:ABS16(wAntlionTempX)
        tax
        lda     #$0001
        jsl     Cell_IsOpen
        cmp     #$0000
        beq     @relocate_next
        lda     #$0001
        sta     a:ABS16(wCellTerrainLayer)
        lda     a:ABS16(wAntlionTempX)
        sta     a:ABS16(wCellTerrainX)
        lda     a:ABS16(wAntlionTempY)
        sta     a:ABS16(wCellTerrainY)
        lda     a:ABS16(wAntlionTempCell)
        sta     a:ABS16(wCellTerrainTile)
        jsl     Cell_SetTerrain
        bra     @relocate_done
@relocate_next:  inc     a:ABS16(wAntlionTempCounter)
        lda     a:ABS16(wAntlionTempHeading)
        inc     a
        and     #$0007
        sta     a:ABS16(wAntlionTempHeading)
        bra     @relocate_loop
@relocate_done:  lda     a:ABS16(wAntlionIndex)
        asl     a
        tax
        lda     #ANTLION_MOUTH
        sta     a:ABS16(wAntlionState),x
        sta     a:ABS16(wAntlionSize),x
        lda     #$0019
        sta     a:ABS16(wAntlionTimer),x
        lda     a:ABS16(wAntlionIndex)
        jsl     Antlion_DrawPit
@exit_loop:  jmp     Antlion_StateClose_NextPit_Done

; ----------------------------------------------------------------------------
; Probes the pit centre and one random neighbour: yellow ant -> YA_Die(2); creature -> deleted,
; wStatBlackEaten / wStatRedEaten++; then state 1, timer 50.
Antlion_Hunt:
        lda     #$0000
        sta     a:ABS16(wAntlionTempHeading)
        sta     a:ABS16(wAntlionTempCounter)
@probe_loop:  lda     a:ABS16(wAntlionTempCounter)
        cmp     #$0002
        bne     @probe
        jmp     @hunt_done

; ----------------------------------------------------------------------------
@probe:  lda     a:ABS16(wAntlionTempHeading)
        asl     a
        tax
        lda     f:::Bank02::DirDY,x
        clc
        adc     a:ABS16(wAntlionTempPitY)
        sta     a:ABS16(wAntlionTempY)
        tay
        lda     f:::Bank02::DirDX,x
        clc
        adc     a:ABS16(wAntlionTempPitX)
        sta     a:ABS16(wAntlionTempX)
        tax
        jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wAntlionTempCell)
        cmp     #$0000
        bne     @occupied
        jmp     @probe_next

; ----------------------------------------------------------------------------
@occupied:  jsl     IsYellowAntCell
        cmp     #$0000
        beq     @eat_creature
        lda     #$0001
        sta     a:ABS16(wYAMoveToLayer)
        lda     a:ABS16(wAntlionIndex)
        asl     a
        tax
        lda     a:ABS16(wAntlionX),x
        sta     a:ABS16(wYAMoveToX)
        lda     a:ABS16(wAntlionY),x
        sta     a:ABS16(wYAMoveToY)
        lda     z:SIMDP(wYellowKind)
        sta     a:ABS16(wYAMoveToKind)
        lda     z:SIMDP(wYellowHeading)
        sta     a:ABS16(wYAMoveToHeading)
        jsl     YA_MoveTo
        lda     #DEATH_ANTLION
        jsl     YA_Die
        bra     @to_mouth_state
@eat_creature:  lda     #$0008
        jsl     ::Bank02::Rand
        bne     @eat_remove
@eat_remove:  ldx     a:ABS16(wAntlionTempX)
        ldy     a:ABS16(wAntlionTempY)
        jsl     ::Bank02::FindSurfCreatureAt
        sta     a:ABS16(wAntlionTempHeading)
        cmp     #$0000
        bmi     @count_eaten
        jsl     ::Bank02::Surface_Remove
@count_eaten:  lda     a:ABS16(wAntlionTempCell)
        and     #$0080
        bne     @red_eaten
        inc     a:ABS16(wStatBlackEaten)
        bne     @black_counted
        inc     a:ABS16(wStatBlackEatenHi)
@black_counted:  bra     @to_mouth_state
@red_eaten:  inc     a:ABS16(wStatRedEaten)
        bne     @to_mouth_state
        inc     a:ABS16(wStatRedEatenHi)
@to_mouth_state:  lda     a:ABS16(wAntlionIndex)
        asl     a
        tax
        lda     #ANTLION_MOUTH
        sta     a:ABS16(wAntlionState),x
        sta     a:ABS16(wAntlionSize),x
        lda     #$0032
        sta     a:ABS16(wAntlionTimer),x
        lda     a:ABS16(wAntlionIndex)
        jsl     Antlion_DrawPit
        bra     @hunt_done
@probe_next:  inc     a:ABS16(wAntlionTempCounter)
        lda     #$0008
        jsl     ::Bank02::Rand
        inc     a
        sta     a:ABS16(wAntlionTempHeading)
        jmp     @probe_loop

; ----------------------------------------------------------------------------
@hunt_done:  lda     a:ABS16(wAntlionTempCell)
        jmp     Antlion_StateClose_NextPit

; ----------------------------------------------------------------------------
; State 1: 7+ of 8 neighbours occupied -> Antlion_Remove; else grows wAntlionSize to 4, animates,
; then state 2.
Antlion_StateMouth:
        cmp     #$0001
        beq     @count_neighbours
        jmp     Antlion_StateClose

; ----------------------------------------------------------------------------
@count_neighbours:  lda     #$0000
        sta     a:ABS16(wAntlionTempCounter)
        sta     a:ABS16(wAntlionTempHeading)
@neighbour_loop:  lda     a:ABS16(wAntlionTempHeading)
        cmp     #$0008
        beq     @check_crowd
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        sta     a:ABS16(wAntlionTempX)
        lda     f:::Bank02::HeadingDY,x
        sta     a:ABS16(wAntlionTempY)
        lda     a:ABS16(wAntlionIndex)
        asl     a
        tax
        lda     a:ABS16(wAntlionY),x
        clc
        adc     a:ABS16(wAntlionTempY)
        sta     a:ABS16(wAntlionTempY)
        tay
        lda     a:ABS16(wAntlionX),x
        clc
        adc     a:ABS16(wAntlionTempX)
        sta     a:ABS16(wAntlionTempX)
        tax
        jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        sta     a:ABS16(wAntlionTempCell)
        cmp     #$0000
        beq     @next_neighbour
        inc     a:ABS16(wAntlionTempCounter)
@next_neighbour:  inc     a:ABS16(wAntlionTempHeading)
        bra     @neighbour_loop
@check_crowd:  lda     a:ABS16(wAntlionTempCounter)
        cmp     #$0007
        bcc     @grow
        lda     a:ABS16(wAntlionIndex)
        lda     a:ABS16(wAntlionIndex)
        jsl     Antlion_Remove
        jmp     Antlion_StateClose_NextPit

; ----------------------------------------------------------------------------
@grow:  lda     a:ABS16(wAntlionIndex)
        asl     a
        tax
        lda     a:ABS16(wAntlionSize),x
        cmp     #$0004
        bcs     @timer
        inc     a:ABS16(wAntlionSize),x
        bra     @redraw
@timer:  lda     a:ABS16(wAntlionTimer),x
        beq     @to_close
        bmi     @to_close
        dec     a:ABS16(wAntlionTimer),x
        lda     a:ABS16(wAntlionTimer),x
        and     #$0001
        beq     @redraw
        lda     #$0004
        jsl     ::Bank02::Rand
        adc     #$0003
        sta     a:ABS16(wAntlionSize),x
        bra     @redraw
@to_close:  lda     #ANTLION_CLOSE
        sta     a:ABS16(wAntlionState),x
        lda     #$0004
        sta     a:ABS16(wAntlionSize),x
@redraw:  lda     a:ABS16(wAntlionIndex)
        jsl     Antlion_DrawPit
        bra     Antlion_StateClose_NextPit
; State 2: wAntlionSize counts down; at 0 -> state 0 and wAntlionClosedCount++.
Antlion_StateClose:
        cmp     #$0002
        bne     Antlion_StateClose_NextPit
        lda     a:ABS16(wAntlionIndex)
        asl     a
        tax
        lda     a:ABS16(wAntlionSize),x
        beq     @closed
        bmi     @closed
        dec     a:ABS16(wAntlionSize),x
        bra     @close_redraw
@closed:  lda     #ANTLION_IDLE
        sta     a:ABS16(wAntlionState),x
        inc     a:ABS16(wAntlionClosedCount)
@close_redraw:  lda     a:ABS16(wAntlionIndex)
        jsl     Antlion_DrawPit
Antlion_StateClose_NextPit:  inc     a:ABS16(wAntlionIndex)
        jmp     Antlion_TickAll_PitLoop

; ----------------------------------------------------------------------------
Antlion_StateClose_NextPit_Done:  rtl
; Redraws the pit tile $38+wAntlionSize at wAntlionX/Y.
Antlion_DrawPit:
        asl     a
        tax
        lda     a:ABS16(wAntlionX),x
        sta     a:ABS16(wCellTerrainX)
        lda     a:ABS16(wAntlionY),x
        sta     a:ABS16(wCellTerrainY)
        lda     a:ABS16(wAntlionSize),x
        clc
        adc     #$0038
        sta     a:ABS16(wCellTerrainTile)
        lda     #$0001
        sta     a:ABS16(wCellTerrainLayer)
        jsl     Cell_SetTerrain
        rtl
; Unreferenced. X,Y = tile: searches antlions from the last down and returns the index (or a negative
; value). Buggy: the loop bound is cmp $000000 (long, not #0) and wAntlionX/Y are read unindexed.
Antlion_FindAtUnref:
        phx
        phy
        pha
        lda     a:ABS16(wAntlionCount)
        dec     a
        sta     $01,s
@loop:
        lda     $01,s
        cmp     f:$000000
        bmi     @done
        asl     a
        tax
        lda     a:ABS16(wAntlionX)
        cmp     $05,s
        bne     @next
        lda     a:ABS16(wAntlionY)
        cmp     $03,s
        beq     @done
@next:
        lda     $01,s
        dec     a
        sta     $01,s
        bra     @loop
@done:
        lda     $01,s
        ply
        ply
        ply
        rtl
; Removes an antlion: tile $3F at its centre, compacts the wAntlion* arrays, wAntlionCount--.
Antlion_Remove:
        pha
        pha
        asl     a
        tax
        lda     a:ABS16(wAntlionX),x
        sta     a:ABS16(wCellTerrainX)
        lda     a:ABS16(wAntlionY),x
        sta     a:ABS16(wCellTerrainY)
        lda     #$0001
        sta     a:ABS16(wCellTerrainLayer)
        lda     #$003F
        sta     a:ABS16(wCellTerrainTile)
        jsl     Cell_SetTerrain
        lda     a:ABS16(wAntlionCount)
        beq     @done
        bmi     @done
        dec     a:ABS16(wAntlionCount)
        lda     $03,s
        sta     $01,s
@shift_loop:  lda     $01,s
        cmp     a:ABS16(wAntlionCount)
        beq     @done
        asl     a
        tay
        inc     a
        inc     a
        tax
        lda     a:ABS16(wAntlionX),x
        pha
        lda     a:ABS16(wAntlionY),x
        pha
        lda     a:ABS16(wAntlionSize),x
        pha
        lda     a:ABS16(wAntlionState),x
        pha
        lda     a:ABS16(wAntlionTimer),x
        tyx
        sta     a:ABS16(wAntlionTimer),x
        pla
        sta     a:ABS16(wAntlionState),x
        pla
        sta     a:ABS16(wAntlionSize),x
        pla
        sta     a:ABS16(wAntlionY),x
        pla
        sta     a:ABS16(wAntlionX),x
        lda     $01,s
        inc     a
        sta     $01,s
        bra     @shift_loop
@done:  ply
        ply
        rtl
