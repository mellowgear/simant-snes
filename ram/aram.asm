; ram/aram.asm -- SPC700 audio RAM map (docs/spc_driver.md)
; Equates only, emits no bytes.

; ------------------------------------------------------------------------------
; SPC700 ARAM (64 KB; SPC700 addresses, NOT 65816 addresses)
; Values are the plain 16-bit ARAM address.

aramCurPlayer                = $0000 ; [1] current player 3..0
aramCurVoice                 = $0001 ; [1] current DSP voice
aramCurVoiceBit              = $0002 ; [1] voice bit
aramCurTrack                 = $0003 ; [1] track index X = player*8+voice
aramOwnedVoices              = $0004 ; [1] voices owned by higher players
aramSeqPtr                   = $0005 ; [2] sequence read pointer
aramPitchEnvValue            = $0007 ; [2] pitch envelope value
aramVolEnvValue              = $0009 ; [1] volume envelope value
aramTemp                     = $000A ; [8] temporaries ($0E/$0F NoteToPitch result)
aramFLGShadow                = $0014 ; [1] FLG shadow
aramNONShadow                = $0015 ; [1] NON
aramKONShadow                = $0016 ; [1] KON
aramKOFFShadow               = $0017 ; [1] KOFF
aramEONShadow                = $0018 ; [1] EON
aramPMONShadow               = $0019 ; [1] PMON (never set)
aramFade                     = $001A ; [6] master fade: frames left, step, volume 8.8
aramPlayerPaused             = $0020 ; [4] per player
aramPlayerTempo              = $0024 ; [4] per player
aramPlayerVolume             = $0028 ; [4] per player
aramPlayerTranspose          = $002C ; [4] per player
aramLastPortCmd              = $0030 ; [4] last command per port
aramVoiceSRCN                = $0048 ; [8] SRCN cache per voice
aramNoteTicks                = $0050 ; [$20] ticks left per track
aramVolEnvFrame              = $0070 ; [$20] per track
aramVolEnvNum                = $0090 ; [$20] per track
aramPitchEnvFrame            = $00B0 ; [$20] per track
aramPitchEnvNum              = $00D0 ; [$20] per track
aramIO                       = $00F0 ; [$10] SPC I/O $F0-$FF
aramStack                    = $0100 ; [$20] stack (SP=$1F)
aramTrackPtrLo               = $0120 ; [$20] sequence pointer lo
aramTrackPtrHi               = $0140 ; [$20] hi (0 = track off)
aramTempoAcc                 = $0160 ; [$20] tempo accumulator
aramInstrument               = $0180 ; [$20] instrument
aramTrackTranspose           = $01A0 ; [$20] transpose
aramPitchLo                  = $0200 ; [$20] pitch x2 lo
aramPitchHi                  = $0220 ; [$20] pitch hi (bit7 resting)
aramVolRFrac                 = $0240 ; [$20]
aramVolR                     = $0260 ; [$20]
aramVolLFrac                 = $0280 ; [$20]
aramVolL                     = $02A0 ; [$20]
aramSlideRLo                 = $02C0 ; [$20] right slide step
aramSlideRHi                 = $02E0 ; [$20]
aramFineTune                 = $0300 ; [$20]
aramSlideLLo                 = $0320 ; [$20] left slide step
aramSlideLHi                 = $0340 ; [$20]
aramVolSlideFrames           = $0360 ; [$20]
aramPortaLo                  = $0380 ; [$20] portamento step
aramPortaHi                  = $03A0 ; [$20]
aramNoiseOn                  = $03C0 ; [$20]
aramEchoOn                   = $03E0 ; [$20]
aramLoopCounters             = $0400 ; [$80] 4 per track ($0400+X*4+n)
aramCallDepth                = $0480 ; [$20]
aramCallStackLo              = $0500 ; [$80] return lo $0500+X*4+d
aramCallStackHi              = $0580 ; [$80]
aramDriver                   = $0600 ; [$CFF] driver code + tables
aramSongTable                = $1300 ; [$80] song pointer table (64 words)
aramSongData                 = $1380 ; [$2980] song data of the loaded set
aramSampleDir                = $3D00 ; [$84] DSP DIR=$3D, 33 entries
aramInstruments              = $3D84 ; [$63] 3 bytes per slot ADSR1/ADSR2/GAIN
aramSamples                  = $3DE7 ; [$C119] BRR samples (packed, < $FF00)
