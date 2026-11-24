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
#include '../utilities/SupportTeam.au3'


#Region Configuration
Global Const $SIEGE_GOLEMS_PLAYER_SKILLBAR		= 'OwUUMKX+UoS1D3VGELBRA0kAEyDA'
Global Const $SIEGE_GOLEMS_OGDEN_SKILLBAR		= 'OwUSMOIHREgAAAAAAAAA'
Global Const $SIEGE_GOLEMS_MORGAHN_SKILLBAR		= 'OQijEamM6Om4bMPeHPsBAAAAAA'

Global Const $SIEGE_GOLEMS_PROTECTIVE_SPIRIT		= 1
Global Const $SIEGE_GOLEMS_SHIELD_OF_ABSORPTION		= 2
Global Const $SIEGE_GOLEMS_SHIELD_OF_JUDGMENT		= 3
Global Const $SIEGE_GOLEMS_ARCANE_ECHO			= 4
Global Const $SIEGE_GOLEMS_MANTRA_OF_RESOLVE		= 5
Global Const $SIEGE_GOLEMS_I_AM_UNSTOPPABLE		= 6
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
Global Const $SIEGE_GOLEMS_FARM_DURATION = 8 * 60 * 1000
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

Global Const $SIEGE_GOLEMS_RUN_TO_SECOND_FIGHT_PATH[][2] = [ _
	[16729, -5236], _
	[16446, -5330], _
	[16186, -5461], _
	[15922, -5583], _
	[15685, -5556], _
	[15390, -5638], _
	[15144, -5575], _
	[14881, -5564], _
	[14595, -5516], _
	[14334, -5394], _
	[14164, -5213], _
	[14065, -4924], _
	[14038, -4795], _
	[13989, -4391], _
	[13981, -4324], _
	[13969, -4238], _
	[13963, -4151], _
	[13963, -4065], _
	[13966, -3993], _
	[13974, -3862], _
	[13984, -3647], _
	[13988, -3491] _
]

Global Const $SIEGE_GOLEMS_ECHO_DELAY_MS = 19000
Global Const $SIEGE_GOLEMS_FIGHT_TIMEOUT_MS = 240000
Global Const $SIEGE_GOLEMS_FIGHT_SETTLE_MS = 1500
Global Const $SIEGE_GOLEMS_PROTECTIVE_SPIRIT_ENERGY = 15
Global Const $SIEGE_GOLEMS_ENGAGE_RANGE = $RANGE_LONGBOW
Global Const $SIEGE_GOLEMS_AGGRO_CHECK_WAYPOINTS = 6
Global Const $SIEGE_GOLEMS_APPROACH_GUARD_RANGE = $RANGE_LONGBOW
Global Const $SIEGE_GOLEMS_STATUS_LOG_MS = 1000
Global Const $SIEGE_GOLEMS_PS_REFRESH_MS = 11000
Global Const $SIEGE_GOLEMS_MANTRA_REFRESH_MS = 49000
Global Const $SIEGE_GOLEMS_IAU_REFRESH_MS = 18000

Global $siege_golems_farm_setup = False
Global $siege_golems_ogden_hero = Null
Global $siege_golems_morgahn_hero = Null
Global $siege_golems_mantra_active = False
Global $siege_golems_prot_active = False
Global $siege_golems_aggro_check = False
Global $siege_golems_soj_timer = 0
Global $siege_golems_log_handle = -1
Global $siege_golems_log_timer = 0
Global $siege_golems_log_run = 0
Global $siege_golems_status_timer = 0
Global $siege_golems_fight_started = False
Global $siege_golems_spike_while_walking = False
Global $siege_golems_ps_timer = 0
Global $siege_golems_soa_timer = 0
Global $siege_golems_mantra_timer = 0
Global $siege_golems_iau_timer = 0
Global $siege_golems_holding = False


;~ Main method to farm Siege Golems
Func SiegeGolemsFarm()
	If $siege_golems_log_handle == -1 Then SiegeGolemsLogInit()
	$siege_golems_log_run += 1
	$siege_golems_ps_timer = 0
	$siege_golems_soa_timer = 0
	$siege_golems_mantra_timer = 0
	$siege_golems_iau_timer = 0
	$siege_golems_holding = False
	SiegeGolemsLogWrite('run_start')

	If Not $siege_golems_farm_setup And SetupSiegeGolemsFarm() == $FAIL Then Return $PAUSE

	Local $result = SiegeGolemsRun()
	If $result == $SUCCESS Then Info('Successfully cleared the Siege Golems')
	If $result == $FAIL Then Info(IsPlayerDead() ? 'Player died. Could not clear the Siege Golems' : 'Run aborted. Could not clear the Siege Golems')
	SiegeGolemsLogWrite('run_end', 'result=' & $result)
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
	SupportTeamOpenHeroPanels('Siege Golems')
	$siege_golems_farm_setup = True
	Info('Preparations complete')
	Return $SUCCESS
EndFunc


Func SiegeGolemsSetupTeam()
	Local $heroIDs[2] = [$ID_OGDEN, $ID_GENERAL_MORGAHN]
	If Not SupportTeamHasExactHeroes($heroIDs, 3) Then
		KickAllHeroes()
		RandomSleep(500)
		If AddRequiredHero($ID_OGDEN) == $FAIL Then Return $FAIL
		If AddRequiredHero($ID_GENERAL_MORGAHN) == $FAIL Then Return $FAIL

		Local $timer = TimerInit()
		While GetPartySize() < 3 And TimerDiff($timer) < 9000
			RandomSleep(250)
		WEnd
	EndIf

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
	If Not HeroHasTemplate(0, $SIEGE_GOLEMS_PLAYER_SKILLBAR) Then
		LoadSkillTemplate($SIEGE_GOLEMS_PLAYER_SKILLBAR)
		RandomSleep(250)
	EndIf
	ChangeWeaponSet($SIEGE_GOLEMS_WEAPON_SET)
	Return $SUCCESS
EndFunc


Func SiegeGolemsSetupHeroes()
	Info('Setting up hero build skill bars')
	If Not HeroHasTemplate($siege_golems_ogden_hero, $SIEGE_GOLEMS_OGDEN_SKILLBAR) Then
		LoadSkillTemplate($SIEGE_GOLEMS_OGDEN_SKILLBAR, $siege_golems_ogden_hero)
		RandomSleep(250)
	EndIf
	If Not HeroHasTemplate($siege_golems_morgahn_hero, $SIEGE_GOLEMS_MORGAHN_SKILLBAR) Then
		LoadSkillTemplate($SIEGE_GOLEMS_MORGAHN_SKILLBAR, $siege_golems_morgahn_hero)
		RandomSleep(250)
	EndIf
	SiegeGolemsLockHeroSkills()
	Return $SUCCESS
EndFunc


;~ The hand-cast hero skills stay off the hero AI, which re-enables them whenever the team build is reloaded
Func SiegeGolemsLockHeroSkills()
	DisableHeroSkillSlot($siege_golems_ogden_hero, $SIEGE_GOLEMS_OGDEN_SPELL_BREAKER)
	DisableHeroSkillSlot($siege_golems_morgahn_hero, $SIEGE_GOLEMS_MORGAHN_ENDURING_HARMONY)
	DisableHeroSkillSlot($siege_golems_morgahn_hero, $SIEGE_GOLEMS_MORGAHN_MAKE_HASTE)
EndFunc


;~ One run: rezone into a fresh instance, run to the cast spot, then run to the fight spot
Func SiegeGolemsRun()
	If SiegeGolemsEnterExplorable() == $FAIL Then Return $PAUSE
	If SiegeGolemsRezone() == $FAIL Then Return $PAUSE

	SiegeGolemsLockHeroSkills()
	$siege_golems_prot_active = False
	$siege_golems_fight_started = False
	ChangeWeaponSet($SIEGE_GOLEMS_WEAPON_SET)
	SiegeGolemsCastMaintainedEnchants()
	If SiegeGolemsWalkPath($SIEGE_GOLEMS_RUN_TO_CAST_PATH, False, False, $SIEGE_GOLEMS_APPROACH_GUARD_RANGE) == $FAIL Then Return $FAIL

	SiegeGolemsCastPreparation()
	If SiegeGolemsWalkPath($SIEGE_GOLEMS_RUN_TO_FIGHT_PATH, True) == $FAIL Then Return $FAIL

	If SiegeGolemsWalkPath($SIEGE_GOLEMS_RUN_TO_SECOND_FIGHT_PATH, True, True) == $FAIL Then Return $FAIL
	Return SiegeGolemsFight()
EndFunc


;~ The first pack is meant to die on the move, so the whole opener goes up in one burst and keeps running while the second spot is walked
Func SiegeGolemsStartFightChoreo()
	Info('Starting the fight choreo')
	$siege_golems_mantra_active = True
	$siege_golems_aggro_check = True
	$siege_golems_soj_timer = 0
	SiegeGolemsLogWrite('fight_choreo_start', 'foes=' & CountFoesInRangeOfAgent(GetMyAgent(), $RANGE_EARSHOT + 400) & ';iau_ready=' & (IsRecharged($SIEGE_GOLEMS_I_AM_UNSTOPPABLE) ? 1 : 0))
	SiegeGolemsCastUnstoppableIfAggroed()
	SiegeGolemsCastMantra()
	SiegeGolemsCastSpike()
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


Func SiegeGolemsWalkPath($path, $aggroCheck = False, $spikeWhileWalking = False, $guardRange = 0)
	Local $count = UBound($path)
	;~ Once the fight choreo runs there are golems the whole way, so the shout is armed from the first waypoint
	Local $aggroFrom = $aggroCheck ? ($spikeWhileWalking ? 0 : $count - $SIEGE_GOLEMS_AGGRO_CHECK_WAYPOINTS) : $count
	$siege_golems_spike_while_walking = $spikeWhileWalking
	For $index = 0 To $count - 1
		If CheckStuck('Siege Golems', $SIEGE_GOLEMS_FARM_DURATION) == $FAIL Then Return $FAIL
		If IsPlayerDead() Then Return $FAIL
		;~ Ice Imps sometimes sit on the bridge, so the run stops outside their aggro range and casts from there
		If $guardRange > 0 Then
			Local $guardedFoes = CountFoesInRangeOfCoords($path[$index][0], $path[$index][1], $guardRange)
			If $guardedFoes > 0 Then
				Info('Foes near point ' & ($index + 1) & '/' & $count & ' - stopping short to cast')
				SiegeGolemsLogWrite('approach_guard', 'index=' & ($index + 1) & '/' & $count & ';foes=' & $guardedFoes)
				ExitLoop
			EndIf
		EndIf
		Info('Running to point ' & ($index + 1) & '/' & $count)
		SiegeGolemsLogWrite('path_point', 'index=' & ($index + 1) & '/' & $count & ';spike=' & ($spikeWhileWalking ? 1 : 0))
		$siege_golems_aggro_check = $index >= $aggroFrom
		If $siege_golems_aggro_check And $index == $aggroFrom Then SiegeGolemsLogWrite('aggro_check_armed', 'index=' & ($index + 1) & '/' & $count)
		If SiegeGolemsWalkTo($path[$index][0], $path[$index][1]) == $FAIL Then Return $FAIL
	Next
	$siege_golems_aggro_check = False
	$siege_golems_spike_while_walking = False
	Return $SUCCESS
EndFunc


;~ Ice Imps knock the runner down with Water Trident, so any step taken while the shout is on recharge risks four seconds without a single cast
Func SiegeGolemsUnstoppableGap()
	If TimerDiff($siege_golems_iau_timer) <= $SIEGE_GOLEMS_IAU_REFRESH_MS Then Return False
	If IsRecharged($SIEGE_GOLEMS_I_AM_UNSTOPPABLE) Then Return False
	Return SiegeGolemsFoesEngaged()
EndFunc


;~ Moving cancels a spell cast in Guild Wars, so the walk stops issuing Move while a choreo cast is running
Func SiegeGolemsWalkTo($x, $y)
	Local $me = GetMyAgent()
	Local $blockedCount = 0
	While GetDistanceToPoint($me, $x, $y) > 120
		SiegeGolemsMaintainBuffs()
		If IsPlayerDead() Then Return $FAIL
		Local $inGap = SiegeGolemsUnstoppableGap()
		If $inGap And Not $siege_golems_holding Then
			$siege_golems_holding = True
			Info('I Am Unstoppable is down - holding position until it is back up')
			SiegeGolemsLogWrite('hold_unstoppable', 'foes=' & CountFoesInRangeOfAgent($me, $SIEGE_GOLEMS_ENGAGE_RANGE))
		EndIf
		If Not $inGap Then $siege_golems_holding = False
		If IsCasting(GetMyAgent()) Then
			Sleep(60)
		ElseIf $inGap Then
			Sleep(60)
		Else
			Move($x, $y)
			PingSleep(100)
			If Not IsPlayerMoving() Then
				$blockedCount += 1
				If $blockedCount > 6 Then
					MoveRadial($x, $y, $RANGE_AREA * 1.5)
					Sleep(600)
					$blockedCount = 0
				EndIf
			Else
				$blockedCount = 0
			EndIf
		EndIf
		$me = GetMyAgent()
	WEnd
	Return $SUCCESS
EndFunc


;~ Ice Imps are in reach long before the golems, so the shout is armed only for the last stretch of the run
Func SiegeGolemsFoesEngaged()
	Return CountFoesInRangeOfAgent(GetMyAgent(), $SIEGE_GOLEMS_ENGAGE_RANGE) > 0
EndFunc


Func SiegeGolemsCastPreparation()
	Info('Casting the preparations')
	$siege_golems_prot_active = True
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
	SiegeGolemsLogWrite('prep', 'heroes_cancelled=1')
EndFunc


Func SiegeGolemsMaintainBuffs()
	If IsPlayerDead() Then Return

	Local $me = GetMyAgent()
	If IsCasting($me) Then Return
	If Not $siege_golems_fight_started And $siege_golems_aggro_check And SiegeGolemsFoesEngaged() Then
		$siege_golems_fight_started = True
		SiegeGolemsStartFightChoreo()
		Return
	EndIf
	If GetEffect($ID_BLESSED_AURA) == Null And IsRecharged($SIEGE_GOLEMS_BLESSED_AURA) Then
		UseSkill($SIEGE_GOLEMS_BLESSED_AURA, $me)
		SiegeGolemsLogWrite('cast_blessed_aura', '', $SIEGE_GOLEMS_BLESSED_AURA)
		Return
	EndIf
	If GetEffect($ID_BALTHAZARS_SPIRIT) == Null And IsRecharged($SIEGE_GOLEMS_BALTHAZARS_SPIRIT) Then
		UseSkill($SIEGE_GOLEMS_BALTHAZARS_SPIRIT, $me)
		SiegeGolemsLogWrite('cast_balthazars_spirit', '', $SIEGE_GOLEMS_BALTHAZARS_SPIRIT)
		Return
	EndIf
	If Not $siege_golems_prot_active Then Return

	If (GetEffect($ID_PROTECTIVE_SPIRIT) == Null Or TimerDiff($siege_golems_ps_timer) >= $SIEGE_GOLEMS_PS_REFRESH_MS) _
		And IsRecharged($SIEGE_GOLEMS_PROTECTIVE_SPIRIT) And GetEnergy() >= $SIEGE_GOLEMS_PROTECTIVE_SPIRIT_ENERGY Then
		UseSkill($SIEGE_GOLEMS_PROTECTIVE_SPIRIT, $me)
		$siege_golems_ps_timer = TimerInit()
		SiegeGolemsLogWrite('cast_ps', '', $SIEGE_GOLEMS_PROTECTIVE_SPIRIT)
		Return
	EndIf
	If IsRecharged($SIEGE_GOLEMS_SHIELD_OF_ABSORPTION) And GetEnergy() >= 5 Then
		UseSkill($SIEGE_GOLEMS_SHIELD_OF_ABSORPTION)
		$siege_golems_soa_timer = TimerInit()
		SiegeGolemsLogWrite('cast_soa', '', $SIEGE_GOLEMS_SHIELD_OF_ABSORPTION)
		Return
	EndIf
	If $siege_golems_mantra_active Then SiegeGolemsCastMantra()
	If $siege_golems_aggro_check Or $siege_golems_fight_started Then SiegeGolemsCastUnstoppableIfAggroed()
	If $siege_golems_spike_while_walking Or $siege_golems_fight_started Then SiegeGolemsCastSpike()
	If TimerDiff($siege_golems_status_timer) > $SIEGE_GOLEMS_STATUS_LOG_MS Then
		$siege_golems_status_timer = TimerInit()
		SiegeGolemsLogWrite('status')
	EndIf
EndFunc


;~ The golems knock the runner down with Water Trident before the fight spot, so the shout goes up as soon as one is in reach
Func SiegeGolemsCastMantra()
	If Not IsRecharged($SIEGE_GOLEMS_MANTRA_OF_RESOLVE) Then Return
	If GetEnergy() < 5 Then Return
	If TimerDiff($siege_golems_mantra_timer) < $SIEGE_GOLEMS_MANTRA_REFRESH_MS Then Return
	UseSkillEx($SIEGE_GOLEMS_MANTRA_OF_RESOLVE)
	$siege_golems_mantra_timer = TimerInit()
	SiegeGolemsLogWrite('cast_mantra', '', $SIEGE_GOLEMS_MANTRA_OF_RESOLVE)
EndFunc


Func SiegeGolemsCastUnstoppableIfAggroed()
	If GetEffect($ID_I_AM_UNSTOPPABLE) <> Null And TimerDiff($siege_golems_iau_timer) < $SIEGE_GOLEMS_IAU_REFRESH_MS Then Return
	If Not IsRecharged($SIEGE_GOLEMS_I_AM_UNSTOPPABLE) Then Return
	If Not SiegeGolemsFoesEngaged() Then Return
	Info('Siege Golems in reach - casting I Am Unstoppable')
	UseSkillEx($SIEGE_GOLEMS_I_AM_UNSTOPPABLE)
	$siege_golems_iau_timer = TimerInit()
	SiegeGolemsLogWrite('cast_unstoppable', '', $SIEGE_GOLEMS_I_AM_UNSTOPPABLE)
EndFunc


Func SiegeGolemsFight()
	Info('Spiking the Siege Golems')
	If Not $siege_golems_fight_started Then
		$siege_golems_fight_started = True
		SiegeGolemsStartFightChoreo()
	EndIf

	Local $fightTimer = TimerInit()
	Local $foesCount = CountFoesInRangeOfAgent(GetMyAgent(), $RANGE_EARSHOT + 400)
	Info('Aggro check at the fight spot: ' & $foesCount & ' foes')
	SiegeGolemsLogWrite('fight_start', 'foes=' & $foesCount)
	While $foesCount > 0 And TimerDiff($fightTimer) < $SIEGE_GOLEMS_FIGHT_TIMEOUT_MS
		SiegeGolemsMaintainBuffs()
		SiegeGolemsCastSpike()
		SiegeGolemsApproachTarget()
		Sleep(250)
		If IsPlayerDead() Then
			SiegeGolemsLogWrite('death', 'foes=' & $foesCount)
			Return $FAIL
		EndIf
		$foesCount = CountFoesInRangeOfAgent(GetMyAgent(), $RANGE_EARSHOT + 400)
	WEnd

	If IsPlayerDead() Then Return $FAIL
	If $foesCount > 0 Then Warn('Siege Golems fight: timed out with ' & $foesCount & ' foes left')
	SiegeGolemsLogWrite('fight_end', 'foes=' & $foesCount)
	Info('Siege Golems cleared')
	$siege_golems_mantra_active = False
	RandomSleep($SIEGE_GOLEMS_FIGHT_SETTLE_MS)
	PickUpItems(SiegeGolemsMaintainBuffs)
	Return $SUCCESS
EndFunc


;~ The echo copy expires 20s after the original cast, so the mirror goes off 1s before that window closes. The whole circle is cast in one blocking burst, so the fresh Shield of Absorption cannot slip in between Arcane Echo and Shield of Judgment
Func SiegeGolemsCastSpike()
	If IsCasting(GetMyAgent()) Then Return
	If GetSkillbarSkillID($SIEGE_GOLEMS_ARCANE_ECHO) == $ID_SHIELD_OF_JUDGMENT Then
		If $siege_golems_soj_timer <> 0 And TimerDiff($siege_golems_soj_timer) < $SIEGE_GOLEMS_ECHO_DELAY_MS Then Return
		If Not IsRecharged($SIEGE_GOLEMS_ARCANE_ECHO) Then Return
		SiegeGolemsCastShieldOfJudgment($SIEGE_GOLEMS_ARCANE_ECHO)
		Return
	EndIf

	If Not IsRecharged($SIEGE_GOLEMS_ARCANE_ECHO) Or Not IsRecharged($SIEGE_GOLEMS_SHIELD_OF_JUDGMENT) Then Return
	If GetNearestEnemyToAgent(GetMyAgent(), $RANGE_SPELLCAST) == Null Then Return
	If IsRecharged($SIEGE_GOLEMS_SHIELD_OF_ABSORPTION) And GetEnergy() >= 5 Then
		UseSkillEx($SIEGE_GOLEMS_SHIELD_OF_ABSORPTION)
		$siege_golems_soa_timer = TimerInit()
		SiegeGolemsLogWrite('cast_soa', '', $SIEGE_GOLEMS_SHIELD_OF_ABSORPTION)
	EndIf
	UseSkillEx($SIEGE_GOLEMS_ARCANE_ECHO)
	SiegeGolemsLogWrite('cast_ae', '', $SIEGE_GOLEMS_ARCANE_ECHO)
	SiegeGolemsCastShieldOfJudgment($SIEGE_GOLEMS_SHIELD_OF_JUDGMENT)
EndFunc


Func SiegeGolemsCastShieldOfJudgment($skillSlot)
	Local $foe = GetNearestEnemyToAgent(GetMyAgent(), $RANGE_SPELLCAST)
	If $foe == Null Then Return
	UseSkill($skillSlot, $foe)
	$siege_golems_soj_timer = TimerInit()
	SiegeGolemsLogWrite('cast_soj', 'dist=' & Round(GetDistance(GetMyAgent(), $foe)), $skillSlot)
EndFunc


Func SiegeGolemsApproachTarget()
	Local $me = GetMyAgent()
	If IsCasting($me) Then Return
	Local $foe = GetNearestEnemyToAgent($me, $RANGE_EARSHOT + 400)
	If $foe == Null Then Return
	If GetDistance($me, $foe) <= $RANGE_SPELLCAST Then Return
	Move(DllStructGetData($foe, 'X'), DllStructGetData($foe, 'Y'))
EndFunc


Func SiegeGolemsLogInit()
	$siege_golems_log_run = 0
	Local $path = @ScriptDir & '/logs/siege_golems_debug-' & GetCharacterName() & '.csv'
	$siege_golems_log_handle = FileOpen($path, $FO_OVERWRITE + $FO_CREATEPATH + $FO_UTF8)
	$siege_golems_log_timer = TimerInit()
	Info('Siege Golems CSV: ' & $path)
	If $siege_golems_log_handle == -1 Then Return
	FileWriteLine($siege_golems_log_handle, 'time_ms;run;event;energy;hp;map_id;x;y;casting;ps_age;soa_age;mantra_age;foes;nearest_dist;nearest_model;skill;note')
EndFunc


;~ Every line is flushed so the CSV survives a death or a killed bot process
Func SiegeGolemsTimerAge($timer)
	If $timer == 0 Then Return -1
	Return Int(TimerDiff($timer))
EndFunc


Func SiegeGolemsLogWrite($eventName, $note = '', $skillSlot = -1)
	If $siege_golems_log_handle == -1 Then Return
	Local $me = GetMyAgent()
	Local $nearestDistance = -1
	Local $nearestModel = -1
	Local $foe = GetNearestEnemyToAgent($me, $SIEGE_GOLEMS_ENGAGE_RANGE)
	If $foe <> Null Then
		$nearestDistance = Round(GetDistance($me, $foe))
		$nearestModel = DllStructGetData($foe, 'ModelID')
	EndIf
	Local $safeNote = StringReplace(StringReplace($note, ';', ','), @CRLF, ' ')
	FileWriteLine($siege_golems_log_handle, Int(TimerDiff($siege_golems_log_timer)) & ';' & $siege_golems_log_run & ';' & $eventName & ';' _
		& Round(GetEnergy(), 1) & ';' & Round(DllStructGetData($me, 'HealthPercent'), 3) & ';' & GetMapID() & ';' _
		& DllStructGetData($me, 'X') & ';' & DllStructGetData($me, 'Y') & ';' & (IsCasting($me) ? 1 : 0) & ';' _
		& SiegeGolemsTimerAge($siege_golems_ps_timer) & ';' & SiegeGolemsTimerAge($siege_golems_soa_timer) & ';' _
		& SiegeGolemsTimerAge($siege_golems_mantra_timer) & ';' & CountFoesInRangeOfAgent($me, $SIEGE_GOLEMS_ENGAGE_RANGE) & ';' _
		& $nearestDistance & ';' & $nearestModel & ';' & $skillSlot & ';' & $safeNote)
	FileFlush($siege_golems_log_handle)
EndFunc
