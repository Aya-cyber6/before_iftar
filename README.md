# Before Iftar 🍲⏳

A 2D hand-drawn mobile cooking game built with **Flutter** and **Dart** for the 2026–2027 Fall Mobile Programming course.

You wake up on the living-room couch with just **3 minutes (180 seconds)** left before the evening Adhan (Iftar). Rush into the kitchen, gather ingredients from the fridge and pantry, prep the dish, and time the oven before the clock hits zero!

---

## 🎮 Gameplay Overview

1. **Living Room Intro (`intro_screen.dart`):** Tap the sleeping character to wake up and start the 180-second countdown.
2. **Kitchen Hub (`kitchen_screen.dart`):** Navigate interactive hotspots for the fridge, pantry, prep counter, and oven, with a live countdown timer and leaderboard dialog.
3. **Ingredient Collection (`fridge_screen.dart`, `pantry_screen.dart`):** Tap illustrated ingredients to add or remove them from the shared inventory basket (`basket_display.dart`).
4. **Preparation Counter (`prep_screen.dart`):** Drag and drop bowls, cut and stuff eggplants on the cutting board, place them on the tray, and **tilt your phone** to pour tomato sauce using the accelerometer.
5. **Oven Timing (`kitchen_screen.dart`):** Place the sauced tray in the oven and stop the 10-second timer bar inside the target zone (**46%–53%**) before overall time runs out.

---

## 🛠️ Tech Stack & Architecture

* **Framework:** Flutter & Dart (`sdk: ^3.13.5`)
* **State Management:** `flutter_riverpod` (`StateNotifierProvider` in `game_controller.dart`) for shared timer, inventory, and game status (`idle`, `running`, `victory`, `gameOver`), paired with screen-local state for detailed prep and oven animations.
* **Local Storage:** `sqflite` (`database_helper.dart`) managing `before_iftar.db` with `recipes` and `game_records` tables.
* **Hardware Sensors:** `sensors_plus` for device accelerometer tilt detection during sauce pouring.
* **Artwork:** 100% original hand-drawn 2D illustrations located in `assets/images/`.

---

## 📁 Project Structure

```text
lib/
├── main.dart                  # App entry point and Riverpod ProviderScope
├── game_controller.dart       # Shared GameState and GameNotifier
├── database_helper.dart       # SQLite setup, seeding, and leaderboard queries
├── recipe_model.dart          # Recipe data model and seed entries
├── intro_screen.dart          # Living-room wake-up screen
├── kitchen_screen.dart        # Main kitchen hub and oven timing sequence
├── fridge_screen.dart         # Fridge ingredient selection
├── pantry_screen.dart         # Pantry ingredient selection
├── prep_screen.dart           # Cutting, stuffing, and tilt-pouring mini-game
├── basket_display.dart        # Shared inventory UI
├── cookbook_screen.dart       # Recipe book screen (currently unlinked in active route)
└── stove_screen.dart          # Tilt pot-balancing mini-game (currently unlinked in active route)
test/
└── widget_test.dart           # Widget and simulated accelerometer flow tests
```

---

## 🚀 Getting Started

### Prerequisites
* Flutter SDK (`^3.13.5`)
* Android Studio / VS Code with an Android emulator or physical device (recommended for testing accelerometer tilt controls)

### Installation & Run
```bash
# Clone the repository
git clone https://github.com/Aya-cyber6/tungtung_Iftar.git
cd tungtung_Iftar

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Running Tests
```bash
flutter test
```

---

## 📌 Current Status & Known Limitations

* Active gameplay follows a fixed two-eggplant preparation and oven sequence.
* `cookbook_screen.dart` and `stove_screen.dart` remain in the codebase but are currently detached from the main kitchen route.
* Connecting `saveGameRecord()` to the active oven victory path is planned so wins persist directly to the SQLite leaderboard.

---

## 👤 Author

* **Aya Khalifa** — Solo Developer (Design, Illustration, Architecture & Implementation)