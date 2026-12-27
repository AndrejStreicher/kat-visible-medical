// Ends placement tuning and saves the changes
private _oldUnit = katvis_main_tuneUnit;
if (katvis_main_tuneEH >= 0) then {
    (findDisplay 46) displayRemoveEventHandler ["KeyDown", katvis_main_tuneEH];
    private _saved = [];
    {
        if (count _y > 0) then {
            _saved pushBack [_x, (keys _y) apply {[_x, _y get _x]}];
        };
    } forEach katvis_main_ownFits;
    profileNamespace setVariable ["katvis_main_fits", _saved];
    saveProfileNamespace;
};
katvis_main_tuneEH = -1;
katvis_main_tuneUnit = objNull;
if (!isNull _oldUnit) then {[_oldUnit] call katvis_main_fnc_updateUnit};
hintSilent "";
