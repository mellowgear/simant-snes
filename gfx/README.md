# Graphics

Every LZ-compressed graphic in the ROM, in ROM order. PNGs are indexed (colour indices exact; the embedded
palette is only for viewing). Tile maps are 2 KB 32x32 BG maps. A `_unknown` suffix marks a guessed name.

| file | ROM | bytes | format | what it shows |
|---|---|---|---|---|
| `title/maxis_logo.png` | $16:9D63 | 3328 | 4bpp | Maxis logo tiles (boot) |
| `tilemaps/maxis_logo.bin` | $1E:FA24 | 2048 | tile map | Maxis logo tile map |
| `font/font.png` | $10:8000 | 8192 | 4bpp | main font: ASCII, hiragana, katakana, gauges; loaded with nearly every screen |
| `font/text_font.png` | $06:E600 | 2048 | 1bpp | bitmap-text font, 256 glyphs, plotted pixel by pixel by DrawChar (engine/ui/text.asm) |
| `sprites/spider.png` | $1F:8000 | 32768 | 4bpp | spider animation: 16 frames of 4 x $200 bytes, streamed to VRAM $4800 by NmiUploadTileChunk |
| `title/mountains.png` | $18:FF9E | 13600 | 4bpp | mountain/cloud backdrop of the title screen and the intro "fly away" scene; also referenced by ending code ($00:B9AE) |
| `tilemaps/title_mountains.bin` | $07:D79E | 2048 | tile map | tile map for title/mountains |
| `title/simant_logo.png` | $19:A9C9 | 4096 | 4bpp | SimAnt logo + copyright text tiles of the title screen |
| `tilemaps/title_logo.bin` | $07:E070 | 2048 | tile map | title logo/copyright tile map |
| `title/title_ant.png` | $16:CBF3 | 8192 | 4bpp | green ant + grass art loaded with the title screen and again for the scenario win cutscene (not visible in the kept title shots) |
| `intro/grass.png` | $1A:9F31 | 8960 | 4bpp | intro scene 1: tall grass with ants (also scene 3) |
| `tilemaps/intro_grass.bin` | $07:E6E9 | 2048 | tile map | tile map for intro/grass |
| `tilemaps/caption_text.bin` | $07:D5A6 | 2048 | tile map | caption/text layer map shared by all intro and win-cutscene scenes |
| `intro/grass_ants.png` | $1A:8662 | 8192 | 4bpp | foreground ants/leaf layer of intro grass scenes |
| `intro/sunburst.png` | $19:FC44 | 5280 | 4bpp | intro scene 2: sun rays over ant silhouettes |
| `tilemaps/intro_sunburst.bin` | $07:E339 | 2048 | tile map | tile map for intro/sunburst |
| `intro/ant_silhouettes.png` | $1A:9091 | 8192 | 4bpp | big ant-head silhouettes in the sunburst scene |
| `intro/winged_ants.png` | $1A:B7E3 | 8192 | 4bpp | winged males/females ("mating flight" caption) |
| `intro/yard_mode7.png` | $1A:C25C | 32768 | Mode 7 | Mode 7 dirt yard with house (intro, win cutscene start) |
| `intro/soil.png` | $1B:A1C4 | 7488 | 4bpp | intro soil/grass cross-section ("Soon after the flight...") |
| `tilemaps/intro_soil.bin` | $07:EEAE | 2048 | tile map | tile map for intro/soil |
| `intro/caption_tiles.png` | $18:FF8A | 96 | 4bpp | 3 blank/filler tiles for the caption layer |
| `intro/queen.png` | $1B:BCA8 | 8192 | 4bpp | new queen sprites (walking, shedding wings, digging) |
| `intro/wing_mode7.png` | $1B:8447 | 32768 | Mode 7 | Mode 7 shed wing close-up |
| `menus/icons.png` | $16:A16F | 8192 | 4bpp | UI icon sheet (tool icons, map ball, ants) loaded with every menu/game screen |
| `menus/window.png` | $17:EE4F | 8192 | 4bpp | menu window frames / title bar ("Status" etc.); main menu and status screen |
| `tilemaps/main_menu.bin` | $07:CF08 | 2048 | tile map | main menu tile map |
| `font/font_small.png` | $10:8AE3 | 4096 | 4bpp | second (yellow) text font, loaded with every menu/game screen |
| `encyclopedia/background.png` | $17:F9CD | 17856 | 4bpp | Ant Encyclopedia title/background art |
| `tilemaps/encyclopedia.bin` | $07:D035 | 2048 | tile map | Ant Encyclopedia tile map |
| `sprites/humans_dogs.png` | $17:D474 | 8192 | 4bpp | humans, dogs and HUD bits; loaded for the encyclopedia and the House screen |
| `menus/scenario_select.png` | $18:E7BA | 6592 | 4bpp | scenario select level pictures 1-8 |
| `tilemaps/scenario_select.bin` | $07:C07A | 2048 | tile map | scenario select tile map |
| `menus/cursor_balloon.png` | $18:FA91 | 8192 | 4bpp | hand cursor and message balloon |
| `game/closeup_terrain.png` | $10:C57D | 8192 | 4bpp | in-game close-up terrain textures (surface/nest) |
| `game/closeup_ants.png` | $10:A590 | 8192 | 4bpp | in-game close-up layer (loaded after closeup_terrain) |
| `game/closeup_objects.png` | $10:B76A | 8192 | 4bpp | in-game close-up layer; also loaded to $7E3000 with overview |
| `sprites/ants.png` | $10:93A4 | 8192 | 4bpp | ant/egg/larva/food sprites (all colonies) |
| `game/view_icons.png` | $15:E9E0 | 8192 | 4bpp | map/overview view icons (nest/house markers, cocoon) |
| `panels/panel_text.png` | $16:E371 | 16384 | 4bpp | Behavior/Caste control panel text (Forage Nurse Dig, Breeders Workers Soldiers, digits) |
| `tilemaps/behavior_panel.bin` | $07:B380 | 2048 | tile map | Behavior Control panel map |
| `panels/panel_background.png` | $16:F76C | 5088 | 4bpp | shaded panel background (behavior + caste) |
| `tilemaps/panel_background.bin` | $07:B975 | 2048 | tile map | panel background map (behavior + caste) |
| `panels/behavior_ants.png` | $16:FEEC | 8192 | 4bpp | behavior panel ant cartoons; also loaded by the evaluation menu |
| `panels/behavior_ants_2.png` | $17:8F2F | 8192 | 4bpp | behavior panel ant cartoons (part 2) |
| `tilemaps/caste_panel.bin` | $07:B671 | 2048 | tile map | Caste Control panel map |
| `panels/caste_ants.png` | $17:A03E | 8192 | 4bpp | caste panel ants/eggs |
| `panels/caste_ants_2.png` | $17:B1E9 | 8192 | 4bpp | caste panel ants (part 2) |
| `evaluation/eval_menu.png` | $16:FD89 | 1280 | 4bpp | evaluation menu text (History / Status / House) |
| `tilemaps/eval_menu.bin` | $07:BF2E | 2048 | tile map | evaluation menu map |
| `evaluation/status_text.png` | $17:F3F9 | 8192 | 4bpp | Status screen text and digits |
| `tilemaps/status.bin` | $07:CA37 | 2048 | tile map | Status screen map |
| `tilemaps/status_2.bin` | $07:CD6B | 2048 | tile map | Status screen map (second layer) |
| `tilemaps/status_alt_unknown.bin` | $07:C865 | 2048 | tile map | not seen in play; code at $00:D0D9 sits beside the status-screen loads (alternate status map?) |
| `tilemaps/status_alt_2_unknown.bin` | $07:CBCE | 2048 | tile map | not seen in play; code at $00:D10C next to status loads |
| `evaluation/house_roof.png` | $17:CE27 | 3424 | 4bpp | House screen tiles (part 1) |
| `tilemaps/house.bin` | $07:C678 | 2048 | tile map | House screen map; reloaded for the population graph |
| `sprites/humans_walking.png` | $17:E0AE | 8192 | 4bpp | walking human sprites (house screen) |
| `evaluation/house.png` | $17:C13E | 6176 | 4bpp | House cut-away tiles |
| `tilemaps/house_2.bin` | $07:C3DF | 2048 | tile map | House screen map (second layer) |
| `win/giant_ant.png` | $19:E91E | 8192 | 4bpp | scenario-win cutscene: ant close-up |
| `win/mating_flight.png` | $16:AE3B | 16384 | 4bpp | scenario-win cutscene mating flight layer (unusual striped data) |
| `win/grass.png` | $1A:DD84 | 8224 | 4bpp | scenario-win cutscene grass stalks |
| `tilemaps/win_grass.bin` | $07:EBB2 | 2048 | tile map | map for win/grass |
| `win/winged_ant.png` | $1A:F4F1 | 8192 | 4bpp | winged ant sprite in the grass scene |
| `tilemaps/caption_text_alt_unknown.bin` | $07:D6A2 | 2048 | tile map | alternate caption map, loaded at $00:BB29 right after caption_text; not seen in play |
| `ending/the_end_forest.png` | $19:B02F | 16384 | 4bpp | THE END forest valley (debug FULL END/SCENARIO END) |
| `ending/the_end_forest_map.png` | $07:DBED | 1024 | 4bpp | tile map stored as a sheet, loaded with the forest |
| `ending/the_end.png` | $19:E43C | 8192 | 4bpp | "THE END" text |
| `ending/fence_yard.png` | $1B:C487 | 12160 | 4bpp | FULL END scene 1 background: sky, pine, power pole, fence |
| `tilemaps/ending_fence_yard.bin` | $07:F27A | 2048 | tile map | ending scene tile map |
| `ending/fleeing_humans.png` | $1B:E73B | 8192 | 4bpp | people and dog running (humans flee the ants, Full Game ending) |
| `ending/fence_yard_bushes.png` | $1B:F319 | 8192 | 4bpp | bush/tree tiles loaded with scene 1 |
| `ending/house_on_hill.png` | $1B:FA97 | 12224 | 4bpp | FULL END scene 2: storm clouds, house on a hill |
| `tilemaps/ending_house_on_hill.bin` | $07:F66A | 2048 | tile map | ending scene tile map |
| `ending/house_darken_masks_small.png` | $1C:9901 | 8192 | 4bpp | loaded in FULL END scene 2, no fire shown; sprite masks for actor $4D that darken the house in 8 steps |
| `ending/house_darken_masks.png` | $1C:9F44 | 8192 | 4bpp | second half of the $4D darken frames (VRAM $5000) |
| `ending/ant_swarm.png` | $1C:A856 | 16416 | 4bpp | black/red ant swarm (FULL END, GAME OVER) |
| `tilemaps/ending_ant_swarm.bin` | $07:FA58 | 2048 | tile map | ending scene tile map |
| `ending/giant_ants.png` | $1C:E2D6 | 8192 | 4bpp | big ants in the swarm scenes |
| `ending/giant_ants_front.png` | $1C:EFCC | 8192 | 4bpp | big ants, front view, swarm scenes |
| `ending/winter_night.png` | $1C:F834 | 16320 | 4bpp | SCENARIO END winter night scene |
| `tilemaps/ending_winter_night.bin` | $1E:F400 | 2048 | tile map | ending scene tile map |
| `ending/falling_snow.png` | $1D:9F47 | 8192 | 4bpp | falling stars/snowflakes in the winter scene |
| `encyclopedia/introduction_1.png` | $05:8000 | 6144 | 4bpp | Ant Encyclopedia picture, Introduction p1: whole ant, top view |
| `encyclopedia/introduction_2.png` | $05:88E4 | 6144 | 4bpp | Ant Encyclopedia picture, Introduction p2: ant body: head / thorax / abdomen labels |
| `encyclopedia/introduction_3.png` | $05:9238 | 6144 | 4bpp | Ant Encyclopedia picture, Introduction p3: head close-up: compound eye, antenna, mandible |
| `encyclopedia/introduction_4.png` | $05:9D39 | 6144 | 4bpp | Ant Encyclopedia picture, Introduction p4: eyes and antenna close-up |
| `encyclopedia/introduction_5.png` | $05:A76E | 6144 | 4bpp | Ant Encyclopedia picture, Introduction p5: leg and comb |
| `encyclopedia/introduction_6.png` | $05:B113 | 6144 | 4bpp | Ant Encyclopedia picture, Introduction p6: ant's stomach / community stomach |
| `encyclopedia/ant_life_1.png` | $05:BCD9 | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p1: ant with eggs (castes page; reused for SimAnt Strategy p5-6) |
| `encyclopedia/ant_life_2.png` | $05:C53A | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p2: worker (reused for Strategy p1-2) |
| `encyclopedia/ant_life_3.png` | $05:CB6E | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p3: soldier (reused for Strategy p4) |
| `encyclopedia/ant_life_4.png` | $05:D29A | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p4: winged male (reused for Strategy p3) |
| `encyclopedia/ant_life_5.png` | $05:DA5C | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p5: two ants touching antennae (communication) |
| `encyclopedia/ant_life_6.png` | $05:E35D | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p6: pheromone trail |
| `encyclopedia/ant_life_7.png` | $05:EA5C | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p7: two ants fighting |
| `encyclopedia/ant_life_8.png` | $05:F433 | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p8: ant tending aphids (secretion) |
| `encyclopedia/ant_life_9.png` | $05:FE01 | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p9: nurse ant carrying eggs |
| `encyclopedia/ant_life_10.png` | $06:858E | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p10: ants sharing food (crop) |
| `encyclopedia/ant_life_11.png` | $06:8F96 | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p11: ant carrying a seed |
| `encyclopedia/ants_at_home_1.png` | $06:97CF | 6144 | 4bpp | Ant Encyclopedia picture, Ants at Home p1: nest cross-section: entrance, queen ant, brood |
| `encyclopedia/ants_at_home_2.png` | $06:A417 | 6656 | 4bpp | Ant Encyclopedia picture, Ants at Home p2-3: life stages egg -> larva -> pupa (pages 2-3) |
| `encyclopedia/ants_at_home_3.png` | $06:AE85 | 6144 | 4bpp | Ant Encyclopedia picture, Ants at Home p4-5: colony stages F/E/R population graph (pages 4-5) |
| `encyclopedia/ants_and_relatives_1.png` | $06:B3DD | 6144 | 4bpp | Ant Encyclopedia picture, Ants & Relatives p1: bee |
| `encyclopedia/ants_and_relatives_2.png` | $06:BCD5 | 6144 | 4bpp | Ant Encyclopedia picture, Ants & Relatives p2: wasp |
| `encyclopedia/ants_and_relatives_3.png` | $06:C4D6 | 6144 | 4bpp | Ant Encyclopedia picture, Ants & Relatives p3: termite |
| `encyclopedia/ants_and_relatives_4.png` | $06:C9AC | 6144 | 4bpp | Ant Encyclopedia picture, Ants & Relatives p4: weaver ants with larva and thread |
| `encyclopedia/ants_and_relatives_5.png` | $06:D47B | 6144 | 4bpp | Ant Encyclopedia picture, Ants & Relatives p5: army ant |
| `encyclopedia/ants_and_relatives_6.png` | $06:DB68 | 6144 | 4bpp | Ant Encyclopedia picture, Ants & Relatives p6-7: leafcutter ant (pages 6-7) |
| `tilesets/level6_surface_1.png` | $10:D58D | 8192 | 4bpp | level 6 surface close-up tiles (1/3): gravel, potato-chip bag; bottle and glass shards; map 0 in $01:996F/$01:999F (tiles) |
| `tilesets/level6_surface_2.png` | $10:F369 | 8192 | 4bpp | level 6 surface close-up tiles (2/3): gravel, potato-chip bag; bottle and glass shards; map 0 in $01:996F/$01:999F (tiles) |
| `tilesets/level6_surface_3.png` | $11:8EFC | 8192 | 4bpp | level 6 surface close-up tiles (3/3): gravel, potato-chip bag; bottle and glass shards; map 0 in $01:996F/$01:999F (tiles) |
| `sprites/level6_surface.png` | $14:FA85 | 8192 | 4bpp | level 6 surface close-up sprites: insect larvae / nymph sprites; map 0 in $01:996F/$01:999F (sprites $01:9A5F/$01:9A6F) |
| `tilesets/level5_surface_1.png` | $11:A8F4 | 8192 | 4bpp | level 5 surface close-up tiles (1/3): pavement/grass pieces, picnic litter; chalk drawings on pavement; map 1 in $01:996F/$01:999F (tiles) |
| `tilesets/level5_surface_2.png` | $11:BA9B | 8192 | 4bpp | level 5 surface close-up tiles (2/3): pavement/grass pieces, picnic litter; chalk drawings on pavement; map 1 in $01:996F/$01:999F (tiles) |
| `tilesets/level5_surface_3.png` | $11:D095 | 8192 | 4bpp | level 5 surface close-up tiles (3/3): pavement/grass pieces, picnic litter; chalk drawings on pavement; map 1 in $01:996F/$01:999F (tiles) |
| `sprites/level5_surface.png` | $15:8927 | 8192 | 4bpp | level 5 surface close-up sprites: bees, wasps and wings; map 1 in $01:996F/$01:999F (sprites $01:9A5F/$01:9A6F) |
| `tilesets/level8_surface_1.png` | $11:E565 | 8192 | 4bpp | level 8 surface close-up tiles (1/3): maple leaves; leaves, pinecone, mushrooms, ginkgo; chestnut burr; map 2 in $01:996F/$01:999F (tiles) |
| `tilesets/level8_surface_2.png` | $11:FB86 | 8192 | 4bpp | level 8 surface close-up tiles (2/3): maple leaves; leaves, pinecone, mushrooms, ginkgo; chestnut burr; map 2 in $01:996F/$01:999F (tiles) |
| `tilesets/level8_surface_3.png` | $12:9747 | 8192 | 4bpp | level 8 surface close-up tiles (3/3): maple leaves; leaves, pinecone, mushrooms, ginkgo; chestnut burr; map 2 in $01:996F/$01:999F (tiles) |
| `sprites/level8_surface.png` | $15:9776 | 8192 | 4bpp | level 8 surface close-up sprites: spiders and moths; map 2 in $01:996F/$01:999F (sprites $01:9A5F/$01:9A6F) |
| `tilesets/level7_surface_1.png` | $12:ADCB | 8192 | 4bpp | level 7 surface close-up tiles (1/3): concrete slabs and kerbs; flowers, marble, stars; map 3 in $01:996F/$01:999F (tiles) |
| `tilesets/level7_surface_2.png` | $12:C662 | 8192 | 4bpp | level 7 surface close-up tiles (2/3): concrete slabs and kerbs; flowers, marble, stars; map 3 in $01:996F/$01:999F (tiles) |
| `tilesets/level7_surface_3.png` | $12:DD8B | 8192 | 4bpp | level 7 surface close-up tiles (3/3): concrete slabs and kerbs; flowers, marble, stars; map 3 in $01:996F/$01:999F (tiles) |
| `sprites/level7_surface.png` | $15:A2B1 | 8192 | 4bpp | level 7 surface close-up sprites: human hands and flies; map 3 in $01:996F/$01:999F (sprites $01:9A5F/$01:9A6F) |
| `tilesets/level4_surface_1.png` | $12:F53A | 8192 | 4bpp | level 4 surface close-up tiles (1/3): indoor: wall sockets, pipes, taps, milk carton, playing cards; map 4 in $01:996F/$01:999F (tiles); same tiles are maps 11-15 (Full Game house interior sections) |
| `tilesets/level4_surface_2.png` | $12:FE51 | 8192 | 4bpp | level 4 surface close-up tiles (2/3): indoor: wall sockets, pipes, taps, milk carton, playing cards; map 4 in $01:996F/$01:999F (tiles); same tiles are maps 11-15 (Full Game house interior sections) |
| `tilesets/level4_surface_3.png` | $13:8F82 | 8192 | 4bpp | level 4 surface close-up tiles (3/3): indoor: wall sockets, pipes, taps, milk carton, playing cards; map 4 in $01:996F/$01:999F (tiles); same tiles are maps 11-15 (Full Game house interior sections) |
| `sprites/level4_surface.png` | $15:ACF1 | 8192 | 4bpp | level 4 surface close-up sprites: cockroaches, mantis and other bugs; map 4 in $01:996F/$01:999F (sprites $01:9A5F/$01:9A6F); same tiles are maps 11-15 (Full Game house interior sections) |
| `tilesets/level3_surface_1.png` | $13:A0CF | 8192 | 4bpp | level 3 surface close-up tiles (1/3): concrete slab and wood plank; bread, clothes pegs, ball; hydrangea and ferns; map 5 in $01:996F/$01:999F (tiles) |
| `tilesets/level3_surface_2.png` | $13:B9A8 | 8192 | 4bpp | level 3 surface close-up tiles (2/3): concrete slab and wood plank; bread, clothes pegs, ball; hydrangea and ferns; map 5 in $01:996F/$01:999F (tiles) |
| `tilesets/level3_surface_3.png` | $13:CDC8 | 8192 | 4bpp | level 3 surface close-up tiles (3/3): concrete slab and wood plank; bread, clothes pegs, ball; hydrangea and ferns; map 5 in $01:996F/$01:999F (tiles) |
| `sprites/level3_surface.png` | $15:BBA8 | 8192 | 4bpp | level 3 surface close-up sprites: ladybugs, snail, caterpillar; map 5 in $01:996F/$01:999F (sprites $01:9A5F/$01:9A6F) |
| `tilesets/level1_surface_1.png` | $13:E9B5 | 8192 | 4bpp | level 1 surface close-up tiles (1/3): pebbles, soda can, bottle caps; trowel and bricks; bottle and wood; map 6 in $01:996F/$01:999F (tiles) |
| `tilesets/level1_surface_2.png` | $14:83E9 | 8192 | 4bpp | level 1 surface close-up tiles (2/3): pebbles, soda can, bottle caps; trowel and bricks; bottle and wood; map 6 in $01:996F/$01:999F (tiles) |
| `tilesets/level1_surface_3.png` | $14:97F0 | 8192 | 4bpp | level 1 surface close-up tiles (3/3): pebbles, soda can, bottle caps; trowel and bricks; bottle and wood; map 6 in $01:996F/$01:999F (tiles) |
| `sprites/level1_surface.png` | $15:CCAB | 8192 | 4bpp | level 1 surface close-up sprites: water drops / sparkle (rain) sprites; map 6 in $01:996F/$01:999F (sprites $01:9A5F/$01:9A6F) |
| `tilesets/level2_surface_1.png` | $14:A947 | 8192 | 4bpp | level 2 surface close-up tiles (1/3): dandelion; pansies; flower bed; map 7 in $01:996F/$01:999F (tiles) |
| `tilesets/level2_surface_2.png` | $14:C363 | 8192 | 4bpp | level 2 surface close-up tiles (2/3): dandelion; pansies; flower bed; map 7 in $01:996F/$01:999F (tiles) |
| `tilesets/level2_surface_3.png` | $14:DEFE | 8192 | 4bpp | level 2 surface close-up tiles (3/3): dandelion; pansies; flower bed; map 7 in $01:996F/$01:999F (tiles) |
| `sprites/level2_surface.png` | $15:D897 | 8192 | 4bpp | level 2 surface close-up sprites: dandelion seeds and white butterflies; map 7 in $01:996F/$01:999F (sprites $01:9A5F/$01:9A6F) |
| `tilesets/yard_surface_1.png` | $15:F0BC | 8192 | 4bpp | Full Game yard surface close-up tiles: soil, grass, debris (maps 8-10) |
| `tilesets/yard_surface_2.png` | $16:8886 | 8192 | 4bpp | Full Game yard surface tiles: stones, mushroom, golf ball, hose; loaded twice (VRAM $4000 and $6000 slots) |
| `sprites/yard_surface.png` | $15:E0F2 | 8192 | 4bpp | Full Game yard surface sprites: human shoes/footprints |
| `game/event_pictures_1.png` | $18:9E59 | 8192 | 4bpp | event message pictures (message window inset), incl. "Yellow Ant was defeated in battle"; table $00:E164/$00:E172 entries 0-3, 12 |
| `game/event_pictures_2.png` | $18:B862 | 8192 | 4bpp | event message pictures incl. "The Yellow Ant starved to death"; table entries 4-7, 13 |
| `game/event_pictures_3.png` | $18:CD29 | 8192 | 4bpp | event message pictures incl. "It is about to rain"; table entries 8-11 |
| `win/giant_ant_wings.png` | $19:F495 | 8192 | 4bpp | scenario-win cutscene: wings for the giant ant (loaded to $7E4000 with win/giant_ant) |
| `win/clouds.png` | $16:D56A | 8192 | 4bpp | scenario-win cutscene clouds (loaded to $7E4000 with title/title_ant, before win/mating_flight) |
| `title/imagineer_logo.png` | $16:9AC5 | 2560 | 4bpp | Imagineer (Japanese publisher) logo tiles; never loaded, no code reference: leftover from the Japanese version |
| `tilemaps/imagineer_logo.bin` | $1E:FBFA | 2048 | tile map | tile map for title/imagineer_logo (uses exactly its 79 tiles); never loaded, no code reference |

## Notes

- Encyclopedia: 26 pictures for 35 pages (a picture stays up for the page after it); SimAnt Strategy reuses
  the Ant Life pictures. Palettes: one row each of the block at $07:9D80.
- Surface close-up graphics are picked by the map number in WRAM $0296: tile sheets from $01:996F (banks) /
  $01:999F (addresses), entry = map*3 + slot; sprites $01:9A5F/$01:9A6F; palettes $01:99FF/$01:9A0F (BG) and
  $01:9A2F/$01:9A3F (OBJ); loader $00:BCE0. Scenario level n uses map `$00:D798[n-1]` = 6,7,5,4,1,0,3,2; Full
  Game sections use maps 8-15 ($01:817B): 8-10 the yard, 11-15 the level-4 indoor set.
- `game/event_pictures_*`: table $00:E164 (banks) / $00:E172 (addresses), 14 message pictures.
- `title/imagineer_logo` and its tile map are referenced nowhere: the Japanese publisher's logo, left in the ROM.
- `ending/` ($00:B566-$00:BA14) is shown by the Full Game ending and the debug menu's FULL END / SCENARIO END /
  GAME OVER.
