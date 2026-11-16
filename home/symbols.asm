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
.import MatingFlightM7AHdma: far	; $01:8C1D
.import MatingFlightM7DHdma: far	; $01:8D64
.import MatingFlightColdataHdma: far	; $01:8EAB
.import SimThread: far	; $02:8024
.import EncyclopediaHotspots: far	; $01:89C5
.import TextViewMenuBarTop: far	; $01:9A8F
.import TextViewMenuBar: far	; $01:9A90
.import TextOverviewMenuBar: far	; $01:9A91
.import ViewIconColumnHotspots: far	; $01:9A92
.import ViewIconRowHotspots: far	; $01:9AB0
.import TextStatusBar_AntIcon: far	; $01:9B4A
.import TextStatusBar_Swatch: far	; $01:9B4D
.import TextStatusBar_NoLives: far	; $01:9B52
.import ControlPanelHotspots: far	; $01:9B55
.import TextControlPanel_RatioMark: far	; $01:9B6F
.import TextControlPanel_CountMark: far	; $01:9B71
.import TextEvalMenuBar: far	; $01:9B73
.import TextEvalBox: far	; $01:9B74
.import EvalMenuHotspots: far	; $01:9B7A
.import HouseHotspots: far	; $01:9FB4
.import PpuInitTable: far	; $01:98A3
.import CloseUpTilesBanks: far	; $01:996F
.import CloseUpTilesPtrs: far	; $01:999F
.import CloseUpBgPalBanks: far	; $01:99FF
.import CloseUpBgPalPtrs: far	; $01:9A0F
.import CloseUpObjPalBanks: far	; $01:9A2F
.import CloseUpObjPalPtrs: far	; $01:9A3F
.import CloseUpSpriteBanks: far	; $01:9A5F
.import CloseUpSpritePtrs: far	; $01:9A6F
.import ScenarioIconX: far	; $01:9C00
.import ScenarioIconY: far	; $01:9C08
.import ScenarioCursorDpadDelta: far	; $01:9C10
.import TextScenario_ByTheRiverThis_Pointers: far	; $01:9C20
.import TextTutorial_BlackNest_Pointers: far	; $01:B18B
.import TextTutorial_River_Pointers: far	; $01:B1D7
.import MessagePaletteRows: far	; $01:C778
.import EncyclopediaPictureBanks: far	; $01:C796
.import EncyclopediaPicturePtrs: far	; $01:C7B4
.import TextEncyclopedia_SimantIsBasedOn_Pointers: far	; $01:C7F0
.import SurfaceOccupantColours: far	; $01:EB2F
.import OverviewTerrainColours: far	; $01:EB4F
.import BlackNestTerrainColours: far	; $01:EC4F
.import RedNestTerrainColours: far	; $01:EC67
.import OccupantTiles: far	; $01:EC7F
.import SurfaceTerrainTiles: far	; $01:ED7F
.import NestTerrainTiles: far	; $01:EE7F
.import OverviewBorderTiles: far	; $01:EF41

; ----------------------------------------------------------------------------

; Routines in other banks (exported there)
.import BitmapPixelAddr: far, ClearBitmapBuffer: far, DrawHLine_2bpp: far, DrawLine: far
.import FillRect: far, Far_LzssDecompressUnchecked: far, Far_ResetFullGameState: far
.import Far_ResetLevelState: far, Far_SaveLoadYard: far, Far_SaveWriteYard: far
.import Far_SaveWriteYard2: far, PopDataBank: far, PrintWrappedText: far, PushDataBank7E: far
.import ResetActorSlots: far, Save_Checksum: far, SetBitmaskBytes: far
.import SetBitmaskBytes_SkipStore: far, SoundEntry_LoadSet: far, SoundEntry_UploadDriver: far
.import SpawnActor: far, UpdateActors: far

; Used by banks $02-$04
.export JmpFatalError: far, JmpPlaySfx3IfIdle: far, JmpPlaySfx3Long: far, Mode7_ScaledCos: far, Mode7_ScaledSin: far
.export Mode7_SetMatrix: far, Mode7_SetScaleMatrix: far, Mode7_SetScaleY: far, Mode7_SetZoom: far, Mode7_SetZoomTilted: far
.export Mode7_UpdateView: far, PlaySfx2: far, PlaySfx3: far, QueuePaletteRow: far
.import SurfaceMapBanks: far, SurfaceMapPtrs: far, TerrainTableBanks: far, TerrainTablePtrs: far	; $04:FF00-$04:FF4F
.import MetatileTableBanks: far, MetatileTablePtrs: far, MetatileTable9: far	; $04:FF60-$04:FF8F, $04:F200
