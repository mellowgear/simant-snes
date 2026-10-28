; Bank $00: symbols from other banks and objects (emits no bytes).

.import DpadScrollXTable: far	; $01:8000
.import DpadScrollYTable: far	; $01:8010
.import QuarterSineTable: far	; $01:8020
.import SectionIndoorAreas: far	; $01:8143
.import SectionMapNumbers: far	; $01:817B
.import MapOverviewTileOffsets: far	; $01:81B3
.import MapAntlionLevelTablePtrs: far	; $01:81D3
.import MapSoundSetTable: far	; $01:86D3
.import YellowAntMenuSfx: far	; $01:86E3
.import TextGameMenu_Fast3_Pointers: far	; $01:89A1
.import PpuInitTable: far	; $01:98A3
.import CloseUpTilesBanks: far	; $01:996F
.import CloseUpTilesPtrs: far	; $01:999F
.import CloseUpBgPalBanks: far	; $01:99FF
.import CloseUpBgPalPtrs: far	; $01:9A0F
.import CloseUpObjPalBanks: far	; $01:9A2F
.import CloseUpObjPalPtrs: far	; $01:9A3F
.import CloseUpSpriteBanks: far	; $01:9A5F
.import CloseUpSpritePtrs: far	; $01:9A6F
.import Data01_9C00: far	; $01:9C00
.import Data01_9C08: far	; $01:9C08
.import ScenarioCursorDpadDelta: far	; $01:9C10
.import TextScenario_ByTheRiverThis_Pointers: far	; $01:9C20
.import TextTutorial_BlackNest_Pointers: far	; $01:B18B
.import TextTutorial_River_Pointers: far	; $01:B1D7
.import Data01_C778: far	; $01:C778
.import EncyclopediaPictureBanks: far	; $01:C796
.import EncyclopediaPicturePtrs: far	; $01:C7B4
.import TextEncyclopedia_SimantIsBasedOn_Pointers: far	; $01:C7F0
.import SurfaceOccupantColours: far	; $01:EB2F
.import OverviewTerrainColours: far	; $01:EB4F
.import BlackNestTerrainColours: far	; $01:EC4F
.import RedNestTerrainColours: far	; $01:EC67
.import Data01_EC7F: far	; $01:EC7F
.import Data01_ED7F: far	; $01:ED7F
.import Data01_EE7F: far	; $01:EE7F
.import OverviewBorderTiles: far	; $01:EF41

; ----------------------------------------------------------------------------

; Routines in other banks (exported there)
.import BitmapPixelAddr: far, ClearBitmapBuffer: far, DrawHLine_2bpp: far, DrawLine: far
.import DrawVLine: far, Far_LzssDecompressUnchecked: far, Far_ResetFullGameState: far
.import Far_ResetLevelState: far, Far_SaveLoadYard: far, Far_SaveWriteYard: far
.import Far_SaveWriteYard2: far, PopDataBank: far, PrintWrappedText: far, PushDataBank7E: far
.import ResetActorSlots: far, Save_Checksum: far, SetBitmaskBytes: far
.import SetBitmaskBytes_SkipStore: far, SoundEntry_LoadSet: far, SoundEntry_UploadDriver: far
.import SpawnActor: far, UpdateActors: far

; Used by banks $02-$04
.export JmpFatalError: far, JmpPlaySfx3IfIdle: far, JmpPlaySfx3Long: far, Mode7_ScaledCos: far, Mode7_ScaledSin: far
.export Mode7_SetMatrix: far, Mode7_SetScaleMatrix: far, Mode7_SetScaleY: far, Mode7_SetZoom: far, Mode7_SetZoomTilted: far
.export Mode7_UpdateView: far, PlaySfx2: far, PlaySfx3: far, QueuePaletteRow: far
