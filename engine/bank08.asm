; called from bank $00
.export SoundEntry_LoadSet: far, SoundEntry_UploadDriver: far
; Bank $08:8000-$82FD: the 65816 side of the sound system (see docs/spc_driver.md).
; Two jsl entry points; DP is moved to the caller's X for the duration (DP $E7-$F7 are the loader's work bytes).
;   $08:8000  upload the SPC700 driver (SpcDriverBlock, $0B:F000) through the IPL boot ROM handshake
;   $08:8003  LoadSoundSet: A = set number; uploads that set's samples (directory at ARAM $3D00, data from
;             $3D84) and songs (pointer table at ARAM $1300, data from $1380) from SoundSetTable
; Long reads step [$E7] with "inc $E7 / bne / ror $E8 / inc $E9": after a 16-bit inc that wraps to $0000
; (carry was set by sep #$21), ror puts $80 back in the high byte and the bank advances (LoROM bank step).

; ----------------------------------------------------------------------------
; ----------------------------------------------------------------------------
        .a8
        .i16
SoundEntry_UploadDriver:	; jsl $088000 (boot)
        jmp     UploadSpcDriver

; ----------------------------------------------------------------------------
SoundEntry_LoadSet:	; jsl $088003 (A = set number)
        jmp     LoadSoundSet

; ----------------------------------------------------------------------------
; Send SpcDriverBlock to the IPL ROM: a list of (size, ARAM address, data) blocks, size 0 ends.
UploadSpcDriver:  php
        phb
        phd
        rep     #$10
        phx
        pld
        sep     #$20
        phk
        lda     $01,s
        sta     z:SNDDP(wSoundCodeBank)
        plb
        jsr     WaitSpcReady
        rep     #$20
        .a16
        lda     #.loword(SpcDriverBlock)
        sta     z:SNDDP(wSpcSrcPtr)
        sep     #$20
        .a8
        lda     #^SpcDriverBlock
        sta     z:SNDDP(wSpcSrcPtr+2)
        lda     #$CC
        sta     z:SNDDP(wSpcSequence)
@nextBlock:  lda     [wSpcSrcPtr-$7E0A00]
        rep     #$20
        .a16
        inc     z:SNDDP(wSpcSrcPtr)
        sep     #$21
        .a8
        bne     @noWrap1
        ror     z:SNDDP(wSpcSrcPtr+1)
        inc     z:SNDDP(wSpcSrcPtr+2)
@noWrap1:  xba
        lda     [wSpcSrcPtr-$7E0A00]
        rep     #$20
        .a16
        inc     z:SNDDP(wSpcSrcPtr)
        sep     #$21
        .a8
        bne     @noWrap2
        ror     z:SNDDP(wSpcSrcPtr+1)
        inc     z:SNDDP(wSpcSrcPtr+2)
@noWrap2:  xba
        tax
        lda     [wSpcSrcPtr-$7E0A00]
        rep     #$20
        .a16
        inc     z:SNDDP(wSpcSrcPtr)
        sep     #$21
        .a8
        bne     @noWrap3
        ror     z:SNDDP(wSpcSrcPtr+1)
        inc     z:SNDDP(wSpcSrcPtr+2)
@noWrap3:  xba
        lda     [wSpcSrcPtr-$7E0A00]
        rep     #$20
        .a16
        inc     z:SNDDP(wSpcSrcPtr)
        sep     #$21
        .a8
        bne     @noWrap4
        ror     z:SNDDP(wSpcSrcPtr+1)
        inc     z:SNDDP(wSpcSrcPtr+2)
@noWrap4:  xba
        tay
        jsr     SpcSendBlock
        bne     @nextBlock
        rep     #$20
        .a16
        lda     #$0000
        sta     f:APUIO0
        sta     f:APUIO2
        sep     #$20
@waitDone:  .a8
        lda     f:APUIO0
        bpl     @waitDone
        pld
        plb
        plp
        rtl
; A = set; upload its samples and songs; returns A = sample directory bytes used, X = sample ARAM left.
LoadSoundSet:  php
        phb
        phd
        rep     #$10
        phx
        pld
        sep     #$20
        pha
        phk
        lda     $01,s
        sta     z:SNDDP(wSoundCodeBank)
        plb
        pla
        rep     #$20
        .a16
        and     #$00FF
        asl     a
        asl     a
        tax
        lda     .loword(SoundSetTable),x	; sample list
        sta     z:SNDDP(wSoundListPtr)
        jsr     LoadSoundSet_Samples
        lda     .loword(SoundSetTable)+2,x	; song list (0 = none)
        beq     @noSongs
        sta     z:SNDDP(wSoundListPtr)
        jsr     LoadSoundSet_Songs
@noSongs:  ldx     #$0000
        txy
        jsr     SpcSendBlock
        rep     #$20
        lda     #$0000
        sta     f:APUIO0
        sta     f:APUIO2
        lda     z:SNDDP(wSampleAramEnd)
        sec
        sbc     #$3D84
        sec
        sbc     #$C17C
        tax
        lda     z:SNDDP(wSongAramEnd)
        sec
        sbc     #$3D00
        pld
        plb
        plp
        .a8
        rtl
; ($EA) = count, sample numbers; each one goes to ARAM from $3D84 up (directory entries at $3D00).
LoadSoundSet_Samples:  .a16
        php
        phx
        rep     #$20
        lda     #$3DE7
        sta     z:SNDDP(wSoundDirImage)
        stz     z:SNDDP(wSoundDirIndex)
        stz     z:SNDDP(wSampleHeaderIndex)
        sep     #$20
        .a8
        lda     #$FC
        sta     f:APUIO0
        jsr     WaitSpcReady
        sep     #$20
        lda     (<(wSoundListPtr-$7E0A00))
        sta     z:SNDDP(wSoundListCount)
        rep     #$20
        .a16
        inc     z:SNDDP(wSoundListPtr)
        sep     #$20
        .a8
        lda     #$CC
        sta     z:SNDDP(wSpcSequence)
@sampleLoop:  lda     (<(wSoundListPtr-$7E0A00))
        rep     #$20
        .a16
        inc     z:SNDDP(wSoundListPtr)
        sep     #$20
        .a8
        jsr     UploadSample
        dec     z:SNDDP(wSoundListCount)
        bne     @sampleLoop
        jsr     UploadSampleDirectory
        plx
        plp
        .a16
        rts

; ----------------------------------------------------------------------------
; ($EA) = count, song numbers; each song goes to ARAM from $1380 up.
LoadSoundSet_Songs:  php
        phx
        rep     #$20
        lda     #$1380
        sta     z:SNDDP(wSoundDirImage)
        stz     z:SNDDP(wSoundDirIndex)
        sep     #$20
        .a8
        lda     (<(wSoundListPtr-$7E0A00))
        sta     z:SNDDP(wSoundListCount)
        rep     #$20
        .a16
        inc     z:SNDDP(wSoundListPtr)
        sep     #$20
@songLoop:  .a8
        lda     (<(wSoundListPtr-$7E0A00))
        rep     #$20
        .a16
        inc     z:SNDDP(wSoundListPtr)
        sep     #$20
        .a8
        jsr     UploadSong
        dec     z:SNDDP(wSoundListCount)
        bne     @songLoop
        jsr     UploadSongPointers
        plx
        plp
        .a16
        rts

; ----------------------------------------------------------------------------
; Send the 4-byte-per-sample directory built at DP $00+ to ARAM $3D00.
UploadSampleDirectory:  .a8
        php
        rep     #$20
        .a16
        tdc
        sta     z:SNDDP(wSpcSrcPtr)
        sep     #$20
        .a8
        stz     z:SNDDP(wSpcSrcPtr+2)
        ldx     #$00E7
        ldy     #$3D00
        jsr     SpcSendBlock
        plp
        rts

; ----------------------------------------------------------------------------
; Send the song pointer list built at DP $80+ to ARAM $1300.
UploadSongPointers:  php
        rep     #$20
        .a16
        tdc
        sta     z:SNDDP(wSpcSrcPtr)
        sep     #$20
        .a8
        stz     z:SNDDP(wSpcSrcPtr+2)
        ldx     #$0080
        ldy     #$1300
        jsr     SpcSendBlock
        plp
        rts

; ----------------------------------------------------------------------------
; Wait for the IPL ready signature $BBAA on APUIO0/1.
WaitSpcReady:  php
        rep     #$20
        .a16
        lda     #$BBAA
@wait:  cmp     f:APUIO0
        bne     @wait
        plp
        .a8
        rts

; ----------------------------------------------------------------------------
; Send X bytes from [$E7] to ARAM Y (X = 0: start execution at Y), IPL transfer protocol; $F3 = sequence byte.
SpcSendBlock:  .a16
        phx
        php
        rep     #$20
        tya
        sta     f:APUIO2
        sep     #$20
        .a8
        cpx     #$0001
        lda     #$00
        rol     a
        sta     f:APUIO1
        adc     #$7F
        lda     z:SNDDP(wSpcSequence)
        sta     f:APUIO0
@waitStart:  cmp     f:APUIO0
        bne     @waitStart
        bvc     @done
        lda     #$00
        xba
        lda     #$00
@byteLoop:  xba
        lda     [wSpcSrcPtr-$7E0A00]
        rep     #$20
        .a16
        inc     z:SNDDP(wSpcSrcPtr)
        sep     #$21
        .a8
        bne     @noWrap
        ror     z:SNDDP(wSpcSrcPtr+1)
        inc     z:SNDDP(wSpcSrcPtr+2)
@noWrap:  xba
        rep     #$20
        .a16
        sta     f:APUIO0
        sep     #$20
@waitEcho:  .a8
        cmp     f:APUIO0
        bne     @waitEcho
        inc     a
        dex
        bne     @byteLoop
@skipZero:  inc     a
        beq     @skipZero
        sta     z:SNDDP(wSpcSequence)
@done:  plp
        .a16
        plx
        rts

; ----------------------------------------------------------------------------
; A = sample number: header (size, loop offset, 4 ADSR/gain bytes) then data from SoundSampleTable; skipped when it would not fit.
UploadSample:  .a8
        php
        rep     #$20
        .a16
        and     #$00FF
        sta     z:SNDDP(wSpcSrcPtr)
        asl     a
        adc     z:SNDDP(wSpcSrcPtr)
        tax
        lda     .loword(SoundSampleTable),x	; address - $8000
        clc
        adc     #$8000
        sta     z:SNDDP(wSpcSrcPtr)
        sep     #$20
        .a8
        lda     .loword(SoundSampleTable)+2,x	; bank - $09
        adc     z:SNDDP(wSoundCodeBank)
        inc     a
        sta     z:SNDDP(wSpcSrcPtr+2)
        lda     [wSpcSrcPtr-$7E0A00]
        rep     #$20
        .a16
        inc     z:SNDDP(wSpcSrcPtr)
        sep     #$21
        .a8
        bne     @noWrap1
        ror     z:SNDDP(wSpcSrcPtr+1)
        inc     z:SNDDP(wSpcSrcPtr+2)
@noWrap1:  xba
        lda     [wSpcSrcPtr-$7E0A00]
        rep     #$20
        .a16
        inc     z:SNDDP(wSpcSrcPtr)
        sep     #$21
        .a8
        bne     @noWrap2
        ror     z:SNDDP(wSpcSrcPtr+1)
        inc     z:SNDDP(wSpcSrcPtr+2)
@noWrap2:  xba
        rep     #$20
        .a16
        sta     z:SNDDP(wSpcBlockSize)
        ldx     z:SNDDP(wSoundDirIndex)
        clc
        adc     z:SNDDP(wSoundDirImage),x
        sta     z:SNDDP(wSoundDirImage+4),x
        sta     z:SNDDP(wSampleAramEnd)
        sep     #$20
        .a8
        lda     [wSpcSrcPtr-$7E0A00]
        rep     #$20
        .a16
        inc     z:SNDDP(wSpcSrcPtr)
        sep     #$21
        .a8
        bne     @noWrap3
        ror     z:SNDDP(wSpcSrcPtr+1)
        inc     z:SNDDP(wSpcSrcPtr+2)
@noWrap3:  xba
        lda     [wSpcSrcPtr-$7E0A00]
        rep     #$20
        .a16
        inc     z:SNDDP(wSpcSrcPtr)
        sep     #$21
        .a8
        bne     @noWrap4
        ror     z:SNDDP(wSpcSrcPtr+1)
        inc     z:SNDDP(wSpcSrcPtr+2)
@noWrap4:  xba
        rep     #$20
        .a16
        clc
        adc     z:SNDDP(wSoundDirImage),x
        sta     z:SNDDP(wSoundDirImage+2),x
        ldx     z:SNDDP(wSampleHeaderIndex)
        sep     #$20
        .a8
        lda     [wSpcSrcPtr-$7E0A00]
        rep     #$20
        .a16
        inc     z:SNDDP(wSpcSrcPtr)
        sep     #$21
        .a8
        bne     @noWrap5
        ror     z:SNDDP(wSpcSrcPtr+1)
        inc     z:SNDDP(wSpcSrcPtr+2)
@noWrap5:  sta     z:SNDDP(wSoundDirImage+$84),x
        inx
        lda     [wSpcSrcPtr-$7E0A00]
        rep     #$20
        .a16
        inc     z:SNDDP(wSpcSrcPtr)
        sep     #$21
        .a8
        bne     @noWrap6
        ror     z:SNDDP(wSpcSrcPtr+1)
        inc     z:SNDDP(wSpcSrcPtr+2)
@noWrap6:  sta     z:SNDDP(wSoundDirImage+$84),x
        inx
        lda     [wSpcSrcPtr-$7E0A00]
        rep     #$20
        .a16
        inc     z:SNDDP(wSpcSrcPtr)
        sep     #$21
        .a8
        bne     @noWrap7
        ror     z:SNDDP(wSpcSrcPtr+1)
        inc     z:SNDDP(wSpcSrcPtr+2)
@noWrap7:  sta     z:SNDDP(wSoundDirImage+$84),x
        inx
        lda     [wSpcSrcPtr-$7E0A00]
        rep     #$20
        .a16
        inc     z:SNDDP(wSpcSrcPtr)
        sep     #$21
        .a8
        bne     @noWrap8
        ror     z:SNDDP(wSpcSrcPtr+1)
        inc     z:SNDDP(wSpcSrcPtr+2)
@noWrap8:  stx     z:SNDDP(wSampleHeaderIndex)
        rep     #$20
        .a16
        ldx     z:SNDDP(wSoundDirIndex)
        lda     z:SNDDP(wSoundDirImage),x
        tay
        txa
        clc
        adc     #$0004
        sta     z:SNDDP(wSoundDirIndex)
        lda     z:SNDDP(wSoundDirImage+4),x
        cmp     #$FF00
        bcs     @skipUpload
        cmp     #$3D84
        bcc     @skipUpload
        ldx     z:SNDDP(wSpcBlockSize)
        sep     #$20
        .a8
        jsr     SpcSendBlock
@skipUpload:  plp
        rts

; ----------------------------------------------------------------------------
; A = song number: size word then data from SoundSongTable (bank of this code); skipped past ARAM $3D00.
UploadSong:  php
        rep     #$20
        .a16
        and     #$00FF
        asl     a
        tax
        lda     .loword(SoundSongTable),x
        sta     z:SNDDP(wSpcSrcPtr)
        sep     #$20
        .a8
        lda     z:SNDDP(wSoundCodeBank)
        sta     z:SNDDP(wSpcSrcPtr+2)
        lda     [wSpcSrcPtr-$7E0A00]
        rep     #$20
        .a16
        inc     z:SNDDP(wSpcSrcPtr)
        sep     #$21
        .a8
        bne     @noWrap1
        ror     z:SNDDP(wSpcSrcPtr+1)
        inc     z:SNDDP(wSpcSrcPtr+2)
@noWrap1:  xba
        lda     [wSpcSrcPtr-$7E0A00]
        rep     #$20
        .a16
        inc     z:SNDDP(wSpcSrcPtr)
        sep     #$21
        .a8
        bne     @noWrap2
        ror     z:SNDDP(wSpcSrcPtr+1)
        inc     z:SNDDP(wSpcSrcPtr+2)
@noWrap2:  xba
        rep     #$20
        .a16
        sta     z:SNDDP(wSpcBlockSize)
        ldx     z:SNDDP(wSoundDirIndex)
        clc
        adc     z:SNDDP(wSoundDirImage),x
        sta     z:SNDDP(wSoundDirImage+2),x
        sta     z:SNDDP(wSongAramEnd)
        lda     z:SNDDP(wSoundDirImage),x
        tay
        inx
        inx
        stx     z:SNDDP(wSoundDirIndex)
        lda     z:SNDDP(wSongAramEnd)
        cmp     #$3D00
        bcs     @skipUpload
        ldx     z:SNDDP(wSpcBlockSize)
        sep     #$20
        .a8
        jsr     SpcSendBlock
@skipUpload:  plp
        rts

; ----------------------------------------------------------------------------
