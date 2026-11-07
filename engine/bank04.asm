; ============================================================================
; Bank $04: the tutorial script and the UI support library.
;  $8000-$8656  tutorial: TutorialSimTick (sim thread, D=$0200, DBR=$7F) checks the yellow ant / colony state
;               (TutorialCheckTable) and posts tutorial messages $80+step (TutorialStepMsgTable)
;  $8657-$8FFF  unreferenced filler (UnknownData_8657)
;  $9000-$90DF  bitmap text (PrintWrappedText, DrawChar) and PushDataBank7E/PopDataBank
;  $90E0-$9965  bitmap drawing into the $7E:2000 buffer (mode $98)
;  $9966-$D6D3  UI sprite actors: UpdateActors (from NMI, D=$0100, DBR=$04), SpawnActor, ActorHandlerTable
;  $D6D4-$DDA2  actor/sprite helpers (DrawActor, PutOamSprite, MoveActor, Random, ...)
; ============================================================================
; called from bank $00
.export BitmapPixelAddr: far, ClearBitmapBuffer: far, DrawHLine_2bpp: far, DrawLine: far, DrawVLine: far, PopDataBank: far
.export PrintWrappedText: far, PushDataBank7E: far, ResetActorSlots: far, SetBitmaskBytes: far
.export SetBitmaskBytes_SkipStore: far, SpawnActor: far, UpdateActors: far
.import ScenarioIconX: far	; $01:9C00
.import ScenarioIconY: far	; $01:9C08
.import SpriteFramePtrs: far	; $01:EF59
.import SpriteFrameBanks: far	; $01:F043
.import YellowAntGfxBanks: far	; $01:F218
.import YellowAntGfxPtrs: far	; $01:F308

.include "engine/ui/tutorial.asm"
.include "engine/ui/unknown_8657.asm"
.include "engine/ui/text.asm"
.include "engine/ui/bitmap.asm"
.include "engine/ui/actors.asm"
.include "engine/ui/actor_procs_1.asm"
.include "engine/ui/actor_procs_2.asm"
.include "engine/ui/actor_procs_3.asm"
.include "engine/ui/actor_util.asm"
