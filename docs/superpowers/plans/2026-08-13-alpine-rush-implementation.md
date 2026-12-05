# Alpine Rush — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ein lauffähiges Godot-4.7-Android-Spiel: 3-Spuren-Snowboard-Endless-Runner (Subway-Surfers-Feel), bunter Cartoon, plus Power-ups, 6 Skins, Shop und Missionen.

**Architecture:** Neues Repo unter `<project-root>\`. Reine Logik (Lanes, Score, Save, Shop, Missionen) als testbare GDScript-Klassen ohne Node-Baum. 3D-Welt, Player und UI als Szenen. Spieler fährt auf +Z, Chunks spawnen voraus und werden hinter der Kamera recycelt. Imagine-Assets offline nach `assets/imagine/`.

**Tech Stack:** Godot 4.7.1 (bereits installiert), GDScript, Mobile-Renderer, Android-Export, Imagine für Texturen/UI, Git.

**Nicht anfassen:** `C:\WINDOWS\system32`.

---

## Genehmigtes Design (Kurz)

| Thema | Wahl |
|---|---|
| Name | Alpine Rush |
| Feel | 3 Spuren, Wischen wechselt Spur, Sprung, Ducken |
| Look | Bunter Cartoon |
| Ausrichtung | Hochformat 1080×1920 |
| Umfang | Run + Power-ups + Skins + Shop + Missionen + Android |
| Package | `com.alpine.rush` |

**Steuerung:** Swipe L/R = Spur, hoch = Sprung, runter = Ducken. Tastatur: A/D oder Pfeile, Leertaste, S. Maus emuliert Touch.

**Hindernisse:** Block (Spur wechseln), Stamm (springen), Banner (ducken), Zweier-Blockade, Spalte (springen).

**Power-ups:** Magnet, Schild, ×2, Powder Boost (kurz unverwundbar + schneller).

**Skins (gleiche Figur, andere Palette):** default_blue, alpine_red, neon_night, penguin, yeti, gold.

**Save:** `user://save.json` — high_distance, coins, owned_skins, equipped_skin, missions.

**Etappen liefern jeweils etwas Spielbares:** 1 Run → 2 Saft → 3 Meta → 4 Android.

---

## File map

Alles relativ zu `<project-root>\`.

| Path | Verantwortung |
|------|----------------|
| `README.md` | Starten, Tests, Android-Export |
| `godot/project.godot` | Name, Main-Scene, Portrait, Mobile, Physics-Layer |
| `godot/icon.svg` | App-Icon Platzhalter |
| `godot/scripts/game/lane_model.gd` | Spur 0–2, Wechsel |
| `godot/scripts/game/run_score.gd` | Distanz, Münzen, Multiplikator |
| `godot/scripts/game/difficulty.gd` | Speed über Zeit, Pattern-Tier |
| `godot/scripts/game/swipe_detector.gd` | Geste → left/right/up/down |
| `godot/scripts/meta/save_store.gd` | JSON Persistenz |
| `godot/scripts/meta/shop_service.gd` | Kaufen, ausrüsten |
| `godot/scripts/meta/mission_tracker.gd` | 3 Missionen, Fortschritt, Refresh |
| `godot/scripts/meta/skin_catalog.gd` | 6 Skins + Preise + Farben |
| `godot/scripts/player/player_controller.gd` | Bewegung, Sprung, Slide, Crash, Power-ups |
| `godot/scripts/player/swipe_input.gd` | Touch + Tastatur → Signale |
| `godot/scripts/world/chunk_spawner.gd` | Chunk-Pool, Difficulty |
| `godot/scripts/world/chunk.gd` | Ein Streckenstück |
| `godot/scripts/world/hazard.gd` | jump / slide / block |
| `godot/scripts/world/pickup.gd` | coin / magnet / shield / multiplier / boost |
| `godot/scripts/game/game_manager.gd` | Run start/end, Pause, Speed |
| `godot/scripts/ui/hud.gd` | Distanz, Münzen, Power-up |
| `godot/scripts/ui/main_menu.gd` | Play / Shop / Missionen |
| `godot/scripts/ui/shop_ui.gd` | Skin-Raster |
| `godot/scripts/ui/missions_ui.gd` | Missionsliste |
| `godot/scripts/ui/recap_ui.gd` | Game Over |
| `godot/scenes/boot.tscn` | Save laden → Main Menu |
| `godot/scenes/main_menu.tscn` | Titel |
| `godot/scenes/game.tscn` | Welt + Player + HUD |
| `godot/scenes/shop.tscn` | Shop |
| `godot/scenes/missions.tscn` | Missionen |
| `godot/scenes/player/player.tscn` | CharacterBody3D, Board, Camera |
| `godot/scenes/world/chunk.tscn` | Pisten-Mesh + Spawns |
| `godot/scenes/ui/hud.tscn` | CanvasLayer HUD |
| `godot/tests/run_tests.gd` | Headless-Runner wie IslandWalk |
| `godot/tests/test_*.gd` | Lane, Score, Save, Shop, Mission, Swipe, Difficulty |
| `assets/imagine/` | Offline-Texturen und UI |
| `docs/superpowers/specs/2026-08-13-alpine-rush-design.md` | Dieses Design, festgeschrieben |
| `docs/superpowers/plans/2026-08-13-alpine-rush-implementation.md` | Kopie dieses Plans |

Physics-Layer: 1 world, 2 player, 3 hazards, 4 pickups.

Konstanten (überall gleich):

- `LANE_X := [-2.2, 0.0, 2.2]`
- `CHUNK_LENGTH := 48.0`
- `BASE_SPEED := 14.0`, `MAX_SPEED := 28.0`
- `JUMP_VELOCITY := 9.5`, `SLIDE_SECONDS := 0.7`
- `LANE_TWEEN := 0.16`

---

### Task 1: Repo + Godot-Projekt + Test-Runner

**Files:**
- Create: `README.md`, `godot/project.godot`, `godot/icon.svg`
- Create: `godot/scenes/boot.tscn` (leere Control-Scene als Start, wird später ersetzt)
- Create: `godot/tests/run_tests.gd`
- Create: `.gitignore` (`*.import` bleibt versioniert wie IslandWalk; ignorieren: `.godot/`, `export/`, `*.apk`, `android/`)

- [ ] **Step 1:** Ordner `<project-root>\godot` anlegen. Nicht in `C:\WINDOWS\system32` schreiben.

- [ ] **Step 2:** `godot/project.godot`

```ini
; Engine configuration file.
config_version=5

[application]

config/name="Alpine Rush"
run/main_scene="res://scenes/boot.tscn"
config/features=PackedStringArray("4.7", "Mobile")
config/icon="res://icon.svg"

[display]

window/size/viewport_width=1080
window/size/viewport_height=1920
window/size/window_width_override=405
window/size/window_height_override=720
window/stretch/mode="canvas_items"
window/stretch/aspect="keep_width"
window/handheld/orientation=1

[input_devices]

pointing/emulate_touch_from_mouse=true

[rendering]

renderer/rendering_method="forward_plus"
renderer/rendering_method.mobile="mobile"
textures/vram_compression/import_etc2_astc=true
environment/defaults/default_clear_color=Color(0.45, 0.75, 0.95, 1)

[layer_names]

3d_physics/layer_1="world"
3d_physics/layer_2="player"
3d_physics/layer_3="hazards"
3d_physics/layer_4="pickups"
```

- [ ] **Step 3:** Minimales `icon.svg` (einfacher Berg + Brett, 128×128 viewBox).

- [ ] **Step 4:** `godot/tests/run_tests.gd` analog IslandWalk: `extends SceneTree`, Suite-Liste, `ALL TESTS PASSED` / Exit 1.

- [ ] **Step 5:** `git init` im Projektroot, erster Commit `chore: scaffold Alpine Rush Godot project`.

- [ ] **Step 6:** `godot --path godot --headless --quit` — Projekt muss ohne Fehler importieren.

---

### Task 2: Lane, Score, Difficulty, Swipe (TDD)

**Files:**
- Create: `godot/scripts/game/lane_model.gd`
- Create: `godot/scripts/game/run_score.gd`
- Create: `godot/scripts/game/difficulty.gd`
- Create: `godot/scripts/game/swipe_detector.gd`
- Create: `godot/tests/test_lane_model.gd`
- Create: `godot/tests/test_run_score.gd`
- Create: `godot/tests/test_difficulty.gd`
- Create: `godot/tests/test_swipe_detector.gd`

Teststil wie IslandWalk: Klasse mit `func run() -> Array` (Fehlerstrings).

- [ ] **Step 1:** Failing Tests schreiben.

`LaneModel`: Startspur 1; `try_change(-1)` → 0; nochmal `-1` → bleibt 0, return false; `try_change(1)` von 0 → 1; `x_position()` liefert `-2.2 / 0.0 / 2.2`.

`RunScore`: `tick(delta, speed)` erhöht `distance` um `speed * delta`; `add_coins(5)` bei multiplier 1 → +5; bei 2 → +10; `reset()` nullt alles außer dass Multiplier wieder 1 ist.

`Difficulty`: `speed_at(0) == 14`; `speed_at(90)` zwischen 14 und 28; `speed_at(999) == 28`; `tier_at(0)==0`, später 1, dann 2.

`SwipeDetector`: `classify(from, to)` — horizontaler Delta > vertikal und > 40 px → left/right; vertikal → up/down; zu kurz → `none`.

- [ ] **Step 2:** Runner mit nur diesen Suites: muss FAILEN.

```powershell
godot --path "<project-root>\godot" --headless -s res://tests/run_tests.gd
```

- [ ] **Step 3:** Minimale Implementierung.

```gdscript
# lane_model.gd
extends RefCounted
class_name LaneModel
const LANE_X := [-2.2, 0.0, 2.2]
var index: int = 1
func try_change(dir: int) -> bool:
    var next := clampi(index + dir, 0, 2)
    if next == index:
        return false
    index = next
    return true
func x_position() -> float:
    return LANE_X[index]
```

```gdscript
# run_score.gd
extends RefCounted
class_name RunScore
var distance: float = 0.0
var coins: int = 0
var multiplier: int = 1
func tick(delta: float, speed: float) -> void:
    distance += speed * delta
func add_coins(amount: int) -> void:
    coins += amount * multiplier
func set_multiplier(m: int) -> void:
    multiplier = maxi(1, m)
func reset() -> void:
    distance = 0.0
    coins = 0
    multiplier = 1
```

```gdscript
# difficulty.gd
extends RefCounted
class_name Difficulty
const BASE_SPEED := 14.0
const MAX_SPEED := 28.0
const RAMP_SECONDS := 90.0
func speed_at(elapsed: float) -> float:
    var t := clampf(elapsed / RAMP_SECONDS, 0.0, 1.0)
    return lerpf(BASE_SPEED, MAX_SPEED, t)
func tier_at(elapsed: float) -> int:
    if elapsed < 25.0:
        return 0
    if elapsed < 55.0:
        return 1
    return 2
```

```gdscript
# swipe_detector.gd
extends RefCounted
class_name SwipeDetector
const MIN_PX := 40.0
func classify(from: Vector2, to: Vector2) -> StringName:
    var d := to - from
    if d.length() < MIN_PX:
        return &"none"
    if absf(d.x) > absf(d.y):
        return &"right" if d.x > 0.0 else &"left"
    return &"down" if d.y > 0.0 else &"up"
```

- [ ] **Step 4:** Tests PASS. Commit `feat: add lane, score, difficulty, swipe logic`.

---

### Task 3: Save, Shop, Missionen, Skin-Katalog (TDD)

**Files:**
- Create: `godot/scripts/meta/save_store.gd`
- Create: `godot/scripts/meta/skin_catalog.gd`
- Create: `godot/scripts/meta/shop_service.gd`
- Create: `godot/scripts/meta/mission_tracker.gd`
- Create: `godot/tests/test_save_store.gd`
- Create: `godot/tests/test_shop_service.gd`
- Create: `godot/tests/test_mission_tracker.gd`

- [ ] **Step 1:** Failing Tests.

`SaveStore` mit Temp-Pfad: Default `coins=0`, `equipped_skin="default_blue"`, `owned=["default_blue"]`, `high_distance=0`. Nach `add_coins(50)`, `set_high_distance(120)`, `save` + neue Instanz `load` → gleiche Werte.

`ShopService`: Skin `alpine_red` kostet 150; Kauf mit 100 Münzen schlägt fehl; mit 200 klappt, owned enthält id, coins -= 150; `equip` nur wenn owned.

`MissionTracker`: 3 Missionen nach `ensure_active()`. `record("coins", 50)` auf Mission `collect_coins` 200 → progress 50, not complete. `record("coins", 200)` → complete, Reward 100, `completed_count==1`. Wenn alle 3 complete → `refresh()` erzeugt 3 neue ids.

- [ ] **Step 2:** Tests FAIL, dann implementieren.

`SkinCatalog` feste Daten:

```gdscript
# id, name, price, color (Color)
default_blue  / Default / 0    / Color(0.25, 0.45, 0.95)
alpine_red    / Alpine  / 150  / Color(0.90, 0.20, 0.22)
neon_night    / Neon    / 250  / Color(0.70, 0.20, 1.00)
penguin       / Penguin / 400  / Color(0.12, 0.12, 0.16)
yeti          / Yeti    / 600  / Color(0.92, 0.95, 1.00)
gold          / Gold    / 1200 / Color(1.00, 0.78, 0.15)
```

`SaveStore` JSON:

```json
{
  "coins": 0,
  "high_distance": 0,
  "owned_skins": ["default_blue"],
  "equipped_skin": "default_blue",
  "missions": []
}
```

`MissionTracker` Pool (id, type, target, reward, label):

- `collect_coins` / coins / 200 / 80 / "Sammle 200 Münzen"
- `travel_far` / distance / 500 / 80 / "Fahre 500 m"
- `pick_magnets` / magnets / 3 / 60 / "Finde 3 Magnete"
- `slide_banners` / slides / 10 / 60 / "Ducke 10-mal"
- `survive_boost` / boosts / 2 / 70 / "Nutze 2 Powder Boosts"
- `pickup_shields` / shields / 3 / 60 / "Finde 3 Schilde"

Drei zufällige, nicht doppelte, bleiben bis erfüllt. Nach allen drei: neuer Satz.

- [ ] **Step 3:** Tests PASS. Commit `feat: persist coins, shop skins, and missions`.

---

### Task 4: Player-Szene + Swipe-Input

**Files:**
- Create: `godot/scripts/player/swipe_input.gd`
- Create: `godot/scripts/player/player_controller.gd`
- Create: `godot/scenes/player/player.tscn`

- [ ] **Step 1:** `SwipeInput` (Node): merkt Finger-Down, bei Up `SwipeDetector.classify`, emittiert `swiped(dir: StringName)`. Tastatur in `_unhandled_input`: links/rechts/up(Leertaste oder oben)/down(S oder unten).

- [ ] **Step 2:** `PlayerController` (`CharacterBody3D`):

Felder: `lane: LaneModel`, `run_speed`, `alive`, `sliding`, `jumping`, `shield`, `magnet`, `boost`.

- `_physics_process`: wenn nicht alive → return. `velocity.z = run_speed`. X per `lerpf` zur `lane.x_position()`. Gravity wenn in der Luft. `move_and_slide()`.
- `apply_swipe(dir)`: left → `try_change(-1)`, right `+1`, up → jump wenn am Boden und nicht sliding, down → slide `SLIDE_SECONDS` (CollisionShape Höhe 0.6 statt 1.6).
- `hit_hazard(kind)`: jump-hazard nur tödlich wenn nicht jumping und nicht shield/boost; slide-hazard nur wenn nicht sliding; block immer (außer shield/boost). Schild verbraucht sich. Sonst `crash`.
- Signal `crashed`, `picked_up(kind)`.

- [ ] **Step 3:** `player.tscn`: CharacterBody3D, CollisionShape (Capsule), Mesh-Kinder für Körper/Helm/Board (Capsule + Box), Camera3D lokal `(0, 3.2, -7.5)` `rotation_degrees.x = -12`, Look-At Spieler. Collision layer 2, mask 1|3|4.

Skin: `apply_skin(id)` setzt `albedo_color` der Körper-Meshes aus `SkinCatalog`.

- [ ] **Step 4:** Im Editor (oder `godot --path godot`) Szene öffnen: Figur steht, Kamera sieht den Rücken / die Piste. Commit `feat: add snowboard player and swipe input`.

---

### Task 5: Chunks, Hazards, Pickups

**Files:**
- Create: `godot/scripts/world/hazard.gd`
- Create: `godot/scripts/world/pickup.gd`
- Create: `godot/scripts/world/chunk.gd`
- Create: `godot/scripts/world/chunk_spawner.gd`
- Create: `godot/scenes/world/chunk.tscn`

- [ ] **Step 1:** `Hazard` (Area3D, layer 3): export `kind: StringName` = `block|jump|slide`. `body_entered` → Player `hit_hazard(kind)`.

Visuell:

- block: bunter Fels / Schneemann (Sphere + Cylinder)
- jump: liegender Stamm (gestreckte Box)
- slide: Banner zwischen zwei Stangen (dünne Box auf y=1.1)

- [ ] **Step 2:** `Pickup` (Area3D, layer 4): `kind: StringName` = `coin|magnet|shield|multiplier|boost`. Bei Enter: Signal an Player/GameManager, `queue_free()`.

Coin = gelbe Kugel, die rotiert. Power-ups = größere farbige Kapseln.

- [ ] **Step 3:** `Chunk` (Node3D): Boden-Mesh 8×48 (Schnee-Material), zwei Randstreifen mit Tannen (grüne Kegel). Methode `populate(tier, rng)` setzt Hazards/Coins auf den drei Spuren nach Patterns:

Tier 0: einzelne Blocks, Münzlinien, selten jump.  
Tier 1: jump+slide Mix, 2-Lane-Blocks (zwei block nebeneinander).  
Tier 2: dichter, Kombinationen, 1 freie Spur.

Nie alle 3 Spuren gleichzeitig blocken ohne jump/slide-Ausweg.

- [ ] **Step 4:** `ChunkSpawner`: hält 5 Chunks. Start bei z=0, jeder nächste bei `+ CHUNK_LENGTH`. Wenn `player.global_position.z` > ältester.chunk_z + 20 → recyceln nach vorn, `populate(current_tier)`.

- [ ] **Step 5:** Commit `feat: procedural slope chunks with hazards and coins`.

---

### Task 6: Game-Szene — spielbarer Run

**Files:**
- Create: `godot/scripts/game/game_manager.gd`
- Create: `godot/scripts/ui/hud.gd`
- Create: `godot/scripts/ui/recap_ui.gd`
- Create: `godot/scenes/game.tscn`
- Create: `godot/scenes/ui/hud.tscn`
- Modify: `godot/scenes/boot.tscn` → lädt erst Save, dann `game.tscn` (Menü kommt in Task 8; bis dahin direkt in den Run, Tap/Taste startet).

- [ ] **Step 1:** `GameManager`: besitzt `RunScore`, `Difficulty`, `elapsed`. Jeden Frame `speed = difficulty.speed_at(elapsed)` an Player + Score.tick. Bei Player `picked_up`: coins / Magnet 8s / Schild / multiplier 10s / boost 5s. Bei `crashed`: Speed 0, Recap zeigen, `SaveStore.add_coins`, `set_high_distance` wenn besser, Missionen `record`. Retry lädt `game.tscn` neu.

- [ ] **Step 2:** HUD oben: Distanz (m), Münzen, aktives Power-up. Cartoon-Labels, großer Touch-Start-Hinweis „Wischen zum Steuern“.

- [ ] **Step 3:** Recap-Overlay: Distanz, Münzen, Highscore, Button „Nochmal“.

- [ ] **Step 4:** `game.tscn`: WorldEnvironment (heller Himmel, Sonne), DirectionalLight3D, Player, ChunkSpawner, SwipeInput, GameManager, HUD. Piste optisch hangab (Camera Pitch reicht; Boden bleibt XZ-eben, „vorwärts“ = +Z).

- [ ] **Step 5:** Desktop spielen: `godot --path godot`. Muss: losfahren, Spur wechseln, springen, ducken, Münzen, Crash, Recap, Restart.

- [ ] **Step 6:** Commit `feat: playable Alpine Rush run loop`.

---

### Task 7: Saft — Power-up-Feel, Partikel, Audio, Pause

**Files:**
- Modify: `player_controller.gd`, `game_manager.gd`, `hud.gd`
- Create: `godot/scenes/ui/pause.tscn` + `godot/scripts/ui/pause_ui.gd`

- [ ] **Step 1:** Magnet: in `_physics_process` Coins in 6 m Radius an den Spieler ziehen (`global_position` lerp). Boost: `run_speed * 1.35`, Hazard-Hits ignorieren. Schild: kurzer Material-Flash.

- [ ] **Step 2:** GPUParticles3D am Board (Schnee-Spritzer), Crash-Partikel. Leichte Camera-Lag (`lerpf` Position).

- [ ] **Step 3:** Einfache SFX als kurze WAV oder Godot `AudioStreamGenerator` Töne: Coin, Jump, Crash, Power-up. Optional Loop-Musik (stumm schaltbar).

- [ ] **Step 4:** Pause-Button HUD; Esc/Back pausiert. Resume / Aufgeben → Recap.

- [ ] **Step 5:** Desktop-Regression: Power-ups fühlbar, Pause rund. Commit `feat: juice, power-up feel, pause`.

---

### Task 8: Hauptmenü, Shop, Missionen

**Files:**
- Create: `godot/scripts/ui/main_menu.gd`, `shop_ui.gd`, `missions_ui.gd`
- Create: `godot/scenes/main_menu.tscn`, `shop.tscn`, `missions.tscn`
- Modify: `boot.tscn` → Main Menu
- Modify: Recap um Buttons Shop / Menü

- [ ] **Step 1:** Main Menu: Titel „Alpine Rush“, Highscore, Münzstand, Buttons Play / Shop / Missionen. Cartoon-Farben, große Touch-Targets (≥64 px).

- [ ] **Step 2:** Shop: 6 Karten aus `SkinCatalog`. Besessen / Preis / Ausgerüstet. Kauf ruft `ShopService.buy`, Equip `equip`, Save. Vorschau-Figur mit `apply_skin`.

- [ ] **Step 3:** Missionen: 3 Zeilen Label + Progress-Bar + Haken. Live aus `MissionTracker`.

- [ ] **Step 4:** Game startet mit `equipped_skin`. Recap schreibt Missionsfortschritt.

- [ ] **Step 5:** Manuell: Münzen farmen (oder Test-Save), Skin kaufen, ausrüsten, im Run sehen; Mission erfüllen, Reward auf dem Konto.

- [ ] **Step 6:** Commit `feat: main menu, shop skins, and missions`.

---

### Task 9: Cartoon-Art (Imagine)

**Files:**
- Create: `assets/imagine/` + Kopien nach `godot/assets/textures/` und `godot/assets/ui/`

Skill `imagine` + `game-asset-core` + `game-ui-icons` nutzen.

- [ ] **Step 1:** Tileable Schnee-Textur, Cartoon-Fichten-Rinde, Banner-Stoff, Münz-Albedo. Flache knallige Farben, keine Fotorealistik.

- [ ] **Step 2:** UI ohne Text (Lokalisierung): Play-, Shop-, Pause-, Coin-Icons, Panel 9-slice, Recap-Rahmen. Gleiche Style-Bibel.

- [ ] **Step 3:** Key-Art / App-Icon: Snowboarder von hinten die 3 Spuren hinunter, knallblau-rot.

- [ ] **Step 4:** Materialien in Godot umstellen, Icon in `project.godot`. Commit `feat: cartoon textures and UI art`.

---

### Task 10: Android-Export

**Files:**
- Create: `godot/export_presets.cfg`
- Create: `README.md` Abschnitt Export
- Modify: `project.godot` wenn Orientation/Permissions fehlen

- [ ] **Step 1:** Export-Templates 4.7 prüfen unter `%APPDATA%\Godot\export_templates`. Fehlen sie: Godot → Editor → Manage Export Templates, oder CLI-Download der 4.7-Templates.

- [ ] **Step 2:** Java: `C:\Program Files\Android\Android Studio\jbr` als JDK in Godot Editor Settings → Export → Android. SDK: `%LOCALAPPDATA%\Android\Sdk`.

- [ ] **Step 3:** Preset Android: package `com.florian.alpinerush`, name Alpine Rush, Portrait, `gradle_build` falls Templates das verlangen.

- [ ] **Step 4:** APK bauen:

```powershell
godot --path "<project-root>\godot" --headless --export-debug "Android" "..\export\AlpineRush-debug.apk"
```

- [ ] **Step 5:** Wenn Gerät/Emulator da: installieren, Swipe-Schwelle auf Gerät tunen (`MIN_PX` 40–80). Sonst APK-Pfad im README, ehrlich sagen dass Gerät nicht verifiziert wurde.

- [ ] **Step 6:** Commit `feat: Android export preset for Alpine Rush`.

---

### Task 11: Spec + Plan ins Repo, README, Abschluss-Check

**Files:**
- Create: `docs/superpowers/specs/2026-08-13-alpine-rush-design.md`
- Create: `docs/superpowers/plans/2026-08-13-alpine-rush-implementation.md`
- Modify: `README.md`

- [ ] **Step 1:** Genehmigtes Design und diesen Plan ins Repo kopieren.

- [ ] **Step 2:** README: Godot öffnen, Tests, Desktop-Play, Android-Schritte, Steuerung.

- [ ] **Step 3:** `run_tests.gd` alle Suites. Erwartung: `ALL TESTS PASSED`.

- [ ] **Step 4:** Desktop-Smoke: Menü → Play → Spur/Sprung/Ducken → Münze → Crash → Recap → Shop → Missionen.

- [ ] **Step 5:** Commit `docs: Alpine Rush design, plan, and README`.

---

## Self-Review

**Spec-Abdeckung**

| Anforderung | Task |
|---|---|
| 3 Spuren, Swipe, Sprung, Ducken | 2, 4, 6 |
| Hindernisse + Münzen + Tempo | 2, 5, 6 |
| Power-ups | 6, 7 |
| 6 Skins + Shop | 3, 8 |
| Missionen | 3, 8 |
| Save / Highscore | 3, 6, 8 |
| Bunter Cartoon | 4 Primitive + 9 Art |
| Hochformat | 1, 10 |
| Android | 10 |
| Nicht in system32 | 1 |

**Keine Platzhalter.** Typen durchgängig: `LaneModel`, `RunScore`, `Difficulty`, `SwipeDetector`, `SaveStore`, `ShopService`, `MissionTracker`, `SkinCatalog`, `PlayerController`, `ChunkSpawner`, `GameManager`.

**Abweichung vom 2–5-Minuten-Ideal:** Task 4–6 und 8 sind bewusst größer (Szenen). Nicht weiter zerlegen — sonst 40 Tasks ohne spielbaren Schnitt.

---

## Ausführung

Nach Freigabe dieses Plans:

1. **Inline in dieser Session** — Tasks der Reihe nach hier umsetzen (empfohlen, ein zusammenhängendes Spiel).
2. **Subagent pro Task** — isoliert, mehr Overhead bei Szenen/Assets.

Zuerst Task 1–6 (spielbarer Run), dann 7–11 (Casual-Meta + APK).
