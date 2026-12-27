// Placements for uniforms, vests and headgear that the values in props.sqf do not fit.
// Made with the in-game tuner: numpad 5 copies them in this format (see README).
//
// "uniform:", "vest:" or "headgear:" and the path of its model, or "everybody" -> prop id -> [position, dir, up, scale]
katvis_main_fits = createHashMapFromArray ([
] apply {[_x select 0, createHashMapFromArray (_x select 1)]});
