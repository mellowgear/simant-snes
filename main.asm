.include "includes.asm"
.include "gfx/exports.inc"

; Bank $00 routines called from banks $02-$04 (exported by home/symbols.asm)
.import JmpFatalError: far, JmpPlaySfx3IfIdle: far, JmpPlaySfx3Long: far, Mode7_ScaledCos: far
.import Mode7_ScaledSin: far, Mode7_SetMatrix: far, Mode7_SetScaleMatrix: far, Mode7_SetScaleY: far
.import Mode7_SetZoom: far, Mode7_SetZoomTilted: far, Mode7_UpdateView: far, PlaySfx2: far
.import PlaySfx3: far, QueuePaletteRow: far

; Banks $01-$1F, one segment per LoROM bank (layout.cfg). Compressed graphics are built from gfx/; streams are
; packed back to back, and one that runs across a bank boundary is split into two .incbin slices.
.include "data/bank01.asm"


.segment "BANK02"
.scope Bank02
.include "engine/bank02.asm"
.endscope

.segment "BANK03"
.scope Bank03
.include "engine/bank03.asm"
.endscope

.segment "BANK04"
.scope Bank04
.include "engine/bank04.asm"
.endscope
	.incbin "data/unused/filler_04DDA3.bin"	; $04:DDA3
.include "data/maps/surface_maps.asm"
.export SurfaceMapBanks: far, SurfaceMapPtrs: far, TerrainTableBanks: far, TerrainTablePtrs: far	; used by home/overview.asm
.export MetatileTableBanks: far, MetatileTablePtrs: far, MetatileTable9: far

.segment "BANK05"
EncyclopediaIntroduction1Gfx:
	.incbin "build/gfx/encyclopedia/introduction_1.4bpp.lz"	; $05:8000
EncyclopediaIntroduction2Gfx:
	.incbin "build/gfx/encyclopedia/introduction_2.4bpp.lz"	; $05:88E4
EncyclopediaIntroduction3Gfx:
	.incbin "build/gfx/encyclopedia/introduction_3.4bpp.lz"	; $05:9238
EncyclopediaIntroduction4Gfx:
	.incbin "build/gfx/encyclopedia/introduction_4.4bpp.lz"	; $05:9D39
EncyclopediaIntroduction5Gfx:
	.incbin "build/gfx/encyclopedia/introduction_5.4bpp.lz"	; $05:A76E
EncyclopediaIntroduction6Gfx:
	.incbin "build/gfx/encyclopedia/introduction_6.4bpp.lz"	; $05:B113
EncyclopediaAntLife1Gfx:
	.incbin "build/gfx/encyclopedia/ant_life_1.4bpp.lz"	; $05:BCD9
EncyclopediaAntLife2Gfx:
	.incbin "build/gfx/encyclopedia/ant_life_2.4bpp.lz"	; $05:C53A
EncyclopediaAntLife3Gfx:
	.incbin "build/gfx/encyclopedia/ant_life_3.4bpp.lz"	; $05:CB6E
EncyclopediaAntLife4Gfx:
	.incbin "build/gfx/encyclopedia/ant_life_4.4bpp.lz"	; $05:D29A
EncyclopediaAntLife5Gfx:
	.incbin "build/gfx/encyclopedia/ant_life_5.4bpp.lz"	; $05:DA5C
EncyclopediaAntLife6Gfx:
	.incbin "build/gfx/encyclopedia/ant_life_6.4bpp.lz"	; $05:E35D
EncyclopediaAntLife7Gfx:
	.incbin "build/gfx/encyclopedia/ant_life_7.4bpp.lz"	; $05:EA5C
EncyclopediaAntLife8Gfx:
	.incbin "build/gfx/encyclopedia/ant_life_8.4bpp.lz"	; $05:F433
EncyclopediaAntLife9Gfx:
	.incbin "build/gfx/encyclopedia/ant_life_9.4bpp.lz", $0, $1FF	; $05:FE01 (continues in the next bank)

.segment "BANK06"
	.incbin "build/gfx/encyclopedia/ant_life_9.4bpp.lz", $1FF, $58E	; $06:8000 (continued)
EncyclopediaAntLife10Gfx:
	.incbin "build/gfx/encyclopedia/ant_life_10.4bpp.lz"	; $06:858E
EncyclopediaAntLife11Gfx:
	.incbin "build/gfx/encyclopedia/ant_life_11.4bpp.lz"	; $06:8F96
EncyclopediaAntsAtHome1Gfx:
	.incbin "build/gfx/encyclopedia/ants_at_home_1.4bpp.lz"	; $06:97CF
EncyclopediaAntsAtHome2Gfx:
	.incbin "build/gfx/encyclopedia/ants_at_home_2.4bpp.lz"	; $06:A417
EncyclopediaAntsAtHome3Gfx:
	.incbin "build/gfx/encyclopedia/ants_at_home_3.4bpp.lz"	; $06:AE85
EncyclopediaAntsAndRelatives1Gfx:
	.incbin "build/gfx/encyclopedia/ants_and_relatives_1.4bpp.lz"	; $06:B3DD
EncyclopediaAntsAndRelatives2Gfx:
	.incbin "build/gfx/encyclopedia/ants_and_relatives_2.4bpp.lz"	; $06:BCD5
EncyclopediaAntsAndRelatives3Gfx:
	.incbin "build/gfx/encyclopedia/ants_and_relatives_3.4bpp.lz"	; $06:C4D6
EncyclopediaAntsAndRelatives4Gfx:
	.incbin "build/gfx/encyclopedia/ants_and_relatives_4.4bpp.lz"	; $06:C9AC
EncyclopediaAntsAndRelatives5Gfx:
	.incbin "build/gfx/encyclopedia/ants_and_relatives_5.4bpp.lz"	; $06:D47B
EncyclopediaAntsAndRelatives6Gfx:
	.incbin "build/gfx/encyclopedia/ants_and_relatives_6.4bpp.lz"	; $06:DB68
	.incbin "data/unused/filler_06E4FE.bin"	; $06:E4FE
TextFontGfx:	; $06:E600, 1bpp glyphs read by engine/ui/text.asm
	.incbin "build/gfx/font/text_font.1bpp"
	.incbin "data/unused/filler_06EE00.bin"	; $06:EE00

.segment "BANK07"
.include "data/palettes/palettes.asm"
BehaviorPanelTilemap:
	.incbin "build/gfx/tilemaps/behavior_panel.bin.lz"	; $07:B380
CastePanelTilemap:
	.incbin "build/gfx/tilemaps/caste_panel.bin.lz"	; $07:B671
TilemapsPanelBackgroundTilemap:
	.incbin "build/gfx/tilemaps/panel_background.bin.lz"	; $07:B975
TilemapsEvalMenuTilemap:
	.incbin "build/gfx/tilemaps/eval_menu.bin.lz"	; $07:BF2E
TilemapsScenarioSelectTilemap:
	.incbin "build/gfx/tilemaps/scenario_select.bin.lz"	; $07:C07A
House2Tilemap:
	.incbin "build/gfx/tilemaps/house_2.bin.lz"	; $07:C3DF
TilemapsHouseTilemap:
	.incbin "build/gfx/tilemaps/house.bin.lz"	; $07:C678
StatusAltTilemap:
	.incbin "build/gfx/tilemaps/status_alt_unknown.bin.lz"	; $07:C865
StatusTilemap:
	.incbin "build/gfx/tilemaps/status.bin.lz"	; $07:CA37
StatusAlt2Tilemap:
	.incbin "build/gfx/tilemaps/status_alt_2_unknown.bin.lz"	; $07:CBCE
Status2Tilemap:
	.incbin "build/gfx/tilemaps/status_2.bin.lz"	; $07:CD6B
MainMenuTilemap:
	.incbin "build/gfx/tilemaps/main_menu.bin.lz"	; $07:CF08
EncyclopediaTilemap:
	.incbin "build/gfx/tilemaps/encyclopedia.bin.lz"	; $07:D035
CaptionTextTilemap:
	.incbin "build/gfx/tilemaps/caption_text.bin.lz"	; $07:D5A6
CaptionTextAltTilemap:
	.incbin "build/gfx/tilemaps/caption_text_alt_unknown.bin.lz"	; $07:D6A2
TitleMountainsTilemap:
	.incbin "build/gfx/tilemaps/title_mountains.bin.lz"	; $07:D79E
EndingTheEndForestMapGfx:
	.incbin "build/gfx/ending/the_end_forest_map.4bpp.lz"	; $07:DBED
TitleLogoTilemap:
	.incbin "build/gfx/tilemaps/title_logo.bin.lz"	; $07:E070
IntroSunburstTilemap:
	.incbin "build/gfx/tilemaps/intro_sunburst.bin.lz"	; $07:E339
IntroGrassTilemap:
	.incbin "build/gfx/tilemaps/intro_grass.bin.lz"	; $07:E6E9
WinGrassTilemap:
	.incbin "build/gfx/tilemaps/win_grass.bin.lz"	; $07:EBB2
IntroSoilTilemap:
	.incbin "build/gfx/tilemaps/intro_soil.bin.lz"	; $07:EEAE
Ending1Tilemap:
	.incbin "build/gfx/tilemaps/ending_fence_yard.bin.lz"	; $07:F27A
Ending2Tilemap:
	.incbin "build/gfx/tilemaps/ending_house_on_hill.bin.lz"	; $07:F66A
Ending3Tilemap:
	.incbin "build/gfx/tilemaps/ending_ant_swarm.bin.lz"	; $07:FA58
	.incbin "data/unused/filler_07FF43.bin"	; $07:FF43

; Banks $08-$0B: sound (audio.asm); here only what is not sound yet.
.segment "BANK08_CODE"
.scope Bank08
.include "engine/bank08.asm"
.endscope
.segment "BANK08_TAIL"
	.incbin "data/unused/filler_08F4FC.bin"	; $08:F4FC
.segment "BANK0B_GAP"
	.incbin "data/unused/filler_0BDBFF.bin"	; $0B:DBFF
.segment "BANK0B_TAIL"
	.incbin "data/unused/filler_0BFD07.bin"	; $0B:FD07





.segment "BANK10"
FontGfx:
	.incbin "build/gfx/font/font.4bpp.lz"	; $10:8000
FontSmallGfx:
	.incbin "build/gfx/font/font_small.4bpp.lz"	; $10:8AE3
SpritesAntsGfx:
	.incbin "build/gfx/sprites/ants.4bpp.lz"	; $10:93A4
CloseupAntsGfx:
	.incbin "build/gfx/game/closeup_ants.4bpp.lz"	; $10:A590
CloseupObjectsGfx:
	.incbin "build/gfx/game/closeup_objects.4bpp.lz"	; $10:B76A
CloseupTerrainGfx:
	.incbin "build/gfx/game/closeup_terrain.4bpp.lz"	; $10:C57D
Level6Surface1Gfx:
	.incbin "build/gfx/tilesets/level6_surface_1.4bpp.lz"	; $10:D58D
Level6Surface2Gfx:
	.incbin "build/gfx/tilesets/level6_surface_2.4bpp.lz", $0, $C97	; $10:F369 (continues in the next bank)

.segment "BANK11"
	.incbin "build/gfx/tilesets/level6_surface_2.4bpp.lz", $C97, $EFC	; $11:8000 (continued)
Level6Surface3Gfx:
	.incbin "build/gfx/tilesets/level6_surface_3.4bpp.lz"	; $11:8EFC
Level5Surface1Gfx:
	.incbin "build/gfx/tilesets/level5_surface_1.4bpp.lz"	; $11:A8F4
Level5Surface2Gfx:
	.incbin "build/gfx/tilesets/level5_surface_2.4bpp.lz"	; $11:BA9B
Level5Surface3Gfx:
	.incbin "build/gfx/tilesets/level5_surface_3.4bpp.lz"	; $11:D095
Level8Surface1Gfx:
	.incbin "build/gfx/tilesets/level8_surface_1.4bpp.lz"	; $11:E565
Level8Surface2Gfx:
	.incbin "build/gfx/tilesets/level8_surface_2.4bpp.lz", $0, $47A	; $11:FB86 (continues in the next bank)

.segment "BANK12"
	.incbin "build/gfx/tilesets/level8_surface_2.4bpp.lz", $47A, $1747	; $12:8000 (continued)
Level8Surface3Gfx:
	.incbin "build/gfx/tilesets/level8_surface_3.4bpp.lz"	; $12:9747
Level7Surface1Gfx:
	.incbin "build/gfx/tilesets/level7_surface_1.4bpp.lz"	; $12:ADCB
Level7Surface2Gfx:
	.incbin "build/gfx/tilesets/level7_surface_2.4bpp.lz"	; $12:C662
Level7Surface3Gfx:
	.incbin "build/gfx/tilesets/level7_surface_3.4bpp.lz"	; $12:DD8B
Level4Surface1Gfx:
	.incbin "build/gfx/tilesets/level4_surface_1.4bpp.lz"	; $12:F53A
Level4Surface2Gfx:
	.incbin "build/gfx/tilesets/level4_surface_2.4bpp.lz", $0, $1AF	; $12:FE51 (continues in the next bank)

.segment "BANK13"
	.incbin "build/gfx/tilesets/level4_surface_2.4bpp.lz", $1AF, $F82	; $13:8000 (continued)
Level4Surface3Gfx:
	.incbin "build/gfx/tilesets/level4_surface_3.4bpp.lz"	; $13:8F82
Level3Surface1Gfx:
	.incbin "build/gfx/tilesets/level3_surface_1.4bpp.lz"	; $13:A0CF
Level3Surface2Gfx:
	.incbin "build/gfx/tilesets/level3_surface_2.4bpp.lz"	; $13:B9A8
Level3Surface3Gfx:
	.incbin "build/gfx/tilesets/level3_surface_3.4bpp.lz"	; $13:CDC8
Level1Surface1Gfx:
	.incbin "build/gfx/tilesets/level1_surface_1.4bpp.lz", $0, $164B	; $13:E9B5 (continues in the next bank)

.segment "BANK14"
	.incbin "build/gfx/tilesets/level1_surface_1.4bpp.lz", $164B, $3E9	; $14:8000 (continued)
Level1Surface2Gfx:
	.incbin "build/gfx/tilesets/level1_surface_2.4bpp.lz"	; $14:83E9
Level1Surface3Gfx:
	.incbin "build/gfx/tilesets/level1_surface_3.4bpp.lz"	; $14:97F0
Level2Surface1Gfx:
	.incbin "build/gfx/tilesets/level2_surface_1.4bpp.lz"	; $14:A947
Level2Surface2Gfx:
	.incbin "build/gfx/tilesets/level2_surface_2.4bpp.lz"	; $14:C363
Level2Surface3Gfx:
	.incbin "build/gfx/tilesets/level2_surface_3.4bpp.lz"	; $14:DEFE
SpritesLevel6SurfaceGfx:
	.incbin "build/gfx/sprites/level6_surface.4bpp.lz", $0, $57B	; $14:FA85 (continues in the next bank)

.segment "BANK15"
	.incbin "build/gfx/sprites/level6_surface.4bpp.lz", $57B, $927	; $15:8000 (continued)
SpritesLevel5SurfaceGfx:
	.incbin "build/gfx/sprites/level5_surface.4bpp.lz"	; $15:8927
SpritesLevel8SurfaceGfx:
	.incbin "build/gfx/sprites/level8_surface.4bpp.lz"	; $15:9776
SpritesLevel7SurfaceGfx:
	.incbin "build/gfx/sprites/level7_surface.4bpp.lz"	; $15:A2B1
SpritesLevel4SurfaceGfx:
	.incbin "build/gfx/sprites/level4_surface.4bpp.lz"	; $15:ACF1
SpritesLevel3SurfaceGfx:
	.incbin "build/gfx/sprites/level3_surface.4bpp.lz"	; $15:BBA8
SpritesLevel1SurfaceGfx:
	.incbin "build/gfx/sprites/level1_surface.4bpp.lz"	; $15:CCAB
SpritesLevel2SurfaceGfx:
	.incbin "build/gfx/sprites/level2_surface.4bpp.lz"	; $15:D897
SpritesYardSurfaceGfx:
	.incbin "build/gfx/sprites/yard_surface.4bpp.lz"	; $15:E0F2
ViewIconsGfx:
	.incbin "build/gfx/game/view_icons.4bpp.lz"	; $15:E9E0
YardSurface1Gfx:
	.incbin "build/gfx/tilesets/yard_surface_1.4bpp.lz", $0, $F44	; $15:F0BC (continues in the next bank)

.segment "BANK16"
	.incbin "build/gfx/tilesets/yard_surface_1.4bpp.lz", $F44, $886	; $16:8000 (continued)
YardSurface2Gfx:
	.incbin "build/gfx/tilesets/yard_surface_2.4bpp.lz"	; $16:8886
TitleImagineerLogoGfx:
	.incbin "build/gfx/title/imagineer_logo.4bpp.lz"	; $16:9AC5
TitleMaxisLogoGfx:
	.incbin "build/gfx/title/maxis_logo.4bpp.lz"	; $16:9D63
MenusIconsGfx:
	.incbin "build/gfx/menus/icons.4bpp.lz"	; $16:A16F
WinMatingFlightGfx:
	.incbin "build/gfx/win/mating_flight.4bpp.lz"	; $16:AE3B
TitleTitleAntGfx:
	.incbin "build/gfx/title/title_ant.4bpp.lz"	; $16:CBF3
WinCloudsGfx:
	.incbin "build/gfx/win/clouds.4bpp.lz"	; $16:D56A
PanelsPanelTextGfx:
	.incbin "build/gfx/panels/panel_text.4bpp.lz"	; $16:E371
PanelsPanelBackgroundGfx:
	.incbin "build/gfx/panels/panel_background.4bpp.lz"	; $16:F76C
EvaluationEvalMenuGfx:
	.incbin "build/gfx/evaluation/eval_menu.4bpp.lz"	; $16:FD89
PanelsBehaviorAntsGfx:
	.incbin "build/gfx/panels/behavior_ants.4bpp.lz", $0, $114	; $16:FEEC (continues in the next bank)

.segment "BANK17"
	.incbin "build/gfx/panels/behavior_ants.4bpp.lz", $114, $F2F	; $17:8000 (continued)
PanelsBehaviorAnts2Gfx:
	.incbin "build/gfx/panels/behavior_ants_2.4bpp.lz"	; $17:8F2F
PanelsCasteAntsGfx:
	.incbin "build/gfx/panels/caste_ants.4bpp.lz"	; $17:A03E
PanelsCasteAnts2Gfx:
	.incbin "build/gfx/panels/caste_ants_2.4bpp.lz"	; $17:B1E9
EvaluationHouseGfx:
	.incbin "build/gfx/evaluation/house.4bpp.lz"	; $17:C13E
EvaluationHouseRoofGfx:
	.incbin "build/gfx/evaluation/house_roof.4bpp.lz"	; $17:CE27
SpritesHumansDogsGfx:
	.incbin "build/gfx/sprites/humans_dogs.4bpp.lz"	; $17:D474
SpritesHumansWalkingGfx:
	.incbin "build/gfx/sprites/humans_walking.4bpp.lz"	; $17:E0AE
MenusWindowGfx:
	.incbin "build/gfx/menus/window.4bpp.lz"	; $17:EE4F
EvaluationStatusTextGfx:
	.incbin "build/gfx/evaluation/status_text.4bpp.lz"	; $17:F3F9
EncyclopediaBackgroundGfx:
	.incbin "build/gfx/encyclopedia/background.4bpp.lz", $0, $633	; $17:F9CD (continues in the next bank)

.segment "BANK18"
	.incbin "build/gfx/encyclopedia/background.4bpp.lz", $633, $1E59	; $18:8000 (continued)
EventPictures1Gfx:
	.incbin "build/gfx/game/event_pictures_1.4bpp.lz"	; $18:9E59
EventPictures2Gfx:
	.incbin "build/gfx/game/event_pictures_2.4bpp.lz"	; $18:B862
EventPictures3Gfx:
	.incbin "build/gfx/game/event_pictures_3.4bpp.lz"	; $18:CD29
MenusScenarioSelectGfx:
	.incbin "build/gfx/menus/scenario_select.4bpp.lz"	; $18:E7BA
MenusCursorBalloonGfx:
	.incbin "build/gfx/menus/cursor_balloon.4bpp.lz"	; $18:FA91
IntroCaptionTilesGfx:
	.incbin "build/gfx/intro/caption_tiles.4bpp.lz"	; $18:FF8A
TitleMountainsGfx:
	.incbin "build/gfx/title/mountains.4bpp.lz", $0, $62	; $18:FF9E (continues in the next bank)

.segment "BANK19"
	.incbin "build/gfx/title/mountains.4bpp.lz", $62, $29C9	; $19:8000 (continued)
TitleSimantLogoGfx:
	.incbin "build/gfx/title/simant_logo.4bpp.lz"	; $19:A9C9
EndingTheEndForestGfx:
	.incbin "build/gfx/ending/the_end_forest.4bpp.lz"	; $19:B02F
EndingTheEndGfx:
	.incbin "build/gfx/ending/the_end.4bpp.lz"	; $19:E43C
WinGiantAntGfx:
	.incbin "build/gfx/win/giant_ant.4bpp.lz"	; $19:E91E
WinGiantAntWingsGfx:
	.incbin "build/gfx/win/giant_ant_wings.4bpp.lz"	; $19:F495
IntroSunburstGfx:
	.incbin "build/gfx/intro/sunburst.4bpp.lz", $0, $3BC	; $19:FC44 (continues in the next bank)

.segment "BANK1A"
	.incbin "build/gfx/intro/sunburst.4bpp.lz", $3BC, $662	; $1A:8000 (continued)
IntroGrassAntsGfx:
	.incbin "build/gfx/intro/grass_ants.4bpp.lz"	; $1A:8662
IntroAntSilhouettesGfx:
	.incbin "build/gfx/intro/ant_silhouettes.4bpp.lz"	; $1A:9091
IntroGrassGfx:
	.incbin "build/gfx/intro/grass.4bpp.lz"	; $1A:9F31
IntroWingedAntsGfx:
	.incbin "build/gfx/intro/winged_ants.4bpp.lz"	; $1A:B7E3
IntroYardMode7Gfx:
	.incbin "build/gfx/intro/yard_mode7.m7.lz"	; $1A:C25C
WinGrassGfx:
	.incbin "build/gfx/win/grass.4bpp.lz"	; $1A:DD84
WinWingedAntGfx:
	.incbin "build/gfx/win/winged_ant.4bpp.lz", $0, $B0F	; $1A:F4F1 (continues in the next bank)

.segment "BANK1B"
	.incbin "build/gfx/win/winged_ant.4bpp.lz", $B0F, $447	; $1B:8000 (continued)
IntroWingMode7Gfx:
	.incbin "build/gfx/intro/wing_mode7.m7.lz"	; $1B:8447
IntroSoilGfx:
	.incbin "build/gfx/intro/soil.4bpp.lz"	; $1B:A1C4
IntroQueenGfx:
	.incbin "build/gfx/intro/queen.4bpp.lz"	; $1B:BCA8
EndingFenceYardGfx:
	.incbin "build/gfx/ending/fence_yard.4bpp.lz"	; $1B:C487
EndingFleeingHumansGfx:
	.incbin "build/gfx/ending/fleeing_humans.4bpp.lz"	; $1B:E73B
EndingFenceYardBushesGfx:
	.incbin "build/gfx/ending/fence_yard_bushes.4bpp.lz"	; $1B:F319
EndingHouseOnHillGfx:
	.incbin "build/gfx/ending/house_on_hill.4bpp.lz", $0, $569	; $1B:FA97 (continues in the next bank)

.segment "BANK1C"
	.incbin "build/gfx/ending/house_on_hill.4bpp.lz", $569, $1901	; $1C:8000 (continued)
EndingHouseDarkenMasksSmallGfx:
	.incbin "build/gfx/ending/house_darken_masks_small.4bpp.lz"	; $1C:9901
EndingHouseDarkenMasksGfx:
	.incbin "build/gfx/ending/house_darken_masks.4bpp.lz"	; $1C:9F44
EndingAntSwarmGfx:
	.incbin "build/gfx/ending/ant_swarm.4bpp.lz"	; $1C:A856
EndingGiantAntsGfx:
	.incbin "build/gfx/ending/giant_ants.4bpp.lz"	; $1C:E2D6
EndingGiantAntsFrontGfx:
	.incbin "build/gfx/ending/giant_ants_front.4bpp.lz"	; $1C:EFCC
EndingWinterNightGfx:
	.incbin "build/gfx/ending/winter_night.4bpp.lz", $0, $7CC	; $1C:F834 (continues in the next bank)

.segment "BANK1D"
	.incbin "build/gfx/ending/winter_night.4bpp.lz", $7CC, $1F47	; $1D:8000 (continued)
EndingFallingSnowGfx:
	.incbin "build/gfx/ending/falling_snow.4bpp.lz"	; $1D:9F47
UnknownData_1DA5AD:	; unreferenced, see data/unused/README.md
	.incbin "data/unused/unknown_1DA5AD.bin", 0, $5A53	; $1D:A5AD (continues in the next bank)

.segment "BANK1E"
	.incbin "data/unused/unknown_1DA5AD.bin", $5A53, $7400	; $1E:8000 (continued)
Ending4Tilemap:
	.incbin "build/gfx/tilemaps/ending_winter_night.bin.lz"	; $1E:F400
TilemapsMaxisLogoTilemap:
	.incbin "build/gfx/tilemaps/maxis_logo.bin.lz"	; $1E:FA24
TilemapsImagineerLogoTilemap:
	.incbin "build/gfx/tilemaps/imagineer_logo.bin.lz"	; $1E:FBFA
	.incbin "data/unused/unused_1EFDF9.bin"	; $1E:FDF9

.segment "BANK1F"
SpiderGfx:	; $1F:8000, 16 frames x 4 chunks of $200, streamed by NmiUploadTileChunk
	.incbin "build/gfx/sprites/spider.4bpp"
