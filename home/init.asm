; Bank $00 entry points: the long jump stubs at $00:8000 and the reset handler.

; ----------------------------------------------------------------------------
JmpFatalError:
        .a8
        .i16
        jmp     FatalError

; ----------------------------------------------------------------------------
JmpPlaySfx3Long:
        .a16
        jmp     PlaySfx3Long

; ----------------------------------------------------------------------------
JmpPlaySfx3IfIdle:
        jmp     PlaySfx3IfIdle

; ----------------------------------------------------------------------------
Reset:  .a8
        .i8
        sei
        cld
        clc
        xce
        sep     #$20
        lda     #$00
        pha
        plb
        lda     #$00
        xba
        lda     #$00
        tcd
        rep     #$20
        .a16
        rep     #$10
        .i16
        stz     MDMAEN
        stz     HDMAEN
        rep     #$20
        ldx     #$0000
        lda     #$0000
@Loop:  sta     a:ABS16(wCurrentTask),x
        inx
        inx
        cpx     #$2000
        bne     @Loop
        sep     #$20
        .a8
        ldx     #$03FF
        txs
        jmp     ResetMain

