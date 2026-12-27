// Shows the current prop's values and the tuner keys. English only.
private _id = katvis_main_propIds select katvis_main_tuneIndex;
([katvis_main_tuneUnit, _id] call katvis_main_fnc_getFit) params ["_position", "_dir", "_up", "_scale"];
private _key = [katvis_main_tuneUnit, _id] call katvis_main_fnc_fitKey;
private _map = katvis_main_ownFits get _key;
private _own = !isNil "_map" && {_id in _map};

hintSilent format [
    "TUNER: %1%2\nfor %3\n\npos %4\ndir %5\nup %6\nscale %7\n\nNumpad:\n4/6 X, 2/8 Y, 3/9 Z: move\n+Shift: rotate around that axis\n+Ctrl: fine steps\n+/-: scale\n/: reset item\n0: next prop\n5: export all\n.: save and exit",
    _id, ["", " (changed)"] select _own, _key, _position, _dir, _up, _scale
];
