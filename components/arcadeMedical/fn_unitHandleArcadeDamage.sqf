// Derived from 'fn_unit_onHandleDamage' from Cre8or's Conquest mission.

#include "macros.hpp"


// Workaround for return values (see https://community.bistudio.com/wiki/exitWith)
_this call 
{
	// Passed by the engine
	params 
	[
		"_unit",
		"",
		"_damageProcessed",
		"_source",
		"_ammoType", // _projectile
		"",
		"_instigator",
		"_hitPoint",
		"_isDirect",
		"_context"
	];

	_hitPoint = toLower _hitPoint;

	// Filter out fake head hits
	if (_damageProcessed <= 0 or {_context == 3}) exitWith {0};

	// Filter out special hit points
	if (_hitPoint == "incapacitated" or {_hitPoint select [0, 4] == "ace_"}) exitWith {0};

	// Allow killing units through zeus
	if (_context == 0 and {isNull _source} and {isNull _instigator} and {_damageProcessed == 1}) exitWith 
	{
		f_arr_arcadeMedical_damagedUnits pushBackUnique _unit;

		_unit setVariable ["f_var_damage_stored", 1, false];
		_unit setVariable ["f_var_damage_enum", MACRO_ENUM_DAMAGE_CURATOR, false];

		0
	};

	// Filter out indirect damage to anything other than the body
	if (!_isDirect and {_ammoType != ""} and {_hitPoint != ""}) exitWith {0};

	// Don't handle damage if the unit is dead
	if !(alive _unit) exitWith 
	{
		_unit getHitPointDamage _hitPoint;
	};

	private _damageEnum          		= MACRO_ENUM_DAMAGE_UNKNOWN;
	private _unitInVehicle       		= (_unit != vehicle _unit);
	private _isPhysicsDamage     		= false;
	private _newDamage           		= 0;
	private _armourValue 				= [_unit, _hitPoint] call f_fnc_getArmourForUnitHitpoint;
	private "_highestDamageEncountered";

	private _damageProcessedRaw = _damageProcessed * _armourValue;

	_ammoType = toLower _ammoType;


	// World damage
	if ((_ammoType == "" and {isNull _instigator}) or {isNull _source and {isNull _instigator}}) then 
	{
		_isPhysicsDamage = true;
		private _time = time;

		// Filter physics damage inside vehicles
		if (!_unitInVehicle and {_time > _unit getVariable ["f_var_worldDamage_immuneTime", 0]}) then 
		{
			// If the source is a vehicle, fetch the driver
			private _driver = _source;
			if (_driver isKindOf "Man") then 
			{
				_source = vehicle _driver;
			} 
			else 
			{
				_driver = currentPilot _source;

				// Fallback for vehicles other than aircraft
				if (isNull _driver) then 
				{
					_driver = driver _source;
				};
			};

			_damageEnum = MACRO_ENUM_DAMAGE_PHYSICS;

			// Attribute the damage to the correct unit (e.g. the vehicle driver)
			if (isNull _instigator) then 
			{
				_instigator = _driver;
			};

			// Fall-damage
			if (isNull _source or {_source == _unit}) then 
			{
				private _fallVel = abs ((velocity vehicle _unit) # 2);
				private _health  = 0.05 + 0.95 * (_unit getVariable ["f_var_health", 1]); // Scale fall damage with unit health

				_instigator = _unit; // Force self-inflicted damage
				_newDamage  = _health * MACRO_GM_UNIT_DAMAGEMUL_FALLDAMAGE * 0.07 * (0 max (_fallVel - sqrt (2 * 9.81 * MACRO_UNIT_HEALTH_FALLDAMAGEHEIGHT))) ^ 2; // Lethal at around 6 meters
			} 
			else 
			{
				// Sanity-check: vehicle collisions may only happen if the vehicle is within 20 meters of the unit (roughly)
				if (_source distanceSqr _unit < 400) then 
				{
					_newDamage = MACRO_GM_UNIT_DAMAGEMUL_ROADKILL * 0.1 * (vectorMagnitudeSqr (velocity vehicle _instigator vectorDiff velocity vehicle _unit)); // 1 damage at ~7 m/s (25 km/h)
				};
			};
		};

	} 
	else 
	{
		private _damageData = [_ammoType] call f_fnc_getProjectileDamageData;
		_damageData params ["_damageDirect", "_damageIndirect", "_explosive", "_caliber"];

		if (!_isDirect) then 
		{
			if (_explosive > 0.5) then 
			{
				_damageEnum = MACRO_ENUM_DAMAGE_EXPLOSIVE;
				_damageProcessed = _damageProcessed * MACRO_GM_UNIT_DAMAGEMUL_EXPLOSIVE;
			};

			// we trust in jesus and He may take the wheel
			_newDamage = _damageProcessed;
		} 
		else 
		{
			_damageEnum = MACRO_ENUM_DAMAGE_BULLET;

			if (_hitPoint != "") then 
			{
				// Store the largest raw damage, and the selection it occured on
				private _prevDamageProcessedRaw = _unit getVariable ["f_var_damage_storedProcessed", 0];
				if (
					_damageProcessedRaw > _prevDamageProcessedRaw
					or {_damageProcessedRaw > 0.999 * _prevDamageProcessedRaw and {_hitPoint in ["hithead", "hitface"]}} // Upgrade to headshot (usually happens on hitneck anyway)
				) then 
				{
					_highestDamageEncountered = true;
					_unit setVariable ["f_var_damage_storedProcessed", _damageProcessedRaw, false];
					_unit setVariable ["f_var_damage_storedHitPoint", _hitPoint, false];
				};
			};

			private _damageMul = 0;
			switch (_hitPoint) do
			{
				// Head
				case "hithead";
				case "hitface":		{_damageMul = MACRO_GM_DAMAGEMUL_HEAD}; // Headshot multiplier is applied at a later stage (ontop of this value)

				// Torso
				case "hitneck"; // Extends too far down to be registered as "head"
				case "hitchest";
				case "hitdiaphragm";
				case "hitabdomen";
				case "hitpelvis";
				case "hitbody":		{_damageMul = MACRO_GM_DAMAGEMUL_BODY};

				// Legs
				case "hitleftleg";
				case "hitrightleg";
				case "hitlegs":		{_damageMul = MACRO_GM_DAMAGEMUL_LEGS};

				// Arms
				case "hitleftarm";
				case "hitrightarm";
				case "hitarms":		{_damageMul = MACRO_GM_DAMAGEMUL_ARMS};

				// Hands
				case "hithands":	{_damageMul = MACRO_GM_DAMAGEMUL_HANDS};
			};

			#ifdef ENABLE_UNIT_ARMOUR

			private _armourDamageNegation = MACRO_GM_ARMOUR_NEGATION_COEFFICIENT * (MACRO_GM_ARMOUR_SCALING_BASE ^ (1 / ((_armourValue max 0.2) * MACRO_GM_ARMOUR_FALLOFF_FACTOR)));
			_damageDirect = _damageDirect * _caliber;
			_newDamage    = MACRO_GM_UNIT_DAMAGEMUL_BULLET_ARMOUR * _damageMul * (MACRO_GM_UNIT_RAWDAMAGE_BASEAMOUNT_ARMOUR * ((_damageDirect / (MACRO_GM_UNIT_RAWDAMAGE_BASEAMOUNT_ARMOUR * (_armourDamageNegation max 1))) ^ MACRO_GM_UNIT_RAWDAMAGE_EXPONENT_ARMOUR));

			#else

			_damageDirect = MACRO_GM_UNIT_RAWDAMAGE_BASEAMOUNT * ((_damageDirect / MACRO_GM_UNIT_RAWDAMAGE_BASEAMOUNT) ^ MACRO_GM_UNIT_RAWDAMAGE_EXPONENT);
			_newDamage    = MACRO_GM_UNIT_DAMAGEMUL_BULLET * _damageMul * _damageDirect;

			#endif
		};
	};

	// Only keep the highest damage event in this frame
	if 
	(
		(
			((isNil '_highestDamageEncountered') and (_newDamage > (_unit getVariable ["f_var_damage_stored", 0]))) 
			or ((!isNil '_highestDamageEncountered') and {_highestDamageEncountered == true})
		)
		and {_newDamage > MACRO_GM_UNIT_MINDAMAGETHRESHOLD}
	) then 
	{
		// Flag the unit as having received damage
		f_arr_arcadeMedical_damagedUnits pushBackUnique _unit;

		_unit setVariable ["f_var_damage_stored", _newDamage, false];
		_unit setVariable ["f_var_damage_enum", _damageEnum, false];
		_unit setVariable ["f_var_damage_source", _source, false];
		_unit setVariable ["f_var_damage_instigator", _instigator, false];
		_unit setVariable ["f_var_damage_ammoType", _ammoType, false];
	};

	0
};
