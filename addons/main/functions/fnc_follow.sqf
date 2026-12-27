/*
 * Runs on every frame: checks the next units of fnc_update, then places the props that Arma cannot
 * attach to a bone. Patients who did not move are skipped, those far away or out of view are
 * looked at less often.
 */
katvis_main_newPieces = 12; // of hoses that may be created during this frame

if (katvis_main_queue isNotEqualTo []) then {
    private _batch = katvis_main_queue select [0, katvis_main_batch];
    katvis_main_queue deleteRange [0, katvis_main_batch];
    {[_x] call katvis_main_fnc_updateUnit} forEach _batch;
};
if (count katvis_main_patients == 0) exitWith {};

private _active = (values katvis_main_patients) select {(_x select 6) && {!isNull (_x select 0)}};
private _count = count _active;
if (_count == 0) exitWith {};

private _camera = positionCameraToWorld [0, 0, 0];
private _zoom = [1, 0.3] select (cameraView == "GUNNER");
private _now = diag_tickTime;
// Placing takes roughly 0.1 ms and 0.13 ms per hose. Limits active patients together to about 12 % of
// the time, and a single frame to about 1.5 ms
private _share = _count / 120;
private _work = 0;
private _cursor = (missionNamespace getVariable ["katvis_main_followCursor", 0]) % _count;
private _nextCursor = 0;
private _skipped = false;

for "_i" from 0 to (_count - 1) do {
    private _index = (_cursor + _i) % _count;
    private _patient = _active select _index;
    _patient params ["_unit", "_props", "_hoses", "_wanted", "_before", "_checked"];

    private _hoseCount = count _hoses;
    private _cost = 0.1 + 0.13 * _hoseCount;
    // Next frame, unless others have kept it waiting for long
    if (_work > 0 && {_work + _cost > 1.5} && {_now - _checked < 0.15}) then {
        if (!_skipped) then {
            _nextCursor = _index;
            _skipped = true;
        };
        continue;
    };

    private _distance = (_unit distance _camera) * _zoom;
    private _interval = (((_distance - 10) max 0) * 0.003) max (_cost * _share);
    if (_distance > 4) then {
        private _margin = 5 / _distance;
        (worldToScreen (_unit modelToWorldVisual [0, 0, 0])) params [["_x2", -99], ["_y2", -99]];
        if (_x2 < safeZoneX - _margin || {_x2 > safeZoneX + safeZoneW + _margin}
            || {_y2 < safeZoneY - _margin} || {_y2 > safeZoneY + safeZoneH + _margin}) then {_interval = _interval max 0.5};
    };
    if (_now - _checked < _interval) then {continue};
    _patient set [5, _now];

    _wanted params ["", "", "_drips", "_devices"];
    private _joints = katvis_main_joints apply {_unit modelToWorldVisualWorld (_unit selectionPosition _x)};
    if (_hoseCount > 0) then {
        {
            _x params ["_provider", "", "_propId"];
            if (_propId == "" && {!isNull _provider}) then {
                _joints pushBack (_provider modelToWorldVisualWorld (_provider selectionPosition ["pelvis", "Memory"]));
                _joints pushBack (_provider modelToWorldVisualWorld [0, 0.5, 0]);
            };
        } forEach _devices;
    };
    private _moved = count _before != count _joints;
    if (!_moved) then {
        {
            if (_x distanceSqr (_before select _forEachIndex) > 0.000009) exitWith {_moved = true};
        } forEach _joints;
    };
    if (!_moved) then {continue};
    _patient set [4, _joints];
    _work = _work + _cost;

    {
        private _entry = _props get _x;
        if (!isNil "_entry") then {[_unit, _x, _entry select 0] call katvis_main_fnc_place};
    } forEach katvis_main_jointPropIds;

    katvis_main_unfinished = false;
    if ("tank150" in _props || {"tank300" in _props}) then {[_unit, _props, _hoses] call katvis_main_fnc_placeOxygen};
    if ((_drips param [1, []]) isNotEqualTo []) then {[_unit, _props, _hoses, _drips] call katvis_main_fnc_placeDrips};
    if (_devices isNotEqualTo []) then {[_unit, _props, _hoses, _devices] call katvis_main_fnc_placeMonitors};
    // Hoses still need more pieces: retry on the next frame instead of waiting _interval
    if (katvis_main_unfinished) then {
        _patient set [4, []];
        _patient set [5, 0];
    };
};
katvis_main_followCursor = _nextCursor;
