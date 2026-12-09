import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logic/game_controller.dart';
import '../widgets/timer_bar.dart';

class PrepScreen extends ConsumerStatefulWidget {
  const PrepScreen({super.key});

  @override
  ConsumerState<PrepScreen> createState() => _PrepScreenState();
}

class _PrepScreenState extends ConsumerState<PrepScreen> {
  // Coring mechanic state (0 to 10 taps to fully core)
  int _coreProgress = 0;
  static const int _targetCores = 8;
  bool _fillingDropped = false;

  void _onCoreTap() {
    // Handles the tap event for the coring mini-game. Each tap increments the core progress until the target is reached.
    if (_coreProgress < _targetCores) {
      HapticFeedback.lightImpact(); // Provides tactile feedback to the user on each tap, enhancing the interactive experience.
      setState(() {
        _coreProgress++; // Increment the core progress by 1 on each tap
      });

      if (_coreProgress == _targetCores) {
        HapticFeedback.heavyImpact(); // Provides a stronger tactile feedback when the coring is completed, signaling to the user that they have successfully completed the mini-game.
        ref.read(gameProvider.notifier).completeCoring(); // Updates the game state to indicate that the coring step is complete, allowing the player to proceed to the next step of the preparation process.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kabak başarıyla oyuldu! Şimdi harcı doldur!'),
            backgroundColor: Colors.teal,
            duration: Duration(milliseconds: 1200),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider); // Watches the gameProvider for changes and rebuilds the widget when the state changes. This allows the UI to reactively update based on the current game state, such as the remaining time, selected recipe, and inventory items.
    final hasVeggie =
        state.inventory.contains('zucchini') ||
        state.inventory.contains('eggplant');
    final hasFilling =
        state.inventory.contains('rice') ||
        state.inventory.contains('minced_meat');

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Hazırlık Tezgahı',
          style: TextStyle(color: Colors.brown, fontWeight: FontWeight.bold),
        ),
        actions: const [
          Padding(padding: EdgeInsets.only(right: 12.0), child: TimerBar()),
        ],
      ),
      body: SafeArea(
        child: !hasVeggie || !hasFilling
            ? _buildMissingIngredientsView(hasVeggie, hasFilling)
            : _buildInteractivePrepView(state),
      ),
    );
  }

  Widget _buildMissingIngredientsView(bool hasVeggie, bool hasFilling) {
    // Displays a message to the user indicating which ingredients are missing for the preparation mini-game. If either the vegetable or filling is missing, it prompts the user to return to the kitchen to collect them.
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              size: 72,
              color: Colors.deepOrange,
            ),
            const SizedBox(height: 16),
            const Text(
              'Eksik Malzeme Var!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.brown,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Dolma yapabilmek için önce:\n'
              '${!hasVeggie ? '• Buzdolabından Kabak veya Patlıcan\n' : ''}'
              '${!hasFilling ? '• Kilerden Pirinç veya Kıyma\n' : ''}'
              'almalısın!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, color: Colors.black87),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('MUTFAĞA DÖN VE AL'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractivePrepView(GameState state) {
    // Builds the interactive preparation mini-game view. This view allows the user to core the vegetable and fill it with the prepared filling. It displays the current progress of each step and provides interactive elements for the user to engage with.
    final isCored = state.isCored || _coreProgress >= _targetCores;
    final isDone = state.isFilled || _fillingDropped;

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          // Step progress indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _stepChip('1. Oyma', isCored),
              const SizedBox(width: 12),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.grey,
                size: 18,
              ),
              const SizedBox(width: 12),
              _stepChip('2. Doldurma', isDone),
            ],
          ),
          const SizedBox(height: 24),

          // Mini-Game Area
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: isDone
                  ? _buildCompletedState()
                  : (!isCored ? _buildCoringGame() : _buildStuffingGame()),
            ),
          ),
          const SizedBox(height: 20),

          // Bottom Back Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: isDone
                    ? Colors.deepOrange
                    : Colors.brown.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => Navigator.pop(context),
              icon: Icon(isDone ? Icons.check_circle : Icons.arrow_back),
              label: Text(
                isDone ? 'OCAĞA GEÇ (PİŞİRME)' : 'MUTFAK TEZGAHINA DÖN',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Phase 1: Rapid Tap to Core Zucchini ---
  Widget _buildCoringGame() {
    // Builds the coring mini-game view where the user must tap rapidly to core the vegetable. It displays the current progress and provides visual feedback on the number of taps remaining to complete the coring step.
    final percent = _coreProgress / _targetCores;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Kabağın İçini Oymak İçin Hızla Dokun!',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${(_targetCores - _coreProgress)} vuruş kaldı',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: _onCoreTap,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 150,
                      height: 150,
                      child: CircularProgressIndicator(
                        value: percent,
                        strokeWidth: 8,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.teal,
                        ),
                      ),
                    ),
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.cut_rounded,
                        size: 56,
                        color: Colors.green.shade800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                '🥒 Tıkla & Oy',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Phase 2: Drag and Drop Filling to Zucchini ---
  Widget _buildStuffingGame() {
    // Builds the stuffing mini-game view where the user must drag and drop the filling into the cored vegetable. It provides visual feedback on the success of the action and updates the game state accordingly.
    return Padding(
      padding: const EdgeInsets.all(12),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Harcı Kabağın İçine Sürükle!',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown,
                ),
              ),
              const SizedBox(height: 32),

              // Target: The hollow zucchini
              DragTarget<String>(
                onWillAcceptWithDetails: (details) => details.data == 'filling',
                onAcceptWithDetails: (_) {
                  HapticFeedback.heavyImpact();
                  setState(() {
                    _fillingDropped = true;
                  });
                  ref.read(gameProvider.notifier).completeFilling();
                },
                builder: (context, candidateData, rejectedData) {
                  final isHovering = candidateData.isNotEmpty;
                  return Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      color: isHovering
                          ? Colors.teal.shade100
                          : Colors.teal.shade50,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isHovering ? Colors.teal : Colors.teal.shade300,
                        width: 3,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 52,
                          color: Colors.teal,
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Oyulmuş Kabak',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 40),

              // Draggable: Dolma Harcı Bowl
              Draggable<String>(
                data: 'filling',
                feedback: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade300,
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 10),
                      ],
                    ),
                    child: const Icon(
                      Icons.rice_bowl_rounded,
                      size: 54,
                      color: Colors.brown,
                    ),
                  ),
                ),
                childWhenDragging: Opacity(
                  opacity: 0.3,
                  child: _fillingSourceWidget(),
                ),
                child: _fillingSourceWidget(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fillingSourceWidget() {
    // Builds the visual representation of the filling source (Dolma Harcı Bowl) that the user can drag into the cored vegetable. It provides a clear indication of what the user needs to interact with in order to complete the stuffing step.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.amber.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.shade600, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.rice_bowl_rounded, size: 36, color: Colors.brown),
          SizedBox(width: 10),
          Text(
            'Dolma Harcı (Pirinç + Baharat)',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedState() {
    // Displays a congratulatory message to the user upon successfully completing the preparation mini-game, indicating that they can now proceed to the cooking phase.
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(
            Icons.check_circle_outline_rounded,
            size: 80,
            color: Colors.teal,
          ),
          SizedBox(height: 16),
          Text(
            'Dolmalar Dolduruldu!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Şimdi mutfağa dönüp tencereyi ocağa koy!',
            style: TextStyle(fontSize: 14, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _stepChip(String label, bool isDone) {
    // Builds a small chip widget to indicate the progress of each step in the preparation mini-game. It visually represents whether a step is completed or still pending.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: isDone ? Colors.teal : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isDone ? Icons.check : Icons.circle_outlined,
            size: 16,
            color: isDone ? Colors.white : Colors.black54,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: isDone ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
