#include "macros.hpp"

params ["_unit", "_hitPoint"];

private _uniform = uniform _unit;

if (_uniform isEqualTo "") then 
{
    _uniform = getText (configOf _unit >> "nakedUniform");
};

private _gear = [
    _uniform,
    vest _unit,
    headgear _unit
];

private _specificComboKey = format ["%1::%2::%3::%4", _gear#0, _gear#1, _gear#2, _hitPoint];
private _cachedArmour = f_map_armourSpecificCombinationsCache get _specificComboKey;
if !(isNil "_cachedArmour") exitWith {_cachedArmour};

private _gearResults = _gear apply {[_x] call f_fnc_getHitPointsArmourForItem};
private _gearHitpointValues = _gearResults apply { _x select { (_x#0) isEqualTo _hitPoint }};

private _cumulativeArmour = 0;

{
	if (count _x <= 0) then {continue;};

	private _hitpointValues = _x#0;
	_hitpointValues params ["_hitPoint", "_armour", "_passThrough"];

	_cumulativeArmour = _cumulativeArmour + (MACRO_GM_ITEM_ARMOUR_MIN max (_armour * (1 - _passThrough)) min MACRO_GM_ITEM_ARMOUR_CAP);
	
} forEach _gearHitpointValues;


f_map_armourSpecificCombinationsCache set [_specificComboKey, _cumulativeArmour];

_cumulativeArmour
