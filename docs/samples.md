# SimAnt (SNES) samples and instruments

## How it works

There is no global instrument table. A **sound set** (12 sets, `SoundSetTable` at `$08:840D`) lists the samples
to load. The position of a sample in that list is its **slot**. The slot is the DSP SRCN number, and it is the
number the sequences use with `instrument n` (`$80 n`). The same sample usually has a different slot in
different sets: sample 0 is slot 1 in set 0 and slot 17 in sets 1-10. A song is only valid with the set it was written for.

`LoadSoundSet` (`$08:8085`, entry `jsl $088003`, A = set number, X = a WRAM scratch page used as direct page,
always `$0A00`) builds an image of ARAM `$3D00-$3DE6` in that WRAM page and streams the data to the driver
(command `$FC`, see SPC_DRIVER.md). For each sample of the set, in list order:

* `SoundSampleTable[id]` (`$08:82FE`, 3 bytes: `.word addr-$8000`, `.byte bank-$09`) gives the sample record.
* The record is `.word brr_len, .word loop_offset, .byte ADSR1, ADSR2, GAIN, 0`, followed by `brr_len` bytes of BRR.
* The directory entry `$3D00+4*slot` is set to `start, start+loop_offset`. The first start is `$3DE7`. Each next start is the previous start + brr_len.
* The instrument entry `$3D84+3*slot` is set to `ADSR1, ADSR2, GAIN`. The driver copies it to the voice on `instrument`.
* The BRR bytes are uploaded to `start`, but only if `$3D84 <= start+len < $FF00`.

The directory and instrument page (`$E7` bytes from the WRAM image) is uploaded last. DSP DIR = `$3D`, set once by the driver.
Space allows 33 slots (`$3D84/4`). The largest set uses 29.

Every record has ADSR1 `$FF` (ADSR on, fastest attack, decay rate 7), ADSR2 `$E0` (sustain level 7, no sustain decay). The exceptions are
sample 22 (`$8F $F6`) and 28 (`$FF $F4`). GAIN `$B8` is never used because ADSR is enabled.
Every BRR stream starts with a silent block (header `$02`). Looping samples end in a block with flags
end+loop, and `loop_offset` is a multiple of 9. Samples where `loop_offset == brr_len` do not loop. Their last block has only the end flag set.

Pitch: the driver's pitch table gives DSP pitch `$1000` (native 32 kHz playback) at note 96 (`C8`). The WAVs in
`samples/` are decoded at 32 kHz with 3 loop passes. They play as note C8 would.

## Sample records in ROM

Records are packed back to back from `$09:8000` to `$0B:DBFE` (file `$48000-$5DBFE`), in this ROM order:
0, 1, 2, 3, 4, 5, 45, 6, 7, 8, 9, 10, 44, 11, 12, [orphan $09:E378], 14, 15, 37, 39, 16, 17, 18, 19, 43, 20, 21, 22, [orphan $0A:D469], 23, 24, 38, 25, 26, 27, 32, 42, 36, 28, 29, 30, 31, 41, 40, 33, 35, 34, 13, 46.
The two orphans are complete records that no table points to:
`$09:E378` (1530 BRR bytes, loop 1521) and `$0A:D469` (3672 bytes, loop 3663). They are kept as
`audio/brr/orphan_*.brr` and exported as `samples/orphan_*.wav`. Records 37 and 38 cross a bank boundary. The loader
handles this. In `audio/samples.asm` the incbin is split across the bank segments.

| id | ROM | file off | BRR bytes | blocks | loop off | loops | ADSR1 ADSR2 GAIN | used by set:slot |
|---|---|---|---|---|---|---|---|---|
| 0 | $09:8000 | $48000 | 1350 | 150 | 1071 | yes | FF E0 B8 | 0:1 1:17 2:17 3:17 4:17 5:17 6:17 7:17 8:17 9:17 10:17 11:7 |
| 1 | $09:854E | $4854E | 3384 | 376 | 3384 | no | FF E0 B8 | 0:2 1:21 2:21 3:21 4:21 5:21 6:21 7:21 8:21 9:21 10:21 11:14 |
| 2 | $09:928E | $4928E | 72 | 8 | 9 | yes | FF E0 B8 | 0:8 5:24 6:24 7:24 8:23 11:8 |
| 3 | $09:92DE | $492DE | 3051 | 339 | 3042 | no | FF E0 B8 | 0:12 5:25 9:25 10:25 11:19 |
| 4 | $09:9ED1 | $49ED1 | 1080 | 120 | 1071 | no | FF E0 B8 | 0:7 1:26 9:27 10:27 11:21 |
| 5 | $09:A311 | $4A311 | 774 | 86 | 765 | no | FF E0 B8 | 0:13 1:13 2:13 3:13 4:13 5:13 6:13 7:13 8:13 9:13 10:13 11:11 |
| 6 | $09:ACCC | $4ACCC | 1701 | 189 | 1692 | no | FF E0 B8 | 1:24 2:24 9:26 10:26 11:22 |
| 7 | $09:B379 | $4B379 | 2259 | 251 | 2259 | no | FF E0 B8 | 1:25 2:25 11:23 |
| 8 | $09:BC54 | $4BC54 | 1557 | 173 | 1548 | no | FF E0 B8 | 0:15 1:15 2:15 3:15 4:15 5:15 6:15 7:15 8:15 9:15 10:15 11:12 |
| 9 | $09:C271 | $4C271 | 567 | 63 | 558 | no | FF E0 B8 | 0:6 9:23 10:23 11:18 |
| 10 | $09:C4B0 | $4C4B0 | 3384 | 376 | 3384 | no | FF E0 B8 | 1:12 2:12 3:12 4:12 5:12 6:12 7:12 8:12 9:12 10:12 |
| 11 | $09:D9EA | $4D9EA | 1980 | 220 | 1971 | no | FF E0 B8 | 1:8 3:8 4:8 5:8 6:8 7:8 8:8 9:8 10:8 |
| 12 | $09:E1AE | $4E1AE | 450 | 50 | 378 | yes | FF E0 B8 | 2:23 3:23 7:23 9:28 10:28 11:15 |
| 13 | $0B:D0DC | $5D0DC | 1134 | 126 | 1134 | no | FF E0 B8 | 1:1 2:1 3:1 4:1 5:1 6:1 7:1 8:1 9:1 10:1 |
| 14 | $09:E97A | $4E97A | 3222 | 358 | 2646 | yes | FF E0 B8 | 0:9 1:23 3:24 4:26 5:23 6:23 9:24 10:24 |
| 15 | $09:F618 | $4F618 | 1422 | 158 | 1413 | no | FF E0 B8 | 0:10 1:4 2:4 3:4 4:4 5:4 6:4 7:4 8:4 9:4 10:4 11:25 |
| 16 | $0A:9436 | $51436 | 1269 | 141 | 1269 | no | FF E0 B8 | 0:5 1:18 2:18 3:18 4:18 5:18 6:18 7:18 8:18 9:18 10:18 11:13 |
| 17 | $0A:9933 | $51933 | 1701 | 189 | 1692 | no | FF E0 B8 | 4:23 |
| 18 | $0A:9FE0 | $51FE0 | 1701 | 189 | 1692 | no | FF E0 B8 | 3:25 11:20 |
| 19 | $0A:A68D | $5268D | 1125 | 125 | 1035 | yes | FF E0 B8 | 0:17 1:7 2:7 3:7 4:7 5:7 6:7 7:7 8:7 9:7 10:7 11:26 |
| 20 | $0A:BED6 | $53ED6 | 909 | 101 | 909 | no | FF E0 B8 | 5:26 |
| 21 | $0A:C26B | $5426B | 81 | 9 | 9 | yes | FF E0 B8 | 0:14 1:14 2:14 3:14 4:14 5:14 6:14 7:14 8:14 9:14 10:14 11:6 |
| 22 | $0A:C2C4 | $542C4 | 4509 | 501 | 4509 | no | 8F F6 B8 | 0:18 1:5 2:5 3:5 4:5 5:5 6:5 7:5 8:5 9:5 10:5 11:9 |
| 23 | $0A:E2C9 | $562C9 | 4509 | 501 | 4509 | no | FF E0 B8 | 0:3 1:22 2:22 3:22 4:22 5:22 6:22 7:22 8:22 9:22 10:22 11:28 |
| 24 | $0A:F46E | $5746E | 315 | 35 | 9 | yes | FF E0 B8 | 1:3 2:3 3:3 4:3 5:3 6:3 7:3 8:3 9:3 10:3 |
| 25 | $0B:8528 | $58528 | 1134 | 126 | 9 | yes | FF E0 B8 | 0:0 1:20 2:20 3:20 4:20 5:20 6:20 7:20 8:20 9:20 10:20 11:16 |
| 26 | $0B:899E | $5899E | 1233 | 137 | 675 | yes | FF E0 B8 | 11:17 |
| 27 | $0B:8E77 | $58E77 | 99 | 11 | 9 | yes | FF E0 B8 | 2:0 3:0 4:0 5:0 9:0 10:0 |
| 28 | $0B:A04F | $5A04F | 162 | 18 | 144 | yes | FF F4 B8 | 0:16 1:19 2:19 3:19 4:19 5:19 6:19 7:19 8:19 9:19 10:19 11:27 |
| 29 | $0B:A0F9 | $5A0F9 | 2826 | 314 | 2817 | no | FF E0 B8 | 0:4 1:6 2:6 3:6 4:6 5:6 6:6 7:6 8:6 9:6 10:6 11:10 |
| 30 | $0B:AC0B | $5AC0B | 576 | 64 | 9 | yes | FF E0 B8 | 1:16 2:16 3:16 4:16 5:16 6:16 7:16 8:16 9:16 10:16 11:0 |
| 31 | $0B:AE53 | $5AE53 | 855 | 95 | 846 | no | FF E0 B8 | 0:19 1:11 2:11 3:11 4:11 5:11 6:11 7:11 8:11 9:11 10:11 |
| 32 | $0B:8EE2 | $58EE2 | 351 | 39 | 342 | no | FF E0 B8 | 1:2 2:2 3:2 4:2 5:2 6:2 7:2 8:2 9:2 10:2 |
| 33 | $0B:C287 | $5C287 | 1026 | 114 | 1017 | no | FF E0 B8 | 1:10 2:10 3:10 4:10 5:10 6:10 7:10 8:10 9:10 10:10 |
| 34 | $0B:CD3E | $5CD3E | 918 | 102 | 342 | yes | FF E0 B8 | 4:24 |
| 35 | $0B:C691 | $5C691 | 1701 | 189 | 1692 | no | FF E0 B8 | 4:25 |
| 36 | $0B:9843 | $59843 | 2052 | 228 | 2043 | no | FF E0 B8 | 0:11 1:9 2:9 3:9 4:9 5:9 6:9 7:9 8:9 9:9 10:9 11:24 |
| 37 | $09:FBAE | $4FBAE | 5409 | 601 | 5409 | no | FF E0 B8 | 2:26 |
| 38 | $0A:F5B1 | $575B1 | 3951 | 439 | 3942 | no | FF E0 B8 | 2:8 |
| 39 | $0A:90D7 | $510D7 | 855 | 95 | 846 | no | FF E0 B8 | 7:0 11:3 |
| 40 | $0B:B628 | $5B628 | 3159 | 351 | 3159 | no | FF E0 B8 | 8:0 11:4 |
| 41 | $0B:B1B2 | $5B1B2 | 1134 | 126 | 1134 | no | FF E0 B8 | 2:27 |
| 42 | $0B:9049 | $59049 | 2034 | 226 | 2034 | no | FF E0 B8 | 8:24 11:1 |
| 43 | $0A:AAFA | $52AFA | 5076 | 564 | 5067 | no | FF E0 B8 | 1:0 |
| 44 | $09:D1F0 | $4D1F0 | 2034 | 226 | 2034 | no | FF E0 B8 | 6:0 11:2 |
| 45 | $09:A61F | $4A61F | 1701 | 189 | 1692 | no | FF E0 B8 | 6:25 |
| 46 | $0B:D552 | $5D552 | 1701 | 189 | 1692 | no | FF E0 B8 | 8:25 11:5 |

(`used by set:slot` lists every set that loads the sample, with its slot (= instrument number) in that set. Machine-readable copy: `samples.csv`.)

## Sound sets

| set | context |
|---|---|
| 0 | boot / title / main menu / Ant Information (`lda #$00 : jsl $088003` at `$00:9422`, `$AFBB`, `$B176`, `$B70A`) |
| 1-10 | in-game. Chosen by `$01:86D3[$0296]` = 1,2,3,4,5,6,7,8,9,9,9,10... (`$00:982A`). Seen: set 7 (tutorial, scenario run b1), 8 (run b2), 6 (run b3), 9 (full game) |
| 11 | loaded at `$00:AB7A` with A = `$43`. Not seen in any replay |
| `$0B` | `lda #$0B` before `jsl $088003` at `$00:B556`/`$B7CD`. That is set 11 |

| set | samples (slot order = SRCN/instrument number) | ARAM end of samples | songs | ARAM end of songs |
|---|---|---|---|---|
| 0 | 25 0 1 23 29 16 9 4 2 14 15 36 3 5 21 8 28 19 22 31 | $C6A0 | 23 | $2930 |
| 1 | 43 13 32 24 15 22 29 19 11 36 33 31 10 5 21 8 30 0 16 28 25 1 23 14 6 7 4 | $FDC0 | 44 | $319C |
| 2 | 27 13 32 24 15 22 29 19 38 36 33 31 10 5 21 8 30 0 16 28 25 1 23 12 6 7 37 41 | $FC85 | 44 | $309D |
| 3 | 27 13 32 24 15 22 29 19 11 36 33 31 10 5 21 8 30 0 16 28 25 1 23 12 14 18 | $DF06 | 44 | $301C |
| 4 | 27 13 32 24 15 22 29 19 11 36 33 31 10 5 21 8 30 0 16 28 25 1 23 17 34 35 14 | $E77F | 44 | $309C |
| 5 | 27 13 32 24 15 22 29 19 11 36 33 31 10 5 21 8 30 0 16 28 25 1 23 14 2 3 20 | $E65F | 44 | $301B |
| 6 | 44 13 32 24 15 22 29 19 11 36 33 31 10 5 21 8 30 0 16 28 25 1 23 14 2 45 | $E51B | 44 | $2F7E |
| 7 | 39 13 32 24 15 22 29 19 11 36 33 31 10 5 21 8 30 0 16 28 25 1 23 12 2 | $CF07 | 44 | $31DB |
| 8 | 40 13 32 24 15 22 29 19 11 36 33 31 10 5 21 8 30 0 16 28 25 1 23 2 42 46 | $E4DC | 44 | $3119 |
| 9 | 27 13 32 24 15 22 29 19 11 36 33 31 10 5 21 8 30 0 16 28 25 1 23 9 14 3 6 4 12 | $F160 | 44 | $345F |
| 10 | 27 13 32 24 15 22 29 19 11 36 33 31 10 5 21 8 30 0 16 28 25 1 23 9 14 3 6 4 12 | $F160 | 44 | $340C |
| 11 | 30 42 44 39 40 46 21 0 2 22 29 5 8 16 1 12 25 26 9 3 18 4 6 7 36 15 19 28 23 | $FBDA | 3 | $20D9 |
