	; $01:9C04: rest of ScenarioIconX (text/history_labels.asm)
	.byte $A0, $A0, $E0, $E0
ScenarioIconY:	; $01:9C08: per scenario: icon Y, read by actor_procs_2 and scenario_select
	.byte $2F, $6F, $2F, $6F, $2F, $6F, $2F, $6F
ScenarioCursorDpadDelta:	; $01:9C10: cursor move per d-pad state on the scenario select screen
	.byte $00, $02, $FE, $00, $01, $00, $00, $00
	.byte $FF, $00, $00, $00, $00, $00, $00, $00
