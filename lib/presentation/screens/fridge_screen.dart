import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../logic/game_controller.dart';
import '../widgets/timer_bar.dart';

class FridgeScreen extends ConsumerWidget {
  const FridgeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFE0F7FA), // Cool fridge interior tone
      appBar: AppBar(
        title: const Text(
          'Buzdolabı',
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF006064)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF006064)),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: TimerBar(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(12.0),
              child: Text(
                'Malzemelere dokunarak sepetine ekle:',
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: ListView(
                  children: [
                    // Top Shelf
                    _buildShelf(
                      shelfTitle: 'Üst Raf (Sebzeler)',
                      items: [
                        _buildIngredientItem(
                          context: context,
                          ref: ref,
                          id: 'zucchini',
                          name: 'Kabak',
                          icon: Icons.eco,
                          isCollected: state.inventory.contains('zucchini'),
                        ),
                        _buildIngredientItem(
                          context: context,
                          ref: ref,
                          id: 'eggplant',
                          name: 'Patlıcan',
                          icon: Icons.circle,
                          isCollected: state.inventory.contains('eggplant'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Bottom Shelf / Meat Drawer
                    _buildShelf(
                      shelfTitle: 'Alt Bölme (Et & Şarküteri)',
                      items: [
                        _buildIngredientItem(
                          context: context,
                          ref: ref,
                          id: 'minced_meat',
                          name: 'Kıyma',
                          icon: Icons.restaurant,
                          isCollected: state.inventory.contains('minced_meat'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShelf({required String shelfTitle, required List<Widget> items}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFB2EBF2), width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            shelfTitle,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00838F),
            ),
          ),
          const Divider(thickness: 1, color: Color(0xFFE0F7FA)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items,
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientItem({
    required BuildContext context,
    required WidgetRef ref,
    required String id,
    required String name,
    required IconData icon,
    required bool isCollected,
  }) {
    return GestureDetector(
      onTap: isCollected
          ? null
          : () {
              HapticFeedback.lightImpact();
              ref.read(gameProvider.notifier).addIngredient(id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$name sepete eklendi!'),
                  duration: const Duration(milliseconds: 900),
                ),
              );
            },
      child: Opacity(
        opacity: isCollected ? 0.35 : 1.0,
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: isCollected ? Colors.grey.shade200 : const Color(0xFFE0F2F1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCollected ? Colors.grey : const Color(0xFF26A69A),
                  width: 2,
                ),
              ),
              child: Icon(
                icon,
                size: 40,
                color: isCollected ? Colors.grey : const Color(0xFF00796B),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isCollected ? '$name (Alındı)' : name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: isCollected ? Colors.grey : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}