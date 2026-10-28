; engine/yellow_ant/cells.asm -- creature records and cell/tile predicates


; A = layer; X,Y = cell; layer <= 1 tail-calls InMapBounds (surface), else Nest_InBounds (nest bounds, ?); returns A = 1 inside
Layer_InBounds:
        cmp     #$0001
        beq     @surface
        bcs     @nest
@surface:  jmp     InMapBounds

; ----------------------------------------------------------------------------
@nest:  jmp     Nest_InBounds

; ----------------------------------------------------------------------------
; Returns 1 if the occupancy byte in A is $FE/$FF (yellow ant). Large yellow-ant helper code follows.
IsYellowAntCell:
        cmp     #$00FF
        beq     @yes
        cmp     #$00FE
        bne     @no
@yes:  lda     #$0001
        rtl
@no:  lda     #$0000
        rtl

; Zeroes the 5 byte-pointers wCreatureRecAux/FFD/FFB/FF9/FF7, then copies creature record wCreatureRecSlot of table wCreatureRecLayer (0/1 surface, 2 black nest, else red nest) into them (EFF7 x, EFF9 y, EFFB flags, EFFD state, EFFF aux); A = 1 ok, 0 if the slot is out of range
Creature_LoadRecord:
        lda     #$0000
        ldx     a:ABS16(wCreatureRecAux)
        sta     a:$00,x
        ldx     a:ABS16(wCreatureRecState)
        sta     a:$00,x
        ldx     a:ABS16(wCreatureRecFlags)
        sta     a:$00,x
        ldx     a:ABS16(wCreatureRecY)
        sta     a:$00,x
        ldx     a:ABS16(wCreatureRecX)
        sta     a:$00,x
        lda     a:ABS16(wCreatureRecLayer)
        cmp     #$0001
        beq     @surface
        bcs     @nest_b
@surface:  lda     a:ABS16(wCreatureRecSlot)
        bmi     @invalid
        cmp     a:ABS16(wSurfaceCount)
        bcc     @load
@invalid:  lda     #$0000
        rtl
@load:  tax
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceX),x
        pha
        lda     a:ABS16(wSurfaceY),x
        pha
        lda     a:ABS16(wSurfaceFlags),x
        pha
        lda     a:ABS16(wSurfaceState),x
        pha
        lda     a:ABS16(wSurfaceAux),x
        ldx     a:ABS16(wCreatureRecAux)
        sta     a:$00,x
        pla
        ldx     a:ABS16(wCreatureRecState)
        sta     a:$00,x
        pla
        ldx     a:ABS16(wCreatureRecFlags)
        sta     a:$00,x
        pla
        ldx     a:ABS16(wCreatureRecY)
        sta     a:$00,x
        pla
        ldx     a:ABS16(wCreatureRecX)
        sta     a:$00,x
        rep     #$20
        .a16
        jmp     @ok

; ----------------------------------------------------------------------------
@nest_b:  lda     a:ABS16(wCreatureRecLayer)
        cmp     #$0002
        bne     @red_nest
        lda     a:ABS16(wCreatureRecSlot)
        bmi     @black_bad_slot
        cmp     a:ABS16(wBlackNestCount)
        bcc     @black_load
@black_bad_slot:  lda     #$0000
        rtl
@black_load:  tax
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestX),x
        pha
        lda     a:ABS16(wBlackNestY),x
        pha
        lda     a:ABS16(wBlackNestFlags),x
        pha
        lda     a:ABS16(wBlackNestState),x
        pha
        lda     a:ABS16(wBlackNestAux),x
        ldx     a:ABS16(wCreatureRecAux)
        sta     a:$00,x
        pla
        ldx     a:ABS16(wCreatureRecState)
        sta     a:$00,x
        pla
        ldx     a:ABS16(wCreatureRecFlags)
        sta     a:$00,x
        pla
        ldx     a:ABS16(wCreatureRecY)
        sta     a:$00,x
        pla
        ldx     a:ABS16(wCreatureRecX)
        sta     a:$00,x
        rep     #$20
        .a16
        bra     @ok
@red_nest:  lda     a:ABS16(wCreatureRecSlot)
        bmi     @red_bad_slot
        cmp     a:ABS16(wRedNestCount)
        bcc     @red_load
@red_bad_slot:  lda     #$0000
        rtl
@red_load:  tax
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestX),x
        pha
        lda     a:ABS16(wRedNestY),x
        pha
        lda     a:ABS16(wRedNestFlags),x
        pha
        lda     a:ABS16(wRedNestState),x
        pha
        lda     a:ABS16(wRedNestAux),x
        ldx     a:ABS16(wCreatureRecAux)
        sta     a:$00,x
        pla
        ldx     a:ABS16(wCreatureRecState)
        sta     a:$00,x
        pla
        ldx     a:ABS16(wCreatureRecFlags)
        sta     a:$00,x
        pla
        ldx     a:ABS16(wCreatureRecY)
        sta     a:$00,x
        pla
        ldx     a:ABS16(wCreatureRecX)
        sta     a:$00,x
        rep     #$20
@ok:  .a16
        lda     #$0001
        rtl

; Writes x,y,flags,state,aux (values in wCreatureRecX,EFF9,EFFB,EFFD,EFFF) into slot wCreatureRecSlot of table wCreatureRecLayer (1 surface / 2 black nest / 3 red nest); out-of-range slot = silent no-op
Creature_SetSlot:
        lda     a:ABS16(wCreatureRecLayer)
        cmp     #$0001
        beq     @surface_range
        bcs     @nest
@surface_range:  lda     a:ABS16(wCreatureRecSlot)
        bmi     @bad_slot
        cmp     a:ABS16(wSurfaceCount)
        bcc     @store_surface
@bad_slot:  rtl
@store_surface:  ldx     a:ABS16(wCreatureRecSlot)
        sep     #$20
        .a8
        lda     a:ABS16(wCreatureRecX)
        sta     a:ABS16(wSurfaceX),x
        lda     a:ABS16(wCreatureRecY)
        sta     a:ABS16(wSurfaceY),x
        lda     a:ABS16(wCreatureRecFlags)
        sta     a:ABS16(wSurfaceFlags),x
        lda     a:ABS16(wCreatureRecState)
        sta     a:ABS16(wSurfaceState),x
        lda     a:ABS16(wCreatureRecAux)
        sta     a:ABS16(wSurfaceAux),x
        rep     #$20
        .a16
        bra     @done
@nest:  lda     a:ABS16(wCreatureRecLayer)
        cmp     #$0002
        bne     @red_nest
        lda     a:ABS16(wCreatureRecSlot)
        bmi     @black_bad_slot
        cmp     a:ABS16(wBlackNestCount)
        bcc     @store_black
@black_bad_slot:  rtl
@store_black:  ldx     a:ABS16(wCreatureRecSlot)
        sep     #$20
        .a8
        lda     a:ABS16(wCreatureRecX)
        sta     a:ABS16(wBlackNestX),x
        lda     a:ABS16(wCreatureRecY)
        sta     a:ABS16(wBlackNestY),x
        lda     a:ABS16(wCreatureRecFlags)
        sta     a:ABS16(wBlackNestFlags),x
        lda     a:ABS16(wCreatureRecState)
        sta     a:ABS16(wBlackNestState),x
        lda     a:ABS16(wCreatureRecAux)
        sta     a:ABS16(wBlackNestAux),x
        rep     #$20
        .a16
        bra     @done
@red_nest:  lda     a:ABS16(wCreatureRecSlot)
        bmi     @red_bad_slot
        cmp     a:ABS16(wRedNestCount)
        bcc     @store_red
@red_bad_slot:  rtl
@store_red:  ldx     a:ABS16(wCreatureRecSlot)
        sep     #$20
        .a8
        lda     a:ABS16(wCreatureRecX)
        sta     a:ABS16(wRedNestX),x
        lda     a:ABS16(wCreatureRecY)
        sta     a:ABS16(wRedNestY),x
        lda     a:ABS16(wCreatureRecFlags)
        sta     a:ABS16(wRedNestFlags),x
        lda     a:ABS16(wCreatureRecState)
        sta     a:ABS16(wRedNestState),x
        lda     a:ABS16(wCreatureRecAux)
        sta     a:ABS16(wRedNestAux),x
        rep     #$20
@done:  .a16
        rtl

; Searches table wFindByFlagsLayer (1 surface/2 black/3 red) backwards for a slot with x == wFindByFlagsX, y == wFindByFlagsY and (flags & wFindByFlagsMask) in [wFindByFlagsMin, wFindByFlagsMax]; A = slot or $FFFF
Creature_FindByFlagsAt:
        lda     a:ABS16(wFindByFlagsLayer)
        cmp     #$0001
        beq     @surface
        bcs     @not_surface
@surface:  lda     a:ABS16(wSurfaceCount)
        sta     a:ABS16(wFindByFlagsCount)
        lda     #$C000
        sta     a:ABS16(wFindByFlagsXTable)
        lda     #$C3E8
        sta     a:ABS16(wFindByFlagsYTable)
        lda     #$CBB8
        sta     a:ABS16(wFindByFlagsFlagsTable)
        bra     @start_search
@not_surface:  cmp     #$0002
        bne     @red_nest
        lda     a:ABS16(wBlackNestCount)
        sta     a:ABS16(wFindByFlagsCount)
        lda     #$D388
        sta     a:ABS16(wFindByFlagsXTable)
        lda     #$D57C
        sta     a:ABS16(wFindByFlagsYTable)
        lda     #$D964
        sta     a:ABS16(wFindByFlagsFlagsTable)
        bra     @start_search
@red_nest:  lda     a:ABS16(wRedNestCount)
        sta     a:ABS16(wFindByFlagsCount)
        lda     #$DD4C
        sta     a:ABS16(wFindByFlagsXTable)
        lda     #$DF40
        sta     a:ABS16(wFindByFlagsYTable)
        lda     #$E328
        sta     a:ABS16(wFindByFlagsFlagsTable)
@start_search:  lda     a:ABS16(wFindByFlagsCount)
        dec     a
        sta     a:ABS16(wFindByFlagsSlot)
@loop:  lda     a:ABS16(wFindByFlagsSlot)
        bmi     @done
        clc
        adc     a:ABS16(wFindByFlagsFlagsTable)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        and     a:ABS16(wFindByFlagsMask)
        sta     a:ABS16(wFindByFlagsMasked)
        lda     a:ABS16(wFindByFlagsSlot)
        clc
        adc     a:ABS16(wFindByFlagsXTable)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        cmp     a:ABS16(wFindByFlagsX)
        bne     @next
        lda     a:ABS16(wFindByFlagsSlot)
        clc
        adc     a:ABS16(wFindByFlagsYTable)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        cmp     a:ABS16(wFindByFlagsY)
        bne     @next
        lda     a:ABS16(wFindByFlagsMasked)
        cmp     a:ABS16(wFindByFlagsMin)
        bcc     @next
        cmp     a:ABS16(wFindByFlagsMax)
        beq     @found
        bcs     @next
@found:  bra     @done
@next:  dec     a:ABS16(wFindByFlagsSlot)
        bra     @loop
@done:  lda     a:ABS16(wFindByFlagsSlot)
        rtl

; Searches table wFindExactLayer backwards for a slot with x == wFindExactX, y == wFindExactY and flags == wFindExactFlags exactly; A = slot or $FFFF
Creature_FindExact:
        lda     a:ABS16(wFindExactLayer)
        cmp     #$0001
        beq     @surface
        bcs     @not_surface
@surface:  lda     a:ABS16(wSurfaceCount)
        sta     a:ABS16(wFindExactCount)
        lda     #$C000
        sta     a:ABS16(wFindExactXTable)
        lda     #$C3E8
        sta     a:ABS16(wFindExactYTable)
        lda     #$CBB8
        sta     a:ABS16(wFindExactFlagsTable)
        bra     @start_search
@not_surface:  cmp     #$0002
        bne     @red_nest
        lda     a:ABS16(wBlackNestCount)
        sta     a:ABS16(wFindExactCount)
        lda     #$D388
        sta     a:ABS16(wFindExactXTable)
        lda     #$D57C
        sta     a:ABS16(wFindExactYTable)
        lda     #$D964
        sta     a:ABS16(wFindExactFlagsTable)
        bra     @start_search
@red_nest:  lda     a:ABS16(wRedNestCount)
        sta     a:ABS16(wFindExactCount)
        lda     #$DD4C
        sta     a:ABS16(wFindExactXTable)
        lda     #$DF40
        sta     a:ABS16(wFindExactYTable)
        lda     #$E328
        sta     a:ABS16(wFindExactFlagsTable)
@start_search:  lda     a:ABS16(wFindExactCount)
        dec     a
        sta     a:ABS16(wFindExactSlot)
@loop:  lda     a:ABS16(wFindExactSlot)
        bmi     @done
        lda     a:ABS16(wFindExactSlot)
        clc
        adc     a:ABS16(wFindExactXTable)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        cmp     a:ABS16(wFindExactX)
        bne     @next
        lda     a:ABS16(wFindExactSlot)
        clc
        adc     a:ABS16(wFindExactYTable)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        cmp     a:ABS16(wFindExactY)
        bne     @next
        lda     a:ABS16(wFindExactSlot)
        clc
        adc     a:ABS16(wFindExactFlagsTable)
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        cmp     a:ABS16(wFindExactFlags)
        beq     @done
@next:  dec     a:ABS16(wFindExactSlot)
        bra     @loop
@done:  lda     a:ABS16(wFindExactSlot)
        rtl

; (no label in the source, bytes at $A2B0) A=layer, X,Y: 1 if Cell_IsOpenStrict holds for the cell and all 8 neighbours, else 0
Cell_Is3x3Open:
        sta     a:$F369
        stx     a:$F36B
        sty     a:$F36D
        jsl     Cell_IsOpenStrict
        cmp     #$0000
        beq     @blocked
        stz     a:$F36F
@loop:
        lda     a:$F36F
        cmp     #$0008
        beq     @allOpen
        asl     a
        tax
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     a:$F36D
        tay
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     a:$F36B
        tax
        lda     a:$F369
        jsl     Cell_IsOpenStrict
        cmp     #$0000
        beq     @blocked
        inc     a:$F36F
        bra     @loop
@allOpen:
        lda     #$0001
        rtl
@blocked:
        lda     #$0000
        rtl

; (no label in the source) A=layer, X,Y: 1 if terrain is valid, the cell is unoccupied (or holds only the yellow ant) and terrain < $10 on the surface / < 8 in a nest; else 0
Cell_IsOpenStrict:
        sta     a:ABS16(wCellIsOpenArgLayer)
        stx     a:ABS16(wCellIsOpenArgX)
        sty     a:ABS16(wCellIsOpenArgY)
        stz     a:ABS16(wCellIsOpenResult)
        jsl     Cell_GetTerrain
        sta     a:ABS16(wCellIsOpenTerrain)
        cmp     #$0000
        bmi     @done
        lda     a:ABS16(wCellIsOpenArgLayer)
        ldx     a:ABS16(wCellIsOpenArgX)
        ldy     a:ABS16(wCellIsOpenArgY)
        jsl     Cell_GetOccupant
        cmp     #$0000
        bmi     @check_terrain
        jsl     IsYellowAntCell
        cmp     #$0000
        beq     @done
@check_terrain:  lda     a:ABS16(wCellIsOpenArgLayer)
        cmp     #$0001
        beq     @surface_limit
        bcs     @nest_limit
@surface_limit:  lda     a:ABS16(wCellIsOpenTerrain)
        cmp     #$0010
        bcs     @done
        lda     #$0001
        sta     a:ABS16(wCellIsOpenResult)
        bra     @done
@nest_limit:  lda     a:ABS16(wCellIsOpenTerrain)
        cmp     #$0008
        bcs     @done
        lda     #$0001
        sta     a:ABS16(wCellIsOpenResult)
@done:  lda     a:ABS16(wCellIsOpenResult)
        rtl

; A=layer, X,Y: like Cell_IsOpenStrict but the surface limit is terrain < $22 (nests < 8); 1 = a creature may be put here
Cell_IsOpen:
        sta     a:ABS16(wCellIsOpenArgLayer)
        stx     a:ABS16(wCellIsOpenArgX)
        sty     a:ABS16(wCellIsOpenArgY)
        stz     a:ABS16(wCellIsOpenResult)
        jsl     Cell_GetTerrain
        sta     a:ABS16(wCellIsOpenTerrain)
        cmp     #$0000
        bmi     @done
        lda     a:ABS16(wCellIsOpenArgLayer)
        ldx     a:ABS16(wCellIsOpenArgX)
        ldy     a:ABS16(wCellIsOpenArgY)
        jsl     Cell_GetOccupant
        cmp     #$0000
        bmi     @check_terrain
        jsl     IsYellowAntCell
        cmp     #$0000
        beq     @done
@check_terrain:  lda     a:ABS16(wCellIsOpenArgLayer)
        cmp     #$0001
        beq     @surface_limit
        bcs     @nest_limit
@surface_limit:  lda     a:ABS16(wCellIsOpenTerrain)
        cmp     #$0022
        bcs     @done
        lda     #$0001
        sta     a:ABS16(wCellIsOpenResult)
        bra     @done
@nest_limit:  lda     a:ABS16(wCellIsOpenTerrain)
        cmp     #$0008
        bcs     @done
        lda     #$0001
        sta     a:ABS16(wCellIsOpenResult)
@done:  lda     a:ABS16(wCellIsOpenResult)
        rtl

; Adds a creature: wSpawnLayer = layer, EFCD/EFCF = x,y, EFD1 = flags, EFD3 = state, wSpawnAux = aux; refuses when the table is full (surface 1000, nests 500); on success marks the cell occupied; A = 1 added / 0 full
Creature_Spawn:
        lda     a:ABS16(wSpawnX)
        sta     a:ABS16(wNestAddX)
        lda     a:ABS16(wSpawnY)
        sta     a:ABS16(wNestAddY)
        lda     a:ABS16(wSpawnFlags)
        sta     a:ABS16(wNestAddFlags)
        lda     a:ABS16(wSpawnState)
        sta     a:ABS16(wNestAddState)
        lda     a:ABS16(wSpawnAux)
        sta     a:ABS16(wNestAddAux)
        lda     #$0000
        sta     a:ABS16(wCreatureSpawnAdded)
        lda     a:ABS16(wSpawnLayer)
        cmp     #$0001
        beq     @surface
        bcs     @not_surface
@surface:  lda     a:ABS16(wSurfaceCount)
        cmp     #$03E8
        bcs     @added_check
        jsl     ::Bank02::Surface_Add
        lda     #$0001
        sta     a:ABS16(wCreatureSpawnAdded)
        bra     @added_check
@not_surface:  cmp     #$0002
        bne     @red_nest
        lda     a:ABS16(wBlackNestCount)
        cmp     #$01F4
        bcs     @added_check
        jsl     ::Bank02::NestB_Add
        lda     #$0001
        sta     a:ABS16(wCreatureSpawnAdded)
        bra     @added_check
@red_nest:  lda     a:ABS16(wRedNestCount)
        cmp     #$01F4
        bcs     @added_check
        jsl     ::Bank02::NestC_Add
        lda     #$0001
        sta     a:ABS16(wCreatureSpawnAdded)
@added_check:  lda     a:ABS16(wCreatureSpawnAdded)
        beq     @done
        lda     a:ABS16(wSpawnX)
        sta     a:ABS16(wCellSetX)
        lda     a:ABS16(wSpawnY)
        sta     a:ABS16(wCellSetY)
        lda     a:ABS16(wSpawnFlags)
        sta     a:ABS16(wCellSetMarker)
        lda     a:ABS16(wSpawnLayer)
        sta     a:ABS16(wCellSetLayer)
        jsl     Cell_SetOccupancy
@done:  lda     a:ABS16(wCreatureSpawnAdded)
        rtl

; wCellSetLayer = layer, F00D/F00F = x,y, F011 = byte: stores it into the occupancy map; in a nest a nonzero byte on a diggable cell also calls Nest_DigCellAt and returns 1; otherwise 0 (also 0 if out of bounds)
Cell_SetOccupancy:
        lda     a:ABS16(wCellSetLayer)
        ldx     a:ABS16(wCellSetX)
        ldy     a:ABS16(wCellSetY)
        jsl     Layer_InBounds
        cmp     #$0000
        bne     @bounds_ok
        jmp     @done

; ----------------------------------------------------------------------------
@bounds_ok:  lda     a:ABS16(wCellSetLayer)
        cmp     #$0001
        beq     @surface
        bcs     @black_nest
@surface:  ldx     a:ABS16(wCellSetX)
        ldy     a:ABS16(wCellSetY)
        jsl     ::Bank02::MapIndex128
        lda     a:ABS16(wCellSetMarker)
        sep     #$20
        .a8
        sta     a:$00,x
        rep     #$20
        .a16
        jmp     @no_dig

; ----------------------------------------------------------------------------
@black_nest:  cmp     #$0002
        bne     @red_nest
        ldx     a:ABS16(wCellSetX)
        ldy     a:ABS16(wCellSetY)
        jsl     ::Bank02::MapIndex64
        lda     a:ABS16(wCellSetMarker)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        cmp     #$0000
        beq     @no_dig
        ldx     a:ABS16(wCellSetX)
        ldy     a:ABS16(wCellSetY)
        lda     a:ABS16(wCellSetLayer)
        jsl     Nest_IsSoilOrStrip
        cmp     #$0000
        beq     @no_dig
        ldx     a:ABS16(wCellSetX)
        ldy     a:ABS16(wCellSetY)
        lda     a:ABS16(wCellSetLayer)
        jsl     ::Bank02::Nest_DigCellAt
        lda     #$0001
        bra     @done
@red_nest:  ldx     a:ABS16(wCellSetX)
        ldy     a:ABS16(wCellSetY)
        jsl     ::Bank02::MapIndex64
        lda     a:ABS16(wCellSetMarker)
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestOccupancy),x
        rep     #$20
        .a16
        cmp     #$0000
        beq     @no_dig
        ldx     a:ABS16(wCellSetX)
        ldy     a:ABS16(wCellSetY)
        lda     a:ABS16(wCellSetLayer)
        jsl     Nest_IsSoilOrStrip
        cmp     #$0000
        beq     @no_dig
        ldx     a:ABS16(wCellSetX)
        ldy     a:ABS16(wCellSetY)
        lda     a:ABS16(wCellSetLayer)
        jsl     ::Bank02::Nest_DigCellAt
        lda     #$0001
        bra     @done
@no_dig:  lda     #$0000
@done:  rtl

; A = creature flags; 1 if (flags & $7F) is 1..7 (kind 0 = egg/larva, colony bit ignored), else 0
Flags_IsEgg:
        and     #$007F
        cmp     #$0001
        bcc     @no
        cmp     #$0007
        beq     @yes
        bcs     @no
@yes:  lda     #$0001
        rtl
@no:  lda     #$0000
        rtl

; A = layer, X = tile: 1 if layer >= 2 and tile is $1C-$1F (nest row-0 surface strip)
Tile_IsNestStrip:
        cmp     #$0002
        bcc     @no
        txa
        cmp     #$001C
        bcc     @no
        cmp     #$001F
        beq     @yes
        bcs     @no
@yes:  lda     #$0001
        rtl
@no:  lda     #$0000
        rtl

; A = layer, X = tile: surface -> IsFoodTile, nest -> Tile_IsNestFood
Tile_IsFood:
        cmp     #$0001
        beq     @surface
        bcs     @nest
@surface:  txa
        jsl     ::Bank02::IsFoodTile
        rtl
@nest:  txa
        jsl     Tile_IsNestFood
        rtl

; A = layer, X = tile: 1 if surface tile $51-$53 or nest tile $30-$31
Tile_IsPebble:
        cmp     #$0001
        beq     @surface
        bcs     @nest
@surface:  cmp     #$0001
        bne     @no_surface
        cpx     #$0051
        bcc     @no_surface
        cpx     #$0053
        beq     @yes_surface
        bcs     @no_surface
@yes_surface:  lda     #$0001
        rtl
@no_surface:  lda     #$0000
        rtl
@nest:  cpx     #$0030
        bcc     @no_nest
        cpx     #$0031
        beq     @yes_nest
        bcs     @no_nest
@yes_nest:  lda     #$0001
        rtl
@no_nest:  lda     #$0000
        rtl

; A = tile: 1 if $10-$13 (food pile in a nest)
Tile_IsNestFood:
        cmp     #$0010
        bcc     @no
        cmp     #$0013
        beq     @yes
        bcs     @no
@yes:  lda     #$0001
        rtl
@no:  lda     #$0000
        rtl

; A = layer, X,Y: 1 if the cell's terrain is a food tile (surface IsFoodTile / nest $10-$13), 0 otherwise or out of bounds
Cell_IsFood:
        pha
        pha
        jsl     Cell_GetTerrain
        sta     $01,s
        cmp     #$0000
        bpl     @valid
        lda     #$0000
        bra     @done
@valid:  lda     $03,s
        cmp     #$0001
        beq     @surface
        bcs     @nest
@surface:  lda     $01,s
        jsl     ::Bank02::IsFoodTile
        bra     @done
@nest:  lda     $01,s
        jsl     Tile_IsNestFood
@done:  ply
        ply
        rtl

; A = layer, X,Y: returns the occupancy byte of the cell, or $FFFF if the cell is empty or out of bounds
Cell_GetOccupant:
        sta     a:ABS16(wCellGetOccupantArgLayer)
        stx     a:ABS16(wCellGetOccupantArgX)
        sty     a:ABS16(wCellGetOccupantArgY)
        lda     #$FFFF
        sta     a:ABS16(wCellGetOccupantResult)
        lda     a:ABS16(wCellGetOccupantArgLayer)
        jsl     Layer_InBounds
        cmp     #$0000
        beq     @done
        ldx     a:ABS16(wCellGetOccupantArgX)
        ldy     a:ABS16(wCellGetOccupantArgY)
        lda     a:ABS16(wCellGetOccupantArgLayer)
        cmp     #$0001
        beq     @surface
        bcs     @not_surface
@surface:  jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:$00,x
        rep     #$20
        .a16
        bra     @store
@not_surface:  cmp     #$0002
        bne     @red_nest
        jsl     ::Bank02::MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
        .a16
        bra     @store
@red_nest:  jsl     ::Bank02::MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestOccupancy),x
        rep     #$20
@store:  .a16
        sta     a:ABS16(wCellGetOccupantResult)
        bne     @done
        dec     a
        sta     a:ABS16(wCellGetOccupantResult)
@done:  lda     a:ABS16(wCellGetOccupantResult)
        rtl

; A = layer, X,Y: returns the terrain tile of the cell, or $FFFF if out of bounds
Cell_GetTerrain:
        sta     a:ABS16(wCellGetTerrainArgLayer)
        stx     a:ABS16(wCellGetTerrainArgX)
        sty     a:ABS16(wCellGetTerrainArgY)
        lda     #$FFFF
        sta     a:ABS16(wCellGetTerrainResult)
        lda     a:ABS16(wCellGetTerrainArgLayer)
        jsl     Layer_InBounds
        cmp     #$0000
        beq     @out_of_bounds
        ldx     a:ABS16(wCellGetTerrainArgX)
        ldy     a:ABS16(wCellGetTerrainArgY)
        lda     a:ABS16(wCellGetTerrainArgLayer)
        cmp     #$0001
        beq     @surface
        bcs     @not_surface
@surface:  jsl     ::Bank02::MapIndex128
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        bra     @done
@not_surface:  cmp     #$0002
        bne     @red_nest
        jsl     ::Bank02::MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        bra     @done
@red_nest:  jsl     ::Bank02::MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestTerrain),x
        rep     #$20
        .a16
        rtl
@out_of_bounds:  lda     #$FFFF
@done:  rtl

; wCellTerrainLayer = layer, F015/F017 = x,y, F019 = tile: writes the terrain tile (ignored if out of bounds)
Cell_SetTerrain:
        lda     a:ABS16(wCellTerrainLayer)
        ldx     a:ABS16(wCellTerrainX)
        ldy     a:ABS16(wCellTerrainY)
        jsl     Layer_InBounds
        cmp     #$0000
        beq     @done
        ldx     a:ABS16(wCellTerrainX)
        ldy     a:ABS16(wCellTerrainY)
        lda     a:ABS16(wCellTerrainLayer)
        cmp     #$0001
        beq     @surface
        bcs     @not_surface
@surface:  jsl     ::Bank02::MapIndex128
        lda     a:ABS16(wCellTerrainTile)
        sep     #$20
        .a8
        sta     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        bra     @rep_done
@not_surface:  cmp     #$0002
        bne     @red_nest
        jsl     ::Bank02::MapIndex64
        lda     a:ABS16(wCellTerrainTile)
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        bra     @rep_done
@red_nest:  jsl     ::Bank02::MapIndex64
        sep     #$20
        .a8
        lda     a:ABS16(wCellTerrainTile)
        sta     a:ABS16(wRedNestTerrain),x
@rep_done:  .a16
        rep     #$20
@done:  rtl

; wCellClearLayer = layer, EFE3/EFE5 = x,y, EFE7 = byte: clears the cell's occupancy byte only if it equals EFE7
Cell_ClearOccupantIfMatch:
        lda     a:ABS16(wCellClearLayer)
        ldx     a:ABS16(wCellClearX)
        ldy     a:ABS16(wCellClearY)
        jsl     Layer_InBounds
        cmp     #$0000
        beq     @done
        lda     a:ABS16(wCellClearLayer)
        ldx     a:ABS16(wCellClearX)
        ldy     a:ABS16(wCellClearY)
        jsl     Cell_GetOccupant
        cmp     a:ABS16(wCellClearMarker)
        bne     @done
        lda     a:ABS16(wCellClearLayer)
        sta     a:ABS16(wCellSetLayer)
        lda     a:ABS16(wCellClearX)
        sta     a:ABS16(wCellSetX)
        lda     a:ABS16(wCellClearY)
        sta     a:ABS16(wCellSetY)
        stz     a:ABS16(wCellSetMarker)
        jsl     Cell_SetOccupancy
@done:  rtl
