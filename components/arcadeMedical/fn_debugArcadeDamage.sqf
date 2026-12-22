// Derived from 'fn_gm_sys_monitorEntityDamage' from Cre8or's Conquest mission.

#include "macros.hpp"

#ifdef ENABLE_ARCADE_MEDICAL
#ifdef ENABLE_DAMAGE_DEBUG

f_arr_damageDebug = [];

private _drawDamage = 
{
	private _newArray = [];

	{
		_x params ["_posATL", "_damage", "_hitPoint", "_endTime"];

		private _damageText = format ["%1", round (_damage * 100)];
		private _damageTint = (1 - _damage) max 0;

		private _icon = createHashMapFromArray
		[
			["@position", _posATL],
			["@texture", ""],
			["@texts", [
				[_damageText, 0.025, 0, -0.05, [1,_damageTint,_damageTint,1], true],
				[_hitPoint, 0.015, 0, -0.02, [1,_damageTint,_damageTint,1], true]
			]],
			["@size", 0.05],
			["@fade", [250, 300]]
		];

		drawIcon3D _icon;

		if (_endTime - time > 0) then
		{
			_newArray pushBack _x;
		}

	} forEach f_arr_damageDebug;

	f_arr_damageDebug = _newArray;
};

addMissionEventHandler ["Draw3D", _drawDamage];

#endif
#endif