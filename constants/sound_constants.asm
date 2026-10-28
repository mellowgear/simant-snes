; constants/sound_constants.asm -- APU command values used by game code.
; The port protocol constants (SND_STOP, SND_MASTER_VOL, SND_FADE_OUT, SND_PAUSE, SND_UPLOAD,
; SND_RESET) and SONG_* / SAMPLE_* ids are defined in audio/constants.asm (not redefined here).
; Play slot k of the loaded set: command 2*(k+1). Slot meaning depends on the set (docs/songs.md).

.define SND_SLOT(k) 2*((k)+1)

SNDCMD_MUSIC_OVERVIEW  = $02    ; sets 1-10; title in set 0
SNDCMD_MUSIC_BLACK_NEST = $04
SNDCMD_MUSIC_RED_NEST  = $06
SNDCMD_MUSIC_SCENARIO_WON = $08
SNDCMD_MUSIC_SURFACE   = $16    ; per-set surface theme
SNDCMD_SFX_DIG         = $1C
SNDCMD_SFX_HUNGRY      = $20
SNDCMD_SFX_PICK_UP     = $24
SNDCMD_SFX_ALERT       = $26
SNDCMD_SFX_FIGHT       = $28
SNDCMD_SFX_CURSOR      = $2C
SNDCMD_SFX_SELECT      = $2E
SNDCMD_SFX_EAT         = $30
SNDCMD_SFX_RECRUIT     = $36
SNDCMD_SFX_OUTLET      = $3E    ; YA death cause 10 (set-dependent slot)
SNDCMD_SFX_SQUASH      = $40    ; mower rectangle; human coming in sets 9/10
SNDCMD_SFX_MOWER       = $42    ; Full Game ambient / mower engine on port 2
SNDCMD_SFX_HUMAN       = $44
SNDCMD_SFX_QUEEN_DESTROYED = $4A
SNDCMD_SFX_SPIDER_SPOT = $52    ; spider found the yellow ant
SNDCMD_SFX_LAY_EGGS    = $56
SNDCMD_SFX_FED         = $58
SNDCMD_FADE_3S         = $C4

APU_PORT_MUSIC = 0
APU_PORT_SFX1  = 1
APU_PORT_SFX2  = 2
APU_PORT_SFX3  = 3
