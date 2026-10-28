; Surface maps (bank $04 tables + banks $0C-$0F). Indexed by the map number $0296 (see $00:D798 for the
; level -> map order). A surface map is 128x64 bytes of metatile numbers, one per 16x16-px close-up cell.
;   * TerrainTables: metatile -> terrain code; $00:EB58 builds the terrain map $7F6000 from it at level start.
;   * MetatileTables: metatile -> BG tilemap word (BG in 16x16-tile mode: one word per cell); $00:E7D6 draws
;     the visible 16x12 cells around the camera into the tilemap buffer $7E1000.
; Maps 8-10 share table set 8; maps 11-15 (Full Game house sections) share set 4 with map 4 (level 4, indoors).


.segment "BANK04"

MetatileTables:	; $04:E000, 10 x 512 bytes (table 9 is unused)
MetatileTable0:	.incbin "data/maps/metatiles_0.bin"
MetatileTable1:	.incbin "data/maps/metatiles_1.bin"
MetatileTable2:	.incbin "data/maps/metatiles_2.bin"
MetatileTable3:	.incbin "data/maps/metatiles_3.bin"
MetatileTable4:	.incbin "data/maps/metatiles_4.bin"
MetatileTable5:	.incbin "data/maps/metatiles_5.bin"
MetatileTable6:	.incbin "data/maps/metatiles_6.bin"
MetatileTable7:	.incbin "data/maps/metatiles_7.bin"
MetatileTable8:	.incbin "data/maps/metatiles_8.bin"
MetatileTable9:	.incbin "data/maps/metatiles_9.bin"
TerrainTables:	; $04:F400, 9 x 256 bytes
TerrainTable0:	.incbin "data/maps/terrain_0.bin"
TerrainTable1:	.incbin "data/maps/terrain_1.bin"
TerrainTable2:	.incbin "data/maps/terrain_2.bin"
TerrainTable3:	.incbin "data/maps/terrain_3.bin"
TerrainTable4:	.incbin "data/maps/terrain_4.bin"
TerrainTable5:	.incbin "data/maps/terrain_5.bin"
TerrainTable6:	.incbin "data/maps/terrain_6.bin"
TerrainTable7:	.incbin "data/maps/terrain_7.bin"
TerrainTable8:	.incbin "data/maps/terrain_8.bin"
	.incbin "data/unused/filler_04FD00.bin"	; $04:FD00

SurfaceMapBanks:	; $04:FF00
	.byte ^SurfaceMap00, ^SurfaceMap01, ^SurfaceMap02, ^SurfaceMap03, ^SurfaceMap04, ^SurfaceMap05, ^SurfaceMap06, ^SurfaceMap07, ^SurfaceMap08, ^SurfaceMap09, ^SurfaceMap10, ^SurfaceMap11, ^SurfaceMap12, ^SurfaceMap13, ^SurfaceMap14, ^SurfaceMap15
SurfaceMapPtrs:	; $04:FF10
	.word .loword(SurfaceMap00), .loword(SurfaceMap01), .loword(SurfaceMap02), .loword(SurfaceMap03), .loword(SurfaceMap04), .loword(SurfaceMap05), .loword(SurfaceMap06), .loword(SurfaceMap07), .loword(SurfaceMap08), .loword(SurfaceMap09), .loword(SurfaceMap10), .loword(SurfaceMap11), .loword(SurfaceMap12), .loword(SurfaceMap13), .loword(SurfaceMap14), .loword(SurfaceMap15)
TerrainTableBanks:	; $04:FF30
	.byte ^TerrainTable0, ^TerrainTable1, ^TerrainTable2, ^TerrainTable3, ^TerrainTable4, ^TerrainTable5, ^TerrainTable6, ^TerrainTable7, ^TerrainTable8, ^TerrainTable8, ^TerrainTable8, ^TerrainTable4, ^TerrainTable4, ^TerrainTable4, ^TerrainTable4, ^TerrainTable4
TerrainTablePtrs:	; $04:FF40
	.word .loword(TerrainTable0), .loword(TerrainTable1), .loword(TerrainTable2), .loword(TerrainTable3), .loword(TerrainTable4), .loword(TerrainTable5), .loword(TerrainTable6), .loword(TerrainTable7), .loword(TerrainTable8), .loword(TerrainTable8), .loword(TerrainTable8), .loword(TerrainTable4), .loword(TerrainTable4), .loword(TerrainTable4), .loword(TerrainTable4), .loword(TerrainTable4)
MetatileTableBanks:	; $04:FF60
	.byte ^MetatileTable0, ^MetatileTable1, ^MetatileTable2, ^MetatileTable3, ^MetatileTable4, ^MetatileTable5, ^MetatileTable6, ^MetatileTable7, ^MetatileTable8, ^MetatileTable8, ^MetatileTable8, ^MetatileTable4, ^MetatileTable4, ^MetatileTable4, ^MetatileTable4, ^MetatileTable4
MetatileTablePtrs:	; $04:FF70
	.word .loword(MetatileTable0), .loword(MetatileTable1), .loword(MetatileTable2), .loword(MetatileTable3), .loword(MetatileTable4), .loword(MetatileTable5), .loword(MetatileTable6), .loword(MetatileTable7), .loword(MetatileTable8), .loword(MetatileTable8), .loword(MetatileTable8), .loword(MetatileTable4), .loword(MetatileTable4), .loword(MetatileTable4), .loword(MetatileTable4), .loword(MetatileTable4)
	.incbin "data/unused/filler_04FF90.bin"	; $04:FF90

.segment "BANK0C"
SurfaceMap00:	.incbin "data/maps/surface_00.bin"	; $0C:8000
SurfaceMap01:	.incbin "data/maps/surface_01.bin"	; $0C:A000
SurfaceMap02:	.incbin "data/maps/surface_02.bin"	; $0C:C000
SurfaceMap03:	.incbin "data/maps/surface_03.bin"	; $0C:E000

.segment "BANK0D"
SurfaceMap04:	.incbin "data/maps/surface_04.bin"	; $0D:8000
SurfaceMap05:	.incbin "data/maps/surface_05.bin"	; $0D:A000
SurfaceMap06:	.incbin "data/maps/surface_06.bin"	; $0D:C000
SurfaceMap07:	.incbin "data/maps/surface_07.bin"	; $0D:E000

.segment "BANK0E"
SurfaceMap08:	.incbin "data/maps/surface_08.bin"	; $0E:8000
SurfaceMap09:	.incbin "data/maps/surface_09.bin"	; $0E:A000
SurfaceMap10:	.incbin "data/maps/surface_10.bin"	; $0E:C000
SurfaceMap11:	.incbin "data/maps/surface_11.bin"	; $0E:E000

.segment "BANK0F"
SurfaceMap12:	.incbin "data/maps/surface_12.bin"	; $0F:8000
SurfaceMap13:	.incbin "data/maps/surface_13.bin"	; $0F:A000
SurfaceMap14:	.incbin "data/maps/surface_14.bin"	; $0F:C000
SurfaceMap15:	.incbin "data/maps/surface_15.bin"	; $0F:E000
