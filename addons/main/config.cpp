class CfgPatches {
    class katvis_main {
        name = "KAT Visible Medical";
        author = "AndrejStreicher";
        requiredVersion = 2.18;
        requiredAddons[] = {"cba_main", "ace_common", "ace_interact_menu", "kat_airway", "kat_breathing", "kat_circulation"};
        units[] = {};
        weapons[] = {};
        version = 0.1;
        versionStr = "0.1.0";
        versionAr[] = {0, 1, 0};
    };
};

class Extended_PreInit_EventHandlers {
    class katvis_main {
        init = "call compileScript ['\x\katvis\addons\main\XEH_preInit.sqf']";
    };
};

class Extended_PostInit_EventHandlers {
    class katvis_main {
        init = "call compileScript ['\x\katvis\addons\main\XEH_postInit.sqf']";
    };
};
