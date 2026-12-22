// Derived from 'fn_proj_getDamageData' from Cre8or's Conquest mission.

#include "macros.hpp"

params [
	["_class", "", [""]]
];

_class = toLower _class;

// If the result is cached, fetch and return it
private _result = f_map_projectileDamageCache getOrDefault [_class, nil];
if !(isNil '_result') exitWith { _result };

// Otherwise, cache and return it
switch (_class) do 
{
	// Edge cases: dampen vehicle cookoff explosions
	case "fuelexplosion";
	case "fuelexplosionbig": {
		_result = [100, 10000, 1]; // Originally [100, 100, 1]
		// Counter-intuitively, boosting indirect damage dampens the explosion, as the calculate damage
		// within unit_onHandleDamage normalises engine-computed damage using this value.
	};

	default {
		private _config          = configFile >> "CfgAmmo" >> _class;
		private _damageDirect    = getNumber (_config >> "hit");
		private _damageIndirect  = getNumber (_config >> "indirectHit");
		private _damageExplosive = getNumber (_config >> "explosive");
		private _caliber 		 = getNumber (_config >> "caliber");

		_result = [_damageDirect, _damageIndirect, _damageExplosive, _caliber];
	};
};

f_map_projectileDamageCache set [_class, _result];

_result;
