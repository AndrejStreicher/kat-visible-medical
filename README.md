# KAT Visible Medical

Client-side extension for ACE3 + KAT Advanced Medical that renders applied medical equipment on patients.

> **Prototype:** Default offsets are tuned for vanilla uniforms. Use the uniform fit sliders or placement tuner for modded gear.

| Equipment | State tracked | Model |
| --- | --- | --- |
| King LT | `kat_airway_airway_item` | custom |
| Guedel tube | `kat_airway_airway_item` | KAT |
| BVM / pocket BVM (face or King LT) | `kat_breathing_BVMInUse` + `katvis_main_bvm` | custom |
| 150 L / 300 L oxygen tank + hose | same | custom |
| Pulse oximeter (per hand) | `kat_breathing_pulseoximeter` + `kat_breathing_PulseOximeter_Attached` | KAT |
| Chest seal | `kat_breathing_activeChestSeal` | custom |
| Sternal IO, IVs per limb | `kat_pharma_IV` | custom |
| IV bags + line (pole or chest-clipped) | `ace_medical_ivBags` | custom |
| Vitals monitor (BP cuff + SpO2 clip) | `kat_circulation_AED_X_VitalsMonitor_*` | custom |
| AED / AED-X + cables | `kat_circulation_Defibrillator_Provider` | Arma / KAT |
| AED pads | `kat_circulation_DefibrillatorPads_Connected` | custom |
| Tourniquet (per limb) | `ace_medical_tourniquets` | custom |
| Bandages (per body part, toggleable) | `ace_medical_bandagedWounds` (when no open wounds remain) | custom |

## Requirements

- CBA_A3
- ACE3
- KAT Advanced Medical

KAT models are referenced by path, not redistributed. Servers with signature verification need the mod's `.bikey`.

## How it works

Every 0.5s each client checks nearby units' synced ACE/KAT medical variables and spawns local props attached to the body. Medical state is never modified, and players without the mod simply do not see the props.

- Units within the configured render distance are checked in small per-frame batches.
- Joint-tracked props, hoses, IV lines, and cables only update when the patient moves, with throttling at distance or off-screen.
- Hoses, cables, and finger clips only render within half of the render distance.
- Props are hidden while inside vehicles (`attachTo` limitation) and airway tubes are hidden on yourself in first person.
- Chest props shift outward automatically when wearing a vest.
- Since KAT does not sync which BVM variant is being used, the medic's client broadcasts `katvis_main_bvm` when ventilating with a pocket BVM or oxygen tank and clears it afterward. Without the mod on the medic, others see a standard BVM.

## Bandage blood levels

Bandages reflect the severity of the underlying bandaged wounds (`sum(amount * damage * classWeight)` via `katvis_main_woundClasses` and `katvis_main_woundSteps` in `addons/main/props.sqf`). Note that ACE only retains `ace_medical_bandagedWounds` when bandage reopening is enabled.

| Level | Score | Appearance | Example |
| --- | --- | --- | --- |
| 1 (light) | 0+ | Light spotting | Cut, damage 0.5 (0.35) |
| 2 (medium) | 0.4+ | Soaked patches | Medium velocity wound, damage 0.45 (0.45) |
| 3 (severe) | 1.9+ | Heavy soak-through | Grenade avulsion 1.5 + two punctures 0.6 (2.6) |

Each level has 4 visual variants per body part, chosen deterministically from the unit's network ID so all clients see the same wrap.

## Fitting modded uniforms

Settings are under **Addon Options > KAT Visible Medical > Uniform fit**.

- **Sliders:** Global offsets (in cm) for arms, legs, chest without vest, and chest with vest. Client-side unless forced by the server.
- **Placement tuner:** Per-uniform/vest/headgear fine-tuning:
  1. Enable **Placement tuner** in CBA settings.
  2. ACE-interact with a unit wearing the gear -> **Tune medical props**.
  3. Adjust with the numpad:

| Key | Action |
| --- | --- |
| 4/6, 2/8, 3/9 | Move X / Y / Z (1 cm) |
| Shift + move | Rotate around axis (5 deg) |
| Ctrl + move/rotate | Fine step (2 mm / 1 deg) |
| + / - | Scale |
| / | Reset current prop |
| 0 | Next prop |
| 5 | Export all custom fits to clipboard and `.rpt` (`[KATVIS]`) |
| . | Save and exit |

Changes save to `profileNamespace` and apply to all units wearing the same model. To bundle custom fits in the mod, paste exported entries into `addons/main/fits.sqf`.

## Quick test in Eden

Look at a unit in Eden preview and run in the debug console (local exec):

```sqf
cursorObject setVariable ["kat_airway_airway_item", "Larynxtubus", true]; // or "Guedeltubus"
cursorObject setVariable ["kat_breathing_pulseoximeter", true, true];
cursorObject setVariable ["kat_breathing_PulseOximeter_Attached", [1, 1], true];
cursorObject setVariable ["kat_circulation_DefibrillatorPads_Connected", true, true];
```

## Building

Built with [HEMTT](https://hemtt.dev/):

```bash
hemtt check
hemtt release
```

## License

Arma Public License Share Alike (APL-SA), see [LICENSE.md](LICENSE.md).

Unofficial community extension, not affiliated with or endorsed by the ACE3 or KAT teams. Uses assets from the player's installed [KAT Advanced Medical](https://github.com/KAT-Advanced-Medical/KAM) and builds on [ACE3](https://github.com/acemod/ACE3).
