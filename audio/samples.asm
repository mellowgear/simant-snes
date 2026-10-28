; BRR sample records, $09:8000-$0B:DBFE. Each: .word brr_len, .word loop_offset, .byte ADSR1, ADSR2, GAIN, 0, then BRR data.
; Records are packed back to back and may cross a LoROM bank boundary (the 65816 loader steps to the next bank).

.segment "SND_BANK09"
Sample00:	; $09:8000
	.word 1350, 1071	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_00.brr"
Sample01:	; $09:854E
	.word 3384, 3384	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_01.brr"
Sample02:	; $09:928E
	.word 72, 9	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_02.brr"
Sample03:	; $09:92DE
	.word 3051, 3042	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_03.brr"
Sample04:	; $09:9ED1
	.word 1080, 1071	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_04.brr"
Sample05:	; $09:A311
	.word 774, 765	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_05.brr"
Sample45:	; $09:A61F
	.word 1701, 1692	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_45.brr"
Sample06:	; $09:ACCC
	.word 1701, 1692	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_06.brr"
Sample07:	; $09:B379
	.word 2259, 2259	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_07.brr"
Sample08:	; $09:BC54
	.word 1557, 1548	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_08.brr"
Sample09:	; $09:C271
	.word 567, 558	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_09.brr"
Sample10:	; $09:C4B0
	.word 3384, 3384	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_10.brr"
Sample44:	; $09:D1F0
	.word 2034, 2034	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_44.brr"
Sample11:	; $09:D9EA
	.word 1980, 1971	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_11.brr"
Sample12:	; $09:E1AE
	.word 450, 378	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_12.brr"
; unreferenced sample record at $09:E378 (never loaded)
	.word 1530, 1521	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/orphan_09_E378.brr"
Sample14:	; $09:E97A
	.word 3222, 2646	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_14.brr"
Sample15:	; $09:F618
	.word 1422, 1413	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_15.brr"
Sample37:	; $09:FBAE
	.word 5409, 5409	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_37.brr", 0, 1098
.segment "SND_BANK0A"
	.incbin "audio/brr/sample_37.brr", 1098, 4311
Sample39:	; $0A:90D7
	.word 855, 846	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_39.brr"
Sample16:	; $0A:9436
	.word 1269, 1269	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_16.brr"
Sample17:	; $0A:9933
	.word 1701, 1692	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_17.brr"
Sample18:	; $0A:9FE0
	.word 1701, 1692	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_18.brr"
Sample19:	; $0A:A68D
	.word 1125, 1035	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_19.brr"
Sample43:	; $0A:AAFA
	.word 5076, 5067	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_43.brr"
Sample20:	; $0A:BED6
	.word 909, 909	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_20.brr"
Sample21:	; $0A:C26B
	.word 81, 9	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_21.brr"
Sample22:	; $0A:C2C4
	.word 4509, 4509	; length, loop offset
	.byte $8F, $F6, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_22.brr"
; unreferenced sample record at $0A:D469 (never loaded)
	.word 3672, 3663	; length, loop offset
	.byte $FF, $F6, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/orphan_0A_D469.brr"
Sample23:	; $0A:E2C9
	.word 4509, 4509	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_23.brr"
Sample24:	; $0A:F46E
	.word 315, 9	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_24.brr"
Sample38:	; $0A:F5B1
	.word 3951, 3942	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_38.brr", 0, 2631
.segment "SND_BANK0B"
	.incbin "audio/brr/sample_38.brr", 2631, 1320
Sample25:	; $0B:8528
	.word 1134, 9	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_25.brr"
Sample26:	; $0B:899E
	.word 1233, 675	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_26.brr"
Sample27:	; $0B:8E77
	.word 99, 9	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_27.brr"
Sample32:	; $0B:8EE2
	.word 351, 342	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_32.brr"
Sample42:	; $0B:9049
	.word 2034, 2034	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_42.brr"
Sample36:	; $0B:9843
	.word 2052, 2043	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_36.brr"
Sample28:	; $0B:A04F
	.word 162, 144	; length, loop offset
	.byte $FF, $F4, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_28.brr"
Sample29:	; $0B:A0F9
	.word 2826, 2817	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_29.brr"
Sample30:	; $0B:AC0B
	.word 576, 9	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_30.brr"
Sample31:	; $0B:AE53
	.word 855, 846	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_31.brr"
Sample41:	; $0B:B1B2
	.word 1134, 1134	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_41.brr"
Sample40:	; $0B:B628
	.word 3159, 3159	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_40.brr"
Sample33:	; $0B:C287
	.word 1026, 1017	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_33.brr"
Sample35:	; $0B:C691
	.word 1701, 1692	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_35.brr"
Sample34:	; $0B:CD3E
	.word 918, 342	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_34.brr"
Sample13:	; $0B:D0DC
	.word 1134, 1134	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_13.brr"
Sample46:	; $0B:D552
	.word 1701, 1692	; length, loop offset
	.byte $FF, $E0, $B8, $00	; ADSR1, ADSR2, GAIN, unused
	.incbin "audio/brr/sample_46.brr"
