; SNES internal header ($00:FFC0) and interrupt vectors ($00:FFE0).

Header:
	.byte "SimAnt               "   ; title, 21 bytes, space padded
	.byte $20                       ; map mode: LoROM, SlowROM
	.byte $02                       ; cartridge: ROM + RAM + battery
	.byte $0A                       ; ROM size: 1 MB
	.byte $05                       ; SRAM size: 32 KB
	.byte $01                       ; country: USA
	.byte $62                       ; licensee
	.byte $00                       ; version
	.word $6F06                     ; checksum complement
	.word $90F9                     ; checksum

; The native vector table's first four bytes are unused, so the game puts RTI there
; and points COP, BRK, ABORT and IRQ at them.
RTI_COP:   rti                      ; $FFE0
RTI_BRK:   rti                      ; $FFE1
RTI_ABORT: rti                      ; $FFE2
RTI_IRQ:   rti                      ; $FFE3

NativeVectors:
	.word RTI_COP, RTI_BRK, RTI_ABORT, NMI, $0000, RTI_IRQ
EmulationVectors:
	.word $0000, $0000, RTI_COP, $0000, RTI_ABORT, NMI, Reset, RTI_IRQ
