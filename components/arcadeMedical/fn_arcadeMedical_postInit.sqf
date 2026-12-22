#include "macros.hpp"

#ifdef ENABLE_ARCADE_MEDICAL

DEBUG_PRINT_LOG("Initialising Arcade Medical")

diag_log "[ARCADE-MED]: Initialising Arcade Medical";


[
	{
		time > 0
	},
	{
		{
			if !(isPlayer _x) then 
			{
				_x setVariable ["f_var_side", side group _x];
				[_x] call f_fnc_arcadeMedical_initUnit;
			};			
			
		} forEach allUnits;
	},
	[]
] call CBA_fnc_waitUntilAndExecute;


// Local exec - register on every machine for every player.
addMissionEventHandler ["EntityCreated", 
{
	params ["_newEntity"];

	if !(_newEntity isKindOf "CAManBase") exitWith {};
	if (isPlayer _newEntity) exitWith {};
	
	_newEntity setVariable ["f_var_side", side group _newEntity];
	[_newEntity] call f_fnc_arcadeMedical_initUnit;

}];

#endif