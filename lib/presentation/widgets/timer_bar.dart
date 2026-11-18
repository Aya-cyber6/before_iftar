import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../logic/game_controller.dart';

class TimerBar extends ConsumerWidget {// A widget that displays a countdown timer for the game. It shows the remaining time in minutes and seconds, and changes color to indicate urgency as the timer approaches zero.
  const TimerBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);
    final minutes = (gameState.secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (gameState.secondsRemaining % 60).toString().padLeft(2, '0');
    final isCritical = gameState.secondsRemaining <= 30;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isCritical ? Colors.red.shade900 : Colors.black87,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.timer_outlined,
            color: isCritical ? Colors.yellowAccent : Colors.white,
            size: 26,
          ),
          const SizedBox(width: 8),
          Text(
            'İFTARA: $minutes:$seconds',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
              color: isCritical ? Colors.yellowAccent : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}