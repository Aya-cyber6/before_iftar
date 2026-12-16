import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logic/game_controller.dart';
import '../widgets/basket_display.dart';

class PantryScreen extends ConsumerWidget {
  const PantryScreen({super.key});

  static const List<double> _grayscaleMatrix = [
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/pantry_bg.png', fit: BoxFit.cover),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text(
              'Kiler & Çekmece',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF4E342E),
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Color(0xFF4E342E)),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: SizedBox(
              height: 125,
              width: double.infinity,
              child: LayoutBuilder(
                builder: (context, constraints) =>
                    BasketDisplay(width: constraints.maxWidth, height: 125),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: 672,
              height: 1496,
              child: Stack(
                children: [
                  _buildPantrySprite(
                    left: 312,
                    top: 112,
                    width: 225,
                    height: 225,
                    imageAsset: 'assets/images/upper_shelf_right.png',
                    name: 'Üst Raf Sağ',
                    id: 'upper_shelf_right',
                    isCollected: state.inventory.contains('upper_shelf_right'),
                    ref: ref,
                  ),
                  _buildPantrySprite(
                    left: 78,
                    top: 332,
                    width: 204,
                    height: 204,
                    imageAsset: 'assets/images/second_shelf_left.png',
                    name: 'İkinci Raf Sol',
                    id: 'second_shelf_left',
                    isCollected: state.inventory.contains('second_shelf_left'),
                    ref: ref,
                  ),
                  _buildPantrySprite(
                    left: 299,
                    top: 315,
                    width: 266,
                    height: 257,
                    imageAsset: 'assets/images/second_shelf_right.png',
                    name: 'İkinci Raf Sağ',
                    id: 'second_shelf_right',
                    isCollected: state.inventory.contains('second_shelf_right'),
                    ref: ref,
                  ),
                  _buildPantrySprite(
                    left: 145,
                    top: 566,
                    width: 217,
                    height: 210,
                    imageAsset: 'assets/images/sugar.png',
                    name: 'Şeker',
                    id: 'sugar',
                    isCollected: state.inventory.contains('sugar'),
                    ref: ref,
                  ),
                  _buildPantrySprite(
                    left: 423,
                    top: 588,
                    width: 153,
                    height: 155,
                    imageAsset: 'assets/images/third_shelf_right.png',
                    name: 'Üçüncü Raf Sağ',
                    id: 'third_shelf_right',
                    isCollected: state.inventory.contains('third_shelf_right'),
                    ref: ref,
                  ),
                  _buildPantrySprite(
                    left: 110,
                    top: 730,
                    width: 232,
                    height: 252,
                    imageAsset: 'assets/images/bottom_shelf_right.png',
                    name: 'Alt Raf Sol',
                    id: 'bottom_shelf_right',
                    isCollected: state.inventory.contains('bottom_shelf_right'),
                    ref: ref,
                  ),
                  _buildPantrySprite(
                    left: 323,
                    top: 192,
                    width: 115,
                    height: 152,
                    imageAsset: 'assets/images/tomatoJar.png',
                    name: 'Salça',
                    id: 'tomato_paste',
                    isCollected: state.inventory.contains('tomato_paste'),
                    ref: ref,
                  ),
                  _buildPantrySprite(
                    left: 312,
                    top: 776,
                    width: 260,
                    height: 154,
                    imageAsset: 'assets/images/bottom_shelf_left.png',
                    name: 'Nane & Baharat',
                    id: 'spices',
                    isCollected: state.inventory.contains('spices'),
                    ref: ref,
                  ),
                  _buildPantrySprite(
                    left: 61,
                    top: 77,
                    width: 290,
                    height: 290,
                    imageAsset: 'assets/images/rice.png',
                    name: 'Pirinç',
                    id: 'rice',
                    isCollected: state.inventory.contains('rice'),
                    ref: ref,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPantrySprite({
    required double left,
    required double top,
    required double width,
    required double height,
    required String imageAsset,
    required String name,
    required String id,
    required bool isCollected,
    required WidgetRef ref,
  }) {
    final image = Image.asset(imageAsset, fit: BoxFit.fill);

    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: Semantics(
        button: true,
        enabled: true,
        label: isCollected ? '$name (Alındı)' : name,
        child: GestureDetector(
          key: ValueKey('pantry-item-$id'),
          behavior: HitTestBehavior.opaque,
          onTap: () {
            HapticFeedback.lightImpact();
            if (isCollected) {
              ref.read(gameProvider.notifier).removeIngredient(id);
            } else {
              ref.read(gameProvider.notifier).addIngredient(id);
            }
          },
          child: isCollected
              ? ColorFiltered(
                  colorFilter: const ColorFilter.matrix(_grayscaleMatrix),
                  child: image,
                )
              : image,
        ),
      ),
    );
  }
}
