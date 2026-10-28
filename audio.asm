; SimAnt sound data, rebuilt from sources. Segments:
;   SND_TABLES  $08:82FE-$8765  sample/song/set tables
;   SND_SONGS   $08:8766-$F4FB  sequences
;   SND_BANK09..SND_BANK0B  $09:8000-$0B:DBFE  BRR sample records
;   SND_DRIVER  $0B:F000-$0B:FD06  SPC700 driver upload block (audio/driver.s, assembled by tools/spcasm.cpp)
.include "includes.asm"
.include "audio/audio_macros.inc"
.include "audio/constants.asm"
.export SoundSampleTable, SoundSongTable, SoundSetTable, SpcDriverBlock	; used by engine/bank08.asm
.segment "SND_TABLES"
.include "audio/tables.asm"
.segment "SND_SONGS"
.include "audio/songs.asm"
.include "audio/samples.asm"
.segment "SND_DRIVER"
SpcDriverBlock:
	.word SpcDriverEnd - SpcDriver, $0600	; IPL block: length, ARAM destination
SpcDriver:
	.incbin "build/audio/driver.bin"
SpcDriverEnd:
	.word $0000, $0600			; length 0 = end, execution address $0600
