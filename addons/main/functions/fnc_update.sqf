/*
 * Finds the units close to the camera twice a second. fnc_follow then checks them, a few on every
 * frame, so that no single frame has to do all the work.
 */
private _near = [];
if (katvis_main_enabled) then {
    private _range = katvis_main_distance;
    _near = (allUnits + allDeadMen) inAreaArray [positionCameraToWorld [0, 0, 0], _range, _range, 0, false, _range];
};

if (count katvis_main_patients > 0) then {
    private _nearKeys = createHashMapFromArray (_near apply {[hashValue _x, true]});
    {
        if !(_x in _nearKeys) then {[_x] call katvis_main_fnc_remove}; // also deleted units
    } forEach (keys katvis_main_patients);
};

// If the previous pass could not finish (FPS dip), rotate start so tail units do not starve
private _count = count _near;
if (_count > 1 && {katvis_main_queue isNotEqualTo []}) then {
    private _offset = ((missionNamespace getVariable ["katvis_main_queueOffset", 0]) + ((_count - count katvis_main_queue) max 1)) % _count;
    katvis_main_queueOffset = _offset;
    _near = (_near select [_offset, _count - _offset]) + (_near select [0, _offset]);
} else {
    katvis_main_queueOffset = 0;
};

katvis_main_queue = _near;
private _fps = diag_fps min (diag_fpsMin max 10);
katvis_main_batch = ceil (_count / ((_fps * 0.4) max 1)); // done before the next call
