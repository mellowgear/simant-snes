# tools/

Build tools for the game's own formats, in C++ (plain `c++ -O2 -std=c++17`; simgfx also `-lz`).

- `simlz.cpp` — SimAnt LZSS (the game's decoder: $03:8467, via $02:8010 / $00:8D7E).
  - Stream: u16 size, u16 payload length (stream bytes after the header), then groups of 8 items under a flag
    byte read MSB first: 0 = literal, 1 = b0 b1 with distance (b0|b1<<8)>>4 and length (b0&15)+3 from out[pos-1-d].
  - `simlz d IN OUT` decodes. `simlz c IN OUT [FIX]` encodes like the original tool: Okumura LZSS.C tree search
    (N 4096, F 18, threshold 2, zero-filled buffer), relative distances, the last match not cut at the end of input
    (it may match the zero padding), and the pending flag byte always written, even empty after a full group of 8.
  - The original's search loses some recent positions once its window slides (a quirk not yet modelled), so streams
    with more than 4 KB of output need a fix-up file (`gfx/**/*.lzfix`, made once by `simlz mkfix ROM BANK:ADDR OUT`):
    output position, distance, length (1 = literal) where the original's choice differs from ours. Fix-ups only
    make sense for the unedited data; an edited PNG builds without them (still valid, just not the original bytes).
  - 82/82 ROM streams rebuild byte-exact this way; 34 need no fix-ups, the rest 3,369 in all.
- `simgfx.cpp` — SNES 1/2/4/8bpp tiles and Mode 7 <-> indexed PNG (palette embedded for viewing; indices exact).
