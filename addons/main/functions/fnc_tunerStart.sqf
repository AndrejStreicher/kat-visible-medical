/*
 * Starts live placement tuning on a unit. Changes apply to everybody who wears the same uniform, vest
 * or headgear, and are saved in the profile of this player.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 */
params ["_unit"];

call katvis_main_fnc_tunerStop;

katvis_main_tuneUnit = _unit;
if ((katvis_main_propIds select katvis_main_tuneIndex) == "bandageBodyVest" && {vest _unit == ""}) then {
    katvis_main_tuneIndex = (katvis_main_tuneIndex + 1) % count katvis_main_propIds;
};
katvis_main_tuneEH = (findDisplay 46) displayAddEventHandler ["KeyDown", {_this call katvis_main_fnc_tunerKey}];

[_unit] call katvis_main_fnc_updateUnit;
call katvis_main_fnc_tunerShow;
