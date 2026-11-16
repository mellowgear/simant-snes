; engine/sim/thread.asm -- sim thread and the bank $02 trampolines

; Far-call stubs at the top of bank $02 ($02:8000-$8023): other banks jsl here and each stub
; forwards to a bank $03 routine. $800A is a lone rtl; no call to $800B was found.
        .a16
        .i16
Far_ResetFullGameState:
        jsl     ::Bank03::Sim_ResetFullGameState; $02:8000
        rtl
Far_ResetLevelState:
        jsl     ::Bank03::Sim_ResetLevelState   ; $02:8005
        rtl
        rtl                     ; $02:800A
Far_LzssCompress:                       ; $02:800B (no caller found)
        jsl     ::Bank03::Lzss_Compress
        rtl
        .a8
Far_LzssDecompressUnchecked:
        jsl     ::Bank03::Lzss_DecompressUnchecked; $02:8010
        rtl
        .a16
Far_SaveWriteYard:
        jsl     ::Bank03::Save_WriteYard        ; $02:8015
        rtl
Far_SaveWriteYard2:
        jsl     ::Bank03::Save_WriteYard2       ; $02:801A
        rtl
Far_SaveLoadYard:
        jsl     ::Bank03::Save_LoadYard         ; $02:801F
        rtl

; Sim task entry (its own preemptive thread, see home/nmi.asm): DBR=$7F, then forever
; clear the $B9 frame count, run one SimTick and wait until $B9 reaches 7. $B9 (wNmiTask4Count) counts
; NMIs that interrupt this task, so a tick is padded to at least 7 of its own time slices.
SimThread:
        .a8
        rep     #$10
        lda     #$7F
        pha
        plb
        rep     #$20
        .a16
        lda     #$0000
        sta     f:LOWRAM(wYellowMenuCommand)
        stz     z:SIMDP(wSimTaskState)
SimThread_Loop:  stz     $B9
        lda     z:SIMDP(wSimTaskState)
        beq     SimThread_RunTick
        cmp     #$0002
        beq     SimThread_Next
        lda     #$0002
        sta     z:SIMDP(wSimTaskState)
        bra     SimThread_Next
SimThread_RunTick:  jsl     SimTick
        lda     f:LOWRAM(wYellowMenuCommand)
        beq     SimThread_WaitFrames
        jsl     ::Bank03::YA_DoMenuCommand
        lda     #$0000
        sta     f:LOWRAM(wYellowMenuCommand)
SimThread_WaitFrames:  lda     $B9
        cmp     #$0007
        bcc     SimThread_WaitFrames
SimThread_Next:  bra     SimThread_Loop
