import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logic/game_controller.dart';

class BasketDisplay extends ConsumerWidget {
  const BasketDisplay({
    super.key,
    this.width = 250,
    this.height = 125,
    this.enableItemDragging = false,
    this.hiddenItems = const {},
  });

  final double width;
  final double height;
  final bool enableItemDragging;
  final Set<String> hiddenItems;

  static const Map<String, String> _itemAssets = {
    'eggplant': 'assets/images/seperate_eggplants.png',
    'minced_meat': 'assets/images/meat.png',
    'tomato_paste': 'assets/images/tomatoJar.png',
    'tomato': 'assets/images/tomato.png',
    'juice': 'assets/images/juice.png',
    'pepper': 'assets/images/pepper.png',
    'cheese': 'assets/images/seperate_cheese.png',
    'eggs': 'assets/images/seperate_eggs.png',
    'rice': 'assets/images/rice.png',
    'spices': 'assets/images/bottom_shelf_left.png',
    'upper_shelf_right': 'assets/images/upper_shelf_right.png',
    'second_shelf_left': 'assets/images/second_shelf_left.png',
    'second_shelf_right': 'assets/images/second_shelf_right.png',
    'sugar': 'assets/images/sugar.png',
    'third_shelf_right': 'assets/images/third_shelf_right.png',
    'bottom_shelf_right': 'assets/images/bottom_shelf_right.png',
  };

  static const Map<String, String> _itemLabels = {'zucchini': 'Kabak'};

  static const Set<String> _largerItems = {
    'eggs',
    'eggplant',
    'juice',
    'minced_meat',
  };

  static String? assetForItem(String item) => _itemAssets[item];
  static String? labelForItem(String item) => _itemLabels[item];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventory = ref
        .watch(gameProvider)
        .inventory
        .where((item) => !hiddenItems.contains(item))
        .toList();
    final itemSize = height * 0.95;

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/basket.png', fit: BoxFit.fill),
          Positioned(
            left: width * 0.05,
            right: width * 0.05,
            top: -height * 0.425,
            height: height * 1.425,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: inventory
                      .map(
                        (item) => Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: width * 0.005,
                          ),
                          child: GestureDetector(
                            key: ValueKey('basket-item-$item'),
                            behavior: HitTestBehavior.opaque,
                            onTap: () => ref
                                .read(gameProvider.notifier)
                                .removeIngredient(item),
                            child: _buildDraggableItem(
                              item,
                              itemSize *
                                  (_largerItems.contains(item) ? 1.5 : 1),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDraggableItem(String item, double size) {
    final child = _buildItem(item, size);
    if (!enableItemDragging) {
      return child;
    }

    return Draggable<String>(
      data: item,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Material(
        color: Colors.transparent,
        child: Transform.translate(
          offset: Offset(-size / 2, -size / 2),
          child: _buildItem(item, size),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.25, child: _buildItem(item, size)),
      child: child,
    );
  }

  Widget _buildItem(String item, double size) {
    final asset = _itemAssets[item];
    if (asset != null) {
      return Image.asset(asset, width: size, height: size, fit: BoxFit.contain);
    }

    final label = _itemLabels[item];
    if (label == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(size * 0.2),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: const Color(0xFF4E342E),
          fontSize: size * 0.2,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
