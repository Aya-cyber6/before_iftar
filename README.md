# Before Iftar 🍲⏳

A 2D hand-drawn cooking game built with Flutter and Dart for the 2026–2027 Fall Mobile Programming course.

The player wakes up on the living-room couch with three minutes (180 seconds) before Iftar. Collect ingredients, prepare the dish, pour sauce by tilting the device, and stop the oven timer in its target zone before time runs out.

## Gameplay

1. **Living-room intro:** Tap the sleeping character to start a round and its 180-second countdown.
2. **Kitchen hub:** Use the kitchen hotspots to visit the fridge, pantry, and preparation counter, or operate the oven. The HUD includes the timer, leaderboard, and audio mute control.
3. **Ingredient collection:** Drag ingredients from the fridge or pantry into the basket. The basket scrolls horizontally when it contains more items than fit on screen. To return an ingredient, drag it from the basket back to its original location.
4. **Preparation:** Drag ingredients and utensils between the basket, counter, bowl, cutting board, and tray. All three eggplants must be cut before the filling step can proceed. Tilt the device to pour sauce onto the prepared tray.
5. **Oven:** Put the sauced tray in the oven, start the 10-second cooking timer, and stop it in the 46%–53% target zone. A successful stop immediately sets the round to victory; missing the target or running out of round time results in a loss. There is no post-cooking dinner-table sequence.

Prep progress—including counter placements, bowl contents, and tray state—is kept in the round’s Riverpod state when leaving and reopening the preparation screen. Starting a new round resets that progress. Contextual instructions appear as plain, noninteractive on-screen text. Subscreens support right-edge swipe-back navigation.

## Audio

`AudioService` centralizes looping background music, overlapping low-latency sound effects, and the global mute setting. The mute preference is stored in SQLite. Kitchen music stops when the first ingredient is added; the round-summary track is used at the end of a round. Victory and loss cues each play twice, sequentially.

The sound paths are registered in `pubspec.yaml`. Add the corresponding files listed in `lib/audio/audio_manifest.dart` to:

- `assets/audio/bgm/` — `menu_theme.mp3`, `kitchen_round.ogg`, `round_summary.mp3`
- `assets/audio/sfx/` — `ui_click.wav`, `basket_add.wav`, `basket_return.wav`, `ingredient_place.wav`, `knife_chop.wav`, `oil_sizzle.wav`, `tilt_warning.wav`, `countdown_tick.wav`, `serving_chime.wav`, `round_end.wav`, `munch.wav`

Missing audio assets are logged and skipped so they do not prevent gameplay.

## Tech Stack

- **Flutter / Dart:** UI, animation, and mobile application runtime.
- **Riverpod:** Shared game state, inventory, eggplant cut count, and round-scoped preparation progress.
- **SQLite (`sqflite`):** Recipe data, game records, and persisted audio mute preference.
- **`sensors_plus`:** Accelerometer input for pouring sauce.
- **`audioplayers`:** Background music and sound effects.
- **Artwork:** Hand-drawn illustrations in `assets/images/`, with some assets temporarily AI-generated or AI-edited to meet the submission deadline; planned for full manual redraw replacement in a future release.

## Project Structure

```text
lib/
├── audio/
│   ├── audio_manifest.dart
│   └── audio_service.dart
├── data/
│   ├── local/database_helper.dart
│   └── models/recipe_model.dart
├── logic/game_controller.dart
└── presentation/
    ├── screens/
    │   ├── intro_screen.dart
    │   ├── kitchen_screen.dart
    │   ├── fridge_screen.dart
    │   ├── pantry_screen.dart
    │   ├── prep_screen.dart
    │   ├── cookbook_screen.dart
    │   └── stove_screen.dart
    └── widgets/
        ├── basket_display.dart
        ├── game_hint.dart
        ├── swipe_back_layer.dart
        └── timer_bar.dart
test/
└── widget_test.dart
```

The cookbook and standalone stove screens remain in the repository but are not part of the active kitchen route.

## Getting Started

### Prerequisites

- Flutter SDK compatible with the constraint in `pubspec.yaml` (`^3.13.5`)
- Android Studio or VS Code with an Android emulator or physical device
- A physical device is recommended when testing accelerometer-based sauce pouring

### Install and run

```sh
git clone https://github.com/Aya-cyber6/tungtung_Iftar.git
cd tungtung_Iftar
flutter pub get
flutter run
```

### Run tests

```sh
flutter test
```

## Current Status

- Active gameplay uses a fixed two-eggplant stuffing and oven sequence, with all three eggplants required to be cut first.
- The recipe-book and standalone stove screens are currently detached from the active route.
- SQLite includes `recipes`, `game_records`, and `settings` tables. Connecting active-round results to `saveGameRecord()` remains future work.

## Author & Asset Disclosure

**Aya Khalifa** — Solo Developer (Design, Illustration, Architecture & Implementation). While the project's visual direction is hand-drawn, a subset of assets in `assets/images/` used AI generation or editing as a temporary deadline measure and is slated to be replaced with original hand-drawn artwork.
