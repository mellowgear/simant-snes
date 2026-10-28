# Graphics

Every LZ-compressed graphic in the ROM, in ROM order. Names come from replaying the play runs (`play/states/{tour,b2,c1}_head.pkl`, plus an idle boot for the attract/intro loop) and recording each decompression (WRAM $0002CF source pointer) with the CGRAM DMA that followed it.

- Frames: `idle` = boot with no input; `tour`/`b2`/`c1` = frame in that head's input log (screenshot names from `play/marks.json`).
- Confidence: **C** = seen loading in a run and matched to a screen; **G** = never loaded in any run, named from its look and from the code that loads it (bank $00 loader address). The `_unknown` suffix marks guesses.
- Palette: the 512-byte CGRAM palette DMA'd from ROM right after the graphic loaded, and the 16-colour row used to render the PNG. Only the colour indices matter for the build; the palette is for viewing. "unknown" = never shown in a run; the PNG keeps its greyscale render.
- Tile maps are 2 KB 32x32 BG maps (`gfx/tilemaps/*.bin`). `ending/the_end_forest_map.png` (1 KB) is probably a tile map stored as a sheet.

| name | ROM | size | kind | what / where | evidence | palette | conf |
|---|---|---|---|---|---|---|---|
| `title/maxis_logo.png` | $16:9D63 | 3328 | 4bpp | Maxis logo tiles (boot) | idle f59, idle/000121 | $07:8400 row 0 | C |
| `tilemaps/maxis_logo.bin` | $1E:FA24 | 2048 | tile map | Maxis logo tile map | idle f64 |  | C |
| `font/font.png` | $10:8000 | 8192 | 4bpp | main font: ASCII, hiragana, katakana, gauges; loaded with nearly every screen | idle f68; every menu | $07:8400 row 0 | C |
| `font/text_font.png` | $06:E600 | 2048 | 1bpp | bitmap-text font, 256 glyphs, plotted pixel by pixel by DrawChar (engine/ui/text.asm) | code read `lda $6E600,x` | none | C |
| `sprites/spider.png` | $1F:8000 | 32768 | 4bpp | spider animation: 16 frames of 4 x $200 bytes, streamed to VRAM $4800 by NmiUploadTileChunk | code (`lda #$1F` / A1B0) | unknown | C |
| `title/mountains.png` | $18:FF9E | 13600 | 4bpp | mountain/cloud backdrop of the title screen and the intro "fly away" scene; also referenced by ending code ($00:B9AE) | idle f358 (000521), f3538 (003698) | $07:9F80 row 4 | C |
| `tilemaps/title_mountains.bin` | $07:D79E | 2048 | tile map | tile map for title/mountains | idle f387 |  | C |
| `title/simant_logo.png` | $19:A9C9 | 4096 | 4bpp | SimAnt logo + copyright text tiles of the title screen | idle f390 (000478-000600) | $07:9F80 row 0 | C |
| `tilemaps/title_logo.bin` | $07:E070 | 2048 | tile map | title logo/copyright tile map | idle f398 |  | C |
| `title/title_ant.png` | $16:CBF3 | 8192 | 4bpp | green ant + grass art loaded with the title screen and again for the scenario win cutscene (not visible in the kept title shots) | idle f401, b2 f56397 | $07:9F80 row 0 | G |
| `intro/grass.png` | $1A:9F31 | 8960 | 4bpp | intro scene 1: tall grass with ants (also scene 3) | idle f782 (000830-000927), f2557 | $07:A380 row 4 | C |
| `tilemaps/intro_grass.bin` | $07:E6E9 | 2048 | tile map | tile map for intro/grass | idle f800 |  | C |
| `tilemaps/caption_text.bin` | $07:D5A6 | 2048 | tile map | caption/text layer map shared by all intro and win-cutscene scenes | idle f804, f1350, f4725; b2 f57133 |  | C |
| `intro/grass_ants.png` | $1A:8662 | 8192 | 4bpp | foreground ants/leaf layer of intro grass scenes | idle f807 | $07:A380 row 4 | C |
| `intro/sunburst.png` | $19:FC44 | 5280 | 4bpp | intro scene 2: sun rays over ant silhouettes | idle f1337 (001396-001800) | $07:A180 row 1 | C |
| `tilemaps/intro_sunburst.bin` | $07:E339 | 2048 | tile map | tile map for intro/sunburst | idle f1347 |  | C |
| `intro/ant_silhouettes.png` | $1A:9091 | 8192 | 4bpp | big ant-head silhouettes in the sunburst scene | idle f1366 (001467) | $07:A180 row 1 | C |
| `intro/winged_ants.png` | $1A:B7E3 | 8192 | 4bpp | winged males/females ("mating flight" caption) | idle f3128 (003242) | $07:A180 row 1 | C |
| `intro/yard_mode7.png` | $1A:C25C | 32768 | Mode 7 | Mode 7 dirt yard with house (intro, win cutscene start) | idle f4231 (004413); b2 f55986 | $07:A580 | C |
| `intro/soil.png` | $1B:A1C4 | 7488 | 4bpp | intro soil/grass cross-section ("Soon after the flight...") | idle f4704 (004800) | $07:AB80 row 1 | C |
| `tilemaps/intro_soil.bin` | $07:EEAE | 2048 | tile map | tile map for intro/soil | idle f4721 |  | C |
| `intro/caption_tiles.png` | $18:FF8A | 96 | 4bpp | 3 blank/filler tiles for the caption layer | idle f4724; b2 f57132 | $07:AB80 row 1 | C |
| `intro/queen.png` | $1B:BCA8 | 8192 | 4bpp | new queen sprites (walking, shedding wings, digging) | idle f4727 (006123) | $07:AB80 row 1 | C |
| `intro/wing_mode7.png` | $1B:8447 | 32768 | Mode 7 | Mode 7 shed wing close-up | idle f5383 (005503) | $07:A980 | C |
| `menus/icons.png` | $16:A16F | 8192 | 4bpp | UI icon sheet (tool icons, map ball, ants) loaded with every menu/game screen | tour f1517, everywhere | $07:9000 row 0 | C |
| `menus/window.png` | $17:EE4F | 8192 | 4bpp | menu window frames / title bar ("Status" etc.); main menu and status screen | tour f1531, f25415 | $07:9000 row 0 | C |
| `tilemaps/main_menu.bin` | $07:CF08 | 2048 | tile map | main menu tile map | tour f1543, 31690 (tour_exited_to_main_menu) |  | C |
| `font/font_small.png` | $10:8AE3 | 4096 | 4bpp | second (yellow) text font, loaded with every menu/game screen | tour f1546 | $07:9000 row 6 | C |
| `encyclopedia/background.png` | $17:F9CD | 17856 | 4bpp | Ant Encyclopedia title/background art | tour f1917 (tour_ant_encyclopedia_topics) | $07:9B80 row 2 | C |
| `tilemaps/encyclopedia.bin` | $07:D035 | 2048 | tile map | Ant Encyclopedia tile map | tour f1950 |  | C |
| `sprites/humans_dogs.png` | $17:D474 | 8192 | 4bpp | humans, dogs and HUD bits; loaded for the encyclopedia and the House screen | tour f1957; c1 f176194 (house_screen_barea6_rarea15) | $07:9B80 row 0 | C |
| `menus/scenario_select.png` | $18:E7BA | 6592 | 4bpp | scenario select level pictures 1-8 | tour f10029; b2 f57484 (scen_select_level2_unlocked) | $07:9980 row 13 | C |
| `tilemaps/scenario_select.bin` | $07:C07A | 2048 | tile map | scenario select tile map | tour f10042 |  | C |
| `menus/cursor_balloon.png` | $18:FA91 | 8192 | 4bpp | hand cursor and message balloon | tour f10049 | $07:9980 row 9 | C |
| `game/closeup_terrain.png` | $10:C57D | 8192 | 4bpp | in-game close-up terrain textures (surface/nest) | tour f10320 (tour_scen1_start_nest_closeup) | $07:8200 row 8 | C |
| `game/closeup_ants.png` | $10:A590 | 8192 | 4bpp | in-game close-up layer (loaded after closeup_terrain) | tour f10348 | $07:8200 row 8 | C |
| `game/closeup_objects.png` | $10:B76A | 8192 | 4bpp | in-game close-up layer; also loaded to $7E3000 with overview | tour f10364, f12817 | $07:8200 row 8 | C |
| `sprites/ants.png` | $10:93A4 | 8192 | 4bpp | ant/egg/larva/food sprites (all colonies) | tour f12794 (tour_view_surface_overview) | $07:8000 row 8 | C |
| `game/view_icons.png` | $15:E9E0 | 8192 | 4bpp | map/overview view icons (nest/house markers, cocoon) | tour f10909 (tour_view_menu_open) | $07:8000 row 0 | C |
| `panels/panel_text.png` | $16:E371 | 16384 | 4bpp | Behavior/Caste control panel text (Forage Nurse Dig, Breeders Workers Soldiers, digits) | tour f19062 (tour_behavior_panel_open), f20694 | $07:9000 row 3 | C |
| `tilemaps/behavior_panel.bin` | $07:B380 | 2048 | tile map | Behavior Control panel map | tour f19088 |  | C |
| `panels/panel_background.png` | $16:F76C | 5088 | 4bpp | shaded panel background (behavior + caste) | tour f19092 | $07:9000 row 3 | C |
| `tilemaps/panel_background.bin` | $07:B975 | 2048 | tile map | panel background map (behavior + caste) | tour f19100 |  | C |
| `panels/behavior_ants.png` | $16:FEEC | 8192 | 4bpp | behavior panel ant cartoons; also loaded by the evaluation menu | tour f19104, f22417 | $07:9000 row 3 | C |
| `panels/behavior_ants_2.png` | $17:8F2F | 8192 | 4bpp | behavior panel ant cartoons (part 2) | tour f19119 | $07:9000 row 3 | C |
| `tilemaps/caste_panel.bin` | $07:B671 | 2048 | tile map | Caste Control panel map | tour f20720 (tour_caste_panel_open) |  | C |
| `panels/caste_ants.png` | $17:A03E | 8192 | 4bpp | caste panel ants/eggs | tour f20736 | $07:9200 row 6 | C |
| `panels/caste_ants_2.png` | $17:B1E9 | 8192 | 4bpp | caste panel ants (part 2) | tour f20752 | $07:9200 row 6 | C |
| `evaluation/eval_menu.png` | $16:FD89 | 1280 | 4bpp | evaluation menu text (History / Status / House) | tour f22404 (tour_eval_menu_open) | $07:9400 row 9 | C |
| `tilemaps/eval_menu.bin` | $07:BF2E | 2048 | tile map | evaluation menu map | tour f22406 |  | C |
| `evaluation/status_text.png` | $17:F3F9 | 8192 | 4bpp | Status screen text and digits | tour f25400 (tour_status_screen) | $07:9000 row 0 | C |
| `tilemaps/status.bin` | $07:CA37 | 2048 | tile map | Status screen map | tour f25412 |  | C |
| `tilemaps/status_2.bin` | $07:CD6B | 2048 | tile map | Status screen map (second layer) | tour f25426 |  | C |
| `tilemaps/status_alt_unknown.bin` | $07:C865 | 2048 | tile map | never loaded; code at $00:D0D9 sits beside the status-screen loads (alternate status map?) | code ref $00:D0D9 |  | G |
| `tilemaps/status_alt_2_unknown.bin` | $07:CBCE | 2048 | tile map | never loaded; code at $00:D10C next to status loads | code ref $00:D10C |  | G |
| `evaluation/house_roof.png` | $17:CE27 | 3424 | 4bpp | House screen tiles (part 1) | c1 f176171 (fullgame_eval_menu_house_history_status / house_screen_barea6_rarea15) | $07:9600 row 4 | C |
| `tilemaps/house.bin` | $07:C678 | 2048 | tile map | House screen map; reloaded for the population graph | c1 f176191, f176781 (population_graph) |  | C |
| `sprites/humans_walking.png` | $17:E0AE | 8192 | 4bpp | walking human sprites (house screen) | c1 f176208 | $07:9600 row 4 | C |
| `evaluation/house.png` | $17:C13E | 6176 | 4bpp | House cut-away tiles | c1 f176222 | $07:9600 row 4 | C |
| `tilemaps/house_2.bin` | $07:C3DF | 2048 | tile map | House screen map (second layer) | c1 f176234 |  | C |
| `win/giant_ant.png` | $19:E91E | 8192 | 4bpp | scenario-win cutscene: ant close-up | b2 f56035 (scen1_win_cutscene_ant) | $07:A580 row 0 | C |
| `win/mating_flight.png` | $16:AE3B | 16384 | 4bpp | scenario-win cutscene mating flight layer (unusual striped data) | b2 f56424 (scen1_win_cutscene_mating_flight) | $07:8E00 row 8 | C |
| `win/grass.png` | $1A:DD84 | 8224 | 4bpp | scenario-win cutscene grass stalks | b2 f57112 (scen1_win_cutscene_grass) | $07:A780 row 1 | C |
| `tilemaps/win_grass.bin` | $07:EBB2 | 2048 | tile map | map for win/grass | b2 f57129 |  | C |
| `win/winged_ant.png` | $1A:F4F1 | 8192 | 4bpp | winged ant sprite in the grass scene | b2 f57135 | $07:A780 row 1 | C |
| `tilemaps/caption_text_alt_unknown.bin` | $07:D6A2 | 2048 | tile map | never loaded; loaded at $00:BB29 right after caption_text ($00:BB06): alternate caption map | code ref $00:BB29 |  | G |
| `ending/the_end_forest.png` | $19:B02F | 16384 | 4bpp | THE END forest valley (debug FULL END/SCENARIO END) | code ref | seen via debug menu (d1) | G |
| `ending/the_end_forest_map.png` | $07:DBED | 1024 | 4bpp | tile map stored as a sheet, loaded with the forest (d1) | code ref $00:B9E1 | seen via debug menu (d1) | G |
| `ending/the_end.png` | $19:E43C | 8192 | 4bpp | "THE END" text | code ref $00:BA14 | seen via debug menu (d1) | G |
| `ending/fence_yard.png` | $1B:C487 | 12160 | 4bpp | FULL END scene 1 background: sky, pine, power pole, fence (d1) | code ref $00:B566 | seen via debug menu (d1) | G |
| `tilemaps/ending_fence_yard.bin` | $07:F27A | 2048 | tile map | ending scene tile map, seen (d1) | code ref $00:B577 |  | G |
| `ending/fleeing_humans.png` | $1B:E73B | 8192 | 4bpp | people and dog running (humans flee the ants, Full Game ending) | code ref $00:B58B | seen via debug menu (d1) | G |
| `ending/fence_yard_bushes.png` | $1B:F319 | 8192 | 4bpp | bush/tree tiles loaded with scene 1 (d1) | code ref $00:B59C | seen via debug menu (d1) | G |
| `ending/house_on_hill.png` | $1B:FA97 | 12224 | 4bpp | FULL END scene 2: storm clouds, house on a hill (d1) | code ref $00:B634 | seen via debug menu (d1) | G |
| `tilemaps/ending_house_on_hill.bin` | $07:F66A | 2048 | tile map | ending scene tile map, seen (d1) | code ref $00:B645 |  | G |
| `ending/house_darken_masks_small.png` | $1C:9901 | 8192 | 4bpp | loaded in FULL END scene 2, no fire shown; sprite masks for actor $4D that darken the house in 8 steps | code ref $00:B659 | seen via debug menu (d1) | G |
| `ending/house_darken_masks.png` | $1C:9F44 | 8192 | 4bpp | second half of the $4D darken frames (VRAM $5000) | code ref $00:B66A | seen via debug menu (d1) | G |
| `ending/ant_swarm.png` | $1C:A856 | 16416 | 4bpp | black/red ant swarm (FULL END, GAME OVER) | code ref $00:B749 | seen via debug menu (d1) | G |
| `tilemaps/ending_ant_swarm.bin` | $07:FA58 | 2048 | tile map | ending scene tile map, seen (d1) | code ref $00:B75A |  | G |
| `ending/giant_ants.png` | $1C:E2D6 | 8192 | 4bpp | big ants in the swarm scenes (d1) | code ref $00:B76E | seen via debug menu (d1) | G |
| `ending/giant_ants_front.png` | $1C:EFCC | 8192 | 4bpp | big ants, front view, swarm scenes (d1) | code ref $00:B77F | seen via debug menu (d1) | G |
| `ending/winter_night.png` | $1C:F834 | 16320 | 4bpp | SCENARIO END winter night scene (d1) | code ref $00:B7E2 | seen via debug menu (d1) | G |
| `tilemaps/ending_winter_night.bin` | $1E:F400 | 2048 | tile map | ending scene tile map, seen (d1) | code ref $00:B7F3 |  | G |
| `ending/falling_snow.png` | $1D:9F47 | 8192 | 4bpp | falling stars/snowflakes in the winter scene (d1) | code ref $00:B807 | seen via debug menu (d1) | G |
| `encyclopedia/introduction_1.png` | $05:8000 | 6144 | 4bpp | Ant Encyclopedia picture, Introduction p1: whole ant, top view | tour_ai_done f2214 (page shown f2340) | $07:9D80 row 0 | C |
| `encyclopedia/introduction_2.png` | $05:88E4 | 6144 | 4bpp | Ant Encyclopedia picture, Introduction p2: ant body: head / thorax / abdomen labels | tour_ai_done f3174 (page shown f3300) | $07:9D80 row 0 | C |
| `encyclopedia/introduction_3.png` | $05:9238 | 6144 | 4bpp | Ant Encyclopedia picture, Introduction p3: head close-up: compound eye, antenna, mandible | tour_ai_done f3336 (page shown f3462) | $07:9D80 row 0 | C |
| `encyclopedia/introduction_4.png` | $05:9D39 | 6144 | 4bpp | Ant Encyclopedia picture, Introduction p4: eyes and antenna close-up | tour_ai_done f3498 (page shown f3624) | $07:9D80 row 0 | C |
| `encyclopedia/introduction_5.png` | $05:A76E | 6144 | 4bpp | Ant Encyclopedia picture, Introduction p5: leg and comb | tour_ai_done f3660 (page shown f3786) | $07:9D80 row 0 | C |
| `encyclopedia/introduction_6.png` | $05:B113 | 6144 | 4bpp | Ant Encyclopedia picture, Introduction p6: ant's stomach / community stomach | tour_ai_done f3822 (page shown f3948) | $07:9D80 row 2 | C |
| `encyclopedia/ant_life_1.png` | $05:BCD9 | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p1: ant with eggs (castes page; reused for SimAnt Strategy p5-6) | tour_ai_done f4180 (page shown f4306) | $07:9D80 row 6 | C |
| `encyclopedia/ant_life_2.png` | $05:C53A | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p2: worker (reused for Strategy p1-2) | tour_ai_done f4342 (page shown f4468) | $07:9D80 row 0 | C |
| `encyclopedia/ant_life_3.png` | $05:CB6E | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p3: soldier (reused for Strategy p4) | tour_ai_done f4504 (page shown f4630) | $07:9D80 row 0 | C |
| `encyclopedia/ant_life_4.png` | $05:D29A | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p4: winged male (reused for Strategy p3) | tour_ai_done f4666 (page shown f4792) | $07:9D80 row 6 | C |
| `encyclopedia/ant_life_5.png` | $05:DA5C | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p5: two ants touching antennae (communication) | tour_ai_done f4828 (page shown f4954) | $07:9D80 row 0 | C |
| `encyclopedia/ant_life_6.png` | $05:E35D | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p6: pheromone trail | tour_ai_done f4990 (page shown f5116) | $07:9D80 row 0 | C |
| `encyclopedia/ant_life_7.png` | $05:EA5C | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p7: two ants fighting | tour_ai_done f5152 (page shown f5278) | $07:9D80 row 0 | C |
| `encyclopedia/ant_life_8.png` | $05:F433 | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p8: ant tending aphids (secretion) | tour_ai_done f5314 (page shown f5440) | $07:9D80 row 8 | C |
| `encyclopedia/ant_life_9.png` | $05:FE01 | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p9: nurse ant carrying eggs | tour_ai_done f5476 (page shown f5602) | $07:9D80 row 6 | C |
| `encyclopedia/ant_life_10.png` | $06:858E | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p10: ants sharing food (crop) | tour_ai_done f5638 (page shown f5764) | $07:9D80 row 0 | C |
| `encyclopedia/ant_life_11.png` | $06:8F96 | 6144 | 4bpp | Ant Encyclopedia picture, Ant Life p11: ant carrying a seed | tour_ai_done f5800 (page shown f5926) | $07:9D80 row 10 | C |
| `encyclopedia/ants_at_home_1.png` | $06:97CF | 6144 | 4bpp | Ant Encyclopedia picture, Ants at Home p1: nest cross-section: entrance, queen ant, brood | tour_ai_done f6170 (page shown f6296) | $07:9D80 row 7 | C |
| `encyclopedia/ants_at_home_2.png` | $06:A417 | 6656 | 4bpp | Ant Encyclopedia picture, Ants at Home p2-3: life stages egg -> larva -> pupa (pages 2-3) | tour_ai_done f6332 (page shown f6458) | $07:9D80 row 13 | C |
| `encyclopedia/ants_at_home_3.png` | $06:AE85 | 6144 | 4bpp | Ant Encyclopedia picture, Ants at Home p4-5: colony stages F/E/R population graph (pages 4-5) | tour_ai_done f6656 (page shown f6782) | $07:9D80 row 14 | C |
| `encyclopedia/ants_and_relatives_1.png` | $06:B3DD | 6144 | 4bpp | Ant Encyclopedia picture, Ants & Relatives p1: bee | tour_ai_done f7200 (page shown f7326) | $07:9D80 row 4 | C |
| `encyclopedia/ants_and_relatives_2.png` | $06:BCD5 | 6144 | 4bpp | Ant Encyclopedia picture, Ants & Relatives p2: wasp | tour_ai_done f7362 (page shown f7488) | $07:9D80 row 5 | C |
| `encyclopedia/ants_and_relatives_3.png` | $06:C4D6 | 6144 | 4bpp | Ant Encyclopedia picture, Ants & Relatives p3: termite | tour_ai_done f7524 (page shown f7650) | $07:9D80 row 3 | C |
| `encyclopedia/ants_and_relatives_4.png` | $06:C9AC | 6144 | 4bpp | Ant Encyclopedia picture, Ants & Relatives p4: weaver ants with larva and thread | tour_ai_done f7686 (page shown f7812) | $07:9D80 row 9 | C |
| `encyclopedia/ants_and_relatives_5.png` | $06:D47B | 6144 | 4bpp | Ant Encyclopedia picture, Ants & Relatives p5: army ant | tour_ai_done f7848 (page shown f7974) | $07:9D80 row 11 | C |
| `encyclopedia/ants_and_relatives_6.png` | $06:DB68 | 6144 | 4bpp | Ant Encyclopedia picture, Ants & Relatives p6-7: leafcutter ant (pages 6-7) | tour_ai_done f8010 (page shown f8136) | $07:9D80 row 12 | C |
| `tilesets/level6_surface_1.png` | $10:D58D | 8192 | 4bpp | level 6 surface close-up tiles (1/3): gravel, potato-chip bag; bottle and glass shards; map 0 in $01:996F/$01:999F (tiles) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:8740 row 0 | G |
| `tilesets/level6_surface_2.png` | $10:F369 | 8192 | 4bpp | level 6 surface close-up tiles (2/3): gravel, potato-chip bag; bottle and glass shards; map 0 in $01:996F/$01:999F (tiles) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:8740 row 0 | G |
| `tilesets/level6_surface_3.png` | $11:8EFC | 8192 | 4bpp | level 6 surface close-up tiles (3/3): gravel, potato-chip bag; bottle and glass shards; map 0 in $01:996F/$01:999F (tiles) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:8740 row 0 | G |
| `sprites/level6_surface.png` | $14:FA85 | 8192 | 4bpp | level 6 surface close-up sprites: insect larvae / nymph sprites; map 0 in $01:996F/$01:999F (sprites $01:9A5F/$01:9A6F) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:8BC0 row 1 | G |
| `tilesets/level5_surface_1.png` | $11:A8F4 | 8192 | 4bpp | level 5 surface close-up tiles (1/3): pavement/grass pieces, picnic litter; chalk drawings on pavement; map 1 in $01:996F/$01:999F (tiles) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:87C0 row 0 | G |
| `tilesets/level5_surface_2.png` | $11:BA9B | 8192 | 4bpp | level 5 surface close-up tiles (2/3): pavement/grass pieces, picnic litter; chalk drawings on pavement; map 1 in $01:996F/$01:999F (tiles) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:87C0 row 0 | G |
| `tilesets/level5_surface_3.png` | $11:D095 | 8192 | 4bpp | level 5 surface close-up tiles (3/3): pavement/grass pieces, picnic litter; chalk drawings on pavement; map 1 in $01:996F/$01:999F (tiles) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:87C0 row 0 | G |
| `sprites/level5_surface.png` | $15:8927 | 8192 | 4bpp | level 5 surface close-up sprites: bees, wasps and wings; map 1 in $01:996F/$01:999F (sprites $01:9A5F/$01:9A6F) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:8C00 row 1 | G |
| `tilesets/level8_surface_1.png` | $11:E565 | 8192 | 4bpp | level 8 surface close-up tiles (1/3): maple leaves; leaves, pinecone, mushrooms, ginkgo; chestnut burr; map 2 in $01:996F/$01:999F (tiles) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:8840 row 0 | G |
| `tilesets/level8_surface_2.png` | $11:FB86 | 8192 | 4bpp | level 8 surface close-up tiles (2/3): maple leaves; leaves, pinecone, mushrooms, ginkgo; chestnut burr; map 2 in $01:996F/$01:999F (tiles) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:8840 row 0 | G |
| `tilesets/level8_surface_3.png` | $12:9747 | 8192 | 4bpp | level 8 surface close-up tiles (3/3): maple leaves; leaves, pinecone, mushrooms, ginkgo; chestnut burr; map 2 in $01:996F/$01:999F (tiles) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:8840 row 0 | G |
| `sprites/level8_surface.png` | $15:9776 | 8192 | 4bpp | level 8 surface close-up sprites: spiders and moths; map 2 in $01:996F/$01:999F (sprites $01:9A5F/$01:9A6F) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:8C40 row 1 | G |
| `tilesets/level7_surface_1.png` | $12:ADCB | 8192 | 4bpp | level 7 surface close-up tiles (1/3): concrete slabs and kerbs; flowers, marble, stars; map 3 in $01:996F/$01:999F (tiles) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:88C0 row 0 | G |
| `tilesets/level7_surface_2.png` | $12:C662 | 8192 | 4bpp | level 7 surface close-up tiles (2/3): concrete slabs and kerbs; flowers, marble, stars; map 3 in $01:996F/$01:999F (tiles) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:88C0 row 0 | G |
| `tilesets/level7_surface_3.png` | $12:DD8B | 8192 | 4bpp | level 7 surface close-up tiles (3/3): concrete slabs and kerbs; flowers, marble, stars; map 3 in $01:996F/$01:999F (tiles) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:88C0 row 0 | G |
| `sprites/level7_surface.png` | $15:A2B1 | 8192 | 4bpp | level 7 surface close-up sprites: human hands and flies; map 3 in $01:996F/$01:999F (sprites $01:9A5F/$01:9A6F) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:8C80 row 0 | G |
| `tilesets/level4_surface_1.png` | $12:F53A | 8192 | 4bpp | level 4 surface close-up tiles (1/3): indoor: wall sockets, pipes, taps, milk carton, playing cards; map 4 in $01:996F/$01:999F (tiles); same tiles are maps 11-15 (Full Game house interior sections) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:8940 row 1 | G |
| `tilesets/level4_surface_2.png` | $12:FE51 | 8192 | 4bpp | level 4 surface close-up tiles (2/3): indoor: wall sockets, pipes, taps, milk carton, playing cards; map 4 in $01:996F/$01:999F (tiles); same tiles are maps 11-15 (Full Game house interior sections) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:8940 row 1 | G |
| `tilesets/level4_surface_3.png` | $13:8F82 | 8192 | 4bpp | level 4 surface close-up tiles (3/3): indoor: wall sockets, pipes, taps, milk carton, playing cards; map 4 in $01:996F/$01:999F (tiles); same tiles are maps 11-15 (Full Game house interior sections) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:8940 row 1 | G |
| `sprites/level4_surface.png` | $15:ACF1 | 8192 | 4bpp | level 4 surface close-up sprites: cockroaches, mantis and other bugs; map 4 in $01:996F/$01:999F (sprites $01:9A5F/$01:9A6F); same tiles are maps 11-15 (Full Game house interior sections) | level->map table $00:D798 (6,7,5,4,1,0,3,2); level never played | $07:8CC0 row 0 | G |
| `tilesets/level3_surface_1.png` | $13:A0CF | 8192 | 4bpp | level 3 surface close-up tiles (1/3): concrete slab and wood plank; bread, clothes pegs, ball; hydrangea and ferns; map 5 in $01:996F/$01:999F (tiles) | state b3_x_surf: VRAM holds these tiles, $0296=5 | $07:89C0 row 0 | C |
| `tilesets/level3_surface_2.png` | $13:B9A8 | 8192 | 4bpp | level 3 surface close-up tiles (2/3): concrete slab and wood plank; bread, clothes pegs, ball; hydrangea and ferns; map 5 in $01:996F/$01:999F (tiles) | state b3_x_surf: VRAM holds these tiles, $0296=5 | $07:89C0 row 0 | C |
| `tilesets/level3_surface_3.png` | $13:CDC8 | 8192 | 4bpp | level 3 surface close-up tiles (3/3): concrete slab and wood plank; bread, clothes pegs, ball; hydrangea and ferns; map 5 in $01:996F/$01:999F (tiles) | state b3_x_surf: VRAM holds these tiles, $0296=5 | $07:89C0 row 0 | C |
| `sprites/level3_surface.png` | $15:BBA8 | 8192 | 4bpp | level 3 surface close-up sprites: ladybugs, snail, caterpillar; map 5 in $01:996F/$01:999F (sprites $01:9A5F/$01:9A6F) | state b3_x_surf: VRAM holds these tiles, $0296=5 | $07:8D00 row 1 | C |
| `tilesets/level1_surface_1.png` | $13:E9B5 | 8192 | 4bpp | level 1 surface close-up tiles (1/3): pebbles, soda can, bottle caps; trowel and bricks; bottle and wood; map 6 in $01:996F/$01:999F (tiles) | b1 f4318-4380 (scen1_yellow_on_surface_first_time); map from $0296=6 | $07:8A40 row 0 | C |
| `tilesets/level1_surface_2.png` | $14:83E9 | 8192 | 4bpp | level 1 surface close-up tiles (2/3): pebbles, soda can, bottle caps; trowel and bricks; bottle and wood; map 6 in $01:996F/$01:999F (tiles) | b1 f4318-4380 (scen1_yellow_on_surface_first_time); map from $0296=6 | $07:8A40 row 0 | C |
| `tilesets/level1_surface_3.png` | $14:97F0 | 8192 | 4bpp | level 1 surface close-up tiles (3/3): pebbles, soda can, bottle caps; trowel and bricks; bottle and wood; map 6 in $01:996F/$01:999F (tiles) | b1 f4318-4380 (scen1_yellow_on_surface_first_time); map from $0296=6 | $07:8A40 row 0 | C |
| `sprites/level1_surface.png` | $15:CCAB | 8192 | 4bpp | level 1 surface close-up sprites: water drops / sparkle (rain) sprites; map 6 in $01:996F/$01:999F (sprites $01:9A5F/$01:9A6F) | b1 f4318-4380 (scen1_yellow_on_surface_first_time); map from $0296=6 | $07:8D40 row 0 | C |
| `tilesets/level2_surface_1.png` | $14:A947 | 8192 | 4bpp | level 2 surface close-up tiles (1/3): dandelion; pansies; flower bed; map 7 in $01:996F/$01:999F (tiles) | level->map table $00:D798 (6,7,5,4,1,0,3,2); b2/b3 states have $0296=7 for level 2 but never went to the surface | $07:8AC0 row 0 | G |
| `tilesets/level2_surface_2.png` | $14:C363 | 8192 | 4bpp | level 2 surface close-up tiles (2/3): dandelion; pansies; flower bed; map 7 in $01:996F/$01:999F (tiles) | level->map table $00:D798 (6,7,5,4,1,0,3,2); b2/b3 states have $0296=7 for level 2 but never went to the surface | $07:8AC0 row 0 | G |
| `tilesets/level2_surface_3.png` | $14:DEFE | 8192 | 4bpp | level 2 surface close-up tiles (3/3): dandelion; pansies; flower bed; map 7 in $01:996F/$01:999F (tiles) | level->map table $00:D798 (6,7,5,4,1,0,3,2); b2/b3 states have $0296=7 for level 2 but never went to the surface | $07:8AC0 row 0 | G |
| `sprites/level2_surface.png` | $15:D897 | 8192 | 4bpp | level 2 surface close-up sprites: dandelion seeds and white butterflies; map 7 in $01:996F/$01:999F (sprites $01:9A5F/$01:9A6F) | level->map table $00:D798 (6,7,5,4,1,0,3,2); b2/b3 states have $0296=7 for level 2 but never went to the surface | $07:8D80 row 0 | G |
| `tilesets/yard_surface_1.png` | $15:F0BC | 8192 | 4bpp | Full Game yard surface close-up tiles: soil, grass, debris (maps 8-10) | c1 f1873 (fullgame), $0296=8/9/10 | $07:8B40 row 0 | C |
| `tilesets/yard_surface_2.png` | $16:8886 | 8192 | 4bpp | Full Game yard surface tiles: stones, mushroom, golf ball, hose; loaded twice (VRAM $4000 and $6000 slots) | c1 f1889, f1904 | $07:8B40 row 0 | C |
| `sprites/yard_surface.png` | $15:E0F2 | 8192 | 4bpp | Full Game yard surface sprites: human shoes/footprints | c1 f1933 | $07:8DC0 row 0 | C |
| `game/event_pictures_1.png` | $18:9E59 | 8192 | 4bpp | event message pictures (message window inset), incl. "Yellow Ant was defeated in battle"; table $00:E164/$00:E172 entries 0-3, 12 | b1 f28277 (screenshot b1_head f28337) | $07:9800 | C |
| `game/event_pictures_2.png` | $18:B862 | 8192 | 4bpp | event message pictures incl. "The Yellow Ant starved to death"; table entries 4-7, 13 | b3_long_win f309831; c1 f34094 | $07:98A0 | C |
| `game/event_pictures_3.png` | $18:CD29 | 8192 | 4bpp | event message pictures incl. "It is about to rain"; table entries 8-11 | b1 f23719 (screenshot f23779) | $07:9940 | C |
| `win/giant_ant_wings.png` | $19:F495 | 8192 | 4bpp | scenario-win cutscene: wings for the giant ant (loaded to $7E4000 with win/giant_ant) | b1 f56048; code $00:AFF8 | $07:A580 row 0 | C |
| `win/clouds.png` | $16:D56A | 8192 | 4bpp | scenario-win cutscene clouds (loaded to $7E4000 with title/title_ant, before win/mating_flight) | b1 f56410; code $00:AD88 | $07:8E00 row 1 | C |
| `title/imagineer_logo.png` | $16:9AC5 | 2560 | 4bpp | Imagineer (Japanese publisher) logo tiles; never loaded, no code reference: leftover from the Japanese version | content; renders with tilemaps/imagineer_logo | unknown (never shown) | G |
| `tilemaps/imagineer_logo.bin` | $1E:FBFA | 2048 | tile map | tile map for title/imagineer_logo (uses exactly its 79 tiles); never loaded, no code reference | content |  | G |

## Notes
- `tilemaps/caption_text.bin` is used by every intro and win-cutscene scene; `title/mountains` is used by the title screen, the intro and (per its code reference) the ending.
- `sprites/humans_dogs` is loaded both by the Ant Encyclopedia and by the Full Game House screen; `panels/behavior_ants` is also loaded by the evaluation menu; `tilemaps/house.bin` is reloaded for the population graph; `title/title_ant` is loaded by both the title screen and the scenario-win cutscene.
- `font/font`, `font/font_small` and `menus/icons` reload with nearly every screen.
- Second pass (68 streams: encyclopedia pictures, level graphics) used the runs `tour_ai_done` (encyclopedia), `b1_head`, `b3_long_win`, `c2_e1` and the saved states (VRAM check). Frames like `b1 f4318` are in `b1_head`'s log.
- Encyclopedia: 26 pictures for 35 pages. Introduction (6) and Ant Life (11) have one picture per page; Ants at Home shows 3 pictures over 5 pages and Ants & Relatives 6 over 7 (a picture stays up for the page after it); SimAnt Strategy has no pictures of its own and reloads ant_life_2, _2, _4, _3, _1, _1. Each picture's palette is one row of the block at $07:9D80 (rows after the encyclopedia CGRAM palette $07:9B80); the row was matched against the screenshots.
- Surface close-up graphics are picked by the map number in WRAM $0296: three tile sheets from $01:996F (banks) / $01:999F (addresses), entry = map*3 + slot (to $7E2000/$4000/$6000), sprites from $01:9A5F/$01:9A6F, palettes from $01:99FF/$01:9A0F (4 BG rows, CGRAM rows 4-7) and $01:9A2F/$01:9A3F (2 OBJ rows, CGRAM rows 14-15), loader at $00:BCE0-$00:BE30. Scenario level n uses map `$00:D798[n-1]` = 6,7,5,4,1,0,3,2; Full Game sections use maps 8-15 (table $01:817B): 8-10 the yard, 11-15 reuse the level-4 indoor set (house interior). The tileset PNGs are rendered with one of the 4 BG rows; individual tiles use other rows in game.
- `game/event_pictures_*`: table $00:E164 (banks) / $00:E172 (addresses) of 14 message pictures, four per sheet; each sheet is rendered with the palette row seen for one of its pictures.
- `title/imagineer_logo` + `tilemaps/imagineer_logo.bin` are referenced nowhere; they are the Japanese publisher's logo left in the ROM.
- Everything in `ending/` ($00:B566-$00:BA14) was seen through the hidden debug menu (play run d1: FULL END, SCENARIO END, GAME OVER). The house masks are the only open guess.
