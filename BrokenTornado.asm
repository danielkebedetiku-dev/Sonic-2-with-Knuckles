	; ===========================================================================
	; Broken Tornado Demake - Story & Zone Progression
	; ===========================================================================
	
BrokenTornado_StartStory:
	; Kolla vilken karaktär som valdes på titelmenyn:
	; Player_mode: 0 = Sonic & Tails, 1 = Sonic, 2 = Tails, 3 = Knuckles
	cmpi.w #2,(Player_mode).w
	beq.s.startTailsStory
	
	; --- STARTA SONIC STORY ---
	move.w #1,(Player_mode).w; Endast Sonic
	move.b #0,(Story_Mode).w
	move.b #0,(Story_Step).w
	move.w #metropolis_zone_act_3,(Current_ZoneAndAct).w
	rts
	
.startTailsStory:
	; --- STARTA TAILS STORY ---
	move.w #2,(Player_mode).w; Endast Tails
	move.b #1,(Story_Mode).w
	move.b #0,(Story_Step).w
	move.w #emerald_hill_zone_act_1,(Current_ZoneAndAct).w
	rts
	
	; ---------------------------------------------------------------------------
	; Anropas från rad 27938 när en akt har klarats av
	; ---------------------------------------------------------------------------
BrokenTornado_NextStage:
	; Kolla först om Tails precis klarade Chemical Plant Act 1 med >= 50 ringar
	cmpi.b #1,(Story_Mode).w
	bne.s.notTailsCPZ
	cmpi.w #chemical_plant_zone_act_1,(Current_ZoneAndAct).w
	bne.s.notTailsCPZ
	cmpi.w #50,(Ring_count).w
	blo.s.notTailsCPZ
	move.b #1,(Tails_50_Rings).w; Tails samlade 50+ ringar!
	
.notTailsCPZ:
	addq.b #1,(Story_Step).w; Nästa steg (1, 2 eller 3)
	moveq#0,d0
	move.b(Story_Step).w,d0
	cmpi.b #4,d0; Klarat alla 4 banorna?
	bhs.sBrokenTornado_Ending; Ja -> Gå till slutet!
	
	tst.b(Story_Mode).w
	bne.s.loadTailsTable
	
	; --- SONIC STORY ORDNING ---
	add.wd0,d0
	move.wSonicStory_Zones(pc,d0.w),d0
	jmploc_1429C
	
	; --- TAILS STORY ORDNING ---
.loadTailsTable:
	; Vid steg 2 (Wing Fortress) byter vi till spelbar Sonic!
	cmpi.b #2,d0
	bne.s.keepTails
	move.w #1,(Player_mode).w; Byt karaktär till Sonic
	
.keepTails:
	add.wd0,d0
	move.wTailsStory_Zones(pc,d0.w),d0
	jmploc_1429C
	
SonicStory_Zones:
	dc.wmetropolis_zone_act_3; Steg 0
	dc.waquatic_ruin_zone_act_1; Steg 1
	dc.wwing_fortress_zone_act_1; Steg 2
	dc.wemerald_hill_zone_act_1; Steg 3
	
TailsStory_Zones:
	dc.wemerald_hill_zone_act_1; Steg 0
	dc.wchemical_plant_zone_act_1; Steg 1
	dc.wwing_fortress_zone_act_1; Steg 2 (Spelbar Sonic)
	dc.wemerald_hill_zone_act_1; Steg 3
	
	; ---------------------------------------------------------------------------
	; Slutlogik (Bad Ending vs. Good / True Ending)
	; ---------------------------------------------------------------------------
BrokenTornado_Ending:
	tst.b(Got_Last_Emerald).w
	beq.s.badEnding
	tst.b(Tails_50_Rings).w
	beq.s.badEnding
	
.goodAndTrueEnding:
	move.b #GameModeID_EndingSequence,(Game_mode).w
	rts
	
.badEnding:
	move.b #GameModeID_TitleScreen,(Game_mode).w
	rts
