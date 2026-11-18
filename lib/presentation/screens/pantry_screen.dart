import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../logic/game_controller.dart';
import '../widgets/timer_bar.dart';

class PantryScreen extends ConsumerWidget {
  const PantryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFEFEBE9), // Warm pantry wood tone
      appBar: AppBar(
        title: const Text(
          'Kiler & Çekmece',
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4E342E)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4E342E)),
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
                'Kuru bakliyat ve baharatları seç:',
                style: TextStyle(fontSize: 14, color: Colors.brown),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: ListView(
                  children: [
                    _buildCabinet(
                      title: 'Bakliyat Kavanozları',
                      items: [
                        _buildPantryItem(
                          context: context,
                          ref: ref,
                          id: 'rice',
                          name: 'Pirinç',
                          icon: Icons.grain,
                          isCollected: state.inventory.contains('rice'),
                        ),
                        _buildPantryItem(
                          context: context,
                          ref: ref,
                          id: 'tomato_paste',
                          name: 'Salça',
                          icon: Icons.soup_kitchen,
                          isCollected: state.inventory.contains('tomato_paste'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildCabinet(
                      title: 'Baharatlık',
                      items: [
                        _buildPantryItem(
                          context: context,
                          ref: ref,
                          id: 'spices',
                          name: 'Nane & Baharat',
                          icon: Icons.grass,
                          isCollected: state.inventory.contains('spices'),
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

  Widget _buildCabinet({required String title, required List<Widget> items}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFD7CCC8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF8D6E63), width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3E2723),
            ),
          ),
          const Divider(thickness: 1, color: Color(0xFFA1887F)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items,
          ),
        ],
      ),
    );
  }

  Widget _buildPantryItem({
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
                color: isCollected ? Colors.grey.shade300 : const Color(0xFFFFF8E1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCollected ? Colors.grey : const Color(0xFFFFA000),
                  width: 2,
                ),
              ),
              child: Icon(
                icon,
                size: 40,
                color: isCollected ? Colors.grey : const Color(0xFFE65100),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isCollected ? '$name (Alındı)' : name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: isCollected ? Colors.grey : const Color(0xFF3E2723),
              ),
            ),
          ],
        ),
      ),
    );
  }
}