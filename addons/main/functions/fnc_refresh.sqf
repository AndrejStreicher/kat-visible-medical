// Places all props again, after their settings or fits have changed
{
    _y params ["_unit", "_props"];
    if (!isNull _unit) then {
        {[_unit, _x, _y select 0] call katvis_main_fnc_place} forEach _props;
        _y set [4, []];
        {if (!isNull attachedTo (_y select 0) && {_x select [0, 5] == "ivBag"}) then {detach (_y select 0)}} forEach _props;
    };
} forEach katvis_main_patients;
