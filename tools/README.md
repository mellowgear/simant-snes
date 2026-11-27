# tools/

Build tools for the game's own formats, in C++ (plain `c++ -O2 -std=c++17`; simgfx also `-lz`).

- `simlz.cpp` — SimAnt LZSS (the game's decoder: $03:8467, via $02:8010 / $00:8D7E).
  - `simlz d IN OUT` decodes; `simlz c IN OUT [FIX]` encodes like the original tool (Okumura LZSS.C).
  - Streams over 4 KB need a fix-up file (`gfx/**/*.lzfix`, from `simlz mkfix ROM BANK:ADDR OUT`) for the
    matches where the original's search differs; an edited PNG builds without it (valid, not byte-exact).
- `simgfx.cpp` — SNES 1/2/4/8bpp tiles and Mode 7 <-> indexed PNG (palette embedded for viewing; indices exact).
- `spcasm.cpp` — small SPC700 assembler for `audio/driver.s`.
