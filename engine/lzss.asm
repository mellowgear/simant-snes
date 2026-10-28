; engine/lzss.asm -- LZSS compressor and decompressors ($03:8000-$8506)

; ----------------------------------------------------------------------------
; In-ROM LZSS compressor (2KB window, match len 3-18, binary-tree match search); [$CF]=source, $CD=length, [$D4]=dest, $D7=dest limit; returns carry clear on success, set if output would overflow
Lzss_Compress:  .a16
        .i16
        php
        phd
        phb
@begin:  sep     #$20
        .a8
        lda     #$7E
        pha
        plb
        rep     #$20
        .a16
        pea     $0200
        pld
        rep     #$10
        jsr     Lzss_InitCompressor
        jsr     Lzss_InsertNode
        jsr     Lzss_PutLiteral
        rep     #$20
        inc     $520E
        bra     @next_pos
@main_loop:  jsr     Lzss_DeleteNode
        jsr     Lzss_InsertNode
        rep     #$20
        lda     $5210
        cmp     #$0003
        bmi     @literal
        lda     $520E
        dec     a
        sec
        sbc     $520C
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     $5210
        sec
        sbc     #$0003
        jsr     Lzss_PutMatch
        ldy     $5210
        dey
@skip_match_loop:  inc     $520E
        jsr     Lzss_DeleteNode
        jsr     Lzss_InsertNode
        dey
        bne     @skip_match_loop
        inc     $520E
        bra     @next_pos
@literal:  jsr     Lzss_PutLiteral
        inc     $520E
@next_pos:  rep     #$21
        lda     $D2
        adc     #$0020
        cmp     $D7
        bcs     @overflow
        lda     $520E
        cmp     $CD
        bcc     @main_loop
        jsr     Lzss_FlushGroup
        plb
        pld
        plp
        clc
        rtl
@overflow:  plb
        pld
        plp
        sec
        rtl

; Clears compressor state ($520A-$5210, flag byte) and sets the tree tables at $2000/$3202/$4204 to the empty marker $0800
Lzss_InitCompressor:  rep     #$20
        stz     $520E
        stz     $5210
        stz     $520C
        stz     $520A
        stz     $D2
        sep     #$20
        .a8
        stz     $5208
        lda     #$80
        sta     $5206
        rep     #$20
        .a16
        lda     #$0800
        ldx     #$0000
@fill_loop1:  sta     $3202,x
        sta     $2000,x
        sta     $4204,x
        inx
        inx
        cpx     #$1002
        bmi     @fill_loop1
@fill_loop2:  sta     $2000,x
        inx
        inx
        cpx     #$1202
        bmi     @fill_loop2
        rts

; ----------------------------------------------------------------------------
; Writes the pending flag byte and its buffered items ($5214..) to the output [$D4], resets the group
Lzss_FlushGroup:  sep     #$20
        .a8
        phx
        phy
        ldy     $D2
        lda     $5208
        sta     [$D4],y
        iny
        sty     $D2
        ldx     #$0000
@copy_loop:  lda     $5214,x
        sta     [$D4],y
        iny
        inx
        cpx     $520A
        bmi     @copy_loop
        sty     $D2
        lda     #$80
        sta     $5206
        stz     $5208
        rep     #$20
        .a16
        stz     $520A
        sep     #$20
        .a8
        ply
        plx
        rts

; ----------------------------------------------------------------------------
; Buffers the source byte at [$CF]+pos as a literal; flag bit 0; flushes the group after 8 items
Lzss_PutLiteral:  .a16
        php
        sep     #$20
        .a8
        phx
        ldx     $520A
        ldy     $520E
        lda     [$CF],y
        sta     $5214,x
        inx
        stx     $520A
        lsr     $5206
        bcc     @done
        jsr     Lzss_FlushGroup
@done:  plx
        plp
        .a16
        rts

; ----------------------------------------------------------------------------
; A = 16-bit match token; sets the flag bit and buffers it; flushes the group after 8 items
Lzss_PutMatch:  php
        rep     #$20
        phx
        pha
        sep     #$20
        .a8
        lda     $5206
        tsb     $5208
        rep     #$20
        .a16
        pla
        ldx     $520A
        sta     $5214,x
        inx
        inx
        stx     $520A
        sep     #$20
        .a8
        lsr     $5206
        bcc     @done
        jsr     Lzss_FlushGroup
@done:  plx
        plp
        .a16
        rts

; ----------------------------------------------------------------------------
; Inserts the current window position into the binary search tree and finds the longest match ($5210 = length, $520C = position)
Lzss_InsertNode:  rep     #$20
        phx
        phy
        lda     $520E
        bit     #$03FF
        bne     @after_check
@after_check:  stz     $5210
        lda     $520E
        and     #$07FF
        asl     a
        tax
        lda     #$0800
        sta     $2000,x
        sta     $3202,x
        ldy     $520E
        lda     [$CF],y
        and     #$00FF
        inc     a
        clc
        adc     #$0800
        sta     $5224
        lda     #$0001
        sta     $5226
@search_loop:  lda     $5226
        bmi     @go_right
        lda     $5224
        asl     a
        tay
        lda     $2000,y
        cmp     #$0800
        beq     @insert_left
        sta     $5224
        bra     @compare
@insert_left:  txa
        lsr     a
        sta     $2000,y
        tya
        lsr     a
        sta     $4204,x
        jmp     @done

; ----------------------------------------------------------------------------
@go_right:  lda     $5224
        asl     a
        tay
        lda     $3202,y
        cmp     #$0800
        beq     @insert_right
        sta     $5224
        bra     @compare
@insert_right:  txa
        lsr     a
        sta     $3202,y
        tya
        lsr     a
        sta     $4204,x
        jmp     @done

; ----------------------------------------------------------------------------
@compare:  lda     #$0001
        sta     $5228
@compare_loop:  lda     $5224
        jsr     Lzss_NodeToPos
        clc
        adc     $5228
        tay
        lda     [$CF],y
        and     #$00FF
        sta     $5226
        lda     $520E
        clc
        adc     $5228
        tay
        lda     [$CF],y
        and     #$00FF
        sec
        sbc     $5226
        sta     $5226
        bne     @compare_done
        inc     $5228
        lda     $5228
        cmp     #$0013
        bmi     @compare_loop
@compare_done:  lda     $5228
        cmp     $5210
        bmi     @continue_search
        beq     @continue_search
        sta     $5210
        lda     $5224
        jsr     Lzss_NodeToPos
        sta     $520C
        lda     $5210
        cmp     #$0012
        bmi     @continue_search
        lda     #$0012
        sta     $5210
        bra     @replace_node
@continue_search:  jmp     @search_loop

; ----------------------------------------------------------------------------
@replace_node:  lda     $5224
        asl     a
        tay
        lda     $4204,y
        sta     $4204,x
        lda     $3202,y
        sta     $3202,x
        lda     $2000,y
        sta     $2000,x
        lda     $3202,x
        asl     a
        tay
        txa
        lsr     a
        sta     $4204,y
        lda     $2000,x
        asl     a
        tay
        txa
        lsr     a
        sta     $4204,y
        lda     $5224
        asl     a
        tay
        lda     $4204,y
        asl     a
        tay
        lda     $2000,y
        cmp     $5224
        bne     @set_right_link
        txa
        lsr     a
        sta     $2000,y
        bra     @finish
@set_right_link:  txa
        lsr     a
        sta     $3202,y
@finish:  lda     $5224
        asl     a
        tay
        lda     #$0800
        sta     $4204,y
@done:  ply
        plx
        rts

; ----------------------------------------------------------------------------
; Removes the node for the current window position from the tree (relinks children and parent)
Lzss_DeleteNode:  rep     #$20
        phx
        phy
        lda     $520E
        and     #$07FF
        asl     a
        tax
        lda     $4204,x
        cmp     #$0800
        bne     @one_child
        jmp     @done

; ----------------------------------------------------------------------------
@one_child:  lda     $2000,x
        cmp     #$0800
        bne     @right_only
        lda     $3202,x
        sta     $522C
        bra     @relink_parent
@right_only:  lda     $3202,x
        cmp     #$0800
        bne     @two_children
        lda     $2000,x
        sta     $522C
        bra     @relink_parent
@two_children:  lda     $3202,x
        sta     $522C
        asl     a
        tay
        lda     $2000,y
        cmp     #$0800
        beq     @relink_left
        lda     $522C
        asl     a
        tay
        lda     $2000,y
@find_successor_loop:  sta     $522C
        asl     a
        tay
        lda     $2000,y
        cmp     #$0800
        bne     @find_successor_loop
        lda     $522C
        asl     a
        tay
        lda     $3202,y
        sta     $5230
        lda     $4204,y
        sta     $5232
        asl     a
        tay
        lda     $5230
        sta     $2000,y
        asl     a
        tay
        lda     $5232
        sta     $4204,y
        lda     $522C
        asl     a
        tay
        lda     $3202,x
        sta     $3202,y
        asl     a
        tay
        lda     $522C
        sta     $4204,y
@relink_left:  lda     $522C
        asl     a
        tay
        lda     $2000,x
        sta     $2000,y
        asl     a
        tay
        lda     $522C
        sta     $4204,y
@relink_parent:  lda     $522C
        asl     a
        tay
        lda     $4204,x
        sta     $4204,y
        asl     a
        tay
        txa
        lsr     a
        cmp     $2000,y
        bne     @parent_right
        lda     $522C
        sta     $2000,y
        bra     @clear_node
@parent_right:  lda     $522C
        sta     $3202,y
@clear_node:  lda     #$0800
        sta     $4204,x
@done:  ply
        plx
        rts

; ----------------------------------------------------------------------------
; A = 11-bit window slot; returns the absolute input position for it (reconstructs the high bits from $520E)
Lzss_NodeToPos:  rep     #$20
        sta     $5212
        lda     $520E
        bit     #$F800
        beq     @no_high_bits
        and     #$07FF
        cmp     $5212
        beq     @same_or_before
        bmi     @same_or_before
        lda     $520E
        and     #$F800
        bra     @merge
@same_or_before:  lda     $520E
        and     #$F800
        sec
        sbc     #$0800
@merge:  ora     $5212
        rts

; ----------------------------------------------------------------------------
@no_high_bits:  lda     $5212
        rts

; ----------------------------------------------------------------------------
        rep     #$20
        .a16

; Checked LZSS decompressor: [$CF]=source, [$D4]=dest; header = 2-byte size (must be nonzero, < $A000) + 2-byte check word (nonzero, positive, < $7F00); returns A=0 ok, A=$FFFE on bad header
Lzss_Decompress:
        php
        phd
        phb
        rep     #$20
        sep     #$20
        .a8
        lda     #$7E
        pha
        plb
        rep     #$20
        .a16
        pea     $0200
        pld
        stz     $D2
        lda     $CF
        sta     $C7
        sep     #$20
        .a8
        lda     $D1
        sta     $C9
        jsr     Lzss_ReadByte
        sta     $CD
        jsr     Lzss_ReadByte
        sta     $CE
        rep     #$20
        .a16
        lda     $CD
        bne     @check_size_max
        jmp     @fail

; ----------------------------------------------------------------------------
@check_size_max:  cmp     #$A000
        bcc     @read_check_word
        jmp     @fail

; ----------------------------------------------------------------------------
@read_check_word:  jsr     Lzss_ReadByte
        xba
        jsr     Lzss_ReadByte
        xba
        rep     #$20
        cmp     #$0000
        bne     @check_sign
        jmp     @fail

; ----------------------------------------------------------------------------
@check_sign:  bpl     @check_check_max
        jmp     @fail

; ----------------------------------------------------------------------------
@check_check_max:  cmp     #$7F00
        bcc     @start
        jmp     @fail

; ----------------------------------------------------------------------------
@start:  bra     @check_start
@read_flags:  jsr     Lzss_ReadByte
        xba
        sep     #$20
        .a8
        lda     #$FF
        rep     #$20
        .a16
        sta     $D9
        bra     @check_end
@next_item:  .a8
        rep     #$20
        .a16
        asl     $D9
        bcs     @match
        jsr     Lzss_ReadByte
        ldy     $D2
        sep     #$20
        .a8
        sta     [$D4],y
        iny
        sty     $D2
        bra     @check_end
@match:  .a16
        sep     #$20
        .a8
        jsr     Lzss_ReadByte
        sta     $DB
        jsr     Lzss_ReadByte
        sta     $DC
        rep     #$20
        .a16
        lda     $DB
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     $DD
        lda     $D2
        dec     a
        sec
        sbc     $DD
        sta     $DD
        sep     #$20
        .a8
        lda     $DB
        and     #$0F
        clc
        adc     #$03
        sta     $DF
@copy_loop:  .a16
        sep     #$20
        .a8
        ldy     $DD
        lda     [$D4],y
        ldy     $D2
        sta     [$D4],y
        rep     #$20
        .a16
        inc     $DD
        inc     $D2
        lda     $CD
        cmp     $D2
        beq     @ok
        bcc     @ok
        dec     $DF
        bne     @copy_loop
@check_end:  rep     #$20
        lda     $D2
        cmp     $CD
        bcs     @ok
        sep     #$20
        .a8
        lda     $D9
        bne     @next_item
@check_start:  .a16
        rep     #$20
        lda     $D2
        cmp     $CD
        beq     @ok
        bcc     @read_flags
@ok:  plb
        pld
        plp
        rep     #$20
        lda     #$0000
        rtl
@fail:  plb
        pld
        plp
        rep     #$20
        .a16
        lda     #$FFFE
        rtl
        rep     #$20
        .a16

; A(8) = next byte from [$C7]; advances $C7 and the bank byte $C9 on wrap
Lzss_ReadByte:  sep     #$20
        .a8
        lda     [$C7]
        rep     #$20
        .a16
        inc     $C7
        sep     #$21
        .a8
        bne     @done
        ror     $C8
        inc     $C9
@done:  rts

; ----------------------------------------------------------------------------
; Same as Lzss_Decompress but only reads the 4-byte header (size in $CD) with no validation; no return value
Lzss_DecompressUnchecked:
        php
        phd
        phb
        rep     #$20
        .a16
        lda     #$0200
        tcd
        stz     $D2
        lda     $CF
        sta     $C7
        sep     #$20
        .a8
        lda     $D1
        sta     $C9
        jsr     Lzss_ReadByte
        sta     $CD
        jsr     Lzss_ReadByte
        sta     $CE
        jsr     Lzss_ReadByte
        jsr     Lzss_ReadByte
        bra     @check_start
@read_flags:  .a16
        jsr     Lzss_ReadByte
        xba
        sep     #$20
        .a8
        lda     #$FF
        rep     #$20
        .a16
        sta     $D9
        bra     @check_end
@next_item:  .a8
        rep     #$20
        .a16
        asl     $D9
        bcs     @match
        jsr     Lzss_ReadByte
        ldy     $D2
        sep     #$20
        .a8
        sta     [$D4],y
        iny
        sty     $D2
        bra     @check_end
@match:  .a16
        sep     #$20
        .a8
        jsr     Lzss_ReadByte
        sta     $DB
        jsr     Lzss_ReadByte
        sta     $DC
        rep     #$20
        .a16
        lda     $DB
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     $DD
        lda     $D2
        dec     a
        sec
        sbc     $DD
        sta     $DD
        sep     #$20
        .a8
        lda     $DB
        and     #$0F
        clc
        adc     #$03
        sta     $DF
@copy_loop:  .a16
        sep     #$20
        .a8
        ldy     $DD
        lda     [$D4],y
        ldy     $D2
        sta     [$D4],y
        rep     #$20
        .a16
        inc     $DD
        inc     $D2
        dec     $DF
        bne     @copy_loop
@check_end:  rep     #$20
        lda     $D2
        cmp     $CD
        bcs     @done
        sep     #$20
        .a8
        lda     $D9
        bne     @next_item
@check_start:  rep     #$20
        .a16
        lda     $D2
        cmp     $CD
        bcc     @read_flags
@done:  plb
        pld
        plp
        .a8
        rtl
        .a16
