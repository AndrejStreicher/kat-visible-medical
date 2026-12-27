/*
 * Returns how much blood a bandage shows, from the bandaged wounds below it: 1 light, 2 medium, 3 soaked.
 *
 * The score is the sum of amount * damage * weight of the wound class, as for the severity of injuries. Partly
 * bandaged and reopened wounds have only their bandaged amount in this list, and stitched ones are taken out of it.
 *
 * Arguments:
 * 0: Bandaged wounds of the body part, [[class * 10 + size, amount, bleeding, damage], ...] <ARRAY>
 *
 * Return Value:
 * Step <NUMBER>
 */
params ["_wounds"];

// The ids of the wound classes depend on the loaded mods, but are the same on all clients
if (isNil "katvis_main_woundTypes") then {
    katvis_main_woundTypes = (missionNamespace getVariable ["ace_medical_damage_woundClassNames", []]) apply {
        katvis_main_woundClasses getOrDefault [toLowerANSI _x, ["bullet", 1]]
    };
};

private _score = 0;
{
    // ACE keeps reopened wounds with amount 0
    if (_x isEqualTypeParams [0, 0, 0, 0]) then {
        _x params ["_class", "_amount", "", "_damage"];
        _score = _score + _amount * _damage * ((katvis_main_woundTypes param [floor (_class / 10), ["bullet", 1]]) select 1);
    };
} forEach _wounds;

1 max ({_score >= _x} count katvis_main_woundSteps) min 3
