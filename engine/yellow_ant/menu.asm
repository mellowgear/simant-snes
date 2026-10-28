; engine/yellow_ant/menu.asm -- recruits and B-menu commands

; A nestmate bumps the hungry yellow ant: feeds it (YA_AddEnergy) and posts $26 "fed by its nestmate".
; (Name is historical: wYellowHungry, not a recruit flag, gates the call.)
JoinRecruits:
        phx
        phy
        stx     a:ABS16(wDirToX)
        sty     a:ABS16(wDirToY)
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        adc     $03,s
        sta     $03,s
        sta     a:ABS16(wDirFromX)
        lda     f:::Bank02::HeadingDY,x
        adc     $01,s
        sta     $01,s
        sta     a:ABS16(wDirFromY)
        jsl     ::Bank02::DirToTarget
        dec     a
        sta     a:ABS16(wYAMoveToHeading)
        lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYAMoveToLayer)
        lda     $03,s
@cont:  sta     a:ABS16(wYAMoveToX)
        lda     $01,s
        sta     a:ABS16(wYAMoveToY)
        lda     z:SIMDP(wYellowKind)
        sta     a:ABS16(wYAMoveToKind)
        jsl     YA_MoveTo
        lda     #$0001
        jsl     YA_AddEnergy
        lda     #MSG_FED_BY_NESTMATE
        jsl     ::Bank02::PostMessage
        ply
        ply
        rtl
; Dispatches the B-menu command wYellowMenuCommand via YA_MenuCommandTab (refused unless
; wYellowPossessMode <= 1).
YA_DoMenuCommand:
        lda     z:SIMDP(wYellowMenuCommand)
        asl     a
        tax
        lda     z:SIMDP(wYellowPossessMode)
        cmp     #$0001
        beq     @dispatch
        bcc     @dispatch
        rtl
@dispatch:  jmp     (YA_MenuCommandTab,x)
; Commands: 1/2/3 recruit 5/10/all, 4/5 release half/all, 8 dig new nest, 9 lay eggs, 13 unused sweep.
YA_MenuCommandTab:
        .addr   YA_Cmd0_None
        .addr   YA_Cmd1_Recruit5
        .addr   YA_Cmd2_Recruit10
        .addr   YA_Cmd3_RecruitAll
        .addr   YA_Cmd4_ReleaseHalf
        .addr   YA_Cmd5_ReleaseAll
        .addr   YA_Cmd6_None
        .addr   YA_Cmd7_None
        .addr   YA_Cmd_DigNewNest
        .addr   YA_Cmd_LayEggs
        .addr   YA_Cmd10_None
        .addr   YA_Cmd11_None
        .addr   YA_Cmd12_None
        .addr   YA_Cmd13_SquashRect_Unused
YA_Cmd0_None:
        rtl
YA_Cmd1_Recruit5:
        lda     #$0005
        jsl     ::Bank02::Black_Recruit
        rtl
YA_Cmd2_Recruit10:
        lda     #$000A
        jsl     ::Bank02::Black_Recruit
        rtl
YA_Cmd3_RecruitAll:
        lda     #NUM_SURFACE_SLOTS
        jsl     ::Bank02::Black_Recruit
        rtl
YA_Cmd4_ReleaseHalf:
        lda     #$0000
        jsl     ::Bank02::Black_ReleaseRecruits
        rtl
YA_Cmd5_ReleaseAll:
        lda     #$0001
        jsl     ::Bank02::Black_ReleaseRecruits
        rtl
YA_Cmd6_None:
        rtl
YA_Cmd7_None:
        rtl
; Winged female on the surface: checks the site; failure -> $3C "You can't dig there", else enters
; the new nest.
YA_Cmd_DigNewNest:
        lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_SURFACE
        bne     @cant_dig
        lda     z:SIMDP(wYellowLayer)
        ldx     z:SIMDP(wYellowX)
        ldy     z:SIMDP(wYellowY)
        jsl     YA_ActAtCell
        cmp     #$FFFF
        bne     @done
@cant_dig:  lda     #MSG_CANT_DIG
        jsl     ::Bank02::PostMessage
@done:  rtl
; In the black nest at y >= 3: sets up the cell 2 ahead and calls YA_EnterNewNest in lay mode.
YA_Cmd_LayEggs:
        lda     z:SIMDP(wYellowLayer)
        cmp     #LAYER_BLACK_NEST
        bne     @rts
        lda     z:SIMDP(wYellowY)
        cmp     #$0003
        bcs     @go
@rts:  rtl
@go:  lda     z:SIMDP(wYellowLayer)
        sta     a:ABS16(wYAEnterNestArgLayer)
        lda     z:SIMDP(wYellowHeading)
        eor     #$0004
        asl     a
        tax
        lda     f:::Bank02::HeadingDX,x
        clc
        adc     f:::Bank02::HeadingDX,x
        clc
        adc     z:SIMDP(wYellowX)
        sta     a:ABS16(wYAEnterNestArgX)
        lda     f:::Bank02::HeadingDY,x
        clc
        adc     f:::Bank02::HeadingDY,x
        clc
        adc     z:SIMDP(wYellowY)
        sta     a:ABS16(wYAEnterNestArgY)
        lda     #$0010
        sta     a:ABS16(wYAEnterNestArgKind)
        lda     #$0001
        sta     a:ABS16(wYAEnterNestArgLayEggs)
        jsl     YA_EnterNewNest
        rtl
YA_Cmd10_None:
        rtl
YA_Cmd11_None:
        rtl
        .byte   $6B                     ; unreferenced rtl
YA_Cmd12_None:
        rtl
        .byte   $6B                     ; unreferenced rtl
; Menu command 13: Hazard_SquashRect on stale coordinates; unreachable (docs/bugs_and_glitches.md).
YA_Cmd13_SquashRect_Unused:
        jsl     Hazard_SquashRect
        rtl
