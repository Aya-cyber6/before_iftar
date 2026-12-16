import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../logic/game_controller.dart';
import '../widgets/timer_bar.dart';
import '../widgets/basket_display.dart';
import '../../data/local/database_helper.dart';

class StoveScreen extends ConsumerStatefulWidget {
  const StoveScreen({super.key});

  @override
  ConsumerState<StoveScreen> createState() => _StoveScreenState();
}

class _StoveScreenState extends ConsumerState<StoveScreen> {
  StreamSubscription<AccelerometerEvent>? _sensorSubscription;

  // Balancing physics state
  double _tiltX = 0.0; // Current sensor tilt (-10 to 10)
  double _potPosition = 0.0; // Normalized position (-1.0 to 1.0)
  double _cookingProgress = 0.0; // 0.0 to 1.0 (10 seconds total)
  Timer? _cookingTicker;
  bool _isCooked = false;

  @override
  void initState() {
    super.initState();
    _startSensorAndCooking();
  }

  void _startSensorAndCooking() {
    // Listen to device accelerometer
    _sensorSubscription = accelerometerEventStream().listen((event) {
      if (!mounted || _isCooked) return;
      setState(() {
        _tiltX = event.x;
        // Invert X because tilting right gives negative X on portrait
        _potPosition = (-_tiltX / 5.0).clamp(-1.0, 1.0);
      });
    });

    // Cooking timer loop (checks balance every 100ms)
    _cookingTicker = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted || _isCooked) return;

      // Safe zone is between -0.45 and +0.45
      final isBalanced = _potPosition.abs() < 0.45;

      setState(() {
        if (isBalanced) {
          _cookingProgress += 0.01; // ~10 seconds to finish
        } else {
          // Drops slightly if tilted too far (warning the player)
          _cookingProgress = (_cookingProgress - 0.005).clamp(0.0, 1.0);
        }

        if (_cookingProgress >= 1.0) {
          _isCooked = true;
          _cookingTicker?.cancel();
          _sensorSubscription?.cancel();
          HapticFeedback.heavyImpact();

          // Save record to SQLite
          final currentRecipe =
              ref.read(gameProvider).selectedRecipeId ?? 'dolma';
          final timeLeft = ref.read(gameProvider).secondsRemaining;
          DatabaseHelper.instance.saveGameRecord(currentRecipe, timeLeft);

          ref.read(gameProvider.notifier).completeCooking();
          _showVictoryDialog();
        }
      });
    });
  }

  void _showVictoryDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.amber.shade50,
          title: Row(
            children: const [
              Icon(Icons.stars_rounded, color: Colors.deepOrange, size: 36),
              SizedBox(width: 8),
              Text(
                'EZAN OKUNDU!',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: Colors.deepOrange,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                'Tebrikler! İftar sofrasını tam vaktinde kurdun. Dolmalar nar gibi pişti! 🍲✨',
                style: TextStyle(fontSize: 16, height: 1.4),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                ref.read(gameProvider.notifier).resetGame();
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text(
                'YENİDEN OYNA',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _sensorSubscription?.cancel();
    _cookingTicker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    final isBalanced = _potPosition.abs() < 0.45;

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E24), // Dark atmospheric kitchen
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Ocak İstasyonu',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: const [
          Padding(padding: EdgeInsets.only(right: 12.0), child: TimerBar()),
        ],
      ),
      body: SafeArea(
        child: !state.isFilled
            ? _buildNotReadyView()
            : _buildInteractiveStoveView(isBalanced),
      ),
      bottomNavigationBar: const SafeArea(
        top: false,
        child: SizedBox(
          height: 125,
          child: Center(child: BasketDisplay(width: 250, height: 125)),
        ),
      ),
    );
  }

  Widget _buildNotReadyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.soup_kitchen_outlined,
              size: 72,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            const Text(
              'Tencere Hazır Değil!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ocağa koymadan önce Hazırlık Tezgahı\'nda dolmaları oymalı ve iç harcını doldurmalısın!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.white70),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('TEZGAHA DÖN'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractiveStoveView(bool isBalanced) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          // Tilt Instructions
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isBalanced
                  ? Colors.teal.withValues(alpha: 0.2)
                  : Colors.red.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isBalanced ? Colors.tealAccent : Colors.redAccent,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isBalanced
                      ? Icons.screen_rotation_rounded
                      : Icons.warning_rounded,
                  color: isBalanced ? Colors.tealAccent : Colors.redAccent,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isBalanced
                        ? 'Harika! Telefonu dengede tutarak ocağın altını kısık ateşte tut.'
                        : 'DİKKAT! Tencere kayıyor! Telefonu düzelt!',
                    style: TextStyle(
                      color: isBalanced ? Colors.tealAccent : Colors.redAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Cooking Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _cookingProgress,
              minHeight: 14,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Colors.deepOrange,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pişme: %${(_cookingProgress * 100).toInt()}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          // Balance Meter & Tencere (Pan on the stove burner)
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Safe Burner ring
                    Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isBalanced
                              ? Colors.deepOrangeAccent
                              : Colors.red,
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isBalanced
                                ? Colors.orange.withValues(alpha: 0.3)
                                : Colors.red.withValues(alpha: 0.5),
                            blurRadius: 24,
                            spreadRadius: 8,
                          ),
                        ],
                      ),
                    ),

                    // Animated Tilting Pot (moves horizontally based on accelerometer)
                    Transform.translate(
                      offset: Offset(_potPosition * 80.0, 0),
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          color: Colors.brown.shade800,
                          shape: BoxShape.circle,
                          boxShadow: const [
                            BoxShadow(color: Colors.black54, blurRadius: 10),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.soup_kitchen_rounded,
                            size: 60,
                            color: Colors.amber,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const Text(
            '📱 Telefonu sağa/sola eğerek tencereyi hizada tut',
            style: TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
