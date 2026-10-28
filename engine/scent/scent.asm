; engine/scent/scent.asm -- scent layers: nest-entrance seeding, decay, deposit, WearTrail ($03:9419)


; For each of 64 rows with a black entrance x: nest-scent cell = 0 if terrain there is pebble $51, else $FF
Scent_SeedBlackNestEntrances:
        pha
        pha
        pha
        lda     #$0000
        sta     $05,s
@row_loop:  lda     $05,s
        cmp     #$0040
        beq     @done
        asl     a
        tax
        lda     a:ABS16(wBlackEntranceXByRow),x
        sta     $03,s
        beq     @next_row
        tax
        lda     $05,s
        tay
        jsl     ::Bank02::MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceTerrain),x
        rep     #$20
        .a16
        cmp     #$0051
        beq     @plugged
        lda     #$00FF
        bra     @store_seed
@plugged:  lda     #$0000
@store_seed:  sta     $01,s
        lda     $03,s
        lsr     a
        tax
        lda     $05,s
        lsr     a
        tay
        jsl     ::Bank02::MapIndex64
        sep     #$20
        .a8
        lda     $01,s
        sta     a:ABS16(wBlackNestScent),x
        rep     #$20
@next_row:  .a16
        lda     $05,s
        inc     a
        sta     $05,s
        bra     @row_loop
@done:  ply
        ply
        ply
        rtl

; Red twin of Scent_SeedBlackNestEntrances (reads wBlackNestTerrain, probably a copy-paste bug)
Scent_SeedRedNestEntrances:
        pha
        pha
        pha
        lda     #$0000
        sta     $05,s
@row_loop:  lda     $05,s
        cmp     #$0040
        beq     @done
        asl     a
        tax
        lda     a:ABS16(wRedEntranceXByRow),x
        sta     $03,s
        beq     @next_row
        tax
        lda     $05,s
        tay
        jsl     ::Bank02::MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestTerrain),x
        rep     #$20
        .a16
        cmp     #$0051
        beq     @plugged
        lda     #$00FF
        bra     @store_seed
@plugged:  lda     #$0000
@store_seed:  sta     $01,s
        lda     $03,s
        lsr     a
        tax
        lda     $05,s
        lsr     a
        tay
        jsl     ::Bank02::MapIndex64
        sep     #$20
        .a8
        lda     $01,s
        sta     a:ABS16(wRedNestScent),x
        rep     #$20
@next_row:  .a16
        lda     $05,s
        inc     a
        sta     $05,s
        bra     @row_loop
@done:  ply
        ply
        ply
        rtl

; Decrements every nonzero byte of wBlackNestScent ($800 cells) by 1
Scent_DecayBlackNest:
        sep     #$20
        .a8
        ldx     #$0000
@loop:  cpx     #$0800
        beq     @done
        lda     a:ABS16(wBlackNestScent),x
        beq     @next
        dec     a:ABS16(wBlackNestScent),x
@next:  inx
        bra     @loop
@done:  rep     #$20
        .a16
        rtl

; Decrements every nonzero byte of wRedNestScent by 1
Scent_DecayRedNest:
        sep     #$20
        .a8
        ldx     #$0000
@loop:  cpx     #$0800
        beq     @done
        lda     a:ABS16(wRedNestScent),x
        beq     @next
        dec     a:ABS16(wRedNestScent),x
@next:  inx
        bra     @loop
@done:  rep     #$20
        .a16
        rtl

; wBlackTrailScent: values < 8 become 0, others halved
Scent_HalveBlackTrail:
        sep     #$20
        .a8
        ldx     #$0000
@loop:  cpx     #$0800
        beq     @done
        lda     a:ABS16(wBlackTrailScent),x
        cmp     #$08
        bcs     @halve
        lda     #$00
        bra     @store
@halve:  lsr     a
@store:  sta     a:ABS16(wBlackTrailScent),x
        inx
        bra     @loop
@done:  rep     #$20
        .a16
        rtl

; wRedTrailScent: values < 8 become 0, others halved
Scent_HalveRedTrail:
        sep     #$20
        .a8
        ldx     #$0000
@loop:  cpx     #$0800
        beq     @done
        lda     a:ABS16(wRedTrailScent),x
        cmp     #$08
        bcs     @halve
        lda     #$00
        bra     @store
@halve:  lsr     a
@store:  sta     a:ABS16(wRedTrailScent),x
        inx
        bra     @loop
@done:  rep     #$20
        .a16
        rtl
; X,Y = tile: wBlackNestScent[(y/2)*64+x/2] = max(cell, A).
DepositNestScentB:
        pha
        txa
        lsr     a
        tax
        tya
        lsr     a
        tay
        jsl     ::Bank02::MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestScent),x
        rep     #$20
        .a16
        cmp     $01,s
        bcs     @done
        lda     $01,s
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestScent),x
        rep     #$20
@done:  .a16
        ply
        rtl
; X,Y = tile: wRedNestScent[(y/2)*64+x/2] = max(cell, A).
DepositNestScentR:
        pha
        txa
        lsr     a
        tax
        tya
        lsr     a
        tay
        jsl     ::Bank02::MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestScent),x
        rep     #$20
        .a16
        cmp     $01,s
        bcs     @done
        lda     $01,s
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestScent),x
        rep     #$20
@done:  .a16
        ply
        rtl
; X,Y = tile: wBlackTrailScent[(y/2)*64+x/2] = max(cell, A).
DepositFoodTrailB:
        pha
        txa
        lsr     a
        tax
        tya
        lsr     a
        tay
        jsl     ::Bank02::MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackTrailScent),x
        rep     #$20
        .a16
        cmp     $01,s
        bcs     @done
        lda     $01,s
        sep     #$20
        .a8
        sta     a:ABS16(wBlackTrailScent),x
        rep     #$20
@done:  .a16
        ply
        rtl
; X,Y = tile: wRedTrailScent[(y/2)*64+x/2] = max(cell, A).
DepositFoodTrailR:
        pha
        txa
        lsr     a
        tax
        tya
        lsr     a
        tay
        jsl     ::Bank02::MapIndex64
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedTrailScent),x
        rep     #$20
        .a16
        cmp     $01,s
        bcs     @done
        lda     $01,s
        sep     #$20
        .a8
        sta     a:ABS16(wRedTrailScent),x
        rep     #$20
@done:  .a16
        ply
        rtl
; X,Y = tile, A != 0 red: erodes the colony's trail cell by 1 if it is 1..$7F (wBlackTrailScent / Red).
DecayFoodTrail:
        pha
        txa
        lsr     a
        tax
        tya
        lsr     a
        tay
        jsl     ::Bank02::MapIndex64
        pla
        cmp     #$0000
        beq     @black
        sep     #$20
        .a8
        lda     a:ABS16(wRedTrailScent),x
        beq     @red_done
        bmi     @red_done
        dec     a
        sta     a:ABS16(wRedTrailScent),x
@red_done:  rep     #$20
        .a16
        bra     @done
@black:  sep     #$20
        .a8
        lda     a:ABS16(wBlackTrailScent),x
        beq     @black_done
        bmi     @black_done
        dec     a
        sta     a:ABS16(wBlackTrailScent),x
@black_done:  rep     #$20
@done:  .a16
        rtl
