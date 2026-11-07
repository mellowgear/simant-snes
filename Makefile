roms := simant.sfc
rom_obj := home.o main.o audio.o

### Build tools

ifeq (,$(shell command -v sha1sum 2>/dev/null))
SHA1 := shasum
else
SHA1 := sha1sum
endif

# cc65 from git (65816 support): fetched and built into deps/cc65
# on first use. CC65=/path/to/cc65/bin overrides it.
CC65_GIT := https://github.com/cc65/cc65.git
CC65_REV := 2fa92f96007ef62a6b1a3d09a582f8330413e895
CC65 ?= deps/cc65/bin
CA65 := $(CC65)/ca65
LD65 := $(CC65)/ld65
CA65FLAGS := --cpu 65816 -g --auto-import

CXX ?= c++
SIMLZ := build/tools/simlz
SIMGFX := build/tools/simgfx
SPCASM := build/tools/spcasm

.SUFFIXES:
.SECONDEXPANSION:
.PRECIOUS:
.SECONDARY:
.PHONY: all clean tidy compare

all: $(roms)
compare: $(roms)
	@$(SHA1) -c roms.sha1

clean: tidy
tidy:
	rm -f $(roms) $(rom_obj) $(roms:.sfc=.dbg) $(roms:.sfc=.sym) $(rom_obj:.o=.d)
	rm -rf build/gfx build/tools build/audio

### Game tools (C++)

$(SIMLZ): tools/simlz.cpp
	@mkdir -p $(@D)
	$(CXX) -O2 -std=c++17 -o $@ $<
$(SPCASM): tools/spcasm.cpp
	@mkdir -p $(@D)
	$(CXX) -O2 -std=c++17 -o $@ $<
$(SIMGFX): tools/simgfx.cpp
	@mkdir -p $(@D)
	$(CXX) -O2 -std=c++17 -o $@ $< -lz

### Audio: the SPC700 driver (audio/driver.s) is assembled by spcasm; the rest of audio/ is ca65 source

build/audio/driver.bin: audio/driver.s $(SPCASM)
	@mkdir -p $(@D)
	$(SPCASM) $< $@
audio.o: build/audio/driver.bin

### Graphics: gfx/X.png -> build/gfx/X.4bpp -> build/gfx/X.4bpp.lz (gfx/X.lzfix, if present, makes the
### compressor repeat the original tool's choices; see tools/README.md)

include gfx/gfx.mk

build/gfx/%.4bpp: gfx/%.png $(SIMGFX)
	@mkdir -p $(@D)
	$(SIMGFX) frompng --bpp 4 $(COUNT) $< $@
build/gfx/%.1bpp: gfx/%.png $(SIMGFX)
	@mkdir -p $(@D)
	$(SIMGFX) frompng --bpp 1 $< $@
build/gfx/%.m7: gfx/%.png gfx/%.m7map $(SIMGFX)
	@mkdir -p $(@D)
	$(SIMGFX) frompng --bpp m7 $< $@.tiles
	$(SIMGFX) m7join gfx/$*.m7map $@.tiles $@
build/gfx/%.bin: gfx/%.bin
	@mkdir -p $(@D)
	cp $< $@
build/gfx/%.lz: build/gfx/% $$(wildcard gfx/$$(basename $$*).lzfix) $(SIMLZ)
	$(SIMLZ) c $< $@ $(wildcard gfx/$(basename $*).lzfix)

# Each object depends on what it includes (ca65 --create-dep).
%.o: %.asm | $(CA65)
	$(CA65) $(CA65FLAGS) --create-dep $*.d -o $@ $<

-include $(rom_obj:.o=.d)

deps/cc65/bin/ca65 deps/cc65/bin/ld65: deps/cc65.stamp ;
deps/cc65.stamp:
	[ -d deps/cc65/.git ] || git clone -q $(CC65_GIT) deps/cc65
	git -C deps/cc65 checkout -q $(CC65_REV)
	$(MAKE) -C deps/cc65 bin
	touch $@

# the graphics products main.asm includes
main.o: $(shell sed -n 's/^\t\.incbin "\(build\/gfx\/[^"]*\)".*/\1/p' main.asm)

simant.sfc: $(rom_obj) layout.cfg | $(LD65)
	$(LD65) -C layout.cfg --dbgfile $(@:.sfc=.dbg) -Ln $(@:.sfc=.sym) -o $@ $(rom_obj)
