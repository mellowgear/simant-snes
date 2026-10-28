; engine/sim/math.asm -- random numbers, multiply/divide, map indexing

; A = n: the smaller of two Rand(n) calls (biased toward 0).
Rand_Min2:
        tax
        jsl     Rand
        pha
        txa
        jsl     Rand
        cmp     $01,s
        bcc     Rand_Min2_Done
        lda     $01,s
Rand_Min2_Done:  ply
        rtl
; A = n: returns 0..n-1. Steps the additive lagged generator wRandState and scales via Mul16x16
; (high word in wRandProductHi).
Rand:   sta     a:ABS16(wMathA)
        jsl     Rand_Step
        lda     a:ABS16(wRandState)
        sta     a:ABS16(wMathB)
        jsl     Mul16x16
        lda     a:ABS16(wRandProductHi)
        clc
        rtl
        .a8
; A = n: Rand(n) using the hardware multiplier (8-bit).
Rand_HW:
        sta     f:WRMPYA
        rep     #$20
        .a16
        jsl     Rand_Step
        sep     #$20
        .a8
        lda     a:ABS16(wRandState)
        sta     f:WRMPYB
        pha
        pla
        nop
        lda     f:RDMPYH
        clc
        rtl
; Advances wRandState: new = sum of the four state words, shifted down.
Rand_Step:
        .a16
        lda     a:ABS16(wRandState+6)
        sta     a:ABS16(wRandStepArgA)
        sta     a:ABS16(wRandStepTemp0)
        lda     a:ABS16(wRandState+4)
        sta     a:ABS16(wRandState+6)
        clc
        adc     a:ABS16(wRandStepTemp0)
        sta     a:ABS16(wRandStepTemp0)
        lda     a:ABS16(wRandState+2)
        sta     a:ABS16(wRandState+4)
        clc
        adc     a:ABS16(wRandStepTemp0)
        sta     a:ABS16(wRandStepTemp0)
        lda     a:ABS16(wRandState)
        sta     a:ABS16(wRandState+2)
        clc
        adc     a:ABS16(wRandStepTemp0)
        sta     a:ABS16(wRandState)
        rtl
; 16x16 -> 32-bit unsigned multiply of wMathA by wMathB; result in wMathProduct/wRandProductHi.
Mul16x16:
        rep     #$20
        stz     a:ABS16(wMathProduct)
        stz     a:ABS16(wRandProductHi)
        sep     #$20
        .a8
        lda     a:ABS16(wMathA)
        beq     Mul16x16_LoLoDone
        sta     f:WRMPYA
        lda     a:ABS16(wMathB)
        beq     Mul16x16_LoLoDone
        sta     f:WRMPYB
        pha
        nop
        pla
        rep     #$20
        .a16
        lda     f:RDMPYL
        sta     a:ABS16(wMathProduct)
Mul16x16_LoLoDone:  sep     #$20
        .a8
        lda     a:ABS16(wMathA+1)
        beq     Mul16x16_HiHiDone
        sta     f:WRMPYA
        lda     a:ABS16(wMathB+1)
        beq     Mul16x16_HiHiDone
        sta     f:WRMPYB
        pha
        nop
        pla
        rep     #$20
        .a16
        lda     f:RDMPYL
        sta     a:ABS16(wRandProductHi)
Mul16x16_HiHiDone:  sep     #$20
        .a8
        lda     a:ABS16(wMathA)
        beq     Mul16x16_LoHiDone
        sta     f:WRMPYA
        lda     a:ABS16(wMathB+1)
        beq     Mul16x16_LoHiDone
        sta     f:WRMPYB
        pha
        nop
        pla
        rep     #$20
        .a16
        lda     f:RDMPYL
        clc
        adc     a:ABS16(wMathProduct+1)
        sta     a:ABS16(wMathProduct+1)
        sep     #$20
        .a8
        bcc     Mul16x16_LoHiDone
        inc     a:ABS16(wRandProductHi+1)
Mul16x16_LoHiDone:  lda     a:ABS16(wMathA+1)
        beq     Mul16x16_HiLoDone
        sta     f:WRMPYA
        lda     a:ABS16(wMathB)
        beq     Mul16x16_HiLoDone
        sta     f:WRMPYB
        pha
        nop
        pla
        rep     #$20
        .a16
        lda     f:RDMPYL
        clc
        adc     a:ABS16(wMathProduct+1)
        sta     a:ABS16(wMathProduct+1)
        sep     #$20
        .a8
        bcc     Mul16x16_HiLoDone
        inc     a:ABS16(wRandProductHi+1)
Mul16x16_HiLoDone:  rep     #$20
        .a16
        rtl
; Shift-subtract division: dividend wMathA/wMathAHi, divisor in wMathB; remainder in wDivRemainder.
Div32by16:
        lda     a:ABS16(wMathAHi)
        bne     Div32by16_Large
        stz     a:ABS16(wRandProductHi)
        jmp     Div32by16_Small

Div32by16_Large:  phx
        stz     a:ABS16(wDivRemainder)
        stz     a:ABS16(wDivRemainderHi)
        ldx     #$0020
Div32by16_LargeLoop:
        asl     a:ABS16(wMathA)
        rol     a:ABS16(wMathAHi)
        rol     a:ABS16(wDivRemainder)
        rol     a:ABS16(wDivRemainderHi)
        beq     Div32by16_RemHiZero
        sec
        lda     a:ABS16(wDivRemainder)
        sbc     a:ABS16(wMathB)
        sta     a:ABS16(wDivRemainder)
        bcs     Div32by16_ShiftBit
        dec     a:ABS16(wDivRemainderHi)
        sec
        bra     Div32by16_ShiftBit
Div32by16_RemHiZero:  sec
        lda     a:ABS16(wDivRemainder)
        sbc     a:ABS16(wMathB)
        bcc     Div32by16_ShiftBit
        sta     a:ABS16(wDivRemainder)
Div32by16_ShiftBit:  rol     a:ABS16(wMathProduct)
        rol     a:ABS16(wRandProductHi)
        dex
        bne     Div32by16_LargeLoop
        plx
        rtl
        rep     #$20
        .a16
Div32by16_Small:  phx
        stz     a:ABS16(wDivRemainder)
        stz     a:ABS16(wMathProduct)
        ldx     #$0010
Div32by16_SmallLoop:  asl     a:ABS16(wMathA)
        rol     a:ABS16(wDivRemainder)
        beq     Div32by16_SmallShift
        lda     a:ABS16(wDivRemainder)
        sec
        sbc     a:ABS16(wMathB)
        bcc     Div32by16_SmallShift
        sta     a:ABS16(wDivRemainder)
Div32by16_SmallShift:  rol     a:ABS16(wMathProduct)
        dex
        bne     Div32by16_SmallLoop
        plx
        rtl
Mul16x16Signed:
        sep     #$20
        .a8
        lda     a:ABS16(wMathA)
        sta     f:M7A
        lda     a:ABS16(wMathA+1)
        sta     f:M7A
        lda     a:ABS16(wMathB)
        beq     Mul16x16Signed_BLoZero
        sta     f:M7B
        rep     #$20
        .a16
        lda     f:MPYL
        sta     a:ABS16(wMathProduct)
        lda     f:MPYH
        and     #$00FF
        sta     a:ABS16(wRandProductHi)
        bra     Mul16x16Signed_HighByte
Mul16x16Signed_BLoZero:  .a8
        rep     #$20
        .a16
        stz     a:ABS16(wMathProduct)
        stz     a:ABS16(wRandProductHi)
Mul16x16Signed_HighByte:  sep     #$20
        .a8
        lda     a:ABS16(wMathA)
        sta     f:M7A
        lda     a:ABS16(wMathA+1)
        sta     f:M7A
        lda     a:ABS16(wMathB+1)
        beq     Mul16x16Signed_Done
        sta     f:M7B
        lda     f:MPYL
        xba
        lda     #$00
        rep     #$20
        .a16
        clc
        adc     a:ABS16(wMathProduct)
        sta     a:ABS16(wMathProduct)
        lda     f:MPYM
        adc     a:ABS16(wRandProductHi)
        sta     a:ABS16(wRandProductHi)
Mul16x16Signed_Done:
        rep     #$20
        rtl
; X = x, Y = y: returns X = y*128 + x (surface maps).
MapIndex128:
        stx     $F1
        tya
        xba
        lsr     a
        adc     $F1
        tax
        rtl
; X = x, Y = y: returns X = y*64 + x (nest maps; scent with pre-halved x,y).
MapIndex64:
        stx     $F1
        tya
        xba
        lsr     a
        lsr     a
        adc     $F1
        tax
        rtl
; X/Y -> X = (y*8 + x)*2 (word index into an 8-wide table).
Index8x2:
        stx     $F1
        tya
        asl     a
        asl     a
        asl     a
        adc     $F1
        asl     a
        tax
        rtl
MulBy5:
        sta     a:ABS16(wIndex8x2Temp0)
        clc
        adc     a:ABS16(wIndex8x2Temp0)
        clc
        adc     a:ABS16(wIndex8x2Temp0)
        clc
        adc     a:ABS16(wIndex8x2Temp0)
        clc
        adc     a:ABS16(wIndex8x2Temp0)
        rtl
MulBy6:
        asl     a
        sta     a:ABS16(wIndex8x2Temp0)
        asl     a
        clc
        adc     a:ABS16(wIndex8x2Temp0)
        rtl
        asl     a
        asl     a
        sta     a:ABS16(wIndex8x2Temp0)
        asl     a
        clc
        adc     a:ABS16(wIndex8x2Temp0)
        rtl
        asl     a
        asl     a
        asl     a
        sta     a:ABS16(wIndex8x2Temp0)
        asl     a
        adc     a:ABS16(wIndex8x2Temp0)
        rtl
; A = A / 3 (repeated subtraction), X preserved. DivBy12 follows.
DivBy3:
        phx
        ldx     #$0000
DivBy3_Loop:  cmp     #$0003
        bcc     DivBy3_Done
        sec
        sbc     #$0003
        inx
        bra     DivBy3_Loop
DivBy3_Done:  txa
        plx
        rtl
DivBy12:
        phx
        ldx     #$0000
DivBy12_Loop:
        cmp     #$000C
        bcc     DivBy12_Done
        sec
        sbc     #$000C
        inx
        bra     DivBy12_Loop
DivBy12_Done:  txa
        plx
        rtl
DivBy24:
        phx
        ldx     #$0000
DivBy24_Loop:  cmp     #$0018
        bcc     DivBy24_Done
        sec
        sbc     #$0018
        inx
        bra     DivBy24_Loop
DivBy24_Done:  txa
        plx
        rtl
ModBy6:  cmp     #$0006
        bcc     ModBy6_Done
        sec
        sbc     #$0006
        bra     ModBy6
ModBy6_Done:  rtl
ModBy24:  cmp     #$0018
        bcc     ModBy24_Done
        sec
        sbc     #$0018
        bra     ModBy24
ModBy24_Done:  rtl
ModBy12:  cmp     #$000C
        bcc     ModBy12_Done
        sec
        sbc     #$000C
        bra     ModBy12
ModBy12_Done:  rtl
ModBy10:  cmp     #$000A
        bcc     ModBy10_Done
        sec
        sbc     #$000A
        bra     ModBy10
ModBy10_Done:  rtl
