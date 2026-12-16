import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logic/game_controller.dart';
import 'kitchen_screen.dart';

class IntroScreen extends ConsumerWidget {
  const IntroScreen({super.key});

  void _startGame(BuildContext context, WidgetRef ref) {
    ref.read(gameProvider.notifier).startGame();
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const KitchenScreen()));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor:
          Colors.black, // Dark letterbox border if aspect ratio varies
      body: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: 1080,
                height: 1920,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/images/living_room_bg1.png',
                      fit: BoxFit.fill,
                    ),
                    Container(color: Colors.black.withValues(alpha: 0.25)),
                    Positioned(
                      top: 850,
                      left: 220,
                      right: 180,
                      height: 950,
                      child: GestureDetector(
                        key: const ValueKey('intro-character-hotspot'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _startGame(context, ref),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
