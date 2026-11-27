# SimAnt (SNES) disassembly

Rebuilds *SimAnt: The Electronic Ant Colony* (USA) byte for byte, in the style of [pokered](https://github.com/pret/pokered).

	simant.sfc  sha1: b0f4468c99a010aff44ae165893cca5e4c242771

No ROM needed to build; one is only used to verify (`make compare`). See [INSTALL.md](INSTALL.md).

- `home/`: bank $00 · `engine/sim/` $02 (and part of $03) · `engine/{lzss,scent,hazards,yellow_ant,fullgame}/` $03 · `engine/ui/` $04 · `audio/`: driver, music, samples · `gfx/`: graphics as PNG
- `ram/`, `constants/`, `text/`, `data/`: RAM map, constants, text, tables · `tools/`: C++ build tools
- `docs/`: [bugs and glitches](docs/bugs_and_glitches.md) (documented, not fixed), architecture, formats, sim, video, sound, text

Banks $02-$04 call each other as `::BankNN::Name`; bank $00 and the others `.export`/`.import` (`: far`).
