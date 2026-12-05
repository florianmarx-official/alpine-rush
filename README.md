# Alpine Rush

3D-Snowboard-Endless-Runner für Android. Drei Spuren, bunter Cartoon, Subway-Surfers-Feel.

**Package:** `com.alpine.rush`

## Starten (Desktop)

Godot 4.7 öffnen und den Ordner `godot/` importieren, oder:

```powershell
godot --path "./godot"
```

**Steuerung:** Wischen links/rechts (Spur), hoch (Sprung), runter (Ducken).  
Tastatur: A/D oder Pfeile, Leertaste, S. Esc = Pause.

## Highscore

- Lokal in `user://save.json` (`high_distance`).
- Nach jedem Run wird der beste Wert gehalten und im Menü / Recap gezeigt.
- Auf Android wird derselbe Wert an die **Play-Games-Rangliste** geschickt, sobald die IDs in `godot/scripts/meta/play_games_config.gd` stehen.

## Tests

```powershell
godot --path "./godot" --headless -s res://tests/run_tests.gd
```

Erwartung: `ALL TESTS PASSED`

## Google Play Games + Sidekick (Game Bar)

Play Games Services v2 (Login, Rangliste, Erfolge) und **Play Games Sidekick** — die neue In-Game-Game-Bar (Wischen vom rechten Rand: Profil, Erfolge, Aufnahme, Tipps).

### 1. Play Console

1. App mit Package **`com.alpine.rush`** anlegen.
2. **Play Games Services** einrichten (Spiel-Typ Game).
3. Eine Rangliste **Distanz** anlegen (höher ist besser, Einheit Meter).
4. Zehn Erfolge anlegen (Namen stehen in `play_games_config.gd`).
5. Android-OAuth-Client: Package `com.alpine.rush` + SHA-1 (Debug, Release, Play-App-Signing).
6. IDs nach `godot/scripts/meta/play_games_config.gd` kopieren.

### 2. Plugin im Godot-Projekt

Das offizielle Godot-4-Plugin [GodotPlayGameServices](https://github.com/godot-sdk-integrations/godot-play-game-services) nach `godot/addons/GodotPlayGameServices/` legen und aktivieren. Im Android-Export das **Game ID** eintragen.

Ohne Plugin bleibt der Highscore lokal; die Buttons „Rangliste“ / „Erfolge“ sind dann still.

### 3. Sidekick / Game Bar

Sidekick wird an das **AAB** gehängt, nicht fest ins APK kompiliert:

1. Release als Android App Bundle exportieren (`export_presets.cfg`, Format AAB, Package `com.alpine.rush`).
2. In der Play Console bei einem Internal/Closed Test: **„Sidekick is on by default“**.
3. Unter Testing → Advanced settings → Play Games Sidekick automatisch für neue Bundles einschalten.
4. Gerät: Play Store → Version 7× tippen → Developer options → Play Games Sidekick an.

Zusätzlich: `package/app_category = Game`, damit Android Game Dashboard / Game Bar das Spiel erkennt.

## Android-Export

```powershell
godot --path "./godot" --headless --export-debug "Android" "..\export\AlpineRush-debug.aab"
```

Voraussetzungen: Godot 4.7 Export-Templates, Android SDK (`%LOCALAPPDATA%\Android\Sdk`), JDK von Android Studio (`C:\Program Files\Android\Android Studio\jbr`), Custom Gradle Build (`Project → Install Android Build Template`).
