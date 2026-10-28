; engine/sim/next_state.asm -- choosing the next behaviour state

; State hub: A = kind, X = flags. Red (X >= $80) -> PickNextState_Red, else PickNextState_Black.
; Returns the next behaviour state in A.
PickNextState:
        cpx     #CRF_RED
        bcc     PickNextState_IsBlack
        jmp     PickNextState_Red

PickNextState_IsBlack:  jmp     PickNextState_Black

; Black: if wBlackUseBehaviorTable != 0, workers/soldiers take NextStateTab_* [wBlackBehaviorRow][Rand(8)],
; else wBlackDefaultState. Other kinds use DefaultStateByKind.
PickNextState_Black:
        pha
        pha
        lda     z:SIMDP(wBlackUseBehaviorTable)
        beq     PickNextState_Black_NoBehaviorTable
        lda     a:ABS16(wBlackBehaviorRow)
        asl     a
        asl     a
        asl     a
        sta     $01,s
        lda     #$0008
        jsl     Rand
        adc     $01,s
        asl     a
        tax
        lda     $03,s
        cmp     #KIND_WORKER
        bne     PickNextState_Black_NotWorker
        lda     f:NextStateTab_Worker,x
        bra     PickNextState_Black_Done
PickNextState_Black_NotWorker:  cmp     #KIND_SOLDIER
        bne     PickNextState_Black_OtherKind
        lda     f:NextStateTab_Soldier,x
        bra     PickNextState_Black_Done
PickNextState_Black_OtherKind:  asl     a
        tax
        lda     f:DefaultStateByKind,x
        bra     PickNextState_Black_Done
PickNextState_Black_NoBehaviorTable:  lda     $03,s
        cmp     #KIND_WORKER
        beq     PickNextState_Black_WorkerOrSoldier
        cmp     #KIND_SOLDIER
        beq     PickNextState_Black_WorkerOrSoldier
        asl     a
        tax
        lda     f:DefaultStateByKind,x
        bra     PickNextState_Black_Done
PickNextState_Black_WorkerOrSoldier:  lda     a:ABS16(wBlackDefaultState)
PickNextState_Black_Done:  ply
        ply
        rtl
; Worker next-state rows (8 entries per wBlackBehaviorRow / wRedBehaviorRow 0-5); 1/4 nurse/dig, 2 forage,
; 7 raid, 13 pause.
NextStateTab_Worker:
        .word   $0001, $0002, $0007, $0007, $0007, $0007, $0007, $0007
        .word   $0004, $0001, $0001, $0001, $0004, $0002, $0002, $0002
        .word   $000D, $000D, $000D, $0004, $0004, $0004, $0002, $0002
        .word   $000D, $000D, $0004, $0004, $0004, $0004, $0004, $0002
        .word   $0001, $0001, $0001, $0002, $0002, $0002, $0002, $0002
        .word   $0001, $0002, $0002, $0002, $0002, $0002, $0002, $0002
; Soldier next-state rows; row 0 is all 7 (raid), other rows mostly 2 with some 1 and 4.
NextStateTab_Soldier:
        .word   $0007, $0007, $0007, $0007, $0007, $0007, $0007, $0007
        .word   $0001, $0002, $0002, $0002, $0002, $0002, $0002, $0002
        .word   $0002, $0002, $0002, $0004, $0004, $0002, $0002, $0002
        .word   $0002, $0004, $0004, $0004, $0004, $0004, $0004, $0002
        .word   $0002, $0002, $0002, $0002, $0002, $0002, $0002, $0002
        .word   $0002, $0002, $0002, $0002, $0002, $0002, $0002, $0002
; Default state for non-worker kinds: k0->8, k1->1, k2->0, k3->3, k4->14, k5->5, k6->0, k7->3, k8->14,
; k9->5, k12/13->9, k14->10.
DefaultStateByKind:
        .word   $0008, $0001, $0000, $0003, $000E, $0005, $0000, $0003
        .word   $000E, $0005, $0000, $0000, $0009, $0009, $000A, $0000
; Red: workers/soldiers take NextStateTab_* [wRedBehaviorRow][Rand(8)], other kinds DefaultStateByKind.
PickNextState_Red:
        pha
        pha
        lda     a:ABS16(wRedBehaviorRow)
        asl     a
        asl     a
        asl     a
        sta     $01,s
        lda     #$0008
        jsl     Rand
        adc     $01,s
        asl     a
        tax
        lda     $03,s
        cmp     #KIND_WORKER
        bne     PickNextState_Red_NotWorker
        lda     f:NextStateTab_Worker,x
        bra     PickNextState_Red_Done
PickNextState_Red_NotWorker:  cmp     #KIND_SOLDIER
        bne     PickNextState_Red_OtherKind
        lda     f:NextStateTab_Soldier,x
        bra     PickNextState_Red_Done
PickNextState_Red_OtherKind:  asl     a
        tax
        lda     f:DefaultStateByKind,x
PickNextState_Red_Done:  ply
        ply
        rtl
