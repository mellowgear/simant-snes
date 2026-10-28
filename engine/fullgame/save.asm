; engine/fullgame/save.asm -- Full Game stats history and SRAM save/load


; A = 1: also reset area copies; clears the history buffer (wHistBlackPop, $500 bytes) and all yard stat counters, wHistoryIndex=$3F
Yard_ResetStats:
        pha
        lda     #$0000
        ldx     #$0000
@clear:  cpx     #$0500
        beq     @after_clear
        sta     a:ABS16(wHistBlackPop),x
        inx
        inx
        bra     @clear
@after_clear:  pla
        cmp     #$0001
        bne     @stats
        stz     a:ABS16(wYardResetE78A)
        stz     a:ABS16(wYardResetE78C)
        lda     #$0001
        sta     a:ABS16(wBlackSectionsColonized)
        sta     a:ABS16(wRedSectionsColonized)
@stats:  lda     #$003F
        sta     a:ABS16(wHistoryIndex)
        stz     a:ABS16(wHistoryCount)
        stz     a:ABS16(wStatBlackEaten)
        stz     a:ABS16(wStatBlackEatenHi)
        stz     a:ABS16(wStatBlackStarvedDrowned)
        stz     a:ABS16(wStatBlackStarvedDrownedHi)
        stz     a:ABS16(wStatBlackKilled)
        stz     a:ABS16(wStatBlackKilled+2)
        stz     a:ABS16(wStatRedEaten)
        stz     a:ABS16(wStatRedEatenHi)
        stz     a:ABS16(wStatRedDrowned)
        stz     a:ABS16(wStatRedDrownedHi)
        stz     a:ABS16(wStatRedKilled)
        stz     a:ABS16(wStatRedKilled+2)
        stz     a:ABS16(wStatEggsLaid)
        stz     a:ABS16(wStatEggsLaid+2)
        stz     a:ABS16(wStatEggsLost)
        stz     a:ABS16(wStatEggsLost+2)
        rtl

; stores the current populations/food/energy/stats into the 64-entry history ring (wHistBlackPop.. at index wHistoryIndex), count wHistoryCount up to 63
Yard_RecordHistory:
        lda     a:ABS16(wHistoryIndex)
        asl     a
        tax
        lda     a:ABS16(wBlackPopulation)
        sta     a:ABS16(wHistBlackPop),x
        lda     a:ABS16(wRedPopulation)
        sta     a:ABS16(wHistRedPop),x
        lda     a:ABS16(wBlackNestFood)
        sta     a:ABS16(wHistBlackFood),x
        lda     a:ABS16(wRedNestFood)
        sta     a:ABS16(wHistRedFood),x
        lda     a:ABS16(wBlackColonyEnergy)
        sta     a:ABS16(wHistBlackHealth),x
        lda     a:ABS16(wRedColonyEnergy)
        sta     a:ABS16(wHistRedHealth),x
        lda     a:ABS16(wSurfaceFood)
        sta     a:ABS16(wHistSurfaceFood),x
        lda     a:ABS16(wStatBlackStarvedDrowned)
        sta     a:ABS16(wHistBlackStarved),x
        lda     a:ABS16(wStatBlackEaten)
        sta     a:ABS16(wHistBlackEaten),x
        lda     a:ABS16(wStatBlackKilled)
        sta     a:ABS16(wHistBlackKilled),x
        lda     a:ABS16(wHistoryCount)
        cmp     #$003F
        bcs     @advance
        inc     a:ABS16(wHistoryCount)
@advance:  lda     a:ABS16(wHistoryIndex)
        inc     a
        and     #$003F
        sta     a:ABS16(wHistoryIndex)
        rtl

; data: "DOBBY" signature
SaveSigDobby:
        .byte   "DOBBY"

; data: "DURRY" signature
SaveSigDurry:
        .byte   "DURRY"

; saves the Full Game: copies $0200 vars, LZSS-packs the world into wGfxBuffer3 (limit $7FB0), writes the
; signature, copies $7E:6000-$DFAF to SRAM $70:0000 and stores the checksum; A = 0 ok, $FFFF if it did not fit
Save_WriteYard:
        lda     #$7FB0
        sta     $D7
        jsl     Save_CopyDPVars
        jsl     Save_Compress
        bcs     @fail
        jsl     Save_WriteSignature
        phb
        ldy     #$0000
        ldx     #$6000
        lda     #$7FAF
        mvn     #$7E, #$70
        plb
        jsl     Save_Checksum
        sta     f:sFullGameSave+5
        lda     #$0000
        rtl
@fail:  lda     #$FFFF
        rtl
Save_WriteYard2:
        lda     #$7FB0
        sta     $D7
        jsl     Save_CopyDPVars
        jsl     Save_CompressNoTrails
        bcs     @fail
        jsl     Save_WriteSignatureDurry
        phb
        ldy     #$0000
        ldx     #$6000
        lda     #$7FAF
        mvn     #$7E, #$70
        plb
        jsl     Save_Checksum
        sta     f:sFullGameSave+5
        lda     #$0000
        rtl
@fail:  lda     #$FFFF
        rtl

; copies $0200..$02AA (sim direct page) to wSaveDPCopy
Save_CopyDPVars:
        sep     #$20
        .a8
        ldx     #$0000
@loop:  cpx     #$00AB
        beq     @done
        lda     f:$0200,x
        sta     a:ABS16(wSaveDPCopy),x
        inx
        bra     @loop
@done:  rep     #$20
        .a16
        rtl

; Save_Compress without the trail-scent maps: LZSS-packs $7F:6000-$EF84 (skipping $7F:5000-$5FFF)
; into wGfxBuffer3 for Save_WriteYard2, then shares Save_Compress's tail.
Save_CompressNoTrails:
        lda     #$EF85
        sec
        sbc     #$6000
        sta     z:SIMDP(wCompressLength)
        sta     f:wGfxBuffer3+7
        lda     #$6000
        sta     z:SIMDP(wDecompSource)
        jmp     Save_Compress_SetDest

; Lzss_Compress $7F:5000-$EF84 into wGfxBuffer3+$0B (length at +7, packed size at +9); carry set on overflow
Save_Compress:
        lda     #$EF85
        sec
        sbc     #$5000
        sta     z:SIMDP(wCompressLength)
        sta     f:wGfxBuffer3+7
        lda     #$5000
        sta     z:SIMDP(wDecompSource)
Save_Compress_SetDest:
        lda     #$600B
        sta     z:SIMDP(wDecompDest)
        sep     #$20
        .a8
        lda     #$7F
        sta     z:SIMDP(wDecompSource+2)
        lda     #$7E
        sta     z:SIMDP(wDecompDest+2)
        rep     #$20
        .a16
        jsl     Lzss_Compress
        lda     $D2
        sta     f:wGfxBuffer3+9
        rtl

; writes the 5-byte signature "DOBBY" to wGfxBuffer3
Save_WriteSignature:
        sep     #$20
        .a8
        ldx     #$0000
Save_WriteSignature_Loop:  cpx     #$0005
        beq     Save_WriteSignature_Loop_Done
        lda     f:SaveSigDobby,x
        sta     f:wGfxBuffer3,x
        inx
        bra     Save_WriteSignature_Loop
Save_WriteSignature_Loop_Done:  rep     #$20
        .a16
        rtl

; Save_WriteSignature for Save_WriteYard2: writes "DURRY" to wGfxBuffer3.
Save_WriteSignatureDurry:
        sep     #$20
        .a8
        ldx     #$0000
@loop:  cpx     #$0005
        beq     @done
        lda     f:SaveSigDurry,x
        sta     f:wGfxBuffer3,x
        inx
        bra     @loop
@done:  rep     #$20
        .a16
        rtl

; loads the Full Game from SRAM: clears the world, checks the signature (DOBBY / DURRY), decompresses,
; restores vars and rebuilds occupancy; A = 0 ok, $FFFF on a bad signature
Save_LoadYard:
        jsl     Save_ClearWorld
        phb
        ldy     #$6000
        ldx     #$0000
        lda     #$6FFF
        mvn     #$70, #$7E
        plb
        jsl     Save_CheckSignature
        cmp     #$0000
        beq     @sig_dobby
        cmp     #$0001
        beq     @sig_durry
        lda     #$FFFF
        rtl
@sig_durry:  jsl     Save_DecompressA
        bra     @restore
@sig_dobby:  jsl     Save_DecompressB
@restore:  cmp     #$0000
        bne     @done
        jsl     Save_RestoreDPVars
        jsl     Save_RebuildSurfOcc
        jsl     Save_RebuildBlackNestOcc
        jsl     Save_RebuildRedNestOcc
        stz     a:ABS16(wHistoryCount)
        stz     a:ABS16(wHistoryIndex)
        lda     a:ABS16(wBlackCells)
        sta     z:SIMDP(wBlackArea)
        lda     a:ABS16(wRedCells)
        sta     z:SIMDP(wRedArea)
        lda     #$0000
@done:  rtl

; A = 0 if "DOBBY", 1 if "DURRY", $FF otherwise
Save_CheckSignature:
        lda     #$0000
        sep     #$20
        .a8
        ldx     #$0000
@cmp_dobby:  cpx     #$0005
        beq     @is_dobby
        lda     f:SaveSigDobby,x
        cmp     f:wGfxBuffer3,x
        bne     @try_durry
        inx
        bra     @cmp_dobby
@is_dobby:  lda     #$00
        bra     @done
@try_durry:  ldx     #$0000
@cmp_durry:  cpx     #$0005
        beq     @is_durry
        lda     f:SaveSigDurry,x
        cmp     f:wGfxBuffer3,x
        bne     @none
        inx
        bra     @cmp_durry
@is_durry:  lda     #$01
        bra     @done
@none:  lda     #$FF
@done:  rep     #$20
        .a16
        rtl

; clears scent grids, the $2000 bytes at $7F:0000 and the nest occupancy grids
Save_ClearWorld:
        ldx     #$0000
@loop_scent:  cpx     #$0800
        beq     @clear_surface
        stz     a:ABS16(wBlackNestScent),x
        stz     a:ABS16(wRedNestScent),x
        stz     a:ABS16(wBlackTrailScent),x
        stz     a:ABS16(wRedTrailScent),x
        inx
        inx
        bra     @loop_scent
@clear_surface:  ldx     #$0000
@loop_surface:  cpx     #$2000
        beq     @clear_nest
        stz     a:$00,x
        inx
        inx
        bra     @loop_surface
@clear_nest:  ldx     #$0000
@loop_nest:  cpx     #$1000
        beq     @done
        stz     a:ABS16(wBlackNestOccupancy),x
        stz     a:ABS16(wRedNestOccupancy),x
        inx
        inx
        bra     @loop_nest
@done:  rtl

; decompress to $7F:6000
Save_DecompressA:
        lda     #$6000
        sta     z:SIMDP(wDecompDest)
        bra     Save_DecompressB_Decomp

; decompress to $7F:5000
Save_DecompressB:
        lda     #$5000
        sta     z:SIMDP(wDecompDest)

; Lzss_Decompress with source $7E:6007
Save_DecompressB_Decomp:  lda     #$6007
        sta     z:SIMDP(wDecompSource)
        sep     #$20
        .a8
        lda     #$7E
        sta     z:SIMDP(wDecompSource+2)
        lda     #$7F
        sta     z:SIMDP(wDecompDest+2)
        rep     #$20
        .a16
        jsl     Lzss_Decompress
        rtl

; copies wSaveDPCopy back to $0200..$02AA
Save_RestoreDPVars:
        sep     #$20
        .a8
        ldx     #$0000
@loop:  cpx     #$00AB
        beq     @done
        lda     a:ABS16(wSaveDPCopy),x
        sta     f:$0200,x
        inx
        bra     @loop
@done:  rep     #$20
        .a16
        rtl

; rewrites SurfOcc from the surface creature table
Save_RebuildSurfOcc:
        pha
        pha
        lda     #$0000
        sta     $01,s
@loop:  lda     $01,s
        cmp     a:ABS16(wSurfaceCount)
        beq     @done
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceFlags),x
        rep     #$20
        .a16
        beq     @next
        sta     $03,s
        sep     #$20
        .a8
        lda     a:ABS16(wSurfaceY),x
        tay
        lda     a:ABS16(wSurfaceX),x
        tax
        rep     #$20
        .a16
        jsl     ::Bank02::MapIndex128
        lda     $03,s
        sep     #$20
        .a8
        sta     a:$00,x
        rep     #$20
@next:  .a16
        lda     $01,s
        inc     a
        sta     $01,s
        bra     @loop
@done:  ply
        ply
        rtl

; rewrites black nest occupancy from the nest table
Save_RebuildBlackNestOcc:
        pha
        pha
        lda     #$0000
        sta     $01,s
Save_RebuildBlackNestOcc_Loop:  lda     $01,s
        cmp     a:ABS16(wBlackNestCount)
        beq     Save_RebuildBlackNestOcc_Loop_Done
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestFlags),x
        rep     #$20
        .a16
        beq     Save_RebuildBlackNestOcc_Loop_Next
        sta     $03,s
        sep     #$20
        .a8
        lda     a:ABS16(wBlackNestY),x
        tay
      
        lda     a:ABS16(wBlackNestX),x
        tax
        rep     #$20
        .a16
        jsl     ::Bank02::MapIndex64
        lda     $03,s
        sep     #$20
        .a8
        sta     a:ABS16(wBlackNestOccupancy),x
        rep     #$20
Save_RebuildBlackNestOcc_Loop_Next:  .a16
        lda     $01,s
        inc     a
        sta     $01,s
        bra     Save_RebuildBlackNestOcc_Loop
Save_RebuildBlackNestOcc_Loop_Done:  ply
        ply
        rtl

; rewrites red nest occupancy from the nest table
Save_RebuildRedNestOcc:
        pha
        pha
        lda     #$0000
        sta     $01,s
@loop:  lda     $01,s
        cmp     a:ABS16(wRedNestCount)
        beq     @done
        tax
        lda     #$0000
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestFlags),x
        rep     #$20
        .a16
        beq     @next
        sta     $03,s
        sep     #$20
        .a8
        lda     a:ABS16(wRedNestY),x
        tay
        lda     a:ABS16(wRedNestX),x
        tax
        rep     #$20
        .a16
        jsl     ::Bank02::MapIndex64
        lda     $03,s
        sep     #$20
        .a8
        sta     a:ABS16(wRedNestOccupancy),x
        rep     #$20
@next:  .a16
        lda     $01,s
        inc     a
        sta     $01,s
        bra     @loop
@done:  ply
        ply
        rtl

; A = sum of the words at $70:0008..$7F9C
Save_Checksum:
        lda     #$0000
        ldx     #$0008
@loop:  cpx     #$7F9E
        beq     @done
        clc
        adc     f:sFullGameSave,x
        inx
        inx
        bra     @loop
@done:  rtl

; $03:FC4F-$FFFF (945 bytes): unreferenced; $AA/$2A/$EA bit noise like the other bank-end filler, not data.
Bank03_Filler:
        .byte   $0A, $A2, $2A, $AA, $A0, $8A, $8A, $A2, $A8, $AA, $AA, $2A, $AA, $82, $2A, $A2
        .byte   $20, $8A, $A8, $AA, $2A, $2A, $A2, $AA, $AA, $0A, $00, $28, $A8, $08, $AA, $AA
        .byte   $AA, $A2, $AA, $0A, $80, $2A, $2A, $AA, $A8, $A8, $A8, $AA, $AA, $AA, $A2, $2A
        .byte   $08, $AE, $EA, $EB, $AF, $AA, $AA, $AA, $AA, $EB, $AA, $BA, $AF, $EA, $AA, $FE
        .byte   $AA, $AA, $BA, $AB, $AE, $AE, $AA, $AA, $EA, $AE, $AA, $AA, $AA, $EA, $AA, $AA
        .byte   $AB, $EE, $AA, $AA, $AE, $AA, $BB, $AA, $AB, $EA, $AA, $AA, $AA, $AE, $AA, $AE
        .byte   $AE, $AA, $EA, $EE, $AA, $BA, $AA, $EA, $EA, $AE, $AA, $EE, $AE, $EA, $AE, $EE
        .byte   $AA, $EE, $AA, $AE, $BA, $AA, $EA, $EA, $AA, $AA, $EA, $AE, $AA, $AB, $BA, $AA
        .byte   $EB, $AA, $EA, $EA, $AA, $AA, $AA, $AA, $AA, $AE, $AA, $AA, $AA, $FA, $AA, $AB
        .byte   $AE, $EE, $EE, $AA, $AB, $AA, $AE, $AA, $AE, $AA, $AA, $EA, $AA, $AB, $AA, $AE
        .byte   $AE, $AE, $AA, $AE, $AE, $AA, $AA, $AA, $AE, $BB, $EA, $AE, $AE, $AB, $AB, $AE
        .byte   $AA, $20, $A8, $02, $AA, $A2, $A8, $AA, $AA, $A2, $AA, $28, $AA, $2A, $A8, $08
        .byte   $A2, $A2, $AA, $2A, $8A, $0A, $22, $AA, $0A, $AA, $2A, $88, $2A, $2A, $AA, $AA
        .byte   $A2, $0A, $A0, $A8, $8A, $0A, $A8, $02, $A2, $0A, $A0, $AA, $20, $22, $8A, $82
        .byte   $82, $82, $22, $AA, $2A, $28, $88, $AA, $20, $8A, $A2, $0A, $8A, $AA, $A2, $AA
        .byte   $88, $2A, $AA, $88, $AA, $22, $AA, $A8, $2A, $8A, $AA, $A2, $88, $AA, $22, $AA
        .byte   $2A, $2A, $AA, $88, $88, $A8, $AA, $AA, $2A, $8A, $AA, $8A, $A8, $88, $AA, $AA
        .byte   $A8, $AA, $8A, $22, $2A, $AA, $8A, $AA, $AA, $8A, $8A, $2A, $A2, $A0, $AA, $AA
        .byte   $2A, $AA, $AA, $AA, $A8, $AA, $22, $A8, $8A, $2A, $02, $8A, $AA, $AA, $28, $AA
        .byte   $A8, $EA, $AB, $EA, $AB, $EE, $EA, $AE, $BA, $EA, $BB, $BA, $AA, $AE, $AA, $AA
        .byte   $AA, $AE, $EA, $AE, $EB, $EA, $EA, $EA, $AA, $AA, $AA, $FE, $AA, $AE, $AE, $AA
        .byte   $EE, $AE, $AE, $EE, $AA, $AB, $BA, $AE, $BB, $AA, $EA, $AE, $EA, $AA, $AA, $AE
        .byte   $AE, $EA, $AA, $AE, $AE, $AA, $EA, $EA, $AA, $BA, $AA, $AA, $AA, $AF, $BE, $AA
        .byte   $AF, $AA, $AE, $BA, $AA, $AA, $AA, $AA, $AE, $AA, $AA, $AA, $AA, $AA, $EA, $EE
        .byte   $AA, $AA, $AA, $AA, $EB, $EA, $EE, $FE, $AA, $EA, $AA, $BA, $AB, $AA, $AE, $EA
        .byte   $AA, $AA, $AA, $AE, $AA, $AA, $AE, $AA, $AA, $AA, $EA, $AB, $AA, $AA, $AA, $AA
        .byte   $AE, $AE, $AA, $AA, $AA, $AA, $AA, $AE, $AA, $AB, $AA, $AE, $AB, $AA, $EA, $AA
        .byte   $AA, $A8, $AA, $A0, $0A, $AA, $A2, $8A, $02, $A2, $AA, $AA, $28, $A8, $22, $82
        .byte   $28, $8A, $AA, $AA, $AA, $8A, $AA, $02, $A2, $AA, $8A, $AA, $8A, $82, $82, $A2
        .byte   $8A, $AA, $A2, $AA, $22, $A8, $A2, $AA, $A2, $2A, $A8, $80, $28, $2A, $2A, $A8
        .byte   $0A, $A2, $AA, $82, $0A, $20, $AA, $2A, $20, $A0, $8A, $28, $A8, $A0, $AA, $AA
        .byte   $AA, $8A, $AA, $2A, $8A, $AA, $2A, $AA, $A0, $AA, $2A, $88, $28, $8A, $20, $88
        .byte   $AA, $A8, $2A, $AA, $28, $A8, $A8, $28, $AA, $AA, $2A, $8A, $20, $8A, $A8, $A8
        .byte   $2A, $0A, $AA, $AA, $2A, $A2, $22, $20, $A8, $8A, $2A, $8A, $AA, $A8, $2A, $AA
        .byte   $22, $AA, $A8, $80, $AA, $A0, $88, $A2, $AA, $8A, $AA, $2A, $22, $AA, $08, $AA
        .byte   $82, $AA, $AA, $AA, $AA, $EA, $AA, $AA, $BA, $EE, $AE, $AA, $EE, $AA, $AA, $AA
        .byte   $AA, $AE, $AE, $AA, $AA, $AA, $AE, $AA, $AA, $AA, $EA, $AE, $AA, $FE, $AA, $AA
        .byte   $AA, $AE, $AB, $EA, $EA, $EA, $FA, $AE, $AA, $AB, $AA, $AA, $EA, $EE, $AA, $EE
        .byte   $EA, $EA, $AA, $EA, $EB, $AE, $BA, $EB, $AA, $EA, $FA, $BA, $AE, $BA, $FA, $AA
        .byte   $EE, $AA, $EA, $BE, $BE, $AB, $EE, $AA, $AA, $EF, $AE, $AE, $AA, $EA, $EA, $EE
        .byte   $EB, $BA, $AA, $AA, $AA, $AA, $EA, $EA, $EA, $AA, $EA, $AA, $AE, $EB, $EA, $EA
        .byte   $EB, $EE, $AE, $AA, $EA, $AE, $AA, $AE, $AA, $EA, $AE, $BA, $AA, $AA, $FA, $BA
        .byte   $AE, $AB, $AA, $AE, $EA, $EB, $EB, $AA, $EA, $AB, $EA, $AA, $AA, $AA, $EA, $AA
        .byte   $FB, $22, $AA, $28, $AA, $AA, $A8, $2A, $A0, $AA, $A2, $22, $A8, $AA, $A8, $8A
        .byte   $2A, $22, $AA, $A8, $A8, $2A, $AA, $8A, $88, $A2, $2A, $A8, $AA, $8A, $AA, $80
        .byte   $8A, $AA, $88, $AA, $2A, $AA, $08, $82, $A8, $A8, $8A, $2A, $AA, $A2, $AA, $AA
        .byte   $2A, $A2, $AA, $28, $80, $A2, $28, $AA, $8A, $00, $28, $88, $AA, $AA, $82, $A2
        .byte   $AA, $AA, $A2, $2A, $8A, $AA, $AA, $AA, $AA, $AA, $A2, $AA, $AA, $2A, $AA, $AA
        .byte   $AA, $A8, $AA, $08, $A8, $AA, $AA, $AA, $8A, $A2, $2A, $2A, $88, $A2, $A2, $2A
        .byte   $A2, $AA, $88, $8A, $A2, $AA, $82, $88, $A2, $AA, $2A, $AA, $82, $2A, $8A, $A2
        .byte   $0A, $AA, $8A, $88, $AA, $AA, $2A, $AA, $AA, $AA, $8A, $8A, $8A, $A8, $AA, $AA
        .byte   $80, $AA, $EA, $EA, $EA, $EF, $AA, $AE, $EE, $AE, $AA, $EA, $EA, $AE, $AB, $EA
        .byte   $AA, $AA, $BA, $AA, $BA, $AA, $AA, $BE, $AA, $BA, $AA, $AA, $AA, $AA, $BB, $AE
        .byte   $AA, $FE, $EA, $AB, $AA, $BE, $AE, $FE, $AA, $AA, $AA, $AA, $AA, $AE, $AA, $AA
        .byte   $AA, $AA, $BE, $BA, $AA, $AE, $AA, $AA, $AE, $BA, $AA, $AE, $EA, $BA, $FA, $BA
        .byte   $BE, $BA, $AA, $BE, $EA, $BB, $AA, $EA, $AA, $FB, $EA, $EA, $AE, $AA, $AA, $EA
        .byte   $AA, $AA, $AE, $AA, $AE, $AE, $FA, $AA, $EE, $BA, $AA, $AE, $AA, $EA, $AA, $AA
        .byte   $EA, $AE, $AA, $AA, $EE, $AB, $AA, $BA, $EA, $AE, $AA, $AA, $AA, $AA, $AA, $AA
        .byte   $AE, $AA, $AA, $AA, $AA, $EA, $AA, $AA, $AA, $AE, $BA, $AA, $BF, $AA, $EA, $AE
        .byte   $AA
