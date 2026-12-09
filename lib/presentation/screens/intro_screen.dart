import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logic/game_controller.dart';
import 'kitchen_screen.dart';

//ConsumerWidget (from riverpod), Riverpod overrides the standard build signature and automatically passes a second parameter: WidgetRef ref.
class IntroScreen extends ConsumerWidget {
  // ConsumerWidget is a Riverpod widget that allows you to read providers and rebuild when their state changes.
  const IntroScreen({super.key});

  void _triggerAlarm(BuildContext context, WidgetRef ref) {
    //WidgetRef is the bridge between your UI and your Riverpod state.
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.amber.shade50,
          title: Row(
            children: const [
              Icon(
                Icons.warning_amber_rounded,
                color: Colors.deepOrange,
                size: 36,
              ),
              SizedBox(width: 8),
              Text(
                'ACİL DURUM!',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: Colors.deepOrange,
                ),
              ),
            ],
          ),
          content: const Text(
            'İftara sadece 3 dakika kaldı ve sofra henüz hazır değil😱\n\n Mutfağa koş ve hazırlıklara başla!',
            style: TextStyle(fontSize: 16, height: 1.4),
          ),
          actions: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.of(dialogCtx).pop(); // Close dialog
                ref.read(gameProvider.notifier).startGame(); // Start the game by calling the startGame() method on the gameProvider's notifier. This initializes the game state and starts the countdown timer.
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const KitchenScreen()),
                );
              },
              icon: const Icon(Icons.run_circle_outlined),
              label: const Text(
                'MUTFAĞA KOŞ!',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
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
                      'assets/images/living_room_bg.png',
                      fit: BoxFit.fill,
                    ),
                    Container(color: Colors.black.withValues(alpha: 0.25)),
                    Positioned(
                      bottom: 422,
                      left: 162,
                      right: 162,
                      height: 200,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _triggerAlarm(context, ref),
                        child: Container(
                          color: Colors.transparent,
                          alignment: Alignment.topCenter,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.amberAccent,
                                width: 1.2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(
                                  Icons.touch_app_rounded,
                                  color: Colors.amberAccent,
                                  size: 16,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Zzzz... (Karaktere Dokun)',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ==========================================
          // LAYER 3: Story HUD & Explicit Action Button
          // ==========================================
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16.0,
              ),
              child: Column(
                children: [
                  // Top Story Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF9E6).withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black38,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                      border: Border.all(
                        color: const Color(0xFF8D6E63),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: const [
                        Text(
                          'KOLTUKTA İFTARI BEKLERKEN...',
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF4E342E),
                            letterSpacing: 1.1,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Saat 19:27 • Ezan 19:30\'da okunacak!',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.brown,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
