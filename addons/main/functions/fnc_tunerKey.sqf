/*
 * KeyDown handler of the tuner.
 *
 * Return Value:
 * Key was used by the tuner <BOOL>
 */
params ["", "_key", "_shift", "_ctrl"];

// Patient deleted or respawned while tuning
if (isNull katvis_main_tuneUnit) exitWith {
    call katvis_main_fnc_tunerStop;
    false
};

private _id = katvis_main_propIds select katvis_main_tuneIndex;
private _fit = +([katvis_main_tuneUnit, _id] call katvis_main_fnc_getFit);
private _changed = true;

private _axis = switch (_key) do {
    case 0x4D: {[1, 0, 0]};  // 6
    case 0x4B: {[-1, 0, 0]}; // 4
    case 0x48: {[0, 1, 0]};  // 8
    case 0x50: {[0, -1, 0]}; // 2
    case 0x49: {[0, 0, 1]};  // 9
    case 0x51: {[0, 0, -1]}; // 3
    default {[]};
};

private _used = true;
switch (true) do {
    case (_axis isNotEqualTo [] && _shift): {
        private _angle = [5, 1] select _ctrl;
        _fit set [1, vectorNormalized ([_fit select 1, _axis, _angle] call katvis_main_fnc_rotate)];
        _fit set [2, vectorNormalized ([_fit select 2, _axis, _angle] call katvis_main_fnc_rotate)];
    };
    case (_axis isNotEqualTo []): {
        _fit set [0, (_fit select 0) vectorAdd (_axis vectorMultiply ([0.01, 0.002] select _ctrl))];
    };
    case (_key == 0x4E): {_fit set [3, (_fit select 3) + 0.05]};           // +
    case (_key == 0x4A): {_fit set [3, ((_fit select 3) - 0.05) max 0.1]}; // -
    case (_key == 0x52): {                                                 // 0
        katvis_main_tuneIndex = (katvis_main_tuneIndex + 1) % count katvis_main_propIds;
        if ((katvis_main_propIds select katvis_main_tuneIndex) == "bandageBodyVest" && {vest katvis_main_tuneUnit == ""}) then {
            katvis_main_tuneIndex = (katvis_main_tuneIndex + 1) % count katvis_main_propIds;
        };
        [katvis_main_tuneUnit] call katvis_main_fnc_updateUnit;
        _changed = false;
    };
    case (_key == 0xB5): {                                                 // /
        private _key = [katvis_main_tuneUnit, _id] call katvis_main_fnc_fitKey;
        private _own = katvis_main_ownFits get _key;
        if (!isNil "_own") then {
            _own deleteAt _id;
            if (count _own == 0) then {katvis_main_ownFits deleteAt _key};
        };
        _changed = false;
        call katvis_main_fnc_refresh;
    };
    case (_key == 0x4C): {                                                 // 5
        private _lines = [];
        {
            private _fits = _y;
            private _items = (keys _fits) apply {"        " + str [_x, _fits get _x]};
            if (_items isNotEqualTo []) then {
                _lines pushBack (format ["    [%1, [", str _x] + endl + (_items joinString ("," + endl)) + endl + "    ]]");
            };
        } forEach katvis_main_ownFits;
        private _text = _lines joinString ("," + endl);
        {diag_log text ("[KATVIS] " + _x)} forEach (_text splitString endl);
        copyToClipboard _text;
        systemChat "KAT Visible Medical: your placements were copied to the clipboard and written to the .rpt log";
        _changed = false;
    };
    case (_key == 0x53): {_changed = false; call katvis_main_fnc_tunerStop}; // .
    default {_used = false};
};

if (_used && _changed) then {
    private _key = [katvis_main_tuneUnit, _id] call katvis_main_fnc_fitKey;
    (katvis_main_ownFits getOrDefault [_key, createHashMap, true]) set [_id, _fit];
    call katvis_main_fnc_refresh;
};
if (_used && {!isNull katvis_main_tuneUnit}) then {
    call katvis_main_fnc_tunerShow;
};

_used
