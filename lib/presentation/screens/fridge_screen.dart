import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../audio/audio_manifest.dart';
import '../../audio/audio_service.dart';
import '../../logic/game_controller.dart';
import '../widgets/basket_display.dart';
import '../widgets/game_hint.dart';
import '../widgets/swipe_back_layer.dart';

class FridgeScreen extends ConsumerWidget {
  const FridgeScreen({super.key});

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

    return SwipeBackLayer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/fridge_bg.png', fit: BoxFit.cover),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: const Text(
                'Buzdolabı',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF006064),
                ),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: const IconThemeData(color: Color(0xFF006064)),
            ),
          ),
          Positioned.fill(
            child: FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: 672,
                height: 1495,
                child: Stack(
                  children: [
                    _buildIngredientTarget(
                      left: 34,
                      top: 965,
                      width: 375,
                      height: 285,
                      imageAsset: 'assets/images/eggplant.png',
                      name: 'Patlıcan',
                      id: 'eggplant',
                      isCollected: state.inventory.contains('eggplant'),
                      ref: ref,
                    ),
                    _buildIngredientTarget(
                      left: 300,
                      top: 760,
                      width: 372,
                      height: 190,
                      imageAsset: 'assets/images/meat.png',
                      name: 'Kıyma',
                      id: 'minced_meat',
                      isCollected: state.inventory.contains('minced_meat'),
                      ref: ref,
                    ),
                    _buildIngredientTarget(
                      left: 65,
                      top: 305,
                      width: 155,
                      height: 210,
                      imageAsset: 'assets/images/tomatoJar.png',
                      name: 'Salça',
                      id: 'tomato_paste',
                      isCollected: state.inventory.contains('tomato_paste'),
                      ref: ref,
                    ),
                    _buildIngredientTarget(
                      left: 210,
                      top: 388,
                      width: 175,
                      height: 120,
                      imageAsset: 'assets/images/tomato.png',
                      name: 'Domates',
                      id: 'tomato',
                      isCollected: state.inventory.contains('tomato'),
                      ref: ref,
                    ),
                    _buildIngredientTarget(
                      left: 390,
                      top: 255,
                      width: 125,
                      height: 280,
                      imageAsset: 'assets/images/juice.png',
                      name: 'Meyve Suyu',
                      id: 'juice',
                      isCollected: state.inventory.contains('juice'),
                      ref: ref,
                    ),
                    _buildIngredientTarget(
                      left: 475,
                      top: 343,
                      width: 165,
                      height: 165,
                      imageAsset: 'assets/images/pepper.png',
                      name: 'Biber',
                      id: 'pepper',
                      isCollected: state.inventory.contains('pepper'),
                      ref: ref,
                    ),
                    _buildIngredientTarget(
                      left: 10,
                      top: 755,
                      width: 315,
                      height: 190,
                      imageAsset: 'assets/images/cheese.png',
                      name: 'Peynir',
                      id: 'cheese',
                      isCollected: state.inventory.contains('cheese'),
                      ref: ref,
                    ),
                    _buildIngredientTarget(
                      left: 385,
                      top: 1040,
                      width: 230,
                      height: 290,
                      imageAsset: 'assets/images/eggs.png',
                      name: 'Yumurta',
                      id: 'eggs',
                      isCollected: state.inventory.contains('eggs'),
                      ref: ref,
                    ),
                    Positioned(
                      left: 0,
                      top: 1285,
                      width: 672,
                      height: 210,
                      child: DragTarget<String>(
                        key: const ValueKey('ingredient-basket-drop-target'),
                        onWillAcceptWithDetails: (details) =>
                            _fridgeIngredientIds.contains(details.data) &&
                            !ref
                                .read(gameProvider)
                                .inventory
                                .contains(details.data),
                        onAcceptWithDetails: (details) {
                          final id = details.data;
                          if (!_fridgeIngredientIds.contains(id) ||
                              ref.read(gameProvider).inventory.contains(id)) {
                            return;
                          }
                          HapticFeedback.lightImpact();
                          ref.read(gameProvider.notifier).addIngredient(id);
                          unawaited(
                            ref
                                .read(audioServiceProvider.notifier)
                                .playSfx(AudioSfx.basketAdd),
                          );
                        },
                        builder: (context, candidates, _) => Stack(
                          fit: StackFit.expand,
                          children: [
                            const BasketDisplay(
                              width: 672,
                              height: 210,
                              enableItemDragging: true,
                            ),
                            if (candidates.isNotEmpty)
                              ColoredBox(
                                color: Colors.amber.withValues(alpha: 0.2),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 76,
            left: 12,
            right: 12,
            child: const GameHint(
              message: 'Drag an ingredient into the basket. Drag it back to its spot to return it.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientTarget({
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
    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: DragTarget<String>(
        key: ValueKey('fridge-item-$id'),
        onWillAcceptWithDetails: (details) => isCollected && details.data == id,
        onAcceptWithDetails: (details) {
          if (!isCollected || details.data != id) return;
          HapticFeedback.lightImpact();
          ref.read(gameProvider.notifier).removeIngredient(id);
          unawaited(
            ref
                .read(audioServiceProvider.notifier)
                .playSfx(AudioSfx.basketReturn),
          );
        },
        builder: (context, _, _) => Semantics(
          button: !isCollected,
          enabled: !isCollected,
          label: isCollected ? '$name (Alındı)' : name,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (isCollected)
                ColorFiltered(
                  colorFilter: const ColorFilter.matrix(_grayscaleMatrix),
                  child: Image.asset(imageAsset, fit: BoxFit.cover),
                )
              else
                Draggable<String>(
                  data: id,
                  dragAnchorStrategy: pointerDragAnchorStrategy,
                  onDragStarted: SwipeBackLayer.dragStarted,
                  onDragEnd: (_) => SwipeBackLayer.dragEnded(),
                  feedback: Material(
                    color: Colors.transparent,
                    child: Transform.translate(
                      offset: Offset(-width / 2, -height / 2),
                      child: SizedBox(
                        width: width,
                        height: height,
                        child: Image.asset(imageAsset, fit: BoxFit.cover),
                      ),
                    ),
                  ),
                  childWhenDragging: Opacity(
                    opacity: 0.35,
                    child: Image.asset(imageAsset, fit: BoxFit.cover),
                  ),
                  child: Image.asset(imageAsset, fit: BoxFit.cover),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static const Set<String> _fridgeIngredientIds = {
    'eggplant',
    'minced_meat',
    'tomato_paste',
    'tomato',
    'juice',
    'pepper',
    'cheese',
    'eggs',
  };
}
