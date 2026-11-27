; ram/sram.asm -- SRAM (battery-backed, $70:0000)
; Equates only, emits no bytes.

; ------------------------------------------------------------------------------
; Battery RAM (32 KB at $70:0000-$70:7FFF, LoROM)
; Unwritten bytes are $60 (SRAM_FILL).

sFullGameSave                = $700000 ; [$7FB0] Full Game save image, whole region rewritten by Save Game
sTomcatSignature             = $707FB0 ; [$10] ASCII "TOMCAT SYSTEM   " (checked at $00 bank: cmp $707FB0,x)
sScenarioSlot1               = $707FC0 ; [$10] scenario save slot 1; +4 = level won
sScenarioSlot1Level          = $707FC4 ; [1] level won
sScenarioSlot2               = $707FD0 ; [$10] slot 2
sScenarioSlot2Level          = $707FD4 ; [1] level won
sScenarioSlot3               = $707FE0 ; [$10] slot 3
sScenarioSlot3Level          = $707FE4 ; [1] level won
sScenarioSlot4               = $707FF0 ; [$10] slot 4 (bytes +1..+3 checksum/id?)
sScenarioSlot4Level          = $707FF4 ; [1] level won
