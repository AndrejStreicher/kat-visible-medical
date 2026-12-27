private _compile = {
    compileScript [format ["\x\katvis\addons\main\functions\fnc_%1.sqf", _this], true]
};
katvis_main_fnc_bodyAxes = "bodyAxes" call _compile;
katvis_main_fnc_bvmStarted = "bvmStarted" call _compile;
katvis_main_fnc_defaultFit = "defaultFit" call _compile;
katvis_main_fnc_fitKey = "fitKey" call _compile;
katvis_main_fnc_follow = "follow" call _compile;
katvis_main_fnc_getBandageStep = "getBandageStep" call _compile;
katvis_main_fnc_getDrips = "getDrips" call _compile;
katvis_main_fnc_getFit = "getFit" call _compile;
katvis_main_fnc_getModel = "getModel" call _compile;
katvis_main_fnc_getMonitors = "getMonitors" call _compile;
katvis_main_fnc_getWanted = "getWanted" call _compile;
katvis_main_fnc_groundSpot = "groundSpot" call _compile;
katvis_main_fnc_isLyingStill = "isLyingStill" call _compile;
katvis_main_fnc_place = "place" call _compile;
katvis_main_fnc_placeDrips = "placeDrips" call _compile;
katvis_main_fnc_placeHose = "placeHose" call _compile;
katvis_main_fnc_placeMonitors = "placeMonitors" call _compile;
katvis_main_fnc_placeOxygen = "placeOxygen" call _compile;
katvis_main_fnc_refresh = "refresh" call _compile;
katvis_main_fnc_remove = "remove" call _compile;
katvis_main_fnc_rotate = "rotate" call _compile;
katvis_main_fnc_tunerKey = "tunerKey" call _compile;
katvis_main_fnc_tunerShow = "tunerShow" call _compile;
katvis_main_fnc_tunerStart = "tunerStart" call _compile;
katvis_main_fnc_tunerStop = "tunerStop" call _compile;
katvis_main_fnc_update = "update" call _compile;
katvis_main_fnc_updateUnit = "updateUnit" call _compile;

call compile preprocessFileLineNumbers "\x\katvis\addons\main\props.sqf";
call compile preprocessFileLineNumbers "\x\katvis\addons\main\fits.sqf";
katvis_main_fitKeys = createHashMap; // cache of fnc_fitKey
katvis_main_ivVolumes = createHashMap; // cache of IV treatment volumes in fnc_getDrips
// Made by the player with the tuner, same format as katvis_main_fits
katvis_main_ownFits = createHashMapFromArray (((profileNamespace getVariable ["katvis_main_fits", []]) select {
    (_x select 1) isNotEqualTo []
}) apply {
    [_x select 0, createHashMapFromArray (_x select 1)]
});

katvis_main_patients = createHashMap; // hashValue of unit -> see fnc_updateUnit
katvis_main_queue = []; // units that fnc_follow still has to check
katvis_main_queueOffset = 0;
katvis_main_batch = 1;
katvis_main_followCursor = 0;
katvis_main_tuneUnit = objNull;
katvis_main_tuneIndex = 0;
katvis_main_tuneEH = -1;

private _category = localize "STR_katvis_main_Category";

[
    "katvis_main_enabled",
    "CHECKBOX",
    [localize "STR_katvis_main_Setting_Enabled", localize "STR_katvis_main_Setting_Enabled_Tooltip"],
    _category,
    true,
    0
] call CBA_fnc_addSetting;

[
    "katvis_main_bandages",
    "CHECKBOX",
    [localize "STR_katvis_main_Setting_Bandages", localize "STR_katvis_main_Setting_Bandages_Tooltip"],
    _category,
    true,
    0
] call CBA_fnc_addSetting;

[
    "katvis_main_distance",
    "SLIDER",
    [localize "STR_katvis_main_Setting_Distance", localize "STR_katvis_main_Setting_Distance_Tooltip"],
    _category,
    [5, 200, 50, 0],
    0
] call CBA_fnc_addSetting;

// Uniform fit offsets (cm)
{
    _x params ["_setting", "_name"];
    [
        _setting,
        "SLIDER",
        [_name, localize "STR_katvis_main_Setting_Fit_Tooltip"],
        [_category, localize "STR_katvis_main_Category_Fit"],
        [-3, 10, 0, 1],
        0,
        {call katvis_main_fnc_refresh}
    ] call CBA_fnc_addSetting;
} forEach [
    ["katvis_main_fitArms", localize "STR_katvis_main_Setting_FitArms"],
    ["katvis_main_fitLegs", localize "STR_katvis_main_Setting_FitLegs"],
    ["katvis_main_fitChest", localize "STR_katvis_main_Setting_FitChest"],
    ["katvis_main_fitVest", localize "STR_katvis_main_Setting_FitVest"]
];

[
    "katvis_main_tuner",
    "CHECKBOX",
    [localize "STR_katvis_main_Setting_Tuner", localize "STR_katvis_main_Setting_Tuner_Tooltip"],
    [_category, localize "STR_katvis_main_Category_Fit"],
    false,
    0
] call CBA_fnc_addSetting;
