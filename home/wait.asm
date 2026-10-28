; WaitSeconds, intro caption helpers and InitGameState (boot-time defaults: sound on, menu state, PPU).

; ----------------------------------------------------------------------------
WaitSeconds:
        clc
        adc     z:UIDP(wClockSeconds)
@wrapLoop:  cmp     #$3C
        bcc     @waitLoop
        sec
        sbc     #$3C
        bra     @wrapLoop
@waitLoop:  pha
        jsr     WaitFrame
        pla
        cmp     z:UIDP(wClockSeconds)
        bne     @waitLoop
        rts

; ----------------------------------------------------------------------------
; wait until wClockFrames reaches (A + current) mod 60
WaitFrameOffset:  clc
        adc     z:UIDP(wClockFrames)
@wrapLoop:  cmp     #$3C
        bcc     @waitLoop
        sec
        sbc     #$3C
        bra     @wrapLoop
@waitLoop:  pha
        jsr     WaitFrame
        pla
        cmp     z:UIDP(wClockFrames)
        bne     @waitLoop
        rts

; ----------------------------------------------------------------------------
; print caption Y then wait A seconds
ShowCaptionWaitSeconds:  pha
        jsr     PrintCaption
        pla
        jsr     WaitSeconds
        rts

; ----------------------------------------------------------------------------
; clear bitmap and print wrapped text Y as caption, queue VRAM job z:UIDP(wMenuCursor)
PrintCaption:  phy
        jsr     WaitFrame
        jsl     PushDataBank7E
        jsl     ClearBitmapBuffer
        jsl     PopDataBank
        ply
        ldx     #$A420
        lda     #$C0
        jsl     PrintWrappedText
        lda     #$1A
        sta     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; load intro caption tiles and caption tilemap to VRAM
LoadCaptionGfx:  lda     #^IntroCaptionTilesGfx
        ldy     #.loword(IntroCaptionTilesGfx)
        jsr     Decompress
        ldx     #$0100
        ldy     #$6000
        jsr     DmaToVram
        lda     #^CaptionTextTilemap
        ldy     #.loword(CaptionTextTilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7400
        jsr     DmaToVram
        rts

; ----------------------------------------------------------------------------
; load intro caption tiles and alternate caption tilemap to VRAM
LoadCaptionAltGfx:  lda     #^IntroCaptionTilesGfx
        ldy     #.loword(IntroCaptionTilesGfx)
        jsr     Decompress
        ldx     #$0100
        ldy     #$6000
        jsr     DmaToVram
        lda     #^CaptionTextAltTilemap
        ldy     #.loword(CaptionTextAltTilemap)
        jsr     Decompress
        ldx     #$0800
        ldy     #$7400
        jsr     DmaToVram
        rts

; ----------------------------------------------------------------------------
; reset PPU and clock, set mode 1 BG/OBJ setup for cutscenes
InitCutscenePpu:  jsr     ResetPpuState
        stz     z:UIDP(wClockSeconds)
        stz     z:UIDP(wClockFrames)
        lda     #$09
        sta     BGMODE
        jsr     SetBgMapAddrs
        lda     #$60
        sta     BG12NBA
        lda     #$02
        sta     BG34NBA
        lda     #$A2
        sta     OBSEL
        jsr     SetObjSizeTable
        lda     #$00
        sta     z:UIDP(wBitmapMode)
        lda     #$03
        sta     a:ABS16(wTextColorBg)
        lda     #$02
        sta     a:ABS16(wTextColorShadow)
        lda     #$01
        sta     a:ABS16(wTextColor)
        jsl     PushDataBank7E
        jsl     ClearBitmapBuffer
        jsl     PopDataBank
        ldx     #$4000
        ldy     #$2000
        jsr     DmaToVram
        ldx     #$7800
        lda     #$20
        xba
        lda     #$00
        jsr     FillTilemapIncrementing
        rts

; ----------------------------------------------------------------------------
; called once from ResetMain
InitGameState:  lda     #$80
        sta     INIDISP
        jsr     ApplyRamInitTable
        lda     #$81
        sta     z:UIDP(wNmitimenShadow)
        jsr     ResetPpuState
        lda     #$FF
        sta     a:ABS16(wSoundSet)
        lda     #$78
        sta     z:UIDP(wTextMapHigh)
        jsr     SetCursorLimitsFullScreen
        lda     #$01
        sta     a:ABS16(wTextBoxBorders)
        stz     a:ABS16(wUnk0031)
        lda     #$28
        sta     a:ABS16(wMenuHighlightPalette)
        lda     #$2C
        sta     z:UIDP(wTextAttr)
        sta     a:ABS16(wMenuPalette)
        lda     #$04
        sta     z:UIDP(wDpadCursorSpeed)
        stz     a:ABS16(wOverviewKind)
        stz     a:ABS16(wPlayActive)
        stz     a:ABS16(wScentView)
        stz     z:UIDP(wSpriteShadowOffset)
        stz     z:UIDP(wUnk0145)
        stz     a:ABS16(wMouseSpeedSetting)
        stz     z:UIDP(wTickerActive)
        lda     #$FF
        sta     a:ABS16(wEventPopupIndex)
        lda     #$01
        sta     a:ABS16(wMusicEnabled)
        sta     a:ABS16(wSfxEnabled)
        sta     a:ABS16(wSfxEnabled+1)
        sta     a:ABS16(wSfxEnabled+2)
        stz     a:ABS16(wMusicCommand)
        stz     a:ABS16(wSfxCommand)
        stz     a:ABS16(wSfxCommand+1)
        stz     a:ABS16(wSfxCommand+2)
        lda     #$01
        sta     a:ABS16(wGraphSlots)
        lda     #$00
        sta     a:ABS16(wGraphSlots+1)
        lda     #$FF
        sta     a:ABS16(wGraphSlots+2)
        sta     a:ABS16(wGraphSlots+3)
        lda     #$01
        sta     a:ABS16(wControlPanelNumbers)
        sta     a:ABS16(wPanelOpen)
        lda     #$00
        sta     a:ABS16(wUnk0269)
        lda     #$00
        sta     $7FE745
        rep     #$20
        .a16
        lda     #$0013
        sta     wRandState
        lda     #$0044
        sta     f:wRandState+2
        lda     #$0009
        sta     f:wRandState+4
        lda     #$001C
        sta     f:wRandState+6
        lda     #$0182
        sta     f:wRandStepArgA
        sep     #$20
        .a8
        ldx     #$0A00
        jsl     SoundEntry_UploadDriver
        lda     #$02
        sta     a:ABS16(wMouseSpeedTarget)
        ldx     #$0000
        jsr     CycleMouseSensitivity
        jsr     ValidateSramSignature
        rts

; ----------------------------------------------------------------------------
; if SRAM $7FB0 signature differs from ROM, rewrite it and erase all slots
ValidateSramSignature:  ldy     #$0000
        ldx     #$0000
@Loop:  lda     $19893,x
        cmp     f:sTomcatSignature,x
        beq     @match
        sta     f:sTomcatSignature,x
        iny
@match:  inx
        cpx     #$0010
        bcc     @Loop
        tya
        beq     @done
        lda     #$03
        sta     z:UIDP(wLoopCounter)
@clearLoop:  lda     z:UIDP(wLoopCounter)
        jsr     EraseSaveSlot
        dec     z:UIDP(wLoopCounter)
        bpl     @clearLoop
@done:  rts

; ----------------------------------------------------------------------------
; apply (addr16, value) byte pairs from PpuInitTable until zero
ApplyRamInitTable:  ldx     #$0000
@Loop:  lda     $198A3,x
        inx
        sta     z:UIDP(wTextPtr)
        lda     PpuInitTable,x
        beq     @done
        inx
        sta     z:UIDP(wTextPtr+1)
        lda     PpuInitTable,x
        inx
        sta     (wTextPtr-$7E0100)
        bra     @Loop
@done:  rts

; ----------------------------------------------------------------------------
