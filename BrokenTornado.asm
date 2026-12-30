; ===========================================================================
; Broken Tornado Demake - Story & Zone Progression
; ===========================================================================

BrokenTornado_StartStory:
	cmpi.w #2,(Player_mode).w
	beq.s .startTailsStory

	; --- STARTA SONIC STORY ---
	move.w #1,(Player_mode).w
	move.b #0,(Story_Mode).w
	move.b #0,(Story_Step).w
	move.w #metropolis_zone_act_3,(Current_ZoneAndAct).w
	rts

.startTailsStory:
	; --- STARTA TAILS STORY ---
	move.w #2,(Player_mode).w
	move.b #1,(Story_Mode).w
	move.b #0,(Story_Step).w
	move.w #emerald_hill_zone_act_1,(Current_ZoneAndAct).w
	rts

; ---------------------------------------------------------------------------
; Anropas nar en akt har klarats av
; ---------------------------------------------------------------------------
BrokenTornado_NextStage:
	cmpi.b #1,(Story_Mode).w
	bne.s .notTailsCPZ
	cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
	bne.s .notTailsCPZ
	cmpi.w #50,(Ring_count).w
	blo.s .notTailsCPZ
	move.b #1,(Tails_50_Rings).w

.notTailsCPZ:
	addq.b #1,(Story_Step).w
	moveq #0,d0
	move.b (Story_Step).w,d0
	cmpi.b #4,d0
	bhs.s BrokenTornado_Ending

	tst.b (Story_Mode).w
	bne.s .loadTailsTable

	; --- SONIC STORY ORDNING ---
	add.w d0,d0
	move.w SonicStory_Zones(pc,d0.w),d0
	jmp loc_1429C

	; --- TAILS STORY ORDNING ---
.loadTailsTable:
	cmpi.b #2,d0
	bne.s .keepTails
	move.w #1,(Player_mode).w

.keepTails:
	add.w d0,d0
	move.w TailsStory_Zones(pc,d0.w),d0
	jmp loc_1429C

SonicStory_Zones:
	dc.w metropolis_zone_act_3
	dc.w aquatic_ruin_zone_act_1
	dc.w wing_fortress_zone_act_1
	dc.w emerald_hill_zone_act_1

TailsStory_Zones:
	dc.w emerald_hill_zone_act_1
	dc.w chemical_plant_zone_act_1
	dc.w wing_fortress_zone_act_1
	dc.w emerald_hill_zone_act_1

; ---------------------------------------------------------------------------
; Slutlogik (Bad Ending vs. Good / True Ending)
; ---------------------------------------------------------------------------
BrokenTornado_Ending:
	tst.b (Got_Last_Emerald).w
	beq.s .badEnding
	tst.b (Tails_50_Rings).w
	beq.s .badEnding

.goodAndTrueEnding:
	move.b #GameModeID_EndingSequence,($FFFFF600).w
	rts

.badEnding:
	move.b #GameModeID_TitleScreen,($FFFFF600).w
	rts
