# SimAnt (SNES) SPC700 sound driver

This is a custom driver, 3327 bytes at ARAM `$0600-$12FE`. ROM `$0B:F000` holds one IPL block (`.word $0CFF, $0600`, code, `.word 0, $0600`).
It is uploaded once at boot by `$08:8006` (`jsl $088000`), which uses the standard IPL handshake and reads the long pointer at DP `$E7`.
After that, each sound set (samples, instruments, songs) is streamed in through the driver's own `$FC` upload command
(`LoadSoundSet`, `$08:8085`, `jsl $088003`).

Source: `audio/driver.s`, assembled byte-exact by `tools/spcasm.cpp`.

## ARAM map

| range | use |
|---|---|
| `$0000-$00E7` | direct-page variables (below) |
| `$00F0-$00FF` | SPC I/O (`$F2/$F3` DSP addr/data, `$F4-$F7` ports, `$FA` timer 0 = `$80`, `$FD` timer 0 counter) |
| `$0100-$011F` | stack (SP = `$1F`) |
| `$0120-$03FF` | per-track arrays, 32 entries each (track index X = player*8 + track) |
| `$0400-$047F` | loop counters, 4 per track (`$0400 + X*4 + n`) |
| `$0480-$049F` | call-stack depth per track |
| `$0500-$05FF` | call stack: return lo `$0500 + X*4 + d`, hi `$0580 + X*4 + d` (4 levels) |
| `$0600-$12FE` | driver code + tables |
| `$1300-$137F` | song pointer table (64 words) for the loaded set. Command c reads `$12FE + c` |
| `$1380-$3CFF` | song data for the loaded set. Track pointers outside `$1300-$3CFF` kill the track |
| `$3D00-$3D83` | sample directory (DSP DIR = `$3D`), 33 entries of start/loop |
| `$3D84-$3DE6` | instrument table: 3 bytes (ADSR1, ADSR2, GAIN) per slot |
| `$3DE7-$FEFF` | BRR samples of the loaded set (packed; the 65816 skips any sample ending at or above `$FF00`) |

Direct page:

| addr | meaning |
|---|---|
| `$00` | current player (3..0) |
| `$01` / `$02` | current DSP voice (= track number 0-7) / its bit |
| `$03` | current track index X (player*8 + voice) |
| `$04` | voice mask already owned by higher-priority players this frame |
| `$05/$06` | sequence read pointer |
| `$07/$08` | pitch envelope value (sign-extended) |
| `$09` | volume envelope value |
| `$0A-$11` | temporaries (`$0E/$0F` = NoteToPitch result) |
| `$14` | FLG shadow (noise clock in low 5 bits, `$20` echo-write disable) |
| `$15` / `$16` / `$17` / `$18` / `$19` | NON / KON / KOFF / EON / PMON shadows (written every frame; PMON is never set) |
| `$1A-$1F` | master fade: frames left, step, current volume (8.8) |
| `$20+p` | player paused (toggled by `$FA`) |
| `$24+p` | player tempo |
| `$28+p` | player volume (scales every track) |
| `$2C+p` | player (song) transpose |
| `$30+p` | last command seen on port p |
| `$48-$4F` | SRCN currently set on each voice (cache) |
| `$50+X` | ticks left of the current note/rest |
| `$70+X` / `$90+X` | volume envelope frame index / envelope number |
| `$B0+X` / `$D0+X` | pitch envelope frame index / envelope number |

Per-track arrays (`+X`): `$0120/$0140` sequence pointer (hi = 0: track off), `$0160` tempo accumulator, `$0180` instrument,
`$01A0` transpose, `$0200/$0220` current pitch (x2; hi bit 7 set = resting), `$0240/$0260` right volume (frac/int),
`$0280/$02A0` left volume (frac/int), `$02C0/$02E0` right slide step, `$0300` fine tune, `$0320/$0340` left slide step,
`$0360` volume-slide frames left, `$0380/$03A0` portamento step, `$03C0` noise on, `$03E0` echo on.

## Structure

* `Reset` (`$0600`): clears the ports, sets SP, then `InitDSP` (`$0F3A`). InitDSP zeroes the voice registers, keys off all voices, sets MVOL/EVOL/EON/NON = 0,
  DIR = `$3D`, clears DP `$00-$E7` and ARAM `$3D00-$FDFF`, clears the track tables, sets FLG = `$20`, starts timer 0 at
  `$80` (8 kHz / 128 = **62.5 Hz**), puts `$80` on all ports ("ready"), and sets MVOL L/R = `$60`.
* `MainLoop` (`$0611`): waits for a timer-0 tick, then `ClearKeyBits`, `ProcessPlayers`, `WriteDSPFrame`.
* `ProcessPlayers` (`$0690`): for player 3, 2, 1, 0: `PollPort` (a command is new when the port value differs from `$30+p`.
  The driver acknowledges it by writing `value ^ $80` to the same port, then runs `DoCommand`). Then, unless the player is paused, it processes
  tracks 7..0 of that player: `TrackTick` (sequencer) and `TrackFrame` (envelopes / DSP). Last, `ReportPlayerDone` writes 0 to the
  port when none of the player's 8 tracks is active. The game uses this (for example `$00:8EE0`) to see that an SFX has finished.
* `WriteDSPFrame` (`$0620`): KOFF = `$17 & ~$16`, KON = `$16`, PMON = `$19`, NON = `$15`, EON = `$18`, plus one master-fade step.

### Players, voices, priority

There are 4 independent players (one per APU port). Each has 8 tracks, and track n always plays on DSP voice n.
Players are processed 3 → 0. Any voice that a higher-numbered player's track is actively using (`$04`) is not
keyed, keyed off, or written to by lower players. Their sequences keep running silently. So **port 3 has the highest priority,
then 2, then 1, and port 0 (music) the lowest**. A voice returns to the music at the music's next note. The instrument is re-sent
because the per-voice SRCN cache `$48+v` differs. The game uses port 0 for music, port 3 for most SFX, and port 2 for
the full-game ambient sound. SFX sequences use tracks 4-7 (mostly 6 and 7).

### Sequencer (per tick)

`TrackTick` (`$08E2`) adds the player tempo to the track's accumulator every frame. Each carry is one **tick**
(ticks/s = 62.5 * tempo / 256; tempo 255 ≈ 1 tick per frame). On a tick it applies the volume slide and the portamento step, then
decrements the note length. At 0 the voice is keyed off, the slides stop, the volume envelope restarts, and `ReadEvents`
(`$099B`) interprets events until the next note or rest.

### Per frame

`TrackFrame` (`$0D41`): `ApplyVoiceFlags` (instrument if changed, NON bit, EON bit), then the pitch envelope (frame index
`$B0`, values added to the pitch), then `WriteVoicePitch` (pitch/2 → DSP P; for noise tracks the low 5 bits go to the FLG noise
clock instead), then the volume envelope (frame index `$70`). Last, `WriteVoiceVolume`: VOL L = env * playervol * leftvol >> 17,
VOL R the same with rightvol.

Volume envelopes (frame-rate, value 0-255, the last index repeats as the sustain point):

| # | length | shape |
|---|---|---|
| 0 | 60 | hold 200, then decay to 0 |
| 1 | 20 | fast decay 255 → 0 |
| 2 | 1 | constant 255 (no envelope) |
| 3 | 90 | hold 200, long decay to 0 |
| 4 | 60 | 255 → 200 hold → decay to 0 |
| 5 | 160 | swell 0 → 200, hold, decay to 0 |
| 6 | 30 | hold 200 then rise to 255 |
| 7 | 30 | decay 255 → 0 |
| 8 | 30 | decay 255 → 0 (slower start) |
| 9 | 10 | short pluck 255 → 10 |
| 10 | 30 | swell 160 → 255 → 20 |
| 11 | 100 | hold 255, long decay to 0 |

Pitch envelopes: 0 = none, 1 = vibrato ±3 (12-frame triangle), 2 = vibrato ±6.

Pitch: `NoteToPitch` (`$09FF`) computes note + player transpose + track transpose (clamped to 120), reads `PitchTable` (`$0E48`, 121
words = 2 × DSP pitch, 12-TET, `$2000` at note 96), and interpolates toward the next semitone by `fine_tune`/256.
The driver keeps pitch doubled and halves it when writing P. **Note 96 (C8) = sample's native rate.**

Echo: there is an EON bit per track (`$94`), but the driver never sets ESA/EDL/EFB/EVOL (EVOL = 0, FLG echo-write disabled),
so echo is silent. PMON is never used.

## CPU → SPC command protocol

Each port `$2140-$2143` is a separate player. Writing a byte that differs from the previous value on that port issues a command.
The driver answers with `value ^ $80` on the same port. Later it writes `$00` when that player's tracks have all ended.

| value | command |
|---|---|
| `$00`, `$01` | stop the player: clear its 8 tracks, key off its voices (unless a higher player owns them) |
| `$02-$7F` | play slot `(value>>1)-1` of the loaded set: song address = word at `$12FE + (value & $FE)`. Bit 0 is ignored, and the CPU toggles it to retrigger the same sound. Sets tempo `$3F`, player volume `$FF`, transpose 0, MVOL `$7F`, cancels any fade, and starts every track whose header word is non-zero |
| `$80-$BF` | master volume L = R = `(value & $3F) * 2` |
| `$C0-$CF` | fade out: master volume goes from `$7F` to 0 over `(((value & $0F)>>1)+1) * 64` frames, then players 0-3 are stopped and the ports cleared. The game uses `$C4` (~3 s), `$C8` |
| `$D0-$FF` | system command, selected by `(~value) & 6`: `$FE`/`$F8` (…) reset: re-enable IPL ROM in CONTROL and `jmp [$FFFE]`; `$FC` upload; `$FA` toggle pause of this player |

Every command is processed by the player whose port it arrives on. The system commands are only used on port 0.

### `$FC` upload (used by `LoadSoundSet`)

This is the same transfer as the IPL ROM. The SPC answers `$AA/$BB` on ports 0/1. The CPU puts the destination in ports 2-3, a "more blocks" flag (1)
in port 1 and `$CC` in port 0. Then for each byte: port 1 = data, port 0 = running index (the SPC echoes it). A new block = new
destination + port 0 incremented by ≥2. A block with port 1 = 0 ends the transfer, and the driver returns to `MainLoop`.
It does not restart. The 65816 then writes 0 to ports 0-3. The order `LoadSoundSet` uses:

1. `$FC` on port 0, wait `$BBAA`.
2. Each sample's BRR to its packed address from `$3DE7`. The directory/instrument image is built in WRAM (DP = X = `$0A00`).
3. `$E7` bytes of directory + instruments to `$3D00`.
4. Each song of the set (without its length word) to `$1380+`, then the 128-byte pointer table to `$1300`.
5. End block (port 1 = 0).

It returns X = sample end - `$FF00` (negative = free ARAM) and A = song end - `$3D00`.

### 65816 side (bank `$00`)

| routine | does |
|---|---|
| `$00:8E88` | `PlayMusic`: A → `$37`, port 0 if music enabled (`$33`) |
| `$00:8E97` / `$8E9D` / `$8EA3` | `PlaySfx` on port 1 / 2 / 3: A with bit 0 = toggling counter `$3B,y`, if `$33,y` enabled |
| `$00:8EBE` | port-3 SFX, long addressing (callable with any DB) |
| `$00:8EE0` | port-3 SFX only if port 3 reads 0 (no SFX playing) |
| `$08:8000` → `$8006` | IPL upload of the driver (boot) |
| `$08:8003` → `$8085` | `LoadSoundSet` (A = set, X = WRAM page) |
| `$08:80D9` / `$8116` | sample phase / song phase |
| `$08:81CE` / `$82A9` | upload one sample / one song |
| `$08:817A` | send one block (`[$E7]` src, Y = ARAM dest, X = length; X = 0 → end) |
| `$08:8142` / `$8157` | upload directory page / song pointer table |
| `$08:816C` | wait for `$BBAA` |

## Sequence format

A song (in ROM: `.word length` + data) starts with 8 words, the offsets of tracks 0-7 from the song start (0 = unused).
Track n plays on voice n. Events:

| byte(s) | macro | meaning |
|---|---|---|
| `$00-$7F` len | `note P, len` | key on note P (0-127, C0 = 0) for `len` ticks (0 = 256). Key-off happens when the length runs out, so notes are legato only through slides |
| `$80` n | `instrument n` | sample slot n (SRCN) + its ADSR1/ADSR2/GAIN from `$3D84+3n` |
| `$81` l r | `volume l, r` | track volume left/right (0-127 typical; scaled by the player volume and the envelope) |
| `$82` n | `vol_env n` | volume envelope 0-11 |
| `$83` f | `noise f` | non-zero: voice uses noise (NON); note pitch low 5 bits → noise clock |
| `$84` t | `tempo t` | player tempo (shared by all tracks of the player) |
| `$85` n | `pitch_env n` | pitch envelope 0-2 (0 none, 1/2 vibrato) |
| `$86` rel16 | `jump L` | jump; target = address of the rel16 + rel16 |
| `$87` i n | `loop_set i, n` | loop counter i (0-3) := n |
| `$88` i rel16 | `loop i, L` | decrement counter i; if non-zero jump to L (target = address of rel16 + rel16) |
| `$89` | `end` | end of track (voice released) |
| `$8A` len | `rest len` | rest `len` ticks (pitch hi bit set → no DSP writes) |
| `$8B` n | `transpose n` | track transpose (signed semitones) |
| `$8C` rel16 | `call L` | call subroutine (4 levels; target as `jump`) |
| `$8D` | `ret` | return |
| `$8E` f l r | `vol_slide f, l, r` | slide left/right volume to l/r over f ticks |
| `$8F` v | `player_vol v` | player volume (`$28+p`) |
| `$90` n | `song_transpose n` | player transpose (`$2C+p`) |
| `$91` c len | `noise_note c, len` | key on with raw pitch byte c (noise clock), `len` ticks |
| `$92` f | `fine_tune f` | detune toward the next semitone by f/256 |
| `$93` len a b | `portamento len, A, B` | key on note A and glide to B over `len` ticks |
| `$94` f | `echo f` | EON bit for this voice (inaudible: echo is never configured) |
| `$95-$FF` | | invalid (the track's pointer is left in place) |

Sequences are position-independent, so they can be loaded anywhere in `$1380-$3CFF`. `audio/audio_macros.inc` defines the macros and
note constants (`C0`..`G10`).

### Music vs SFX

There is no format difference. Music is sent on port 0 and normally uses tracks 0-5 (some 0-7). SFX are short sequences on
tracks 4-7 that start with `tempo 255`, `player_vol 255`, sent on port 3 (or 1/2). Port 3 wins any voice it uses (see priority).
Song 52 (`music_yellow_ant_died`) is a jingle on port 0. Song 3 (`music_scenario_won`) is also sent on port 3.
