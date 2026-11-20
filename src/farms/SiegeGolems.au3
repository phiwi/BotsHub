#CS ===========================================================================
==================================================================================
|	Siege Golems farm bot								|
|	Ice Caves of Sorrow in Hard Mode						|
|	Monk keeps Protective Spirit and Shield of Absorption up and spikes with	|
|	Shield of Judgment mirrored through Arcane Echo					|
==================================================================================
; Copyright 2025 caustic-kronos
;
; Licensed under the Apache License, Version 2.0 (the 'License');
; you may not use this file except in compliance with the License.
; You may obtain a copy of the License at
; http://www.apache.org/licenses/LICENSE-2.0
;
; Unless required by applicable law or agreed to in writing, software
; distributed under the License is distributed on an 'AS IS' BASIS,
; WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
; See the License for the specific language governing permissions and
; limitations under the License.
#CE ===========================================================================

#include-once
#include '../../lib/GWA2_ID_Maps.au3'
#include '../../lib/GWA2_ID_Skills.au3'
#include '../../lib/GWA2_ID.au3'
#include '../../lib/GWA2.au3'
#include '../../lib/Utils-Agents.au3'
#include '../../lib/Utils-Console.au3'
#include '../../lib/Utils-Storage.au3'
#include '../../lib/Utils.au3'


#Region Configuration
Global Const $SIEGE_GOLEMS_PLAYER_SKILLBAR		= 'OwUUMKX+UoS1D3VGELBRA0kAEyDA'
Global Const $SIEGE_GOLEMS_OGDEN_SKILLBAR		= 'OwUSMOIHREgAAAAAAAAA'
Global Const $SIEGE_GOLEMS_MORGAHN_SKILLBAR		= 'OQijEamM6Om4bMPeHPsBAAAAAA'

Global Const $SIEGE_GOLEMS_PROTECTIVE_SPIRIT		= 1
Global Const $SIEGE_GOLEMS_SHIELD_OF_ABSORPTION		= 2
Global Const $SIEGE_GOLEMS_SHIELD_OF_JUDGMENT		= 3
Global Const $SIEGE_GOLEMS_ARCANE_ECHO			= 4
Global Const $SIEGE_GOLEMS_MANTRA_OF_RESOLVE		= 5
Global Const $SIEGE_GOLEMS_BLESSED_AURA			= 7
Global Const $SIEGE_GOLEMS_BALTHAZARS_SPIRIT		= 8

Global Const $SIEGE_GOLEMS_OGDEN_SPELL_BREAKER		= 1
Global Const $SIEGE_GOLEMS_MORGAHN_ENDURING_HARMONY	= 1
Global Const $SIEGE_GOLEMS_MORGAHN_MAKE_HASTE		= 2

Global Const $SIEGE_GOLEMS_WEAPON_SET			= 2
#EndRegion Configuration

; ==== Constants ====
Global Const $SIEGE_GOLEMS_FARM_INFORMATIONS = 'Farms Siege Golems in Ice Caves of Sorrow in Hard Mode.' & @CRLF _
	& 'For best results, have :' & @CRLF _
	& '- 16 Protection Prayers, high Divine Favor and Inspiration Magic for Mantra of Resolve' & @CRLF _
	& '- a weapon with 20% longer enchantments and +5 energy' & @CRLF _
	& '- Ogden and Morgahn unlocked, with the hero builds loaded by the bot' & @CRLF _
	& 'The monk keeps Protective Spirit and Shield of Absorption up at all times, ' & @CRLF _
	& 'runs to the fight spot and kills with Shield of Judgment mirrored by Arcane Echo.'
Global Const $SIEGE_GOLEMS_FARM_DURATION = 4 * 60 * 1000
Global Const $SIEGE_GOLEMS_EXPLORABLE_MAP = 26

Global Const $SIEGE_GOLEMS_OUTPOST_PORTAL_X = -23036
Global Const $SIEGE_GOLEMS_OUTPOST_PORTAL_Y = -5425
Global Const $SIEGE_GOLEMS_LEAVE_X = 22889
Global Const $SIEGE_GOLEMS_LEAVE_Y = -11737

Global Const $SIEGE_GOLEMS_RUN_TO_CAST_PATH[][2] = [ _
	[22513, -11978], _
	[22197, -12282], _
	[21898, -12530], _
	[21594, -12766], _
	[21280, -12994], _
	[20949, -13189], _
	[20578, -13285], _
	[20138, -13172], _
	[19898, -12795], _
	[19720, -12449], _
	[19529, -12030], _
	[19402, -11667], _
	[19286, -11295], _
	[19175, -10923], _
	[19067, -10556], _
	[18955, -10171], _
	[18847, -9801], _
	[18740, -9433], _
	[18632, -9060], _
	[18523, -8687] _
]

Global Const $SIEGE_GOLEMS_RUN_TO_FIGHT_PATH[][2] = [ _
	[18225, -8421], _
	[17864, -8285], _
	[17477, -8265], _
	[17091, -8282], _
	[16700, -8306], _
	[16310, -8328], _
	[15922, -8339], _
	[15529, -8331], _
	[15141, -8289], _
	[14711, -8155], _
	[14272, -8050], _
	[14141, -7675], _
	[14434, -7333], _
	[14805, -7220], _
	[15186, -7122], _
	[15563, -7030], _
	[15898, -6840], _
	[16203, -6589], _
	[16394, -6214], _
	[16547, -5851], _
	[16721, -5500], _
	[16811, -5398] _
]

Global Const $SIEGE_GOLEMS_ECHO_DELAY_MS = 20000
Global Const $SIEGE_GOLEMS_FIGHT_TIMEOUT_MS = 240000
Global Const $SIEGE_GOLEMS_FIGHT_SETTLE_MS = 1500
Global Const $SIEGE_GOLEMS_PROTECTIVE_SPIRIT_ENERGY = 15

Global $siege_golems_farm_setup = False
Global $siege_golems_ogden_hero = Null
Global $siege_golems_morgahn_hero = Null
Global $siege_golems_mantra_active = False
Global $siege_golems_soj_timer = 0


;~ Main method to farm Siege Golems
Func SiegeGolemsFarm()
	If Not $siege_golems_farm_setup And SetupSiegeGolemsFarm() == $FAIL Then Return $PAUSE

	Local $result = SiegeGolemsRun()
	If $result == $SUCCESS Then Info('Successfully cleared the Siege Golems')
	If $result == $FAIL Then Info('Player died. Could not clear the Siege Golems')
	TravelToOutpost($ID_ICE_CAVES_OF_SORROW, $district_name)
	Return $result
EndFunc


Func SetupSiegeGolemsFarm()
	Info('Setting up farm')
	If TravelToOutpost($ID_ICE_CAVES_OF_SORROW, $district_name) == $FAIL Then Return $FAIL
	SwitchMode($ID_HARD_MODE)
	If SiegeGolemsSetupTeam() == $FAIL Then Return $FAIL
	If SiegeGolemsSetupPlayer() == $FAIL Then Return $FAIL
	If SiegeGolemsSetupHeroes() == $FAIL Then Return $FAIL
	$siege_golems_farm_setup = True
	Info('Preparations complete')
	Return $SUCCESS
EndFunc


Func SiegeGolemsSetupTeam()
	KickAllHeroes()
	RandomSleep(500)
	If AddRequiredHero($ID_OGDEN) == $FAIL Then Return $FAIL
	If AddRequiredHero($ID_GENERAL_MORGAHN) == $FAIL Then Return $FAIL

	Local $timer = TimerInit()
	While GetPartySize() < 3 And TimerDiff($timer) < 9000
		RandomSleep(250)
	WEnd

	$siege_golems_ogden_hero = GetHeroNumberByHeroID($ID_OGDEN)
	$siege_golems_morgahn_hero = GetHeroNumberByHeroID($ID_GENERAL_MORGAHN)
	If $siege_golems_ogden_hero == Null Or $siege_golems_morgahn_hero == Null Then
		Warn('Siege Golems team: Ogden and Morgahn did not join. Party=' & GetPartySize() & ', heroes=' & GetHeroCount())
		Return $FAIL
	EndIf
	Return $SUCCESS
EndFunc


Func SiegeGolemsSetupPlayer()
	If DllStructGetData(GetMyAgent(), 'Primary') <> $ID_MONK Then
		Warn('You need to run this farm bot as Monk')
		Return $FAIL
	EndIf
	Info('Setting up player build skill bar')
	LoadSkillTemplate($SIEGE_GOLEMS_PLAYER_SKILLBAR)
	RandomSleep(250)
	ChangeWeaponSet($SIEGE_GOLEMS_WEAPON_SET)
	Return $SUCCESS
EndFunc


Func SiegeGolemsSetupHeroes()
	Info('Setting up hero build skill bars')
	LoadSkillTemplate($SIEGE_GOLEMS_OGDEN_SKILLBAR, $siege_golems_ogden_hero)
	LoadSkillTemplate($SIEGE_GOLEMS_MORGAHN_SKILLBAR, $siege_golems_morgahn_hero)
	RandomSleep(250)
	DisableHeroSkillSlot($siege_golems_ogden_hero, $SIEGE_GOLEMS_OGDEN_SPELL_BREAKER)
	DisableHeroSkillSlot($siege_golems_morgahn_hero, $SIEGE_GOLEMS_MORGAHN_ENDURING_HARMONY)
	DisableHeroSkillSlot($siege_golems_morgahn_hero, $SIEGE_GOLEMS_MORGAHN_MAKE_HASTE)
	Return $SUCCESS
EndFunc


;~ One run: rezone into a fresh instance, run to the cast spot, then run to the fight spot
Func SiegeGolemsRun()
	If SiegeGolemsEnterExplorable() == $FAIL Then Return $PAUSE
	If SiegeGolemsRezone() == $FAIL Then Return $PAUSE

	ChangeWeaponSet($SIEGE_GOLEMS_WEAPON_SET)
	SiegeGolemsCastMaintainedEnchants()
	If SiegeGolemsWalkPath($SIEGE_GOLEMS_RUN_TO_CAST_PATH) == $FAIL Then Return $FAIL

	SiegeGolemsCastPreparation()
	If SiegeGolemsWalkPath($SIEGE_GOLEMS_RUN_TO_FIGHT_PATH) == $FAIL Then Return $FAIL

	Return SiegeGolemsFight()
EndFunc


Func SiegeGolemsEnterExplorable()
	Info('Entering Ice Caves of Sorrow')
	MoveTo($SIEGE_GOLEMS_OUTPOST_PORTAL_X, $SIEGE_GOLEMS_OUTPOST_PORTAL_Y, 150)
	Move($SIEGE_GOLEMS_OUTPOST_PORTAL_X - 150, $SIEGE_GOLEMS_OUTPOST_PORTAL_Y - 150)
	If Not WaitMapLoading($SIEGE_GOLEMS_EXPLORABLE_MAP) Then
		Warn('Could not enter Ice Caves of Sorrow from the outpost')
		Return $FAIL
	EndIf
	RandomSleep(500)
	Return $SUCCESS
EndFunc


Func SiegeGolemsRezone()
	Info('Rezoning')
	MoveTo($SIEGE_GOLEMS_LEAVE_X, $SIEGE_GOLEMS_LEAVE_Y, 200)
	Move($SIEGE_GOLEMS_LEAVE_X + 350, $SIEGE_GOLEMS_LEAVE_Y + 350)
	If Not WaitMapLoading($ID_ICE_CAVES_OF_SORROW) Then
		Warn('Could not leave Ice Caves of Sorrow')
		Return $FAIL
	EndIf
	RandomSleep(500)
	Return SiegeGolemsEnterExplorable()
EndFunc


Func SiegeGolemsCastMaintainedEnchants()
	Local $me = GetMyAgent()
	If GetEffect($ID_BALTHAZARS_SPIRIT) == Null Then UseSkillEx($SIEGE_GOLEMS_BALTHAZARS_SPIRIT, $me)
	RandomSleep(250)
	If GetEffect($ID_BLESSED_AURA) == Null Then UseSkillEx($SIEGE_GOLEMS_BLESSED_AURA, $me)
	RandomSleep(250)
EndFunc


Func SiegeGolemsWalkPath($path)
	For $waypoint In $path
		If CheckStuck('Siege Golems', $SIEGE_GOLEMS_FARM_DURATION) == $FAIL Then Return $FAIL
		If IsPlayerDead() Then Return $FAIL
		MoveTo($waypoint[0], $waypoint[1], 120, SiegeGolemsMaintainBuffs)
	Next
	Return $SUCCESS
EndFunc


Func SiegeGolemsCastPreparation()
	Info('Casting the preparations')
	CancelAllHeroes()
	RandomSleep(250)

	Local $me = GetMyAgent()
	UseHeroSkill($siege_golems_morgahn_hero, $SIEGE_GOLEMS_MORGAHN_ENDURING_HARMONY, $me)
	RandomSleep(150)
	UseHeroSkill($siege_golems_morgahn_hero, $SIEGE_GOLEMS_MORGAHN_MAKE_HASTE, $me)
	RandomSleep(150)
	UseHeroSkill($siege_golems_ogden_hero, $SIEGE_GOLEMS_OGDEN_SPELL_BREAKER, $me)
	RandomSleep(500)

	UseSkillEx($SIEGE_GOLEMS_PROTECTIVE_SPIRIT, $me)
	UseSkillEx($SIEGE_GOLEMS_SHIELD_OF_ABSORPTION)
EndFunc


Func SiegeGolemsMaintainBuffs()
	If IsPlayerDead() Then Return

	Local $me = GetMyAgent()
	If GetEffect($ID_BLESSED_AURA) == Null And IsRecharged($SIEGE_GOLEMS_BLESSED_AURA) Then UseSkill($SIEGE_GOLEMS_BLESSED_AURA, $me)
	If GetEffect($ID_BALTHAZARS_SPIRIT) == Null And IsRecharged($SIEGE_GOLEMS_BALTHAZARS_SPIRIT) Then UseSkill($SIEGE_GOLEMS_BALTHAZARS_SPIRIT, $me)
	If GetEffect($ID_PROTECTIVE_SPIRIT) == Null And IsRecharged($SIEGE_GOLEMS_PROTECTIVE_SPIRIT) And GetEnergy() >= $SIEGE_GOLEMS_PROTECTIVE_SPIRIT_ENERGY Then
		UseSkill($SIEGE_GOLEMS_PROTECTIVE_SPIRIT, $me)
	EndIf
	If GetEffect($ID_SHIELD_OF_ABSORPTION) == Null And IsRecharged($SIEGE_GOLEMS_SHIELD_OF_ABSORPTION) And GetEnergy() >= 5 Then
		UseSkill($SIEGE_GOLEMS_SHIELD_OF_ABSORPTION)
	EndIf
	If $siege_golems_mantra_active And GetEffect($ID_MANTRA_OF_RESOLVE) == Null And IsRecharged($SIEGE_GOLEMS_MANTRA_OF_RESOLVE) And GetEnergy() >= 5 Then
		UseSkill($SIEGE_GOLEMS_MANTRA_OF_RESOLVE)
	EndIf
EndFunc


Func SiegeGolemsFight()
	Info('Spiking the Siege Golems')
	$siege_golems_mantra_active = True
	$siege_golems_soj_timer = 0

	Local $fightTimer = TimerInit()
	Local $foesCount = CountFoesInRangeOfAgent(GetMyAgent(), $RANGE_EARSHOT + 400)
	While $foesCount > 0 And TimerDiff($fightTimer) < $SIEGE_GOLEMS_FIGHT_TIMEOUT_MS
		SiegeGolemsMaintainBuffs()
		SiegeGolemsCastSpike()
		SiegeGolemsApproachTarget()
		Sleep(250)
		If IsPlayerDead() Then Return $FAIL
		$foesCount = CountFoesInRangeOfAgent(GetMyAgent(), $RANGE_EARSHOT + 400)
	WEnd

	If IsPlayerDead() Then Return $FAIL
	If $foesCount > 0 Then Warn('Siege Golems fight: timed out with ' & $foesCount & ' foes left')
	Info('Siege Golems cleared')
	$siege_golems_mantra_active = False
	RandomSleep($SIEGE_GOLEMS_FIGHT_SETTLE_MS)
	PickUpItems(SiegeGolemsMaintainBuffs)
	Return $SUCCESS
EndFunc


;~ The echo only mirrors Shield of Judgment 20s after the original cast, so the spike is on a fixed clock
Func SiegeGolemsCastSpike()
	If GetSkillbarSkillID($SIEGE_GOLEMS_ARCANE_ECHO) == $ID_SHIELD_OF_JUDGMENT Then
		If $siege_golems_soj_timer <> 0 And TimerDiff($siege_golems_soj_timer) < $SIEGE_GOLEMS_ECHO_DELAY_MS Then Return
		If Not IsRecharged($SIEGE_GOLEMS_ARCANE_ECHO) Then Return
		SiegeGolemsCastShieldOfJudgment($SIEGE_GOLEMS_ARCANE_ECHO)
		Return
	EndIf

	If Not IsRecharged($SIEGE_GOLEMS_ARCANE_ECHO) Or Not IsRecharged($SIEGE_GOLEMS_SHIELD_OF_JUDGMENT) Then Return
	If GetNearestEnemyToAgent(GetMyAgent(), $RANGE_SPELLCAST) == Null Then Return
	UseSkillEx($SIEGE_GOLEMS_ARCANE_ECHO)
	SiegeGolemsCastShieldOfJudgment($SIEGE_GOLEMS_SHIELD_OF_JUDGMENT)
EndFunc


Func SiegeGolemsCastShieldOfJudgment($skillSlot)
	Local $foe = GetNearestEnemyToAgent(GetMyAgent(), $RANGE_SPELLCAST)
	If $foe == Null Then Return
	UseSkill($skillSlot, $foe)
	$siege_golems_soj_timer = TimerInit()
EndFunc


Func SiegeGolemsApproachTarget()
	Local $me = GetMyAgent()
	Local $foe = GetNearestEnemyToAgent($me, $RANGE_EARSHOT + 400)
	If $foe == Null Then Return
	If GetDistance($me, $foe) <= $RANGE_SPELLCAST Then Return
	Move(DllStructGetData($foe, 'X'), DllStructGetData($foe, 'Y'))
EndFunc
