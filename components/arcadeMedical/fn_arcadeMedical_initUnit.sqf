// Derived from 'fn_unit_onInit' from Cre8or's Conquest mission.

#include "macros.hpp"

params ["_unit"];

_unit removeAllEventHandlers "HandleDamage"; // Removes any modded event handlers (e.g. ACE3)
_unit setVariable ["f_eh_unit_onHandleDamage", _unit addEventHandler ["HandleDamage", f_fnc_unitHandleArcadeDamage], false];
