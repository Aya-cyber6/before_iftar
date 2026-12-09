import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logic/game_controller.dart';
import '../widgets/timer_bar.dart';
import '../widgets/leaderboard_dialog.dart';
import 'cookbook_screen.dart';
import 'prep_screen.dart';
import 'stove_screen.dart';
import 'fridge_screen.dart';
import 'pantry_screen.dart';
import 'intro_screen.dart';

class KitchenScreen extends ConsumerStatefulWidget {
  const KitchenScreen({super.key});

  @override
  ConsumerState<KitchenScreen> createState() => _KitchenScreenState();
}

class _KitchenScreenState extends ConsumerState<KitchenScreen> {
  // SET TO true TO SEE THE CLICKABLE BOXES HIGHLIGHTED OVER YOUR ARTWORK
  final bool _showDebugHitboxes = false;

  void _showMustPickRecipeWarning() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          '⚠️ Önce tezgâhtaki Yemek Kitabı\'ndan bir tarif seçmelisin!',
        ),
        backgroundColor: Color.fromARGB(255, 153, 109, 95),
        duration: Duration(milliseconds: 1500),
      ),
    );
  }

  void _openCookbook() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const CookbookScreen()));
  }

  void _openFridge() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const FridgeScreen()));
  }

  void _openPantry() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const PantryScreen()));
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: const Color(0xFF2C2C34),
          title: Row(
            children: const [
              Icon(Icons.timer_off_rounded, color: Colors.redAccent, size: 32),
              SizedBox(width: 10),
              Text(
                'EZAN OKUNDU!',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Vakit doldu! Sofrada sadece boş tabaklar var...',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              SizedBox(height: 8),
              Text(
                'İftara yemek yetiştiremedin. Misafirler aç kaldı!',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                showDialog(
                  context: context,
                  builder: (_) => const LeaderboardDialog(),
                );
              },
              child: const Text(
                'SKORLARI GÖR',
                style: TextStyle(color: Colors.amber),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                ref.read(gameProvider.notifier).resetGame();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const IntroScreen()),
                  (route) => false,
                );
              },
              child: const Text('YENİDEN DENE'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    final hasRecipe = state.hasSelectedRecipe;

    // Listen for Game Over
    ref.listen<GameState>(gameProvider, (previous, next) {
      if (next.status == GameStatus.gameOver &&
          previous?.status != GameStatus.gameOver) {
        _showGameOverDialog();
      }
    });

    return Scaffold(
      backgroundColor: Colors.black,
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
                      'assets/images/kitchen_bg.png',
                      fit: BoxFit.fill,
                    ),

                    // 1. REFRIGERATOR (Opens dedicated FridgeScreen)
                    _buildHotspot(
                      left: 756,
                      top: 480,
                      width: 324,
                      height: 864,
                      label: 'Buzdolabı',
                      icon: Icons.kitchen_rounded,
                      isLocked: !hasRecipe,
                      onTap: hasRecipe
                          ? _openFridge
                          : _showMustPickRecipeWarning,
                    ),

                    // 2. CUPBOARDS / PANTRY (Opens dedicated PantryScreen)
                    _buildHotspot(
                      left: 16,
                      top: 77,
                      width: 470,
                      height: 422,
                      label: 'Dolap & Kiler',
                      icon: Icons.inventory_2_rounded,
                      isLocked: !hasRecipe,
                      onTap: hasRecipe
                          ? _openPantry
                          : _showMustPickRecipeWarning,
                    ),

                    // 3. PREPARATION COUNTER
                    _buildHotspot(
                      left: 486,
                      top: 634,
                      width: 238,
                      height: 307,
                      label: 'Hazırlık Tezgahı',
                      icon: Icons.countertops_rounded,
                      isLocked: !hasRecipe,
                      onTap: hasRecipe
                          ? () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PrepScreen(),
                              ),
                            )
                          : _showMustPickRecipeWarning,
                    ),

                    // 4. COOKBOOK ON THE COUNTER
                    _buildHotspot(
                      left: 22,
                      top: 1210,
                      width: 378,
                      height: 710,
                      label: 'Tarif Kitabı',
                      icon: Icons.menu_book_rounded,
                      isLocked: false,
                      isImportant:
                          !hasRecipe, // Pulsing/Glow cue to click first
                      onTap: _openCookbook,
                    ),

                    // 5. STOVE / OCAK
                    _buildHotspot(
                      left: 27,
                      top: 595,
                      width: 324,
                      height: 576,
                      label: 'Ocak',
                      icon: Icons.local_fire_department_rounded,
                      isLocked: !hasRecipe,
                      onTap: hasRecipe
                          ? () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const StoveScreen(),
                              ),
                            )
                          : _showMustPickRecipeWarning,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ==========================================
          // LAYER 3: HUD (Timer, Score, Ingredients)
          // ==========================================
          SafeArea(
            child: Column(
              children: [
                // Top Header Row
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 8.0,
                  ),
                  child: Row(
                    children: [
                      const TimerBar(),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Skor Tablosu',
                        icon: const Icon(
                          Icons.emoji_events_rounded,
                          color: Colors.amber,
                          size: 28,
                        ),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => const LeaderboardDialog(),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: InkWell(
                          onTap: _openCookbook,
                          borderRadius: BorderRadius.circular(20),
                          child: Chip(
                            backgroundColor: hasRecipe
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                            avatar: Icon(
                              Icons.menu_book,
                              size: 18,
                              color: hasRecipe
                                  ? Colors.green.shade800
                                  : Colors.red.shade800,
                            ),
                            label: Text(
                              hasRecipe
                                  ? 'Tarif: ${state.selectedRecipeId!.toUpperCase()}'
                                  : '📖 KİTAPTAN SEÇ!',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: hasRecipe
                                    ? Colors.green.shade900
                                    : Colors.red.shade900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                if (!hasRecipe)
                  Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade100.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.amber.shade800,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.touch_app_rounded,
                          color: Colors.brown,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Tezgâhtaki Yemek Kitabı\'na dokunarak tarif seç!',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.brown,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                const Spacer(),

                // Bottom Floating Inventory Tray
                Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E1C14).withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.amber.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Text(
                        'Sepet: ',
                        style: TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Expanded(
                        child: state.inventory.isEmpty
                            ? const Text(
                                'Henüz malzeme yok',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 12,
                                ),
                              )
                            : SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: state.inventory
                                      .map(
                                        (item) => Padding(
                                          padding: const EdgeInsets.only(
                                            right: 6.0,
                                          ),
                                          child: Chip(
                                            visualDensity:
                                                VisualDensity.compact,
                                            backgroundColor: Colors.white,
                                            label: Text(
                                              item.toUpperCase(),
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Hotspot Helper Widget
  Widget _buildHotspot({
    required double left,
    required double top,
    required double width,
    required double height,
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    bool isLocked = false,
    bool isImportant = false,
  }) {
    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: _showDebugHitboxes
                ? (isLocked
                      ? Colors.red.withValues(alpha: 0.35)
                      : Colors.green.withValues(alpha: 0.35))
                : Colors.transparent,
            border: _showDebugHitboxes
                ? Border.all(
                    color: isLocked ? Colors.red : Colors.greenAccent,
                    width: 2,
                  )
                : null,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isImportant
                  ? Colors.deepOrange.withValues(alpha: 0.9)
                  : Colors.black.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isImportant ? Colors.amberAccent : Colors.white24,
                width: isImportant ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isLocked ? Icons.lock : icon,
                  size: 14,
                  color: isLocked
                      ? Colors.white70
                      : (isImportant ? Colors.amberAccent : Colors.white),
                ),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isLocked ? Colors.white70 : Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
