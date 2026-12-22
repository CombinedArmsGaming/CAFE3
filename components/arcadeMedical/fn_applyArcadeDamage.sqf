
// Derived from 'fn_gm_processUnitDamage' from Cre8or's Conquest mission.

/* --------------------------------------------------------------------------------------------------------------------
	Author:	 	Cre8or
	Description:
		[LA][GE]
		Processes the damage event on the given unit. If the unit drops below 0 health, this function will
		handle additional steps, such as knocking the unit unconscious and adding score to the instigator.
		Use negative damage values to forcefully kill a unit regardless of their health.
		The unit's revive duration depends on the amount of damage dealt, and can be skipped completely (see
		arguments below).
	Arguments:
		0:	<OBJECT>	The unit which should receive damage
		1:	<NUMBER>	The amount of damage to be dealt
		2:	<NUMBER>	The kind of damage that was dealt (see macros.inc)
		3:	<OBJECT>	The damage source (optional, default: objNull)
		4:	<OBJECT>	The damage instigator (optional, default: objNull)
		5:	<BOOLEAN>	Whether the unit can be revived (optional, default: true)
		6:	<STRING>	The used ammo classname, if specified (optional, default: "")
		7:	<STRING>	Whether the damage was a headshot (optional, default: false)
	Returns:
		(nothing)
-------------------------------------------------------------------------------------------------------------------- */

#include "macros.hpp"

params [
	["_unit", objNull, [objNull]],
	["_damage", 0, [0]],
	["_damageEnum", MACRO_ENUM_DAMAGE_UNKNOWN, [MACRO_ENUM_DAMAGE_UNKNOWN]],
	["_source", objNull, [objNull]],
	["_instigator", objNull, [objNull]],
	["_isRevivable", true, [true]],
	["_ammoType", "", [""]],
	["_isHeadShot", false, [false]]
];


if (!local _unit or {_damage == 0} or {!(alive _unit)}) exitWith {};

private _health = _unit getVariable ["f_var_health", 1];

// Edge case 1: negative damage always kills the unit
if (_damage < 0) then 
{
	_damage = _health;
	_health = 0;
} 
else 
{
	_health = _health - _damage;
};

_unit setVariable ["f_var_health", _health, true];
_unit setDamage (1 - _health);