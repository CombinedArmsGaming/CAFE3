// Derived from 'fn_lo_getAllHitPointsArmour' from Cre8or's Conquest mission.

#include "macros.hpp"

params 
[
	["_class", "", [""]]
];

if (_class == "") exitWith {[]};
_class = toLower _class;

// If the result is cached, fetch and return it
if (_class in f_map_armourHitpointsCache) exitWith 
{
	f_map_armourHitpointsCache get _class
};

// Otherwise, cache and return it
private _result = [];

if (_class != "") then 
{
	private _itemConfig = configFile >> "CfgWeapons" >> _class >> "ItemInfo";
	private _itemType   = getNumber (_itemConfig >> "type");
	private ["_hitPoint", "_armour", "_passThrough"];

	switch (_itemType) do 
	{
		case MACRO_ENUM_CFG_ITEMTYPE_HEADGEAR;
		case MACRO_ENUM_CFG_ITEMTYPE_VEST: 
		{
			{
				_hitPoint = toLower getText (_x >> "hitPointName");
				if (_hitPoint == "") then {continue;};

				_armour      = (getNumber (_x >> "armor")) max 1; // Range 1 .. INF
				_passThrough = ((getNumber (_x >> "passThrough")) max 0) min 1; // Range 0 .. 1
				
				_result pushBack [_hitPoint, _armour, _passThrough];

			} forEach configProperties [_itemConfig >> "HitPointsProtectionInfo", "isClass _x"];
		};

		case MACRO_ENUM_CFG_ITEMTYPE_UNIFORM: 
		{
			private _uniformName   = getText (_itemConfig >> "uniformClass");
			private _uniformConfig = configFile >> "CfgVehicles" >> _uniformName;

			{
				_hitPoint    = toLower configName _x;
				_armour      = (getNumber (_x >> "armor")) max 1; // Range 1 .. INF
				_passThrough = ((getNumber (_x >> "passThrough")) max 0) min 1; // Range 0 .. 1
				_result pushBack [_hitPoint, _armour, _passThrough];
				
			} forEach configProperties [_uniformConfig >> "HitPoints", "isClass _x"];
		};
	};
};
f_map_armourHitpointsCache set [_class, _result];

_result
