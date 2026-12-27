/*
 * Deletes all props of a patient.
 *
 * Arguments:
 * 0: Key in katvis_main_patients <STRING>
 */
params ["_key"];

private _patient = katvis_main_patients deleteAt _key;
if (isNil "_patient") exitWith {};
_patient params ["", "_props", "_hoses"];
{deleteVehicle (_y select 0)} forEach _props;
{{deleteVehicle _x} forEach (_y select 0)} forEach _hoses;
