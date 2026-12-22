// Derived from 'fn_gm_sys_monitorEntityDamage' from Cre8or's Conquest mission.

#include "macros.hpp"

#ifdef ENABLE_ARCADE_MEDICAL

if !(isNil 'f_eh_monitorArcadeEntityDamage') then
{
	removeMissionEventHandler ["EachFrame", f_eh_monitorArcadeEntityDamage];
};

f_eh_monitorArcadeEntityDamage = addMissionEventHandler ["EachFrame", 
{
	if (isGamePaused) exitWith {};

	// Look for injured local units, and if any are found, process their damage
	private ["_isHeadShot", "_storedDamage", "_maxHitPoint"];
	{
		if (!local _x) then {continue};

		_isHeadShot   = false;
		_storedDamage = _x getVariable ["f_var_damage_stored", 0];
		_maxHitPoint  = _x getVariable ["f_var_damage_storedHitPoint", ""];

		if (_storedDamage <= 0) then {continue};

		// Headshot bonus
		if (_maxHitPoint in ["hithead", "hitface"]) then {
			_isHeadShot = true;
			_storedDamage = _storedDamage * MACRO_GM_UNIT_DAMAGEMUL_HEADSHOT;
		};

		[
			_x,
			_storedDamage,
			_x getVariable ["f_var_damage_enum", MACRO_ENUM_DAMAGE_UNKNOWN],
			_x getVariable ["f_var_damage_source", objNull],
			_x getVariable ["f_var_damage_instigator", objNull],
			_storedDamage >= 0,
			_x getVariable ["f_var_damage_ammoType", ""],
			_isHeadShot
		] call f_fnc_applyArcadeDamage;

		#ifdef ENABLE_DAMAGE_DEBUG

		f_arr_damageDebug pushBack [(ASLToATL (getPosWorld _x)) vectorAdd [0,0,1], _storedDamage, ["", "HEADSHOT"] select _isHeadShot, time + 1 + (_storedDamage max 0)];

		#endif

		// Reset the damage event state
		_x setVariable ["f_var_damage_stored",          0, false];
		_x setVariable ["f_var_damage_storedProcessed", 0, false];
		_x setVariable ["f_var_damage_storedHitPoint",  "", false];
		_x setVariable ["f_var_damage_enum",            MACRO_ENUM_DAMAGE_UNKNOWN, false];
		_x setVariable ["f_var_damage_source",          objNull, false];
		_x setVariable ["f_var_damage_instigator",      objNull, false];

	} forEach f_arr_arcadeMedical_damagedUnits;


	/*
	// Look for injured/destroyed local vehicles, and if any are found, process their damage
	private ["_enum", "_damage", "_damageCalc", "_damageOverall", "_damageMulOverall", "_finalDamage"];
	{
		if (!local _x) then {continue};

		_healthOld = _x getVariable ["f_var_health", 1];
		_healthNew = [_x] call FUNC(veh_calculateHealth);
		_enum      = _x getVariable ["f_var_damage_enum", MACRO_ENUM_DAMAGE_UNKNOWN];

		if (_enum == MACRO_ENUM_DAMAGE_CURATOR) then {
			_damage = -1;
		} else {
			_damage = _healthOld - _healthNew;

			// Combine the pending damage from the previous HandleDamage iterations into a final value
			_damageCalc = _x getVariable ["f_var_damage_calc", 0];

			// Since we are unable to determine the cause of overall damage directly, we can infer its
			// parameters from the highest damage's source (which we already store for damage tracking purposes).
			// This way we can retroactively apply the damage multipliers as in the hitpoint iteration check.
			_damageOverall    = _x getVariable ["f_var_damage_overall", 0];
			_damageMulOverall = switch (_enum) do {
				case MACRO_ENUM_DAMAGE_BULLET:    {MACRO_GM_VEH_DAMAGEMUL_BULLET};
				case MACRO_ENUM_DAMAGE_EXPLOSIVE: {MACRO_GM_VEH_DAMAGEMUL_EXPLOSIVE};
				case MACRO_ENUM_DAMAGE_PHYSICS:   {MACRO_GM_VEH_DAMAGEMUL_PHYSICS};
				default                           {1};
			};

			// Put everything together
			_damage = _damage + _damageCalc + _damageOverall * _damageMulOverall;
			//systemChat format ["(%1) Damage (%2): %3", diag_frameNo, typeOf _x, _damage];

			if (_damage <= 0) then {
				continue;
			};

			// Update the hull hitpoint, if this vehicle has one
			_healthNew = _healthOld - _damage;
			_finalDamage = ((1 - _healthNew) min 1) * MACRO_VEHICLE_HEALTH_MAXHITPOINTDAMAGE;

			if (_x getVariable ["f_var_hasHullHitPoint", false]) then {
				_x setHitPointDamage ["hithull", _finalDamage];
			} else {
				_x setDamage [_finalDamage, false];
			};
		};

		[
			_x,
			_damage,
			_enum,
			_x getVariable ["f_var_damage_source", objNull],
			_x getVariable ["f_var_damage_instigator", objNull],
			_x getVariable ["f_var_damage_ammoType", ""]
		] call FUNC(gm_processVehicleDamage);

		// Reset the damage event state
		_x setVariable ["f_var_damage_overall",    0, false];
		_x setVariable ["f_var_damage_calc",       0, false];
		_x setVariable ["f_var_damage_stored",     0, false];
		_x setVariable ["f_var_damage_enum",       MACRO_ENUM_DAMAGE_UNKNOWN, false];
		_x setVariable ["f_var_damage_source",     objNull, false];
		_x setVariable ["f_var_damage_instigator", objNull, false];

	} forEach f_arr_arcadeMedical_damagedVehicles;
	//*/


	// Empty the arrays of damaged units/vehicles
	f_arr_arcadeMedical_damagedUnits    = [];
	f_arr_arcadeMedical_damagedVehicles = [];
}];

#endif