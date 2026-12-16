import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

enum GameStatus { idle, running, victory, gameOver }

class GameState {
  final int secondsRemaining;
  final GameStatus status;
  final String? selectedRecipeId; // null until book is opened and recipe picked
  final List<String> inventory;
  final bool isCored;
  final bool isFilled;
  final bool isCooked;

  GameState({
    this.secondsRemaining = 180, // Default to 3 minutes (180 seconds)
    this.status = GameStatus.idle,
    this.selectedRecipeId,
    this.inventory = const [],
    this.isCored = false,
    this.isFilled = false,
    this.isCooked = false,
  });

  bool get hasSelectedRecipe =>
      selectedRecipeId !=
      null; // Returns true if a recipe has been selected, false otherwise.

  GameState copyWith({
    // Creates a new GameState instance with updated values. If a parameter is not provided, it retains the current value from the existing state.
    int? secondsRemaining,
    GameStatus? status,
    String? selectedRecipeId,
    List<String>? inventory,
    bool? isCored,
    bool? isFilled,
    bool? isCooked,
  }) {
    return GameState(
      secondsRemaining: secondsRemaining ?? this.secondsRemaining,
      status: status ?? this.status,
      selectedRecipeId: selectedRecipeId ?? this.selectedRecipeId,
      inventory: inventory ?? this.inventory,
      isCored: isCored ?? this.isCored,
      isFilled: isFilled ?? this.isFilled,
      isCooked: isCooked ?? this.isCooked,
    );
  }
}

// `StateNotifier` itself is **mutable**, but the `GameState` it holds is completely **immutable** (frozen). Instead of modifying existing data in place, every update generates a brand-new snapshot object (`state = state.copyWith(...)`) and replaces the old reference, which makes comparison trivial (just checking if the memory address changed), enables instant undo/redo by simply saving older snapshot objects in a list, and prevents background tasks from corrupting past states during debugging.
class GameNotifier extends StateNotifier<GameState> {
  Timer? _timer;
  GameNotifier()
    : super(
        GameState(),
      ); // Initializes the GameNotifier with an initial GameState.

  void startGame() {
    _timer?.cancel(); // Cancel any existing timer to prevent multiple timers from running simultaneously.
    state = GameState(status: GameStatus.running, secondsRemaining: 180); // Reset the game state to the initial values, setting the status to running and the timer to 3 minutes (180 seconds).
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.secondsRemaining > 0) {
        state = state.copyWith(secondsRemaining: state.secondsRemaining - 1);
      } else {
        _timer?.cancel();
        state = state.copyWith(status: GameStatus.gameOver);
      }
    });
  }

  void selectRecipe(String recipeId) {
    state = state.copyWith(selectedRecipeId: recipeId);
  }

  void addIngredient(String item) {
    if (!state.inventory.contains(item)) {
      state = state.copyWith(inventory: [...state.inventory, item]);
    }
  }

  void removeIngredient(String item) {
    if (state.inventory.contains(item)) {
      state = state.copyWith(
        inventory: state.inventory
            .where((ingredient) => ingredient != item)
            .toList(),
      );
    }
  }

  void completeCoring() => state = state.copyWith(isCored: true);
  void completeFilling() => state = state.copyWith(isFilled: true);
  void completeCooking() {
    state = state.copyWith(isCooked: true, status: GameStatus.victory);
    _timer?.cancel();
  }

  void resetGame() {
    _timer?.cancel();
    state = GameState(); // Reset the game state to its initial values
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

// The `gameProvider` is a Riverpod provider that exposes the `GameNotifier` and its associated `GameState`. It allows widgets to listen to changes in the game state and rebuild accordingly.
final gameProvider = StateNotifierProvider<GameNotifier, GameState>((ref) {
  return GameNotifier();
});
