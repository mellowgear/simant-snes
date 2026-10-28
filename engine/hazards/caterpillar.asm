; engine/hazards/caterpillar.asm -- caterpillar

; Clears wCaterpillarActive/X/Y/Step/Dir/SavedTiles; spawns snails (Snail_SpawnAll).
Caterpillar_Init:
        stz     a:ABS16(wCaterpillarActive)
        stz     a:ABS16(wCaterpillarX)
        stz     a:ABS16(wCaterpillarY)
        stz     a:ABS16(wCaterpillarStep)
        stz     a:ABS16(wCaterpillarDir)
        stz     a:ABS16(wCaterpillarSavedTiles)
        stz     a:ABS16(wCaterpillarSavedTiles+2)
        stz     a:ABS16(wCaterpillarSavedTiles+4)
        stz     a:ABS16(wCaterpillarSavedTiles+6)
        stz     a:ABS16(wCaterpillarSavedTiles+8)
        stz     a:ABS16(wCaterpillarSavedTiles+$A)
        lda     z:SIMDP(wIndoorArea)
        bne     @done
        jsl     Snail_SpawnAll
@done:  rtl
; Every 2nd tick (outdoor only, wIndoorArea=0): moves snails; spawns if inactive; probes the head:
; free -> advance; creature -> 6+ attackers eats it (popup $48, food); rock -> reverse; off map -> off.
Caterpillar_Tick:
        pha
        lda     z:SIMDP(wIndoorArea)
        cmp     #$0001
        bne     @outdoor
        jmp     @done

; ----------------------------------------------------------------------------
@outdoor:  jsl     Snail_MoveAll
        lda     a:ABS16(wCaterpillarActive)
        bne     @move
        jsl     Caterpillar_SpawnAtEdge
        sta     a:ABS16(wCaterpillarActive)
        lda     #$0004
        sta     a:ABS16(wCaterpillarStep)
        jmp     @done

; ----------------------------------------------------------------------------
@move:  ldx     a:ABS16(wCaterpillarX)
        ldy     a:ABS16(wCaterpillarY)
        lda     a:ABS16(wCaterpillarDir)
        bne     @probe_dir1
        dey
        bra     @probe
@probe_dir1:  cmp     #$0001
        bne     @probe_dir2
        inx
        bra     @probe
@probe_dir2:  cmp     #$0002
        bne     @probe_dir3
        iny
        bra     @probe
@probe_dir3:  cmp     #$0003
        bne     @probe
        dex
@probe:  jsl     Caterpillar_ProbeCell
        sta     $01,s
        cmp     #$0001
        bne     @not_creature
        jsl     Caterpillar_CountAttackers
        cmp     #$0000
        beq     @eaten_done
        stz     a:ABS16(wCaterpillarActive)
        lda     #EVENT_CATERPILLAR
        jsl     ::Bank02::PostMessage
        jsl     Caterpillar_TurnIntoFood
@eaten_done:  jmp     @done

; ----------------------------------------------------------------------------
@not_creature:  cmp     #$0002
        bne     @free_cell
        lda     #$0005
        sta     a:ABS16(wCaterpillarStep)
        lda     a:ABS16(wCaterpillarDir)
        inc     a
        inc     a
        and     #$0003
        sta     a:ABS16(wCaterpillarDir)
        asl     a
        tax
        lda     f:CaterpillarDirDX,x
        clc
        adc     a:ABS16(wCaterpillarX)
        sta     a:ABS16(wCaterpillarX)
        lda     f:CaterpillarDirDY,x
        clc
        adc     a:ABS16(wCaterpillarY)
        sta     a:ABS16(wCaterpillarY)
        jmp     @done

; ----------------------------------------------------------------------------
@free_cell:  dec     a:ABS16(wCaterpillarStep)
        lda     a:ABS16(wCaterpillarStep)
        cmp     #$0004
        bne     @mid_segment
        ldx     a:ABS16(wCaterpillarX)
        ldy     a:ABS16(wCaterpillarY)
        lda     a:ABS16(wCaterpillarDir)
        bne     @tail_dir1
        tya
        clc
        adc     a:ABS16(wCaterpillarStep)
        inc     a
        tay
        bra     @restore_tail
@tail_dir1:  cmp     #$0001
        bne     @tail_dir2
        txa
        sec
        sbc     a:ABS16(wCaterpillarStep)
        dec     a
        tax
        bra     @restore_tail
@tail_dir2:  cmp     #$0002
        bne     @tail_dir3
        tya
        sec
        sbc     a:ABS16(wCaterpillarStep)
        dec     a
        tay
        bra     @restore_tail
@tail_dir3:  txa
        clc
        adc     a:ABS16(wCaterpillarStep)
        inc     a
        tax
@restore_tail:  jsl     Caterpillar_RestoreTile
        bra     @head_segment
@mid_segment:  ldx     a:ABS16(wCaterpillarX)
        ldy     a:ABS16(wCaterpillarY)
        lda     a:ABS16(wCaterpillarDir)
        bne     @mid_dir1
        tya
        clc
        adc     a:ABS16(wCaterpillarStep)
        inc     a
        tay
        lda     #$006D
        bra     @put_mid
@mid_dir1:  cmp     #$0001
        bne     @mid_dir2
        txa
        sec
        sbc     a:ABS16(wCaterpillarStep)
        dec     a
        tax
        lda     #$0069
        bra     @put_mid
@mid_dir2:  cmp     #$0002
        bne     @mid_dir3
        tya
        sec
        sbc     a:ABS16(wCaterpillarStep)
        dec     a
        tay
        lda     #$006D
        bra     @put_mid
@mid_dir3:  txa
        clc
        adc     a:ABS16(wCaterpillarStep)
        inc     a
        tax
        lda     #$0069
@put_mid:  jsl     Caterpillar_PutTile
@head_segment:  ldx     a:ABS16(wCaterpillarX)
        ldy     a:ABS16(wCaterpillarY)
        lda     a:ABS16(wCaterpillarDir)
        bne     @head_dir1
        tya
        clc
        adc     a:ABS16(wCaterpillarStep)
        tay
        lda     #$006E
        bra     @put_head
@head_dir1:  cmp     #$0001
        bne     @head_dir2
        txa
        sec
        sbc     a:ABS16(wCaterpillarStep)
        tax
        lda     #$006A
        bra     @put_head
@head_dir2:  cmp     #$0002
        bne     @head_dir3
        tya
        sec
        sbc     a:ABS16(wCaterpillarStep)
        tay
        lda     #$006E
        bra     @put_head
@head_dir3:  txa
        clc
        adc     a:ABS16(wCaterpillarStep)
        tax
        lda     #$006A
@put_head:  jsl     Caterpillar_PutTile
        lda     a:ABS16(wCaterpillarStep)
        beq     @step_zero
        jmp     @done

; ----------------------------------------------------------------------------
@step_zero:  lda     a:ABS16(wCaterpillarDir)
        bne     @move_dir1
        dec     a:ABS16(wCaterpillarY)
        bra     @bounds_check
@move_dir1:  cmp     #$0001
        bne     @move_dir2
        inc     a:ABS16(wCaterpillarX)
        bra     @bounds_check
@move_dir2:  cmp     #$0002
        bne     @move_dir3
        inc     a:ABS16(wCaterpillarY)
        bra     @bounds_check
@move_dir3:  cmp     #$0003
        bne     @bounds_check
        dec     a:ABS16(wCaterpillarX)
@bounds_check:  lda     a:ABS16(wCaterpillarX)
        bpl     @x_nonneg
        cmp     #$FFFA
        bcc     @despawn
        bra     @new_cell
@x_nonneg:  cmp     #$0086
        beq     @x_ok
        bcs     @despawn
@x_ok:  lda     a:ABS16(wCaterpillarY)
        bpl     @y_nonneg
        cmp     #$FFFA
        bcc     @despawn
        bra     @new_cell
@y_nonneg:  cmp     #$0045
        beq     @new_cell
        bcc     @new_cell
@despawn:  stz     a:ABS16(wCaterpillarActive)
        bra     @done
@new_cell:  ldx     a:ABS16(wCaterpillarX)
        ldy     a:ABS16(wCaterpillarY)
        jsl     Caterpillar_SaveTile
        ldx     a:ABS16(wCaterpillarX)
        ldy     a:ABS16(wCaterpillarY)
        lda     a:ABS16(wCaterpillarDir)
        bne     @cell_dir1
        lda     #$006C
        jsl     Caterpillar_PutTile
        iny
        lda     #$006D
        jsl     Caterpillar_PutTile
        bra     @reset_step
@cell_dir1:  cmp     #$0001
        bne     @cell_dir2
        lda     #$006B
        jsl     Caterpillar_PutTile
        dex
        lda     #$0069
        jsl     Caterpillar_PutTile
        bra     @reset_step
@cell_dir2:  cmp     #$0002
        bne     @cell_dir3
        lda     #$006F
        jsl     Caterpillar_PutTile
        dey
        lda     #$006D
        jsl     Caterpillar_PutTile
        bra     @reset_step
@cell_dir3:  cmp     #$0003
        bne     @reset_step
        lda     #$0068
        jsl     Caterpillar_PutTile
        inx
        lda     #$0069
        jsl     Caterpillar_PutTile
@reset_step:  lda     #$0005
        sta     a:ABS16(wCaterpillarStep)
@done:  ply
        rtl
; Per-direction (0-3) step table for the caterpillar.
CaterpillarDirDX:
        .word   $0000, $0005, $0000, $FFFB
; Per-direction (0-3) y step.
CaterpillarDirDY:
        .word   $FFFB, $0000, $0005, $0000
; Saves the terrain under a body segment into wCaterpillarSavedTiles.
Caterpillar_SaveTile:
        phx
        phy
        jsl     InMapBounds
        cmp     #$0000
        beq     @done
        lda     $03,s
        tax
        lda     $01,s
        tay
        jsl     ::Bank02::MapIndex128
        lda     a:ABS16(wCaterpillarDir)
        and     #$0001
        beq     @use_y
        lda     $03,s
        bra     @index
@use_y:  lda     $01,s
@index:  jsl     ::Bank02::ModBy6
        asl     a
        tay
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        tyx
        sta     a:ABS16(wCaterpillarSavedTiles),x
@done:  ply
        ply
        rtl
; Restores a body segment's saved terrain from wCaterpillarSavedTiles.
Caterpillar_RestoreTile:
        phx
        phy
        jsl     InMapBounds
        cmp     #$0000
        beq     @done
        lda     $03,s
        tax
        lda     $01,s
        tay
        jsl     ::Bank02::MapIndex128
        txy
        lda     a:ABS16(wCaterpillarDir)
        and     #$0001
        beq     @use_y
        lda     $03,s
        bra     @index
@use_y:  lda     $01,s
@index:  jsl     ::Bank02::ModBy6
        asl     a
        tax
        lda     a:ABS16(wCaterpillarSavedTiles),x
        tyx
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
@done:  .a16
        ply
        ply
        rtl
; dir = Rand(4); enters from the opposite edge at a random x or y (wCaterpillarX/Y/Dir).
Caterpillar_SpawnAtEdge:
        lda     #$0004
        jsl     ::Bank02::Rand
        sta     a:ABS16(wCaterpillarDir)
        cmp     #$0000
        bne     @edge_dir1
        lda     #$0080
        jsl     ::Bank02::Rand
        sta     a:ABS16(wCaterpillarX)
        lda     #$003F
        sta     a:ABS16(wCaterpillarY)
        ldx     a:ABS16(wCaterpillarX)
        ldy     a:ABS16(wCaterpillarY)
        jsl     Caterpillar_SaveTile
        ldx     a:ABS16(wCaterpillarX)
        ldy     a:ABS16(wCaterpillarY)
        lda     #$006C
        jsl     Caterpillar_PutTile
        jmp     @done

; ----------------------------------------------------------------------------
@edge_dir1:  cmp     #$0001
        bne     @edge_dir2
        stz     a:ABS16(wCaterpillarX)
        lda     #$0040
        jsl     ::Bank02::Rand
        sta     a:ABS16(wCaterpillarY)
        ldx     a:ABS16(wCaterpillarX)
        ldy     a:ABS16(wCaterpillarY)
        jsl     Caterpillar_SaveTile
        ldx     a:ABS16(wCaterpillarX)
        ldy     a:ABS16(wCaterpillarY)
        lda     #$006B
        jsl     Caterpillar_PutTile
        bra     @done
@edge_dir2:  cmp     #$0002
        bne     @edge_dir3
        lda     #$0080
        jsl     ::Bank02::Rand
        sta     a:ABS16(wCaterpillarX)
        stz     a:ABS16(wCaterpillarY)
        ldx     a:ABS16(wCaterpillarX)
        ldy     a:ABS16(wCaterpillarY)
        jsl     Caterpillar_SaveTile
        ldx     a:ABS16(wCaterpillarX)
        ldy     a:ABS16(wCaterpillarY)
        lda     #$006F
        jsl     Caterpillar_PutTile
        bra     @done
@edge_dir3:  cmp     #$0003
        bne     @done
        lda     #$007F
        sta     a:ABS16(wCaterpillarX)
        lda     #$0040
        jsl     ::Bank02::Rand
        sta     a:ABS16(wCaterpillarY)
        ldx     a:ABS16(wCaterpillarX)
        ldy     a:ABS16(wCaterpillarY)
        jsl     Caterpillar_SaveTile
        ldx     a:ABS16(wCaterpillarX)
        ldy     a:ABS16(wCaterpillarY)
        lda     #$0068
        jsl     Caterpillar_PutTile
@done:  rtl
; Writes a caterpillar body tile ($68-$6F) into wSurfaceTerrain.
Caterpillar_PutTile:
        phx
        phy
        pha
        jsl     Caterpillar_ProbeCell
        cmp     #$0000
        bne     @blocked
        lda     $05,s
        tax
        lda     $03,s
        tay
        jsl     ::Bank02::MapIndex128
        lda     $01,s
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        lda     #$0001
        bra     @done
@blocked:  lda     #$0000
@done:  ply
        ply
        plx
        rtl
; Head probe: returns 0 free, 1 creature, 2 rock ($FF) for the cell ahead.
Caterpillar_ProbeCell:
        phx
        phy
        pha
        jsl     InMapBounds
        cmp     #$0000
        bne     @in_bounds
        lda     #$FFFF
        bra     @done
@in_bounds:  jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        beq     @check_rock
        lda     #$01
        bra     @store
@check_rock:  lda     a:ABS16(wSurfaceTerrain),x
        cmp     #TERRAIN_ROCK
        beq     @rock
        lda     #$00
        bra     @store
@rock:  lda     #$02
@store:  rep     #$20
@done:  .a16
        ply
        ply
        ply
        rtl
; Counts occupied cells in the 3x3 around the head (wCaterpillarX/Y).
Caterpillar_CountAttackers:
        stz     a:ABS16(wCaterpillarAttackerCount)
        lda     a:ABS16(wCaterpillarX)
        dec     a
        sta     a:ABS16(wCaterpillarCountAttackersTempX)
@x_loop:  lda     a:ABS16(wCaterpillarX)
        inc     a
        inc     a
        cmp     a:ABS16(wCaterpillarCountAttackersTempX)
        beq     @check_threshold
        lda     a:ABS16(wCaterpillarY)
        dec     a
        sta     a:ABS16(wCaterpillarCountAttackersTempY)
@y_loop:  lda     a:ABS16(wCaterpillarY)
        inc     a
        inc     a
        cmp     a:ABS16(wCaterpillarCountAttackersTempY)
        beq     @next_x
        ldx     a:ABS16(wCaterpillarCountAttackersTempX)
        ldy     a:ABS16(wCaterpillarCountAttackersTempY)
        jsl     Caterpillar_ProbeCell
        cmp     #$0001
        bne     @next_y
        inc     a:ABS16(wCaterpillarAttackerCount)
@next_y:  inc     a:ABS16(wCaterpillarCountAttackersTempY)
        bra     @y_loop
@next_x:  inc     a:ABS16(wCaterpillarCountAttackersTempX)
        bra     @x_loop
@check_threshold:  lda     a:ABS16(wCaterpillarAttackerCount)
        cmp     #$0005
        beq     @few
        bcc     @few
        lda     #$0001
        bra     @done
@few:  lda     #$0000
@done:  rtl
; Eaten caterpillar: drops 6 food tiles along the body.
Caterpillar_TurnIntoFood:
        lda     a:ABS16(wCaterpillarDir)
        bne     @dir1
        lda     #$0000
@up_loop:  cmp     #$0006
        beq     @up_done
        pha
        clc
        adc     a:ABS16(wCaterpillarY)
        tay
        ldx     a:ABS16(wCaterpillarX)
        jsl     Caterpillar_DropFoodAt
        pla
        inc     a
        bra     @up_loop
@up_done:  bra     @done
@dir1:  cmp     #$0001
        bne     @dir2
        lda     #$0000
@dir1_loop:  cmp     #$0006
        beq     @dir1_done
        pha
        sec
        sbc     a:ABS16(wCaterpillarX)
        eor     #$FFFF
        inc     a
        tax
        ldy     a:ABS16(wCaterpillarY)
        jsl     Caterpillar_DropFoodAt
        pla
        inc     a
        bra     @dir1_loop
@dir1_done:  bra     @done
@dir2:  cmp     #$0002
        bne     @dir3
        lda     #$0000
@dir2_loop:  cmp     #$0006
        beq     @dir2_done
        pha
        sec
        sbc     a:ABS16(wCaterpillarY)
        eor     #$FFFF
        inc     a
        tay
        ldx     a:ABS16(wCaterpillarX)
        jsl     Caterpillar_DropFoodAt
        pla
        inc     a
        bra     @dir2_loop
@dir2_done:  bra     @done
@dir3:  cmp     #$0003
        bne     @done
        lda     #$0000
@dir3_loop:  cmp     #$0006
        beq     @done
        pha
        clc
        adc     a:ABS16(wCaterpillarX)
        tax
        ldy     a:ABS16(wCaterpillarY)
        jsl     Caterpillar_DropFoodAt
        pla
        inc     a
        bra     @dir3_loop
@done:  rtl
; Drops food at one body tile if in bounds.
Caterpillar_DropFoodAt:
        jsl     InMapBounds
        cmp     #$0000
        beq     @done
        phx
        phy
        jsl     Caterpillar_RestoreTile
        ply
        plx
        jsl     ::Bank02::MapIndex128
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        cmp     #$22
        bcs     @no_food
        lda     #$49
        sta     a:ABS16(wSurfaceTerrain),x
@no_food:  rep     #$20
@done:  .a16
        rtl
