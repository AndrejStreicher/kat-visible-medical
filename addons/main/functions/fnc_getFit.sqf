/*
 * Returns where a prop sits on a unit, before the sliders in the settings.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Prop id <STRING>
 *
 * Return Value:
 * [position, dir, up, scale] <ARRAY>
 */
params ["_unit", "_id"];

// The player's own changes, then those that come with the mod
if (count katvis_main_ownFits > 0 || {count katvis_main_fits > 0}) then {
    private _key = [_unit, _id] call katvis_main_fnc_fitKey;
    private _fit = [];
    private _map = katvis_main_ownFits get _key;
    if (!isNil "_map") then {_fit = _map getOrDefault [_id, []]};
    if (_fit isEqualTo []) then {
        _map = katvis_main_fits get _key;
        if (!isNil "_map") then {_fit = _map getOrDefault [_id, []]};
    };
    if (_fit isNotEqualTo []) exitWith {_fit};
    _this call katvis_main_fnc_defaultFit
} else {
    _this call katvis_main_fnc_defaultFit
};
