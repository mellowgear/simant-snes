; NMI handler: task switcher (round robin over wTaskActive), pause check, CreateTask, and the
; NMI VRAM job table (wNmiVramJob).

; ----------------------------------------------------------------------------
; NMI: the per-frame vblank work, then a preemptive task switch.
; Order: OAM DMA ($00:$0D00, $220 bytes), the pending wNmiVramJob, yellow-ant gfx rows (even
; frames) or one spider gfx chunk (odd frames), the VRAM list, palette queue, scroll, sprite
; reset, UpdateActors, pause check, then the 60 Hz clock (wClock*).
; The switch saves SP in wTaskSavedSP[wCurrentTask] and resumes the next active task whose
; slice counter runs out; the RTI then returns into that task, not the interrupted one.
; RAM changed: wFrameCounter, wClock*, wCurrentTask, wTaskSavedSP, wTaskSliceCounter, wNmiTask4Count.
NMI:    .a16
        rep     #$30
        pha
        phx
        phy
        phb
        phd
        sep     #$20
        .a8
        rep     #$10
        lda     #$00
        pha
        plb
        lda     #$01
        xba
        lda     #$00
        tcd
        lda     RDNMI
; OAM DMA: channel 0, $220 bytes from the shadow OAM at $0D00 to OAMDATA
        lda     #$00
        sta     DMAP0
        lda     #$04
        sta     BBAD0
        ldx     #$0D00
        stx     A1TL0
        lda     #$00
        sta     A1B0
        ldx     #$0220
        stx     DASL0
        lda     #$01
        sta     MDMAEN
        jsr     NmiDispatchVramJob
        lda     z:UIDP(wFrameCounter)
        and     #$01
        bne     @oddFrame
        jsr     NmiUploadBgRows
        bra     @flushVram
@oddFrame:  jsr     NmiUploadTileChunk
@flushVram:  jsr     NmiFlushVramList
        jsr     FlushPaletteQueue
        jsr     NmiWriteScroll
        jsr     HideAllSprites
        jsl     UpdateActors
        jsr     NmiCheckPause
        inc     z:UIDP(wFrameCounter)
        inc     z:UIDP(wClockFrames)
        lda     z:UIDP(wClockFrames)
        cmp     #$3C
        bcc     @clockDone
        stz     z:UIDP(wClockFrames)
        inc     z:UIDP(wClockSeconds)
        lda     z:UIDP(wClockSeconds)
        cmp     #$3C
        bcc     @clockDone
        stz     z:UIDP(wClockSeconds)
        inc     z:UIDP(wClockMinutes)
        lda     z:UIDP(wClockMinutes)
        cmp     #$3C
        bcc     @clockDone
        stz     z:UIDP(wClockMinutes)
        inc     z:UIDP(wClockHours)
; D=$0000 from here: the task switcher. $02B9 (wNmiTask4Count, word; SimThread paces ticks on it) counts NMIs that
; interrupt task slot 4.
@clockDone:  lda     #$00
        xba
        lda     #$00
        tcd
        lda     z:DP0(wCurrentTask)
        cmp     #$04
        bne     @noTick
        inc     a:ABS16(wNmiTask4Count)
        bne     @noTick
        inc     a:ABS16(wNmiTask4Count+1)
; Y = slot*2. Slots with wTaskActive=0 are skipped; a task runs again only after its
; wTaskSliceReload NMIs (all start at 1: plain round robin). Slot 0 is never picked ($02 wraps).
@noTick:  ldy     z:DP0(wCurrentTask)
        tsx
        stx     z:DP0(wTaskSavedSP),y
@taskLoop:  iny
        iny
        cpy     z:DP0(wTaskCount)
        bcc     @noWrap
        ldy     #$0002
@noWrap:  lda     a:ABS16(wTaskActive),y
        beq     @taskLoop
        lda     a:ABS16(wTaskSliceCounter),y
        dec     a
        beq     @reloadSlice
        sta     a:ABS16(wTaskSliceCounter),y
        bra     @taskLoop
@reloadSlice:  lda     a:ABS16(wTaskSliceReload),y
        sta     a:ABS16(wTaskSliceCounter),y
        sty     z:DP0(wCurrentTask)
        ldx     z:DP0(wTaskSavedSP),y
        txs
        rep     #$30
        .a16
        pld
        plb
        ply
        plx
        pla
        rti

; ----------------------------------------------------------------------------
; Joypad only: Start (wJoyPressed bit 12) sets wPauseRequest. Ignored with a mouse plugged in.
NmiCheckPause:
        .a8
        lda     a:ABS16(wMouseConnected)
        bne     @done
        lda     a:ABS16(wJoyPressed+1)
        and     #$10
        beq     @done
        lda     #$01
        sta     a:ABS16(wPauseRequest)
@done:  rts

; ----------------------------------------------------------------------------
; Add a task in the next slot (wTaskCount): A = bank, X = entry address.
; Builds a fake interrupt frame on the new stack at $(slot+3)FF (page 3 for slot 0): bank/PC/P
; for RTI, then A/X/Y (=entry), B, D = slot*$100, as NMI's restore expects. The first NMI that
; picks the slot jumps to the entry. Returns on the caller's stack.
; RAM changed: wTaskSavedSP, wTaskSlice*, wTaskActive for the slot, wTaskCount += 2.
CreateTask:
        sta     z:DP0(wNewTaskBank)
        stx     z:DP0(wNewTaskEntry)
        tsx
        stx     z:DP0(wNewTaskCallerSP)
        lda     z:DP0(wTaskCount)
        lsr     a
        clc
        adc     #$03
        xba
        lda     #$FF
        tcs
        lda     z:DP0(wNewTaskBank)
        pha
        ldx     z:DP0(wNewTaskEntry)
        phx
        php
        phx
        phx
        phx
        phb
        lda     z:DP0(wTaskCount)
        lsr     a
        xba
        lda     #$00
        tax
        phx
        ldy     z:DP0(wTaskCount)
        tsx
        stx     z:DP0(wTaskSavedSP),y
        lda     #$01
        sta     a:ABS16(wTaskSliceReload),y
        sta     a:ABS16(wTaskSliceCounter),y
        sta     a:ABS16(wTaskActive),y
        iny
        iny
        sty     z:DP0(wTaskCount)
        ldx     z:DP0(wNewTaskCallerSP)
        txs
        rts

; ----------------------------------------------------------------------------
; Run VRAM job wNmiVramJob (one per frame). Jobs that INC it instead of clearing it chain:
; $0E-$15 and $16-$1D each upload eight $800 blocks over eight frames, $21-$23 three.
NmiDispatchVramJob:
        lda     z:UIDP(wNmiVramJob)
        xba
        lda     #$00
        xba
        asl     a
        tax
        jmp     (NmiVramJobTable,x)
NmiVramJobTable:  .addr   NmiVramJob_None
        .addr   NmiVramJob01
        .addr   NmiVramJob02
        .addr   NmiVramJob03
        .addr   NmiVramJob04
        .addr   NmiVramJob05
        .addr   NmiVramJob06
        .addr   NmiVramJob07
        .addr   NmiVramJob08
        .addr   NmiVramJob09
        .addr   NmiVramJob0A
        .addr   NmiVramJob0B
        .addr   NmiVramJob0C
        .addr   NmiVramJob0D
        .addr   NmiVramJob0E
        .addr   NmiVramJob0F
        .addr   NmiVramJob10
        .addr   NmiVramJob11
        .addr   NmiVramJob12
        .addr   NmiVramJob13
        .addr   NmiVramJob14
        .addr   NmiVramJob15
        .addr   NmiVramJob16
        .addr   NmiVramJob17
        .addr   NmiVramJob18
        .addr   NmiVramJob19
        .addr   NmiVramJob1A
        .addr   NmiVramJob1B
        .addr   NmiVramJob1C
        .addr   NmiVramJob1D
        .addr   NmiVramJob1E
        .addr   NmiVramJob1F
        .addr   NmiVramJob20
        .addr   NmiVramJob21
        .addr   NmiVramJob22
        .addr   NmiVramJob23
        .addr   NmiVramJob24
; ----------------------------------------------------------------------------
; NMI VRAM job $00 (entry $00 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): no job
NmiVramJob_None:  rts

; ----------------------------------------------------------------------------
; NMI VRAM job $01 (entry $01 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$3000 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $0800
NmiVramJob01:  ldy     #$3000
        sty     A1TL0
        ldy     #$0800
        sty     VMADDL
        jmp     NmiVramJob_DmaBuffer0800

; ----------------------------------------------------------------------------
; NMI VRAM job $02 (entry $02 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$3800 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $0C00
NmiVramJob02:  ldy     #$3800
        sty     A1TL0
        ldy     #$0C00
        sty     VMADDL
        jmp     NmiVramJob_DmaBuffer0800

; ----------------------------------------------------------------------------
; NMI VRAM job $03 (entry $03 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$4000 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $1000
NmiVramJob03:  ldy     #$4000
        sty     A1TL0
        ldy     #$1000
        sty     VMADDL
        jmp     NmiVramJob_DmaBuffer0800

; ----------------------------------------------------------------------------
; NMI VRAM job $04 (entry $04 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$4800 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $1400
NmiVramJob04:  ldy     #$4800
        sty     A1TL0
        ldy     #$1400
        sty     VMADDL
        jmp     NmiVramJob_DmaBuffer0800

; ----------------------------------------------------------------------------
; NMI VRAM job $05 (entry $05 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$5000 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $1800
NmiVramJob05:  ldy     #$5000
        sty     A1TL0
        ldy     #$1800
        sty     VMADDL
        jmp     NmiVramJob_DmaBuffer0800

; ----------------------------------------------------------------------------
; NMI VRAM job $06 (entry $06 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$5800 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $1C00
NmiVramJob06:  ldy     #$5800
        sty     A1TL0
        ldy     #$1C00
        sty     VMADDL
        jmp     NmiVramJob_DmaBuffer0800

; ----------------------------------------------------------------------------
; NMI VRAM job $07 (entry $07 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$6000 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $2000
NmiVramJob07:  ldy     #$6000
        sty     A1TL0
        ldy     #$2000
        sty     VMADDL
        jmp     NmiVramJob_DmaBuffer0800

; ----------------------------------------------------------------------------
; NMI VRAM job $08 (entry $08 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$6800, VRAM word address $2400, size $0800
NmiVramJob08:  ldy     #$6800
        sty     A1TL0
        ldy     #$2400
        sty     VMADDL
NmiVramJob_DmaBuffer0800:  lda     #$01
        sta     DMAP0
        lda     #$18
        sta     BBAD0
        lda     #$7E
        sta     A1B0
        ldy     #$0800
        sty     DASL0
        lda     #$01
        sta     MDMAEN
        stz     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; NMI VRAM job $09 (entry $09 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $00:$1000, VRAM word address $7000, size $0300
NmiVramJob09:  ldy     #$7000
        sty     VMADDL
        lda     #$01
        sta     DMAP0
        lda     #$18
        sta     BBAD0
        ldx     #$1000
        stx     A1TL0
        lda     #$00
        sta     A1B0
        ldx     #$0300
        stx     DASL0
        lda     #$01
        sta     MDMAEN
        stz     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; NMI VRAM job $0A (entry $0A of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $00:$1400, VRAM word address $7400, size $0300
NmiVramJob0A:  ldy     #$7400
        sty     VMADDL
        lda     #$01
        sta     DMAP0
        lda     #$18
        sta     BBAD0
        ldx     #$1400
        stx     A1TL0
        lda     #$00
        sta     A1B0
        ldx     #$0300
        stx     DASL0
        lda     #$01
        sta     MDMAEN
        stz     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; NMI VRAM job $0B (entry $0B of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $00:$1000/$1400, VRAM word address $7000/$7400, size $0300/$0300
NmiVramJob0B:  ldy     #$7000
        sty     VMADDL
        lda     #$01
        sta     DMAP0
        lda     #$18
        sta     BBAD0
        ldx     #$1000
        stx     A1TL0
        lda     #$00
        sta     A1B0
        ldx     #$0300
        stx     DASL0
        lda     #$01
        sta     MDMAEN
        stz     z:UIDP(wNmiVramJob)
        ldy     #$7400
        sty     VMADDL
        lda     #$01
        sta     DMAP0
        lda     #$18
        sta     BBAD0
        ldx     #$1400
        stx     A1TL0
        lda     #$00
        sta     A1B0
        ldx     #$0300
        stx     DASL0
        lda     #$01
        sta     MDMAEN
        stz     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; NMI VRAM job $0C (entry $0C of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $00:$1800, VRAM word address $7800, size $0600
NmiVramJob0C:  ldy     #$7800
        sty     VMADDL
        lda     #$01
        sta     DMAP0
        lda     #$18
        sta     BBAD0
        ldx     #$1800
        stx     A1TL0
        lda     #$00
        sta     A1B0
        ldx     #$0600
        stx     DASL0
        lda     #$01
        sta     MDMAEN
        stz     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; NMI VRAM job $0D (entry $0D of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $00:$1400, VRAM word address $7480, size $0400
NmiVramJob0D:  ldy     #$7480
        sty     VMADDL
        lda     #$01
        sta     DMAP0
        lda     #$18
        sta     BBAD0
        ldx     #$1400
        stx     A1TL0
        lda     #$00
        sta     A1B0
        ldx     #$0400
        stx     DASL0
        lda     #$01
        sta     MDMAEN
        stz     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; NMI VRAM job $0E (entry $0E of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$3000 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $0800
NmiVramJob0E:  ldy     #$3000
        sty     A1TL0
        ldy     #$0800
        sty     VMADDL
        inc     z:UIDP(wNmiVramJob)
        jmp     DmaToVram_7E_800

; ----------------------------------------------------------------------------
; NMI VRAM job $0F (entry $0F of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$3800 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $0C00
NmiVramJob0F:  ldy     #$3800
        sty     A1TL0
        ldy     #$0C00
        sty     VMADDL
        inc     z:UIDP(wNmiVramJob)
        jmp     DmaToVram_7E_800

; ----------------------------------------------------------------------------
; NMI VRAM job $10 (entry $10 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$4000 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $1000
NmiVramJob10:  ldy     #$4000
        sty     A1TL0
        ldy     #$1000
        sty     VMADDL
        inc     z:UIDP(wNmiVramJob)
        jmp     DmaToVram_7E_800

; ----------------------------------------------------------------------------
; NMI VRAM job $11 (entry $11 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$4800 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $1400
NmiVramJob11:  ldy     #$4800
        sty     A1TL0
        ldy     #$1400
        sty     VMADDL
        inc     z:UIDP(wNmiVramJob)
        jmp     DmaToVram_7E_800

; ----------------------------------------------------------------------------
; NMI VRAM job $12 (entry $12 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$5000 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $1800
NmiVramJob12:  ldy     #$5000
        sty     A1TL0
        ldy     #$1800
        sty     VMADDL
        inc     z:UIDP(wNmiVramJob)
        jmp     DmaToVram_7E_800

; ----------------------------------------------------------------------------
; NMI VRAM job $13 (entry $13 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$5800 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $1C00
NmiVramJob13:  ldy     #$5800
        sty     A1TL0
        ldy     #$1C00
        sty     VMADDL
        inc     z:UIDP(wNmiVramJob)
        jmp     DmaToVram_7E_800

; ----------------------------------------------------------------------------
; NMI VRAM job $14 (entry $14 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$6000 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $2000
NmiVramJob14:  ldy     #$6000
        sty     A1TL0
        ldy     #$2000
        sty     VMADDL
        inc     z:UIDP(wNmiVramJob)
        jmp     DmaToVram_7E_800

; ----------------------------------------------------------------------------
; NMI VRAM job $15 (entry $15 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$6800 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $2400
NmiVramJob15:  ldy     #$6800
        sty     A1TL0
        ldy     #$2400
        sty     VMADDL
        stz     z:UIDP(wNmiVramJob)
        jmp     DmaToVram_7E_800

; ----------------------------------------------------------------------------
; NMI VRAM job $16 (entry $16 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$2000 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $2000
NmiVramJob16:  ldy     #$2000
        sty     A1TL0
        ldy     #$2000
        sty     VMADDL
        inc     z:UIDP(wNmiVramJob)
        jmp     DmaToVram_7E_800

; ----------------------------------------------------------------------------
; NMI VRAM job $17 (entry $17 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$2800 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $2400
NmiVramJob17:  ldy     #$2800
        sty     A1TL0
        ldy     #$2400
        sty     VMADDL
        inc     z:UIDP(wNmiVramJob)
        jmp     DmaToVram_7E_800

; ----------------------------------------------------------------------------
; NMI VRAM job $18 (entry $18 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$3000 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $2800
NmiVramJob18:  ldy     #$3000
        sty     A1TL0
        ldy     #$2800
        sty     VMADDL
        inc     z:UIDP(wNmiVramJob)
        jmp     DmaToVram_7E_800

; ----------------------------------------------------------------------------
; NMI VRAM job $19 (entry $19 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$3800 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $2C00
NmiVramJob19:  ldy     #$3800
        sty     A1TL0
        ldy     #$2C00
        sty     VMADDL
        inc     z:UIDP(wNmiVramJob)
        jmp     DmaToVram_7E_800

; ----------------------------------------------------------------------------
; NMI VRAM job $1A (entry $1A of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$4000 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $3000
NmiVramJob1A:  ldy     #$4000
        sty     A1TL0
        ldy     #$3000
        sty     VMADDL
        inc     z:UIDP(wNmiVramJob)
        jmp     DmaToVram_7E_800

; ----------------------------------------------------------------------------
; NMI VRAM job $1B (entry $1B of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$4800 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $3400
NmiVramJob1B:  ldy     #$4800
        sty     A1TL0
        ldy     #$3400
        sty     VMADDL
        inc     z:UIDP(wNmiVramJob)
        jmp     DmaToVram_7E_800

; ----------------------------------------------------------------------------
; NMI VRAM job $1C (entry $1C of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$5000 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $3800
NmiVramJob1C:  ldy     #$5000
        sty     A1TL0
        ldy     #$3800
        sty     VMADDL
        inc     z:UIDP(wNmiVramJob)
        jmp     DmaToVram_7E_800

; ----------------------------------------------------------------------------
; NMI VRAM job $1D (entry $1D of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$5800 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $3C00
NmiVramJob1D:  ldy     #$5800
        sty     A1TL0
        ldy     #$3C00
        sty     VMADDL
        stz     z:UIDP(wNmiVramJob)
        jmp     DmaToVram_7E_800

; ----------------------------------------------------------------------------
; NMI VRAM job $1E (entry $1E of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $00:$1000, VRAM word address $7000, size $0800
NmiVramJob1E:  ldy     #$7000
        sty     VMADDL
        lda     #$01
        sta     DMAP0
        lda     #$18
        sta     BBAD0
        ldx     #$1000
        stx     A1TL0
        lda     #$00
        sta     A1B0
        ldx     #$0800
        stx     DASL0
        lda     #$01
        sta     MDMAEN
        stz     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; NMI VRAM job $1F (entry $1F of NmiVramJobTable, selected by wNmiVramJob; cleared when done): VRAM word address $4800, size $0800
NmiVramJob1F:  lda     #$01
        sta     DMAP0
        lda     #$18
        sta     BBAD0
        ldy     #$0800
        sty     DASL0
        lda     #$7E
        sta     A1B0
        lda     #$00
        xba
        lda     a:ABS16(wEventPopupIndex)
        asl     a
        tax
        rep     #$20
        .a16
        lda     NmiBgMapSrcTable,x
        sta     A1TL0
        sep     #$20
        .a8
        ldy     #$4800
        sty     VMADDL
        lda     #$01
        sta     MDMAEN
        stz     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; source addresses ($7E:xxxx) for NMI job $1F, indexed by wEventPopupIndex
NmiBgMapSrcTable:
        .byte   $00
        .byte   $20
        .byte   $00
        .byte   $28
        .byte   $00
        .byte   $30
        .byte   $00
        .byte   $38
        .byte   $00
        .byte   $20
        .byte   $00
        .byte   $28
        .byte   $00
        .byte   $30
        .byte   $00
        .byte   $38
        .byte   $00
        .byte   $20
        .byte   $00
        .byte   $28
        .byte   $00
        .byte   $30
        .byte   $00
        .byte   $38
        .byte   $00
        .byte   $28
        .byte   $00
        .byte   $30
; NMI VRAM job $20 (entry $20 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): CGRAM
NmiVramJob20:  lda     #$90
        sta     CGADD
        lda     #$00
        xba
        lda     a:ABS16(wEventPopupIndex)
        asl     a
        tay
        rep     #$20
        .a16
        lda     NmiPaletteOffsetTable,y
        clc
        adc     #.loword(HousePalette+$200)
        tay
        sep     #$20
        .a8
        lda     #^HousePalette
        ldx     #$0020
        jsr     DmaPalette
        stz     z:UIDP(wNmiVramJob)
        rts

; ----------------------------------------------------------------------------
; palette offsets into HousePalette+$200 for NMI job $20, indexed by wEventPopupIndex
NmiPaletteOffsetTable:
        .byte   $00
        .byte   $00
        .byte   $20
        .byte   $00
        .byte   $40
        .byte   $00
        .byte   $60
        .byte   $00
        .byte   $80
        .byte   $00
        .byte   $A0
        .byte   $00
        .byte   $C0
        .byte   $00
        .byte   $E0
        .byte   $00
        .byte   $00
        .byte   $01
        .byte   $20
        .byte   $01
        .byte   $40
        .byte   $01
        .byte   $60
        .byte   $01
        .byte   $20
        .byte   $00
        .byte   $C0
        .byte   $00
; NMI VRAM job $21 (entry $21 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$2000 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $5000
NmiVramJob21:  ldy     #$2000
        sty     A1TL0
        ldy     #$5000
        sty     VMADDL
        inc     z:UIDP(wNmiVramJob)
        jmp     DmaToVram_7E_800

; ----------------------------------------------------------------------------
; NMI VRAM job $22 (entry $22 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$2800 ($800 bytes via NmiVramJob_DmaBuffer0800), VRAM word address $5400
NmiVramJob22:  ldy     #$2800
        sty     A1TL0
        ldy     #$5400
        sty     VMADDL
        inc     z:UIDP(wNmiVramJob)
        jmp     DmaToVram_7E_800

; ----------------------------------------------------------------------------
; NMI VRAM job $23 (entry $23 of NmiVramJobTable, selected by wNmiVramJob; cleared when done): source $7E:$3000, VRAM word address $5800, size $0800
NmiVramJob23:  ldy     #$3000
        sty     A1TL0
        ldy     #$5800
        sty     VMADDL
        stz     z:UIDP(wNmiVramJob)
DmaToVram_7E_800:
        lda     #$01
        sta     DMAP0
        lda     #$18
        sta     BBAD0
        lda     #$7E
        sta     A1B0
        ldy     #$0800
        sty     DASL0
        lda     #$01
        sta     MDMAEN
        rts

; ----------------------------------------------------------------------------
; NMI VRAM job $24: not a DMA. Copies $7E:$2000-$21FF to $7E:$2200 (MVN, $200 bytes) and
; never clears wNmiVramJob, so it repeats every frame until another job or a stz replaces it.
; Started only by UpdateWipeWindow (iris wipe), which rebuilds $2000 each frame anyway; harmless.
NmiVramJob24:  phb
        ldy     #$2200
        ldx     #$2000
        lda     #$FF
        xba
        lda     #$01
        xba
        mvn     #$7E, #$7E
        plb
        rts

; ----------------------------------------------------------------------------
; If wYellowGfxFrame != wYellowGfxFrameLoaded, DMA four 128-byte rows from $00:$1E00 to
; VRAM $4C00/$4D00/$4E00/$4F00 and mark the frame loaded.
NmiUploadBgRows:  lda     z:UIDP(wYellowGfxFrame)
        cmp     z:UIDP(wYellowGfxFrameLoaded)
        bne     @rowsPending
        rts

; ----------------------------------------------------------------------------
@rowsPending:  lda     #$01
        sta     DMAP0
        lda     #$18
        sta     BBAD0
        lda     #$00
        sta     A1B0
        ldy     #$1E00
        rep     #$20
        .a16
        lda     #$4C00
        sta     VMADDL
        jsr     NmiDma128Bytes
        lda     #$4D00
        sta     VMADDL
        jsr     NmiDma128Bytes
        lda     #$4E00
        sta     VMADDL
        jsr     NmiDma128Bytes
        lda     #$4F00
        sta     VMADDL
        jsr     NmiDma128Bytes
        sep     #$20
        .a8
        lda     z:UIDP(wYellowGfxFrame)
        sta     z:UIDP(wYellowGfxFrameLoaded)
        rts

; ----------------------------------------------------------------------------
; A16 = Y: DMA 128 bytes from Y to VRAM, Y += $80
NmiDma128Bytes:  .a16
        tya
        sta     A1TL0
        clc
        adc     #$0080
        tay
        lda     #$0080
        sta     DASL0
        sep     #$20
        .a8
        lda     #$01
        sta     MDMAEN
        rep     #$20
        .a16
        rts

; ----------------------------------------------------------------------------
; Upload chunk wSpiderGfxChunk (0-3) of spider frame wSpiderGfxFrame: $200 bytes from
; $1F:$8000+(frame*4+chunk)*$200 to VRAM $4800+chunk*$100. After chunk 3 marks the frame loaded.
NmiUploadTileChunk:  .a8
        lda     z:UIDP(wSpiderGfxChunk)
        cmp     #$04
        bcc     @chunkReady
        rts

; ----------------------------------------------------------------------------
@chunkReady:  lda     #$01
        sta     DMAP0
        lda     #$18
        sta     BBAD0
        lda     #$1F
        sta     A1B0
        ldy     #$0200
        sty     DASL0
        stz     A1TL0
        lda     z:UIDP(wSpiderGfxFrame)
        asl     a
        asl     a
        clc
        adc     z:UIDP(wSpiderGfxChunk)
        asl     a
        clc
        adc     #$80
        sta     A1TH0
        stz     VMADDL
        lda     z:UIDP(wSpiderGfxChunk)
        clc
        adc     #$48
        sta     VMADDH
        lda     #$01
        sta     MDMAEN
        inc     z:UIDP(wSpiderGfxChunk)
        lda     z:UIDP(wSpiderGfxChunk)
        cmp     #$04
        bcc     @done
        lda     z:UIDP(wSpiderGfxFrame)
        sta     z:UIDP(wSpiderGfxFrameLoaded)
@done:  rts

