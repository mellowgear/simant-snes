; Sound calls: PlayMusic / PlaySfx1-3 write the APU ports (see docs/spc_driver.md).

; ----------------------------------------------------------------------------
PlayMusic:
        sta     a:ABS16(wMusicCommand)
        lda     a:ABS16(wMusicEnabled)
        beq     @done
        lda     a:ABS16(wMusicCommand)
        sta     APUIO0
@done:  rtl
PlaySfx1:
        ldy     #$0001
        jmp     PlaySfxOnChannel

; ----------------------------------------------------------------------------
PlaySfx2:
        ldy     #$0002
        jmp     PlaySfxOnChannel

; ----------------------------------------------------------------------------
PlaySfx3:
        ldy     #$0003
; A = sound, Y = APU port: send with toggle bit if channel enabled
PlaySfxOnChannel:  sta     a:ABS16(wMusicCommand),y
        lda     a:ABS16(wMusicEnabled),y
        beq     @done
        lda     a:ABS16(wSfxToggle),y
        inc     a
        sta     a:ABS16(wSfxToggle),y
        and     #$01
        ora     a:ABS16(wMusicCommand),y
        sta     APUIO0,y
@done:  rtl
PlaySfx3Long:
        .a16
        sep     #$20
        .a8
        sta     f:LOWRAM(wSfxCommand+2)
        lda     f:LOWRAM(wSfxEnabled+2)
        beq     @done
        lda     f:LOWRAM(wSfxToggle+3)
        inc     a
        sta     f:LOWRAM(wSfxToggle+3)
        and     #$01
        ora     f:LOWRAM(wSfxCommand+2)
        sta     f:APUIO3
@done:  rep     #$20
        .a16
        rtl
PlaySfx3IfIdle:
        sep     #$20
        .a8
        sta     f:LOWRAM(wSfxCommand+2)
        lda     f:LOWRAM(wSfxEnabled+2)
        beq     @done
        lda     f:APUIO3
        bne     @done
        lda     f:LOWRAM(wSfxToggle+3)
        inc     a
        sta     f:LOWRAM(wSfxToggle+3)
        and     #$01
        ora     f:LOWRAM(wSfxCommand+2)
        sta     f:APUIO3
@done:  rep     #$20
        .a16
        rtl
