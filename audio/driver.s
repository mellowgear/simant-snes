; SimAnt (SNES) SPC700 sound driver, ARAM $0600-$12FE (ROM $0B:F004-$0B:FD02).
; Generated once by the workspace tool gen_driver.py, now maintained by hand; assembled by tools/spcasm.cpp in the build (make).
; Syntax: Sony mnemonics. #$xx immediate, $xx direct page (P=0), !addr absolute, [dp]+y / [dp+x] indirect,
; $aaaa.b absolute bit (mov1/and1/or1/eor1/not1), $xx.b dp bit (set1/clr1/bbs/bbc). Branch operands are labels.
; Direct page: see docs/spc_driver.md (ARAM map).

	.org $0600

Reset:
	; clear ports, SP=$1F (stack in page 1 $0100-$011F shared with nothing: page-1 tables start at $0120)
	clrp                        ; 0600: 20
	mov a,#$00                  ; 0601: e800
	mov $F4,a                   ; 0603: c4f4
	mov $F5,a                   ; 0605: c4f5
	mov $F6,a                   ; 0607: c4f6
	mov $F7,a                   ; 0609: c4f7
	mov x,#$1F                  ; 060B: cd1f
	mov sp,x                    ; 060D: bd
	; one-time DSP/RAM init
	call !InitDSP               ; 060E: 3f3a0f
MainLoop:
	; wait for timer 0 tick (TIMER0 = $80 -> 8000/128 = 62.5 Hz)
	mov a,$FD                   ; 0611: e4fd
	beq MainLoop                ; 0613: f0fc
	call !ClearKeyBits          ; 0615: 3f7006
	call !ProcessPlayers        ; 0618: 3f9006
	call !WriteDSPFrame         ; 061B: 3f2006
	bra MainLoop                ; 061E: 2ff1
WriteDSPFrame:
	; KOFF = $17 & ~$16, KON = $16, PMON = $19, NON = $15, EON = $18; master-volume fade step
	mov a,$16                   ; 0620: e416
	eor a,#$FF                  ; 0622: 48ff
	and a,$17                   ; 0624: 2417
	mov $F2,#$5C                ; 0626: 8f5cf2
	mov $F3,a                   ; 0629: c4f3
	mov $F2,#$4C                ; 062B: 8f4cf2
	mov $F3,$16                 ; 062E: fa16f3
	mov $F2,#$2D                ; 0631: 8f2df2
	mov $F3,$19                 ; 0634: fa19f3
	mov $F2,#$3D                ; 0637: 8f3df2
	mov $F3,$15                 ; 063A: fa15f3
	mov $F2,#$4D                ; 063D: 8f4df2
	mov $F3,$18                 ; 0640: fa18f3
	; $1A/$1B = fade frames left, $1C/$1D = fade step, $1E/$1F = current master volume (8.8)
	movw ya,$1A                 ; 0643: ba1a
	beq L066F                   ; 0645: f028
	movw ya,$1E                 ; 0647: ba1e
	subw ya,$1C                 ; 0649: 9a1c
	movw $1E,ya                 ; 064B: da1e
	mov $F2,#$0C                ; 064D: 8f0cf2
	mov $F3,y                   ; 0650: cbf3
	mov $F2,#$1C                ; 0652: 8f1cf2
	mov $F3,y                   ; 0655: cbf3
	decw $1A                    ; 0657: 1a1a
	bne L066F                   ; 0659: d014
	; fade finished: stop all four players and clear ports
	mov $00,#$03                ; 065B: 8f0300
L065E:
	call !StopPlayer            ; 065E: 3fa108
	dec $00                     ; 0661: 8b00
	bpl L065E                   ; 0663: 10f9
	mov a,#$00                  ; 0665: e800
	mov $F4,a                   ; 0667: c4f4
	mov $F5,a                   ; 0669: c4f5
	mov $F6,a                   ; 066B: c4f6
	mov $F7,a                   ; 066D: c4f7
L066F:
	ret                         ; 066F: 6f
ClearKeyBits:
	mov a,#$00                  ; 0670: e800
	mov $16,a                   ; 0672: c416
	mov $17,a                   ; 0674: c417
	mov $F2,#$5C                ; 0676: 8f5cf2
	mov $F3,#$00                ; 0679: 8f00f3
	ret                         ; 067C: 6f
PollPort:
	; C=1 if port $00 (player) changed since last frame; latch in $30+x and acknowledge with value^$80
	mov x,$00                   ; 067D: f800
	mov a,$F4+x                 ; 067F: f4f4
	cbne $30+x,PollPort_new     ; 0681: de3002
	clrc                        ; 0684: 60
	ret                         ; 0685: 6f
PollPort_new:
	mov $30+x,a                 ; 0686: d430
	eor a,#$80                  ; 0688: 4880
	mov $F4+x,a                 ; 068A: d4f4
	eor a,#$80                  ; 068C: 4880
	setc                        ; 068E: 80
	ret                         ; 068F: 6f
ProcessPlayers:
	; players 3..0 (3 = highest priority). $04 accumulates the voice mask already owned by higher players
	mov a,#$00                  ; 0690: e800
	mov $04,a                   ; 0692: c404
	mov $00,#$03                ; 0694: 8f0300
L0697:
	call !PollPort              ; 0697: 3f7d06
	bcc ProcessPlayers_tick     ; 069A: 9005
	call !DoCommand             ; 069C: 3fcc06
	bcc ProcessPlayers_next     ; 069F: 9026
ProcessPlayers_tick:
	mov x,$00                   ; 06A1: f800
	mov a,$20+x                 ; 06A3: f420
	bne L06C4                   ; 06A5: d01d
	mov a,$00                   ; 06A7: e400
	asl a                       ; 06A9: 1c
	asl a                       ; 06AA: 1c
	asl a                       ; 06AB: 1c
	; $03 = track index (player*8 + 7), $01 = DSP voice 7, $02 = voice bit
	or a,#$07                   ; 06AC: 0807
	mov $03,a                   ; 06AE: c403
	mov $01,#$07                ; 06B0: 8f0701
	mov $02,#$80                ; 06B3: 8f8002
L06B6:
	call !TrackTick             ; 06B6: 3fe208
	call !TrackFrame            ; 06B9: 3f410d
	dec $03                     ; 06BC: 8b03
	dec $01                     ; 06BE: 8b01
	lsr $02                     ; 06C0: 4b02
	bne L06B6                   ; 06C2: d0f2
L06C4:
	call !ReportPlayerDone      ; 06C4: 3fbd08
ProcessPlayers_next:
	dec $00                     ; 06C7: 8b00
	bpl L0697                   ; 06C9: 10cc
	ret                         ; 06CB: 6f
DoCommand:
	; command: 0/1 = stop, even 2..$7E = play song (bit 0 ignored: toggled by the CPU to retrigger), $80+ = special
	and a,#$FE                  ; 06CC: 28fe
	bne DoCommand_nonzero       ; 06CE: d005
	call !StopPlayer            ; 06D0: 3fa108
	clrc                        ; 06D3: 60
	ret                         ; 06D4: 6f
DoCommand_nonzero:
	bpl Cmd_PlaySong            ; 06D5: 1003
	jmp !Cmd_Special            ; 06D7: 5f2907
Cmd_PlaySong:
	mov y,a                     ; 06DA: fd
	; song start address from table at $1300 (index = cmd-2)
	mov a,!$12FE+y              ; 06DB: f6fe12
	mov $05,a                   ; 06DE: c405
	mov a,!$12FF+y              ; 06E0: f6ff12
	mov $06,a                   ; 06E3: c406
	mov y,#$00                  ; 06E5: 8d00
	mov x,$00                   ; 06E7: f800
	; tempo=$3F, song transpose=0, unpause, player volume=$FF
	mov a,#$3F                  ; 06E9: e83f
	mov $24+x,a                 ; 06EB: d424
	mov a,#$00                  ; 06ED: e800
	mov $2C+x,a                 ; 06EF: d42c
	mov $20+x,a                 ; 06F1: d420
	dec a                       ; 06F3: 9c
	mov $28+x,a                 ; 06F4: d428
	mov a,x                     ; 06F6: 7d
	asl a                       ; 06F7: 1c
	asl a                       ; 06F8: 1c
	asl a                       ; 06F9: 1c
	mov $03,a                   ; 06FA: c403
	mov $01,#$00                ; 06FC: 8f0001
	mov $02,#$01                ; 06FF: 8f0102
L0702:
	call !InitTrack             ; 0702: 3fe507
	inc $03                     ; 0705: ab03
	inc $01                     ; 0707: ab01
	asl $02                     ; 0709: 0b02
	bne L0702                   ; 070B: d0f5
	; master volume L/R = $7F; cancel fade
	mov a,#$7F                  ; 070D: e87f
	mov $F2,#$0C                ; 070F: 8f0cf2
	mov $F3,a                   ; 0712: c4f3
	mov $F2,#$1C                ; 0714: 8f1cf2
	mov $F3,a                   ; 0717: c4f3
	mov a,#$00                  ; 0719: e800
	mov $1A,a                   ; 071B: c41a
	mov $1B,a                   ; 071D: c41b
	mov $1C,a                   ; 071F: c41c
	mov $1D,a                   ; 0721: c41d
	mov $1E,a                   ; 0723: c41e
	mov $1F,a                   ; 0725: c41f
	setc                        ; 0727: 80
	ret                         ; 0728: 6f
Cmd_Special:
	; $80-$BF master volume, $C0-$CF fade-out, $D0-$FF system (bits 1-2): 0 reset, 1 upload, 2 pause toggle, 3 reset
	cmp a,#$C0                  ; 0729: 68c0
	bcs L0732                   ; 072B: b005
	and a,#$3F                  ; 072D: 283f
	jmp !Cmd_MasterVolume       ; 072F: 5f4b07
L0732:
	cmp a,#$D0                  ; 0732: 68d0
	bcs L073B                   ; 0734: b005
	and a,#$0F                  ; 0736: 280f
	jmp !Cmd_FadeOut            ; 0738: 5f5807
L073B:
	eor a,#$FE                  ; 073B: 48fe
	and a,#$06                  ; 073D: 2806
	mov x,a                     ; 073F: 5d
	jmp [!SystemCmdTable+x]     ; 0740: 1f4307
SystemCmdTable:
	.word Cmd_ResetToIPL, Cmd_Upload, Cmd_TogglePause, Cmd_ResetToIPL
Cmd_MasterVolume:
	asl a                       ; 074B: 1c
	mov $F2,#$0C                ; 074C: 8f0cf2
	mov $F3,a                   ; 074F: c4f3
	mov $F2,#$1C                ; 0751: 8f1cf2
	mov $F3,a                   ; 0754: c4f3
	setc                        ; 0756: 80
	ret                         ; 0757: 6f
Cmd_FadeOut:
	; fade out: time = ((cmd&15)>>1)+1 * 64 frames
	lsr a                       ; 0758: 5c
	inc a                       ; 0759: bc
	mov x,a                     ; 075A: 5d
	mov $1B,a                   ; 075B: c41b
	mov a,#$00                  ; 075D: e800
	mov $1A,a                   ; 075F: c41a
	lsr $1B                     ; 0761: 4b1b
	ror $1A                     ; 0763: 6b1a
	lsr $1B                     ; 0765: 4b1b
	ror $1A                     ; 0767: 6b1a
	mov $1E,#$FF                ; 0769: 8fff1e
	mov $1F,#$7F                ; 076C: 8f7f1f
	mov a,$1F                   ; 076F: e41f
	mov y,#$00                  ; 0771: 8d00
	div ya,x                    ; 0773: 9e
	mov $1D,a                   ; 0774: c41d
	mov a,$1E                   ; 0776: e41e
	div ya,x                    ; 0778: 9e
	mov $1C,a                   ; 0779: c41c
	lsr $1D                     ; 077B: 4b1d
	ror $1C                     ; 077D: 6b1c
	lsr $1D                     ; 077F: 4b1d
	ror $1C                     ; 0781: 6b1c
	lsr $1D                     ; 0783: 4b1d
	ror $1C                     ; 0785: 6b1c
	lsr $1D                     ; 0787: 4b1d
	ror $1C                     ; 0789: 6b1c
	lsr $1D                     ; 078B: 4b1d
	ror $1C                     ; 078D: 6b1c
	lsr $1D                     ; 078F: 4b1d
	ror $1C                     ; 0791: 6b1c
	setc                        ; 0793: 80
	ret                         ; 0794: 6f
Cmd_ResetToIPL:
	; re-enable IPL ROM and jump through $FFFE (back to the boot loader)
	mov $F1,#$31                ; 0795: 8f31f1
	mov $F2,#$6C                ; 0798: 8f6cf2
	mov $F3,#$FF                ; 079B: 8ffff3
	mov x,#$00                  ; 079E: cd00
	jmp [!$FFFE+x]              ; 07A0: 1ffeff
Cmd_Upload:
	; block upload (same protocol as the IPL: $AA/$BB, $CC kick, counter in port 0, data in port 1, dest in ports 2-3, port 1 = 0 ends)
	mov $F4,#$AA                ; 07A3: 8faaf4
	mov $F5,#$BB                ; 07A6: 8fbbf5
L07A9:
	cmp $F4,#$CC                ; 07A9: 78ccf4
	bne L07A9                   ; 07AC: d0fb
	bra L07CB                   ; 07AE: 2f1b
L07B0:
	mov y,$F4                   ; 07B0: ebf4
	bne L07B0                   ; 07B2: d0fc
L07B4:
	cmp y,$F4                   ; 07B4: 7ef4
	bne L07C5                   ; 07B6: d00d
	mov a,$F5                   ; 07B8: e4f5
	mov $F4,y                   ; 07BA: cbf4
	mov [$0C]+y,a               ; 07BC: d70c
	inc y                       ; 07BE: fc
	bne L07B4                   ; 07BF: d0f3
	inc $0D                     ; 07C1: ab0d
	bra L07B4                   ; 07C3: 2fef
L07C5:
	bpl L07B4                   ; 07C5: 10ed
	cmp y,$F4                   ; 07C7: 7ef4
	bpl L07B4                   ; 07C9: 10e9
L07CB:
	movw ya,$F6                 ; 07CB: baf6
	movw $0C,ya                 ; 07CD: da0c
	movw ya,$F4                 ; 07CF: baf4
	mov $F4,a                   ; 07D1: c4f4
	cmp y,#$00                  ; 07D3: ad00
	bne L07B0                   ; 07D5: d0d9
	mov $F1,#$31                ; 07D7: 8f31f1
	ret                         ; 07DA: 6f
Cmd_TogglePause:
	mov x,$00                   ; 07DB: f800
	mov a,$20+x                 ; 07DD: f420
	eor a,#$01                  ; 07DF: 4801
	mov $20+x,a                 ; 07E1: d420
	setc                        ; 07E3: 80
	ret                         ; 07E4: 6f
InitTrack:
	; reset all per-track state for track X=$03
	mov x,$03                   ; 07E5: f803
	mov a,#$00                  ; 07E7: e800
	mov !$0480+x,a              ; 07E9: d58004
	mov $70+x,a                 ; 07EC: d470
	mov $90+x,a                 ; 07EE: d490
	mov $B0+x,a                 ; 07F0: d4b0
	mov $D0+x,a                 ; 07F2: d4d0
	mov !$0180+x,a              ; 07F4: d58001
	mov !$03C0+x,a              ; 07F7: d5c003
	mov !$03E0+x,a              ; 07FA: d5e003
	mov !$01A0+x,a              ; 07FD: d5a001
	mov !$02C0+x,a              ; 0800: d5c002
	mov !$02E0+x,a              ; 0803: d5e002
	mov !$0320+x,a              ; 0806: d52003
	mov !$0340+x,a              ; 0809: d54003
	mov !$0360+x,a              ; 080C: d56003
	mov !$0380+x,a              ; 080F: d58003
	mov !$03A0+x,a              ; 0812: d5a003
	mov !$0300+x,a              ; 0815: d50003
	inc a                       ; 0818: bc
	mov $50+x,a                 ; 0819: d450
	mov a,#$FF                  ; 081B: e8ff
	mov !$0160+x,a              ; 081D: d56001
	mov !$0200+x,a              ; 0820: d50002
	mov !$0220+x,a              ; 0823: d52002
	mov a,#$7F                  ; 0826: e87f
	mov !$0240+x,a              ; 0828: d54002
	mov !$0260+x,a              ; 082B: d56002
	mov !$0280+x,a              ; 082E: d58002
	mov !$02A0+x,a              ; 0831: d5a002
	and a,$04                   ; 0834: 2404
	and a,$02                   ; 0836: 2402
	bne L0880                   ; 0838: d046
	mov a,!$0140+x              ; 083A: f54001
	beq L0880                   ; 083D: f041
	mov a,$01                   ; 083F: e401
	xcn a                       ; 0841: 9f
	or a,#$00                   ; 0842: 0800
	mov $F2,a                   ; 0844: c4f2
	mov a,#$00                  ; 0846: e800
	mov $F3,a                   ; 0848: c4f3
	inc $F2                     ; 084A: abf2
	mov $F3,a                   ; 084C: c4f3
	inc $F2                     ; 084E: abf2
	mov a,#$00                  ; 0850: e800
	mov $F3,a                   ; 0852: c4f3
	inc $F2                     ; 0854: abf2
	mov $F3,a                   ; 0856: c4f3
	inc $F2                     ; 0858: abf2
	mov $F3,a                   ; 085A: c4f3
	mov a,#$FF                  ; 085C: e8ff
	inc $F2                     ; 085E: abf2
	mov $F3,a                   ; 0860: c4f3
	inc $F2                     ; 0862: abf2
	mov $F3,a                   ; 0864: c4f3
	inc $F2                     ; 0866: abf2
	mov $F3,a                   ; 0868: c4f3
	mov a,!$0140+x              ; 086A: f54001
	beq L0880                   ; 086D: f011
	or $17,$02                  ; 086F: 090217
	mov a,$02                   ; 0872: e402
	tclr1 !$0015                ; 0874: 4e1500
	tclr1 !$0016                ; 0877: 4e1600
	tclr1 !$0018                ; 087A: 4e1800
	tclr1 !$0019                ; 087D: 4e1900
L0880:
	; track pointer = song + header word (0 = track unused)
	mov a,[$05]+y               ; 0880: f705
	inc y                       ; 0882: fc
	mov $0C,a                   ; 0883: c40c
	mov a,[$05]+y               ; 0885: f705
	inc y                       ; 0887: fc
	mov $0D,a                   ; 0888: c40d
	push y                      ; 088A: 6d
	movw ya,$0C                 ; 088B: ba0c
	beq L089A                   ; 088D: f00b
	addw ya,$05                 ; 088F: 7a05
	mov !$0120+x,a              ; 0891: d52001
	mov a,y                     ; 0894: dd
	mov !$0140+x,a              ; 0895: d54001
	bra L089F                   ; 0898: 2f05
L089A:
	mov a,#$00                  ; 089A: e800
	mov !$0140+x,a              ; 089C: d54001
L089F:
	pop y                       ; 089F: ee
	ret                         ; 08A0: 6f
StopPlayer:
	mov a,$00                   ; 08A1: e400
	asl a                       ; 08A3: 1c
	asl a                       ; 08A4: 1c
	asl a                       ; 08A5: 1c
	mov x,a                     ; 08A6: 5d
	mov y,#$08                  ; 08A7: 8d08
	mov a,#$00                  ; 08A9: e800
L08AB:
	mov !$0140+x,a              ; 08AB: d54001
	mov !$0120+x,a              ; 08AE: d52001
	inc x                       ; 08B1: 3d
	dbnz y,L08AB                ; 08B2: fef7
	mov a,$04                   ; 08B4: e404
	eor a,#$FF                  ; 08B6: 48ff
	or a,$17                    ; 08B8: 0417
	mov $17,a                   ; 08BA: c417
	ret                         ; 08BC: 6f
ReportPlayerDone:
	mov a,$00                   ; 08BD: e400
	asl a                       ; 08BF: 1c
	asl a                       ; 08C0: 1c
	asl a                       ; 08C1: 1c
	mov x,a                     ; 08C2: 5d
	mov a,!$0140+x              ; 08C3: f54001
	or a,!$0141+x               ; 08C6: 154101
	or a,!$0142+x               ; 08C9: 154201
	or a,!$0143+x               ; 08CC: 154301
	or a,!$0144+x               ; 08CF: 154401
	or a,!$0145+x               ; 08D2: 154501
	or a,!$0146+x               ; 08D5: 154601
	or a,!$0147+x               ; 08D8: 154701
	bne L08E1                   ; 08DB: d004
	mov x,$00                   ; 08DD: f800
	mov $F4+x,a                 ; 08DF: d4f4
L08E1:
	ret                         ; 08E1: 6f
TrackTick:
	; per-frame: tempo accumulator; on carry advance one tick
	mov x,$03                   ; 08E2: f803
	mov a,!$0140+x              ; 08E4: f54001
	bne L08EA                   ; 08E7: d001
	ret                         ; 08E9: 6f
L08EA:
	mov y,$00                   ; 08EA: eb00
	mov a,!$0024+y              ; 08EC: f62400
	setc                        ; 08EF: 80
	adc a,!$0160+x              ; 08F0: 956001
	mov !$0160+x,a              ; 08F3: d56001
	bcc L0919                   ; 08F6: 9021
	call !VolSlideStep          ; 08F8: 3f3609
	call !PitchSlideStep        ; 08FB: 3f1a09
	dec $50+x                   ; 08FE: 9b50
	bne L0919                   ; 0900: d017
	; note ended: key off (unless voice owned by higher player), clear pitch slide, restart vol env
	mov a,$04                   ; 0902: e404
	and a,$02                   ; 0904: 2402
	bne L090B                   ; 0906: d003
	or $17,$02                  ; 0908: 090217
L090B:
	mov a,#$00                  ; 090B: e800
	mov !$0380+x,a              ; 090D: d58003
	mov !$03A0+x,a              ; 0910: d5a003
	dec a                       ; 0913: 9c
	mov $70+x,a                 ; 0914: d470
	call !ReadEvents            ; 0916: 3f9b09
L0919:
	ret                         ; 0919: 6f
PitchSlideStep:
	mov a,!$0380+x              ; 091A: f58003
	or a,!$03A0+x               ; 091D: 15a003
	beq L0935                   ; 0920: f013
	mov a,!$0200+x              ; 0922: f50002
	clrc                        ; 0925: 60
	adc a,!$0380+x              ; 0926: 958003
	mov !$0200+x,a              ; 0929: d50002
	mov a,!$0220+x              ; 092C: f52002
	adc a,!$03A0+x              ; 092F: 95a003
	mov !$0220+x,a              ; 0932: d52002
L0935:
	ret                         ; 0935: 6f
VolSlideStep:
	mov a,!$0360+x              ; 0936: f56003
	beq L0965                   ; 0939: f02a
	dec a                       ; 093B: 9c
	mov !$0360+x,a              ; 093C: d56003
	clrc                        ; 093F: 60
	mov a,!$0240+x              ; 0940: f54002
	adc a,!$02C0+x              ; 0943: 95c002
	mov !$0240+x,a              ; 0946: d54002
	mov a,!$0260+x              ; 0949: f56002
	adc a,!$02E0+x              ; 094C: 95e002
	mov !$0260+x,a              ; 094F: d56002
	clrc                        ; 0952: 60
	mov a,!$0280+x              ; 0953: f58002
	adc a,!$0320+x              ; 0956: 952003
	mov !$0280+x,a              ; 0959: d58002
	mov a,!$02A0+x              ; 095C: f5a002
	adc a,!$0340+x              ; 095F: 954003
	mov !$02A0+x,a              ; 0962: d5a002
L0965:
	ret                         ; 0965: 6f
SetInstrument:
	; A = instrument (sample slot). SRCN := A; ADSR1/ADSR2/GAIN := 3 bytes at $3D84+3*A
	mov $0C,#$84                ; 0966: 8f840c
	mov $0D,#$3D                ; 0969: 8f3d0d
	push y                      ; 096C: 6d
	push x                      ; 096D: 4d
	mov x,$01                   ; 096E: f801
	mov $48+x,a                 ; 0970: d448
	mov y,#$03                  ; 0972: 8d03
	mul ya                      ; 0974: cf
	addw ya,$0C                 ; 0975: 7a0c
	movw $0C,ya                 ; 0977: da0c
	mov a,x                     ; 0979: 7d
	xcn a                       ; 097A: 9f
	or a,#$04                   ; 097B: 0804
	mov $F2,a                   ; 097D: c4f2
	mov a,$48+x                 ; 097F: f448
	mov $F3,a                   ; 0981: c4f3
	inc $F2                     ; 0983: abf2
	mov y,#$00                  ; 0985: 8d00
L0987:
	mov a,[$0C]+y               ; 0987: f70c
	mov $F3,a                   ; 0989: c4f3
	inc $F2                     ; 098B: abf2
	inc y                       ; 098D: fc
	cmp y,#$03                  ; 098E: ad03
	bne L0987                   ; 0990: d0f5
	pop x                       ; 0992: ce
	pop y                       ; 0993: ee
L0994:
	ret                         ; 0994: 6f
TrackKill:
	mov a,#$00                  ; 0995: e800
	mov !$0140+x,a              ; 0997: d54001
	ret                         ; 099A: 6f
ReadEvents:
	; interpret events until a note/rest; pointer must be in $1300-$3CFF or the track is killed
	mov a,!$0140+x              ; 099B: f54001
	beq L0994                   ; 099E: f0f4
	cmp a,#$13                  ; 09A0: 6813
	bmi TrackKill               ; 09A2: 30f1
	cmp a,#$3D                  ; 09A4: 683d
	bcs TrackKill               ; 09A6: b0ed
	mov y,a                     ; 09A8: fd
	mov a,!$0120+x              ; 09A9: f52001
	movw $05,ya                 ; 09AC: da05
	mov y,#$00                  ; 09AE: 8d00
NextEvent:
	mov a,[$05]+y               ; 09B0: f705
	inc y                       ; 09B2: fc
	; < $80 = note
	cmp a,#$00                  ; 09B3: 6800
	bmi L09BD                   ; 09B5: 3006
	call !Ev_Note               ; 09B7: 3f460a
	jmp !SaveTrackPtr           ; 09BA: 5f340d
L09BD:
	; $80-$94 event dispatch
	mov $0D,x                   ; 09BD: d80d
	and a,#$7F                  ; 09BF: 287f
	cmp a,#$15                  ; 09C1: 6815
	bcc L09C8                   ; 09C3: 9003
	jmp !SaveTrackPtr           ; 09C5: 5f340d
L09C8:
	asl a                       ; 09C8: 1c
	mov x,a                     ; 09C9: 5d
	mov a,!$09D6+x              ; 09CA: f5d609
	push a                      ; 09CD: 2d
	mov a,!EventTable+x         ; 09CE: f5d509
	push a                      ; 09D1: 2d
	mov x,$03                   ; 09D2: f803
	ret                         ; 09D4: 6f
EventTable:
	.word Ev_Instrument, Ev_Volume, Ev_VolEnv, Ev_Noise
	.word Ev_Tempo, Ev_PitchEnv, Ev_Jump, Ev_LoopSet
	.word Ev_Loop, Ev_End, Ev_Rest, Ev_Transpose
	.word Ev_Call, Ev_Ret, Ev_VolSlide, Ev_PlayerVolume
	.word Ev_SongTranspose, Ev_NoiseNote, Ev_FineTune, Ev_Portamento
	.word Ev_Echo
NoteToPitch:
	; A = note -> $0E/$0F = DSP pitch (PitchTable[note+song_transpose+transpose] lerp fine_tune)
	push x                      ; 09FF: 4d
	push y                      ; 0A00: 6d
	mov x,$00                   ; 0A01: f800
	clrc                        ; 0A03: 60
	adc a,$2C+x                 ; 0A04: 942c
	mov x,$03                   ; 0A06: f803
	clrc                        ; 0A08: 60
	adc a,!$01A0+x              ; 0A09: 95a001
	cmp a,#$78                  ; 0A0C: 6878
	bmi L0A12                   ; 0A0E: 3002
	mov a,#$78                  ; 0A10: e878
L0A12:
	asl a                       ; 0A12: 1c
	mov x,a                     ; 0A13: 5d
	mov a,!$0E49+x              ; 0A14: f5490e
	mov y,a                     ; 0A17: fd
	mov a,!PitchTable+x         ; 0A18: f5480e
	movw $0E,ya                 ; 0A1B: da0e
	mov a,!$0E4B+x              ; 0A1D: f54b0e
	mov y,a                     ; 0A20: fd
	mov a,!$0E4A+x              ; 0A21: f54a0e
	subw ya,$0E                 ; 0A24: 9a0e
	movw $10,ya                 ; 0A26: da10
	mov x,$03                   ; 0A28: f803
	mov a,!$0300+x              ; 0A2A: f50003
	beq L0A43                   ; 0A2D: f014
	mov y,$11                   ; 0A2F: eb11
	mul ya                      ; 0A31: cf
	addw ya,$0E                 ; 0A32: 7a0e
	movw $0E,ya                 ; 0A34: da0e
	mov a,!$0300+x              ; 0A36: f50003
	mov y,$10                   ; 0A39: eb10
	mul ya                      ; 0A3B: cf
	mov a,y                     ; 0A3C: dd
	mov y,#$00                  ; 0A3D: 8d00
	addw ya,$0E                 ; 0A3F: 7a0e
	movw $0E,ya                 ; 0A41: da0e
L0A43:
	pop y                       ; 0A43: ee
	pop x                       ; 0A44: ce
	ret                         ; 0A45: 6f
Ev_Note:
	; note: pitch byte, length byte
	mov !$0200+x,a              ; 0A46: d50002
	mov a,[$05]+y               ; 0A49: f705
	inc y                       ; 0A4B: fc
	mov $50+x,a                 ; 0A4C: d450
	mov a,!$03C0+x              ; 0A4E: f5c003
	bne L0A65                   ; 0A51: d012
	mov a,!$0200+x              ; 0A53: f50002
	call !NoteToPitch           ; 0A56: 3fff09
	mov a,$0E                   ; 0A59: e40e
	mov !$0200+x,a              ; 0A5B: d50002
	mov a,$0F                   ; 0A5E: e40f
	mov !$0220+x,a              ; 0A60: d52002
	bra L0A6A                   ; 0A63: 2f05
L0A65:
	mov a,#$00                  ; 0A65: e800
	mov !$0220+x,a              ; 0A67: d52002
L0A6A:
	mov a,$04                   ; 0A6A: e404
	and a,$02                   ; 0A6C: 2402
	bne L0A73                   ; 0A6E: d003
	or $16,$02                  ; 0A70: 090216
L0A73:
	ret                         ; 0A73: 6f
Ev_Instrument:
	mov a,[$05]+y               ; 0A74: f705
	inc y                       ; 0A76: fc
	mov !$0180+x,a              ; 0A77: d58001
	mov a,$04                   ; 0A7A: e404
	and a,$02                   ; 0A7C: 2402
	bne L0A83                   ; 0A7E: d003
	call !SetInstrument         ; 0A80: 3f6609
L0A83:
	jmp !NextEvent              ; 0A83: 5fb009
Ev_Volume:
	mov a,[$05]+y               ; 0A86: f705
	inc y                       ; 0A88: fc
	mov !$02A0+x,a              ; 0A89: d5a002
	mov a,[$05]+y               ; 0A8C: f705
	inc y                       ; 0A8E: fc
	mov !$0260+x,a              ; 0A8F: d56002
	mov a,#$00                  ; 0A92: e800
	mov !$0280+x,a              ; 0A94: d58002
	mov !$0240+x,a              ; 0A97: d54002
	jmp !NextEvent              ; 0A9A: 5fb009
Ev_PlayerVolume:
	mov a,[$05]+y               ; 0A9D: f705
	inc y                       ; 0A9F: fc
	mov x,$00                   ; 0AA0: f800
	mov $28+x,a                 ; 0AA2: d428
	mov x,$03                   ; 0AA4: f803
	jmp !NextEvent              ; 0AA6: 5fb009
Ev_Noise:
	mov a,[$05]+y               ; 0AA9: f705
	inc y                       ; 0AAB: fc
	mov !$03C0+x,a              ; 0AAC: d5c003
	jmp !NextEvent              ; 0AAF: 5fb009
Ev_Echo:
	mov a,[$05]+y               ; 0AB2: f705
	inc y                       ; 0AB4: fc
	mov !$03E0+x,a              ; 0AB5: d5e003
	jmp !NextEvent              ; 0AB8: 5fb009
Ev_NoiseNote:
	mov a,[$05]+y               ; 0ABB: f705
	inc y                       ; 0ABD: fc
	mov !$0200+x,a              ; 0ABE: d50002
	mov a,[$05]+y               ; 0AC1: f705
	inc y                       ; 0AC3: fc
	mov $50+x,a                 ; 0AC4: d450
	mov a,$04                   ; 0AC6: e404
	and a,$02                   ; 0AC8: 2402
	bne L0ACF                   ; 0ACA: d003
	or $15,$02                  ; 0ACC: 090215
L0ACF:
	jmp !NextEvent              ; 0ACF: 5fb009
Ev_VolEnv:
	mov a,[$05]+y               ; 0AD2: f705
	inc y                       ; 0AD4: fc
	mov $90+x,a                 ; 0AD5: d490
	jmp !NextEvent              ; 0AD7: 5fb009
Ev_Tempo:
	mov a,[$05]+y               ; 0ADA: f705
	inc y                       ; 0ADC: fc
	mov x,$00                   ; 0ADD: f800
	mov $24+x,a                 ; 0ADF: d424
	mov x,$03                   ; 0AE1: f803
	jmp !NextEvent              ; 0AE3: 5fb009
Ev_PitchEnv:
	mov a,[$05]+y               ; 0AE6: f705
	inc y                       ; 0AE8: fc
	mov $D0+x,a                 ; 0AE9: d4d0
	jmp !NextEvent              ; 0AEB: 5fb009
Ev_Jump:
	mov a,y                     ; 0AEE: dd
	mov y,#$00                  ; 0AEF: 8d00
	addw ya,$05                 ; 0AF1: 7a05
	movw $05,ya                 ; 0AF3: da05
	mov y,#$00                  ; 0AF5: 8d00
	mov a,[$05]+y               ; 0AF7: f705
	inc y                       ; 0AF9: fc
	push a                      ; 0AFA: 2d
	mov a,[$05]+y               ; 0AFB: f705
	inc y                       ; 0AFD: fc
	mov y,a                     ; 0AFE: fd
	pop a                       ; 0AFF: ae
	addw ya,$05                 ; 0B00: 7a05
	movw $05,ya                 ; 0B02: da05
	mov y,#$00                  ; 0B04: 8d00
	jmp !NextEvent              ; 0B06: 5fb009
Ev_LoopSet:
	mov a,x                     ; 0B09: 7d
	asl a                       ; 0B0A: 1c
	asl a                       ; 0B0B: 1c
	adc a,[$05]+y               ; 0B0C: 9705
	inc y                       ; 0B0E: fc
	mov x,a                     ; 0B0F: 5d
	mov a,[$05]+y               ; 0B10: f705
	inc y                       ; 0B12: fc
	mov !$0400+x,a              ; 0B13: d50004
	mov x,$03                   ; 0B16: f803
	jmp !NextEvent              ; 0B18: 5fb009
Ev_Loop:
	mov a,x                     ; 0B1B: 7d
	asl a                       ; 0B1C: 1c
	asl a                       ; 0B1D: 1c
	adc a,[$05]+y               ; 0B1E: 9705
	inc y                       ; 0B20: fc
	mov x,a                     ; 0B21: 5d
	mov a,!$0400+x              ; 0B22: f50004
	dec a                       ; 0B25: 9c
	mov !$0400+x,a              ; 0B26: d50004
	beq L0B45                   ; 0B29: f01a
	mov a,y                     ; 0B2B: dd
	mov y,#$00                  ; 0B2C: 8d00
	addw ya,$05                 ; 0B2E: 7a05
	movw $05,ya                 ; 0B30: da05
	mov y,#$00                  ; 0B32: 8d00
	mov a,[$05]+y               ; 0B34: f705
	inc y                       ; 0B36: fc
	push a                      ; 0B37: 2d
	mov a,[$05]+y               ; 0B38: f705
	inc y                       ; 0B3A: fc
	mov y,a                     ; 0B3B: fd
	pop a                       ; 0B3C: ae
	addw ya,$05                 ; 0B3D: 7a05
	movw $05,ya                 ; 0B3F: da05
	mov y,#$00                  ; 0B41: 8d00
	bra L0B47                   ; 0B43: 2f02
L0B45:
	inc y                       ; 0B45: fc
	inc y                       ; 0B46: fc
L0B47:
	mov x,$03                   ; 0B47: f803
	jmp !NextEvent              ; 0B49: 5fb009
Ev_End:
	mov a,#$00                  ; 0B4C: e800
	mov !$0140+x,a              ; 0B4E: d54001
	ret                         ; 0B51: 6f
Ev_Rest:
	mov a,$04                   ; 0B52: e404
	and a,$02                   ; 0B54: 2402
	bne L0B5F                   ; 0B56: d007
	dec a                       ; 0B58: 9c
	mov !$0200+x,a              ; 0B59: d50002
	mov !$0220+x,a              ; 0B5C: d52002
L0B5F:
	mov a,[$05]+y               ; 0B5F: f705
	inc y                       ; 0B61: fc
	mov $50+x,a                 ; 0B62: d450
	jmp !SaveTrackPtr           ; 0B64: 5f340d
Ev_Transpose:
	mov a,[$05]+y               ; 0B67: f705
	inc y                       ; 0B69: fc
	mov !$01A0+x,a              ; 0B6A: d5a001
	jmp !NextEvent              ; 0B6D: 5fb009
Ev_SongTranspose:
	mov a,[$05]+y               ; 0B70: f705
	inc y                       ; 0B72: fc
	mov x,$00                   ; 0B73: f800
	mov $2C+x,a                 ; 0B75: d42c
	mov x,$03                   ; 0B77: f803
	jmp !NextEvent              ; 0B79: 5fb009
Ev_Call:
	mov a,y                     ; 0B7C: dd
	mov y,#$00                  ; 0B7D: 8d00
	addw ya,$05                 ; 0B7F: 7a05
	movw $05,ya                 ; 0B81: da05
	push a                      ; 0B83: 2d
	push y                      ; 0B84: 6d
	mov y,#$00                  ; 0B85: 8d00
	mov a,[$05]+y               ; 0B87: f705
	inc y                       ; 0B89: fc
	push a                      ; 0B8A: 2d
	mov a,[$05]+y               ; 0B8B: f705
	inc y                       ; 0B8D: fc
	push a                      ; 0B8E: 2d
	call !SaveTrackPtr          ; 0B8F: 3f340d
	mov a,x                     ; 0B92: 7d
	asl a                       ; 0B93: 1c
	asl a                       ; 0B94: 1c
	adc a,!$0480+x              ; 0B95: 958004
	mov y,a                     ; 0B98: fd
	mov a,!$0480+x              ; 0B99: f58004
	inc a                       ; 0B9C: bc
	mov !$0480+x,a              ; 0B9D: d58004
	mov a,!$0140+x              ; 0BA0: f54001
	mov !$0580+y,a              ; 0BA3: d68005
	mov a,!$0120+x              ; 0BA6: f52001
	mov !$0500+y,a              ; 0BA9: d60005
	pop y                       ; 0BAC: ee
	pop a                       ; 0BAD: ae
	movw $05,ya                 ; 0BAE: da05
	pop y                       ; 0BB0: ee
	pop a                       ; 0BB1: ae
	addw ya,$05                 ; 0BB2: 7a05
	movw $05,ya                 ; 0BB4: da05
	mov y,#$00                  ; 0BB6: 8d00
	jmp !NextEvent              ; 0BB8: 5fb009
Ev_Ret:
	mov a,!$0480+x              ; 0BBB: f58004
	dec a                       ; 0BBE: 9c
	mov !$0480+x,a              ; 0BBF: d58004
	mov a,x                     ; 0BC2: 7d
	asl a                       ; 0BC3: 1c
	asl a                       ; 0BC4: 1c
	adc a,!$0480+x              ; 0BC5: 958004
	mov y,a                     ; 0BC8: fd
	mov a,!$0580+y              ; 0BC9: f68005
	mov $06,a                   ; 0BCC: c406
	mov a,!$0500+y              ; 0BCE: f60005
	mov $05,a                   ; 0BD1: c405
	mov y,#$00                  ; 0BD3: 8d00
	jmp !NextEvent              ; 0BD5: 5fb009
Ev_VolSlide:
	mov a,[$05]+y               ; 0BD8: f705
	inc y                       ; 0BDA: fc
	mov !$0360+x,a              ; 0BDB: d56003
	mov a,[$05]+y               ; 0BDE: f705
	inc y                       ; 0BE0: fc
	mov !$0340+x,a              ; 0BE1: d54003
	mov a,[$05]+y               ; 0BE4: f705
	inc y                       ; 0BE6: fc
	mov !$02E0+x,a              ; 0BE7: d5e002
	push y                      ; 0BEA: 6d
	mov y,#$00                  ; 0BEB: 8d00
	setc                        ; 0BED: 80
	sbc a,!$0260+x              ; 0BEE: b56002
	bmi L0C12                   ; 0BF1: 301f
	push a                      ; 0BF3: 2d
	mov a,!$0360+x              ; 0BF4: f56003
	mov x,a                     ; 0BF7: 5d
	pop a                       ; 0BF8: ae
	div ya,x                    ; 0BF9: 9e
	mov x,$03                   ; 0BFA: f803
	mov !$02E0+x,a              ; 0BFC: d5e002
	mov a,!$0360+x              ; 0BFF: f56003
	mov x,a                     ; 0C02: 5d
	mov a,#$FF                  ; 0C03: e8ff
	div ya,x                    ; 0C05: 9e
	mov x,$03                   ; 0C06: f803
	mov !$02C0+x,a              ; 0C08: d5c002
	mov a,#$00                  ; 0C0B: e800
	mov !$0240+x,a              ; 0C0D: d54002
	bra L0C4A                   ; 0C10: 2f38
L0C12:
	eor a,#$FF                  ; 0C12: 48ff
	inc a                       ; 0C14: bc
	push a                      ; 0C15: 2d
	mov a,!$0360+x              ; 0C16: f56003
	mov x,a                     ; 0C19: 5d
	pop a                       ; 0C1A: ae
	div ya,x                    ; 0C1B: 9e
	mov x,$03                   ; 0C1C: f803
	mov !$02E0+x,a              ; 0C1E: d5e002
	mov a,!$0360+x              ; 0C21: f56003
	mov x,a                     ; 0C24: 5d
	mov a,#$00                  ; 0C25: e800
	div ya,x                    ; 0C27: 9e
	mov x,$03                   ; 0C28: f803
	eor a,#$FF                  ; 0C2A: 48ff
	inc a                       ; 0C2C: bc
	mov !$02C0+x,a              ; 0C2D: d5c002
	bne L0C3D                   ; 0C30: d00b
	mov a,!$02E0+x              ; 0C32: f5e002
	eor a,#$FF                  ; 0C35: 48ff
	inc a                       ; 0C37: bc
	mov !$02E0+x,a              ; 0C38: d5e002
	bra L0C45                   ; 0C3B: 2f08
L0C3D:
	mov a,!$02E0+x              ; 0C3D: f5e002
	eor a,#$FF                  ; 0C40: 48ff
	mov !$02E0+x,a              ; 0C42: d5e002
L0C45:
	mov a,#$00                  ; 0C45: e800
	mov !$0240+x,a              ; 0C47: d54002
L0C4A:
	mov y,#$00                  ; 0C4A: 8d00
	mov a,!$0340+x              ; 0C4C: f54003
	setc                        ; 0C4F: 80
	sbc a,!$02A0+x              ; 0C50: b5a002
	bmi L0C74                   ; 0C53: 301f
	push a                      ; 0C55: 2d
	mov a,!$0360+x              ; 0C56: f56003
	mov x,a                     ; 0C59: 5d
	pop a                       ; 0C5A: ae
	div ya,x                    ; 0C5B: 9e
	mov x,$03                   ; 0C5C: f803
	mov !$0340+x,a              ; 0C5E: d54003
	mov a,!$0360+x              ; 0C61: f56003
	mov x,a                     ; 0C64: 5d
	mov a,#$FF                  ; 0C65: e8ff
	div ya,x                    ; 0C67: 9e
	mov x,$03                   ; 0C68: f803
	mov !$0320+x,a              ; 0C6A: d52003
	mov a,#$00                  ; 0C6D: e800
	mov !$0280+x,a              ; 0C6F: d58002
	bra L0CAC                   ; 0C72: 2f38
L0C74:
	eor a,#$FF                  ; 0C74: 48ff
	inc a                       ; 0C76: bc
	push a                      ; 0C77: 2d
	mov a,!$0360+x              ; 0C78: f56003
	mov x,a                     ; 0C7B: 5d
	pop a                       ; 0C7C: ae
	div ya,x                    ; 0C7D: 9e
	mov x,$03                   ; 0C7E: f803
	mov !$0340+x,a              ; 0C80: d54003
	mov a,!$0360+x              ; 0C83: f56003
	mov x,a                     ; 0C86: 5d
	mov a,#$00                  ; 0C87: e800
	div ya,x                    ; 0C89: 9e
	mov x,$03                   ; 0C8A: f803
	eor a,#$FF                  ; 0C8C: 48ff
	inc a                       ; 0C8E: bc
	mov !$0320+x,a              ; 0C8F: d52003
	bne L0C9F                   ; 0C92: d00b
	mov a,!$0340+x              ; 0C94: f54003
	eor a,#$FF                  ; 0C97: 48ff
	inc a                       ; 0C99: bc
	mov !$0340+x,a              ; 0C9A: d54003
	bra L0CA7                   ; 0C9D: 2f08
L0C9F:
	mov a,!$0340+x              ; 0C9F: f54003
	eor a,#$FF                  ; 0CA2: 48ff
	mov !$0340+x,a              ; 0CA4: d54003
L0CA7:
	mov a,#$00                  ; 0CA7: e800
	mov !$0280+x,a              ; 0CA9: d58002
L0CAC:
	pop y                       ; 0CAC: ee
	jmp !NextEvent              ; 0CAD: 5fb009
Ev_FineTune:
	mov a,[$05]+y               ; 0CB0: f705
	inc y                       ; 0CB2: fc
	mov !$0300+x,a              ; 0CB3: d50003
	jmp !NextEvent              ; 0CB6: 5fb009
Ev_Portamento:
	mov a,[$05]+y               ; 0CB9: f705
	inc y                       ; 0CBB: fc
	mov $50+x,a                 ; 0CBC: d450
	mov a,[$05]+y               ; 0CBE: f705
	inc y                       ; 0CC0: fc
	call !NoteToPitch           ; 0CC1: 3fff09
	mov a,$0E                   ; 0CC4: e40e
	mov $0A,a                   ; 0CC6: c40a
	mov !$0200+x,a              ; 0CC8: d50002
	mov a,$0F                   ; 0CCB: e40f
	mov $0B,a                   ; 0CCD: c40b
	mov !$0220+x,a              ; 0CCF: d52002
	mov a,[$05]+y               ; 0CD2: f705
	inc y                       ; 0CD4: fc
	call !NoteToPitch           ; 0CD5: 3fff09
	push y                      ; 0CD8: 6d
	movw ya,$0E                 ; 0CD9: ba0e
	subw ya,$0A                 ; 0CDB: 9a0a
	movw $0A,ya                 ; 0CDD: da0a
	bmi L0CFB                   ; 0CDF: 301a
	mov a,$50+x                 ; 0CE1: f450
	mov x,a                     ; 0CE3: 5d
	mov a,$0B                   ; 0CE4: e40b
	mov y,#$00                  ; 0CE6: 8d00
	div ya,x                    ; 0CE8: 9e
	mov x,$03                   ; 0CE9: f803
	mov !$03A0+x,a              ; 0CEB: d5a003
	mov a,$50+x                 ; 0CEE: f450
	mov x,a                     ; 0CF0: 5d
	mov a,$0A                   ; 0CF1: e40a
	div ya,x                    ; 0CF3: 9e
	mov x,$03                   ; 0CF4: f803
	mov !$0380+x,a              ; 0CF6: d58003
	bra L0D2A                   ; 0CF9: 2f2f
L0CFB:
	eor $0A,#$FF                ; 0CFB: 58ff0a
	eor $0B,#$FF                ; 0CFE: 58ff0b
	incw $0A                    ; 0D01: 3a0a
	mov a,$50+x                 ; 0D03: f450
	mov x,a                     ; 0D05: 5d
	mov a,$0B                   ; 0D06: e40b
	mov y,#$00                  ; 0D08: 8d00
	div ya,x                    ; 0D0A: 9e
	mov x,$03                   ; 0D0B: f803
	mov $0B,a                   ; 0D0D: c40b
	mov a,$50+x                 ; 0D0F: f450
	mov x,a                     ; 0D11: 5d
	mov a,$0A                   ; 0D12: e40a
	div ya,x                    ; 0D14: 9e
	mov x,$03                   ; 0D15: f803
	mov $0A,a                   ; 0D17: c40a
	eor $0A,#$FF                ; 0D19: 58ff0a
	eor $0B,#$FF                ; 0D1C: 58ff0b
	incw $0A                    ; 0D1F: 3a0a
	movw ya,$0A                 ; 0D21: ba0a
	mov !$0380+x,a              ; 0D23: d58003
	mov a,y                     ; 0D26: dd
	mov !$03A0+x,a              ; 0D27: d5a003
L0D2A:
	pop y                       ; 0D2A: ee
	mov a,$04                   ; 0D2B: e404
	and a,$02                   ; 0D2D: 2402
	bne SaveTrackPtr            ; 0D2F: d003
	or $16,$02                  ; 0D31: 090216
SaveTrackPtr:
	mov a,y                     ; 0D34: dd
	mov y,#$00                  ; 0D35: 8d00
	addw ya,$05                 ; 0D37: 7a05
	mov !$0120+x,a              ; 0D39: d52001
	mov a,y                     ; 0D3C: dd
	mov !$0140+x,a              ; 0D3D: d54001
	ret                         ; 0D40: 6f
TrackFrame:
	; per-frame voice update: instrument/noise/echo flags, pitch envelope + pitch write, volume envelope + volume write
	mov x,$03                   ; 0D41: f803
	mov a,!$0140+x              ; 0D43: f54001
	bne L0D49                   ; 0D46: d001
	ret                         ; 0D48: 6f
L0D49:
	mov a,$04                   ; 0D49: e404
	and a,$02                   ; 0D4B: 2402
	beq L0D50                   ; 0D4D: f001
	ret                         ; 0D4F: 6f
L0D50:
	call !ApplyVoiceFlags       ; 0D50: 3fb40d
	mov a,!$0220+x              ; 0D53: f52002
	bpl L0D59                   ; 0D56: 1001
	ret                         ; 0D58: 6f
L0D59:
	inc $B0+x                   ; 0D59: bbb0
	mov y,$D0+x                 ; 0D5B: fbd0
	mov a,$B0+x                 ; 0D5D: f4b0
	cmp a,!PitchEnvLen+y        ; 0D5F: 76ed12
	bcc L0D69                   ; 0D62: 9005
	mov a,!PitchEnvLoop+y       ; 0D64: f6fc12
	mov $B0+x,a                 ; 0D67: d4b0
L0D69:
	mov a,y                     ; 0D69: dd
	asl a                       ; 0D6A: 1c
	mov y,a                     ; 0D6B: fd
	mov a,!PitchEnvPtrs+y       ; 0D6C: f65510
	mov $0C,a                   ; 0D6F: c40c
	mov a,!$1056+y              ; 0D71: f65610
	mov $0D,a                   ; 0D74: c40d
	mov y,$B0+x                 ; 0D76: fbb0
	mov a,[$0C]+y               ; 0D78: f70c
	mov $07,a                   ; 0D7A: c407
	bmi L0D82                   ; 0D7C: 3004
	mov a,#$00                  ; 0D7E: e800
	bra L0D84                   ; 0D80: 2f02
L0D82:
	mov a,#$FF                  ; 0D82: e8ff
L0D84:
	mov $08,a                   ; 0D84: c408
	call !WriteVoicePitch       ; 0D86: 3f070e
	inc $70+x                   ; 0D89: bb70
	mov y,$90+x                 ; 0D8B: fb90
	mov a,$70+x                 ; 0D8D: f470
	cmp a,!VolEnvLen+y          ; 0D8F: 76e112
	bcc L0D99                   ; 0D92: 9005
	mov a,!VolEnvLoop+y         ; 0D94: f6f012
	mov $70+x,a                 ; 0D97: d470
L0D99:
	mov a,$90+x                 ; 0D99: f490
	asl a                       ; 0D9B: 1c
	mov y,a                     ; 0D9C: fd
	mov a,!VolEnvPtrs+y         ; 0D9D: f63d10
	mov $0C,a                   ; 0DA0: c40c
	mov a,!$103E+y              ; 0DA2: f63e10
	mov $0D,a                   ; 0DA5: c40d
	mov y,$70+x                 ; 0DA7: fb70
	mov a,[$0C]+y               ; 0DA9: f70c
	mov $09,a                   ; 0DAB: c409
	call !WriteVoiceVolume      ; 0DAD: 3fe00d
	or $04,$02                  ; 0DB0: 090204
	ret                         ; 0DB3: 6f
ApplyVoiceFlags:
	mov y,$01                   ; 0DB4: eb01
	mov a,!$0180+x              ; 0DB6: f58001
	cmp a,!$0048+y              ; 0DB9: 764800
	beq L0DC1                   ; 0DBC: f003
	call !SetInstrument         ; 0DBE: 3f6609
L0DC1:
	mov a,!$03C0+x              ; 0DC1: f5c003
	beq L0DCB                   ; 0DC4: f005
	or $15,$02                  ; 0DC6: 090215
	bra L0DD0                   ; 0DC9: 2f05
L0DCB:
	mov a,$02                   ; 0DCB: e402
	tclr1 !$0015                ; 0DCD: 4e1500
L0DD0:
	mov a,!$03E0+x              ; 0DD0: f5e003
	beq L0DDA                   ; 0DD3: f005
	or $18,$02                  ; 0DD5: 090218
	bra L0DDF                   ; 0DD8: 2f05
L0DDA:
	mov a,$02                   ; 0DDA: e402
	tclr1 !$0018                ; 0DDC: 4e1800
L0DDF:
	ret                         ; 0DDF: 6f
WriteVoiceVolume:
	push y                      ; 0DE0: 6d
	mov a,$01                   ; 0DE1: e401
	xcn a                       ; 0DE3: 9f
	or a,#$00                   ; 0DE4: 0800
	mov $F2,a                   ; 0DE6: c4f2
	mov y,$09                   ; 0DE8: eb09
	mov x,$00                   ; 0DEA: f800
	mov a,$28+x                 ; 0DEC: f428
	mul ya                      ; 0DEE: cf
	push y                      ; 0DEF: 6d
	mov x,$03                   ; 0DF0: f803
	mov a,!$02A0+x              ; 0DF2: f5a002
	mul ya                      ; 0DF5: cf
	mov a,y                     ; 0DF6: dd
	lsr a                       ; 0DF7: 5c
	mov $F3,a                   ; 0DF8: c4f3
	inc $F2                     ; 0DFA: abf2
	pop y                       ; 0DFC: ee
	mov a,!$0260+x              ; 0DFD: f56002
	mul ya                      ; 0E00: cf
	mov a,y                     ; 0E01: dd
	lsr a                       ; 0E02: 5c
	mov $F3,a                   ; 0E03: c4f3
	pop y                       ; 0E05: ee
	ret                         ; 0E06: 6f
WriteVoicePitch:
	; noise tracks write the low 5 bits of pitch to FLG noise clock instead of PITCH
	mov x,$03                   ; 0E07: f803
	mov a,!$03C0+x              ; 0E09: f5c003
	beq L0E23                   ; 0E0C: f015
	mov a,$14                   ; 0E0E: e414
	and a,#$E0                  ; 0E10: 28e0
	mov $14,a                   ; 0E12: c414
	mov a,!$0200+x              ; 0E14: f50002
	and a,#$1F                  ; 0E17: 281f
	or a,$14                    ; 0E19: 0414
	mov $14,a                   ; 0E1B: c414
	mov $F2,#$6C                ; 0E1D: 8f6cf2
	mov $F3,a                   ; 0E20: c4f3
	ret                         ; 0E22: 6f
L0E23:
	mov a,!$0220+x              ; 0E23: f52002
	mov y,a                     ; 0E26: fd
	mov a,!$0200+x              ; 0E27: f50002
	addw ya,$07                 ; 0E2A: 7a07
	bvc L0E32                   ; 0E2C: 5004
	mov y,#$7F                  ; 0E2E: 8d7f
	mov a,#$FF                  ; 0E30: e8ff
L0E32:
	movw $07,ya                 ; 0E32: da07
	lsr $08                     ; 0E34: 4b08
	ror $07                     ; 0E36: 6b07
	mov a,$01                   ; 0E38: e401
	xcn a                       ; 0E3A: 9f
	or a,#$02                   ; 0E3B: 0802
	mov $F2,a                   ; 0E3D: c4f2
	mov $F3,$07                 ; 0E3F: fa07f3
	inc $F2                     ; 0E42: abf2
	mov $F3,$08                 ; 0E44: fa08f3
	ret                         ; 0E47: 6f
PitchTable:
	; 121 words: 2x DSP pitch for notes 0..120 (note 96 = $2000 -> DSP $1000 = 1:1)
	.word $0020, $0022, $0024, $0026
	.word $0028, $002B, $002D, $0030
	.word $0033, $0036, $0039, $003C
	.word $0040, $0043, $0047, $004C
	.word $0050, $0055, $005A, $005F
	.word $0065, $006B, $0072, $0078
	.word $0080, $0087, $008F, $0098
	.word $00A1, $00AA, $00B5, $00BF
	.word $00CB, $00D7, $00E4, $00F1
	.word $0100, $010F, $011F, $0130
	.word $0142, $0155, $016A, $017F
	.word $0196, $01AE, $01C8, $01E3
	.word $0200, $021E, $023E, $0260
	.word $0285, $02AB, $02D4, $02FF
	.word $032C, $035D, $0390, $03C6
	.word $0400, $043C, $047D, $04C1
	.word $050A, $0556, $05A8, $05FE
	.word $0659, $06BA, $0720, $078D
	.word $0800, $0879, $08FA, $0983
	.word $0A14, $0AAD, $0B50, $0BFC
	.word $0CB2, $0D74, $0E41, $0F1A
	.word $1000, $10F3, $11F5, $1306
	.word $1428, $155B, $16A0, $17F9
	.word $1965, $1AE8, $1C82, $1E34
	.word $2000, $21E7, $23EB, $260D
	.word $2851, $2AB7, $2D41, $2FF2
	.word $32CB, $35D1, $3904, $3C68
	.word $4000, $43CE, $47D6, $4C1B
	.word $50A2, $556E, $5A82, $5FE4
	.word $6597, $6BA2, $7208, $78D0
	.word $7FFF
InitDSP:
	; zero all voice registers, KOFF all, MVOL/EVOL/EFB=0, NON=EON=0, DIR=$3D (directory at $3D00), clear $00-$E7 and $3D00-$FFFF, init tables
	mov a,#$00                  ; 0F3A: e800
	mov $0C,a                   ; 0F3C: c40c
L0F3E:
	mov $F2,$0C                 ; 0F3E: fa0cf2
	mov a,#$00                  ; 0F41: e800
	mov y,#$08                  ; 0F43: 8d08
L0F45:
	mov $F3,a                   ; 0F45: c4f3
	inc $F2                     ; 0F47: abf2
	dbnz y,L0F45                ; 0F49: fefa
	mov a,$0C                   ; 0F4B: e40c
	clrc                        ; 0F4D: 60
	adc a,#$10                  ; 0F4E: 8810
	mov $0C,a                   ; 0F50: c40c
	cmp a,#$80                  ; 0F52: 6880
	bne L0F3E                   ; 0F54: d0e8
	mov $F2,#$5C                ; 0F56: 8f5cf2
	mov $F3,#$01                ; 0F59: 8f01f3
	mov $F3,#$02                ; 0F5C: 8f02f3
	mov $F3,#$04                ; 0F5F: 8f04f3
	mov $F3,#$08                ; 0F62: 8f08f3
	mov $F3,#$10                ; 0F65: 8f10f3
	mov $F3,#$20                ; 0F68: 8f20f3
	mov $F3,#$40                ; 0F6B: 8f40f3
	mov $F3,#$80                ; 0F6E: 8f80f3
	mov $F3,#$00                ; 0F71: 8f00f3
	mov a,#$00                  ; 0F74: e800
	mov $F2,#$0C                ; 0F76: 8f0cf2
	mov $F3,a                   ; 0F79: c4f3
	mov $F2,#$1C                ; 0F7B: 8f1cf2
	mov $F3,a                   ; 0F7E: c4f3
	mov $F2,#$2C                ; 0F80: 8f2cf2
	mov $F3,a                   ; 0F83: c4f3
	mov $F2,#$3C                ; 0F85: 8f3cf2
	mov $F3,a                   ; 0F88: c4f3
	mov $F2,#$3D                ; 0F8A: 8f3df2
	mov $F3,a                   ; 0F8D: c4f3
	mov $F2,#$4D                ; 0F8F: 8f4df2
	mov $F3,a                   ; 0F92: c4f3
	mov $F2,#$5D                ; 0F94: 8f5df2
	mov $F3,#$3D                ; 0F97: 8f3df3
	mov a,#$00                  ; 0F9A: e800
	mov x,a                     ; 0F9C: 5d
	mov y,#$E8                  ; 0F9D: 8de8
L0F9F:
	mov (x)+,a                  ; 0F9F: af
	dbnz y,L0F9F                ; 0FA0: fefd
	mov a,#$00                  ; 0FA2: e800
	mov y,#$3D                  ; 0FA4: 8d3d
	movw $0C,ya                 ; 0FA6: da0c
L0FA8:
	mov a,#$00                  ; 0FA8: e800
	mov y,a                     ; 0FAA: fd
L0FAB:
	mov [$0C]+y,a               ; 0FAB: d70c
	inc y                       ; 0FAD: fc
	bne L0FAB                   ; 0FAE: d0fb
	mov a,$0D                   ; 0FB0: e40d
	inc a                       ; 0FB2: bc
	mov $0D,a                   ; 0FB3: c40d
	inc a                       ; 0FB5: bc
	bne L0FA8                   ; 0FB6: d0f0
	mov y,#$20                  ; 0FB8: 8d20
L0FBA:
	mov !$013F+y,a              ; 0FBA: d63f01
	mov !$011F+y,a              ; 0FBD: d61f01
	mov !$015F+y,a              ; 0FC0: d65f01
	mov !$004F+y,a              ; 0FC3: d64f00
	mov !$006F+y,a              ; 0FC6: d66f00
	mov !$008F+y,a              ; 0FC9: d68f00
	mov !$00AF+y,a              ; 0FCC: d6af00
	mov !$00CF+y,a              ; 0FCF: d6cf00
	mov !$03BF+y,a              ; 0FD2: d6bf03
	mov !$017F+y,a              ; 0FD5: d67f01
	mov !$021F+y,a              ; 0FD8: d61f02
	mov !$01FF+y,a              ; 0FDB: d6ff01
	mov !$019F+y,a              ; 0FDE: d69f01
	mov !$02FF+y,a              ; 0FE1: d6ff02
	mov !$025F+y,a              ; 0FE4: d65f02
	mov !$023F+y,a              ; 0FE7: d63f02
	mov !$029F+y,a              ; 0FEA: d69f02
	mov !$027F+y,a              ; 0FED: d67f02
	mov !$02DF+y,a              ; 0FF0: d6df02
	mov !$02BF+y,a              ; 0FF3: d6bf02
	mov !$033F+y,a              ; 0FF6: d63f03
	mov !$031F+y,a              ; 0FF9: d61f03
	mov !$035F+y,a              ; 0FFC: d65f03
	mov !$047F+y,a              ; 0FFF: d67f04
	dbnz y,L0FBA                ; 1002: feb6
	; FLG=$20 (echo writes off), TIMER0 ctl, ports -> $80 ready, MVOL=$60
	mov a,#$20                  ; 1004: e820
	mov $14,a                   ; 1006: c414
	mov $F2,#$6C                ; 1008: 8f6cf2
	mov $F3,a                   ; 100B: c4f3
	mov $F1,#$30                ; 100D: 8f30f1
	mov a,#$00                  ; 1010: e800
	mov $F4,a                   ; 1012: c4f4
	mov $F5,a                   ; 1014: c4f5
	mov $F6,a                   ; 1016: c4f6
	mov $F7,a                   ; 1018: c4f7
	mov $FA,#$80                ; 101A: 8f80fa
	mov $F1,#$01                ; 101D: 8f01f1
	mov a,#$80                  ; 1020: e880
	mov $F4,a                   ; 1022: c4f4
	mov $F5,a                   ; 1024: c4f5
	mov $F6,a                   ; 1026: c4f6
	mov $F7,a                   ; 1028: c4f7
	mov $F2,#$5C                ; 102A: 8f5cf2
	mov $F3,#$00                ; 102D: 8f00f3
	mov a,#$60                  ; 1030: e860
	mov $F2,#$0C                ; 1032: 8f0cf2
	mov $F3,a                   ; 1035: c4f3
	mov $F2,#$1C                ; 1037: 8f1cf2
	mov $F3,a                   ; 103A: c4f3
	ret                         ; 103C: 6f
VolEnvPtrs:
	; volume envelope pointer table (12)
	.word VolEnvData, $1097, $10AB, $10AC
	.word $1106, $1142, $11E2, $1200
	.word $121E, $123C, $1246, $1264
PitchEnvPtrs:
	; pitch envelope pointer table (3)
	.word PitchEnvData, $12C9, $12D5
VolEnvData:
	.byte $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $CD
	.byte $D7, $E1, $EB, $F5, $FF, $F5, $EB, $E1, $D7, $C8, $C8, $C8, $C8, $C8, $C8, $C8
	.byte $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $BE, $B4, $AA, $A0, $96, $8C, $82, $78
	.byte $6E, $64, $5A, $50, $46, $3C, $32, $28, $1E, $14, $0A, $00, $FF, $EB, $D7, $C3
	.byte $AF, $9B, $87, $73, $69, $5F, $4B, $41, $37, $2D, $23, $19, $0F, $05, $00, $00
	.byte $FF, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8
	.byte $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $CD, $D7, $E1, $EB, $F5, $FF
	.byte $F5, $EB, $E1, $D7, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8
	.byte $C8, $C8, $C8, $C3, $BE, $B9, $B4, $AF, $AA, $A5, $A0, $9B, $96, $91, $8C, $87
	.byte $82, $7D, $78, $7D, $78, $73, $6E, $69, $6E, $69, $64, $5F, $5A, $55, $50, $4B
	.byte $46, $41, $3C, $37, $32, $2D, $28, $1E, $14, $0A, $00, $FF, $F5, $EB, $E1, $D7
	.byte $C8, $C8, $C8, $C8, $C8, $C3, $BE, $B9, $B4, $AF, $AA, $A5, $A0, $9B, $96, $91
	.byte $8C, $87, $82, $7D, $78, $7D, $78, $73, $6E, $69, $6E, $69, $64, $5F, $5A, $55
	.byte $50, $4B, $46, $45, $44, $43, $42, $41, $40, $3F, $3E, $3D, $3C, $3A, $39, $37
	.byte $32, $2D, $28, $1E, $14, $0A, $00, $00, $05, $0A, $0F, $14, $19, $1E, $23, $28
	.byte $2D, $32, $37, $3C, $41, $46, $4B, $50, $55, $5A, $5F, $64, $69, $6E, $73, $78
	.byte $7D, $82, $87, $8C, $91, $96, $9B, $A0, $A5, $AA, $AF, $B4, $B9, $BE, $C3, $C8
	.byte $C8, $C8, $C8, $C8, $CD, $D7, $E1, $EB, $F5, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	.byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	.byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	.byte $FF, $FF, $F5, $EB, $E1, $D7, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8
	.byte $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C3
	.byte $BE, $B9, $B4, $AF, $AA, $A5, $A0, $9B, $96, $91, $8C, $87, $82, $7D, $78, $7D
	.byte $78, $73, $6E, $69, $6E, $69, $64, $5F, $5A, $55, $50, $4B, $46, $41, $3C, $37
	.byte $32, $2D, $28, $1E, $14, $0A, $00, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8
	.byte $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $CD
	.byte $D7, $E1, $EB, $F5, $FF, $FF, $EB, $D7, $C3, $AF, $9B, $87, $73, $69, $5F, $4B
	.byte $41, $37, $2D, $23, $19, $0F, $05, $00, $00, $0A, $14, $1E, $28, $32, $28, $1E
	.byte $14, $0A, $00, $FF, $EB, $D7, $CD, $C3, $B9, $B9, $AA, $A0, $96, $8C, $82, $78
	.byte $78, $6E, $64, $5A, $50, $46, $3C, $32, $2D, $28, $23, $1E, $19, $14, $0F, $0A
	.byte $00, $FF, $D2, $B4, $A0, $78, $64, $50, $28, $14, $0A, $A0, $B4, $C8, $DC, $F0
	.byte $FA, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FA, $F0, $E6, $DC, $D2, $C8
	.byte $B4, $A0, $8C, $78, $64, $50, $3C, $28, $14, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	.byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF
	.byte $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $F5, $EB, $E1, $D7, $C8, $C8, $C8, $C8
	.byte $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C8, $C3, $BE, $B9, $B4, $AF
	.byte $AA, $A5, $A0, $9B, $96, $91, $8C, $87, $82, $7D, $78, $7D, $78, $73, $6E, $69
	.byte $6E, $69, $64, $5F, $5A, $55, $50, $4B, $46, $45, $44, $43, $42, $41, $40, $3F
	.byte $3E, $3D, $3C, $3A, $39, $37, $32, $2D, $28, $1E, $14, $0A, $00
PitchEnvData:
	.byte $00, $00, $01, $02, $03, $02, $01, $00, $FF, $FE, $FD, $FE, $FF, $00, $02, $04
	.byte $06, $04, $02, $00, $FE, $FC, $FA, $FC, $FE
VolEnvLen:
	; vol env lengths
	.byte $3C, $14, $01, $5A, $3C, $A0, $1E, $1E, $1E, $0A, $1E, $64
PitchEnvLen:
	; pitch env lengths
	.byte $01, $0C, $0C
VolEnvLoop:
	; vol env loop indexes
	.byte $3B, $13, $00, $59, $3B, $9F, $1D, $1D, $1D, $09, $1D, $63
PitchEnvLoop:
	; pitch env loop indexes (3; last 1 byte shared with nothing)
	.byte $00, $00, $00
