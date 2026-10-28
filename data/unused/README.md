# data/unused

`unknown_1DA5AD.bin` ($1D:A5AD-$1E:F3FF, 52,819 bytes, split across the bank boundary in main.asm).

What is known:
- Nothing reads it. No code bank has a pointer, immediate address or bank byte for it; replaying the
  b1-b5 win runs, c1/c5 and the tour (all modes, 1.4 M+ frames) records no DMA source and no
  Decompress (`$00:8D7E`) source inside it.
- It is not a SimAnt LZ stream (the stream header's compressed length does not match), and it is not a
  copy of any decoded graphics in gfx/. 32-byte blocks repeat only within itself, which fits raw tile
  data, but it does not render as aligned 2bpp/4bpp tiles from $A5AD.
- Most likely leftover data from development (like the unused Imagineer logo in gfx/). Kept as a raw file.

Filler: the gaps between used data and bank ends hold the development tool's fill pattern (mostly
$AA/$EA-style bytes, never referenced), kept as `filler_<bank><addr>.bin`. `filler_00EBD6.bin`
($00:EBD6-$00:FFBF) also holds a checkerboard of $08/$09 (and $28/$29) byte pairs at $00:EF40-$00:FEFF,
apparently a leftover tile map. `unused_1EFDF9.bin` ($1E:FDF9-$1E:FFFF) is a fragment of 4bpp tiles
(not tile-aligned), never loaded.
