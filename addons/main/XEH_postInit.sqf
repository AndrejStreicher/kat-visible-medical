if (!hasInterface) exitWith {};

[{call katvis_main_fnc_update}, 0.5] call CBA_fnc_addPerFrameHandler;
[{call katvis_main_fnc_follow}] call CBA_fnc_addPerFrameHandler;
["ace_treatmentSucceded", {_this call katvis_main_fnc_bvmStarted}] call CBA_fnc_addEventHandler;

private _action = [
    "katvis_main_tuner",
    localize "STR_katvis_main_Action_Tuner",
    "",
    {[_target] call katvis_main_fnc_tunerStart},
    {katvis_main_tuner}
] call ace_interact_menu_fnc_createAction;
["CAManBase", 0, ["ACE_MainActions"], _action, true] call ace_interact_menu_fnc_addActionToClass;
