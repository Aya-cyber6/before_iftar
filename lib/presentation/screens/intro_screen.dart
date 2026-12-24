import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../audio/audio_manifest.dart';
import '../../audio/audio_service.dart';
import '../../logic/game_controller.dart';
import 'kitchen_screen.dart';

class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(ref.read(audioServiceProvider.notifier).playBgm(AudioBgm.menu));
  }

  void _startGame(BuildContext context, WidgetRef ref) {
    final audio = ref.read(audioServiceProvider.notifier);
    unawaited(audio.playSfx(AudioSfx.uiClick));
    ref.read(gameProvider.notifier).startGame();
    unawaited(audio.playBgm(AudioBgm.kitchenRound));
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const KitchenScreen()));
  }

  @override
  Widget build(BuildContext context) {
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
