; engine/sim/math.asm -- random numbers, multiply/divide, map indexing

; Rand_Min2: A = n: returns the smaller of two Rand(n) draws (biased toward 0). X = n.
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
; Rand: A = n: returns A = 0..n-1 = (n * new RNG word) >> 16, carry clear.
; Changes wRandState, wMathA/B, wMathProduct(Hi).
Rand:   sta     a:ABS16(wMathA)
        jsl     Rand_Step
        lda     a:ABS16(wRandState)
        sta     a:ABS16(wMathB)
        jsl     Mul16x16
        lda     a:ABS16(wMathProductHi)
        clc
        rtl
        .a8
; Rand_HW: A (8-bit) = n: 0..n-1 from the high byte of n * RNG low byte (hardware multiplier).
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
; Rand_Step: shifts wRandState down one word and puts the sum of all four old words in word 0
; (additive lagged Fibonacci, lag 4).
Rand_Step:
        .a16
        lda     a:ABS16(wRandState+6)
        sta     a:ABS16(wRandOldest)
        sta     a:ABS16(wRandSum)
        lda     a:ABS16(wRandState+4)
        sta     a:ABS16(wRandState+6)
        clc
        adc     a:ABS16(wRandSum)
        sta     a:ABS16(wRandSum)
        lda     a:ABS16(wRandState+2)
        sta     a:ABS16(wRandState+4)
        clc
        adc     a:ABS16(wRandSum)
        sta     a:ABS16(wRandSum)
        lda     a:ABS16(wRandState)
        sta     a:ABS16(wRandState+2)
        clc
        adc     a:ABS16(wRandSum)
        sta     a:ABS16(wRandState)
        rtl
; Mul16x16: wMathA * wMathB -> 32-bit wMathProduct (low) / wMathProductHi (high), unsigned,
; from four 8x8 hardware multiplies. Exits with A 16-bit.
Mul16x16:
        rep     #$20
        stz     a:ABS16(wMathProduct)
        stz     a:ABS16(wMathProductHi)
        sep     #$20
        .a8
        ; lo*lo -> bytes 0-1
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
        ; hi*hi -> bytes 2-3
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
        sta     a:ABS16(wMathProductHi)
Mul16x16_HiHiDone:  sep     #$20
        .a8
        ; cross terms lo*hi and hi*lo add into bytes 1-2, carry into byte 3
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
        inc     a:ABS16(wMathProductHi+1)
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
        inc     a:ABS16(wMathProductHi+1)
Mul16x16_HiLoDone:  rep     #$20
        .a16
        rtl
; Div32by16: wMathAHi:wMathA / wMathB -> quotient wMathProductHi:wMathProduct, remainder
; wDivRemainder. A 16-bit dividend (wMathAHi = 0) takes the faster 16-step loop. X preserved.
Div32by16:
        lda     a:ABS16(wMathAHi)
        bne     Div32by16_Large
        stz     a:ABS16(wMathProductHi)
        jmp     Div32by16_Small

Div32by16_Large:  phx
        stz     a:ABS16(wDivRemainder)
        stz     a:ABS16(wDivRemainderHi)
        ldx     #$0020
; 32 steps: shift a dividend bit into the 32-bit remainder, subtract the divisor if it fits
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
        rol     a:ABS16(wMathProductHi)
        dex
        bne     Div32by16_LargeLoop
        plx
        rtl
        ; unreachable
        rep     #$20
        .a16
; 16-bit dividend: 16 steps, quotient in wMathProduct only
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
; Mul16x16Signed: wMathA (signed) * wMathB via the PPU Mode 7 multiplier (16 x signed 8 bits,
; twice). Result in wMathProduct / wMathProductHi. The high byte of the first partial is not
; sign-extended, so negative results may be off (?).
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
        sta     a:ABS16(wMathProductHi)
        bra     Mul16x16Signed_HighByte
Mul16x16Signed_BLoZero:  .a8
        rep     #$20
        .a16
        stz     a:ABS16(wMathProduct)
        stz     a:ABS16(wMathProductHi)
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
        adc     a:ABS16(wMathProductHi)
        sta     a:ABS16(wMathProductHi)
Mul16x16Signed_Done:
        rep     #$20
        rtl
; MapIndex128: X = x, Y = y: returns X = y*128 + x (surface maps). Uses $F1.
MapIndex128:
        stx     $F1
        tya
        xba
        lsr     a
        adc     $F1
        tax
        rtl
; MapIndex64: X = x, Y = y: returns X = y*64 + x (nest maps; scent with pre-halved x,y). Uses $F1.
MapIndex64:
        stx     $F1
        tya
        xba
        lsr     a
        lsr     a
        adc     $F1
        tax
        rtl
; Index8x2: X = x, Y = y: returns X = (y*8 + x)*2 (word index into an 8-wide table). Uses $F1.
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
; MulBy5: A = A*5. MulBy6: A = A*6. Then two unlabeled ones: A*12 and A*24 (no caller found).
MulBy5:
        sta     a:ABS16(wMulTemp)
        clc
        adc     a:ABS16(wMulTemp)
        clc
        adc     a:ABS16(wMulTemp)
        clc
        adc     a:ABS16(wMulTemp)
        clc
        adc     a:ABS16(wMulTemp)
        rtl
; A = A*6.
MulBy6:
        asl     a
        sta     a:ABS16(wMulTemp)
        asl     a
        clc
        adc     a:ABS16(wMulTemp)
        rtl
        ; A = A*12 (no label, no caller found)
        asl     a
        asl     a
        sta     a:ABS16(wMulTemp)
        asl     a
        clc
        adc     a:ABS16(wMulTemp)
        rtl
        ; A = A*24 (no label, no caller found)
        asl     a
        asl     a
        asl     a
        sta     a:ABS16(wMulTemp)
        asl     a
        adc     a:ABS16(wMulTemp)
        rtl
; DivBy3 / DivBy12 / DivBy24: A = A / n by repeated subtraction, X preserved.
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
; A = A / 12.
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
; A = A / 24.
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
; ModBy6 / ModBy24 / ModBy12 / ModBy10: A = A mod n by repeated subtraction.
ModBy6:  cmp     #$0006
        bcc     ModBy6_Done
        sec
        sbc     #$0006
        bra     ModBy6
ModBy6_Done:  rtl
; A = A mod 24.
ModBy24:  cmp     #$0018
        bcc     ModBy24_Done
        sec
        sbc     #$0018
        bra     ModBy24
ModBy24_Done:  rtl
; A = A mod 12.
ModBy12:  cmp     #$000C
        bcc     ModBy12_Done
        sec
        sbc     #$000C
        bra     ModBy12
ModBy12_Done:  rtl
; A = A mod 10.
ModBy10:  cmp     #$000A
        bcc     ModBy10_Done
        sec
        sbc     #$000A
        bra     ModBy10
ModBy10_Done:  rtl
