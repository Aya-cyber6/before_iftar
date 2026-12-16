import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'package:before_iftar/logic/game_controller.dart';
import 'package:before_iftar/main.dart';
import 'package:before_iftar/presentation/screens/fridge_screen.dart';
import 'package:before_iftar/presentation/screens/kitchen_screen.dart';
import 'package:before_iftar/presentation/screens/pantry_screen.dart';
import 'package:before_iftar/presentation/widgets/basket_display.dart';
import 'package:before_iftar/presentation/widgets/timer_bar.dart';

void main() {
  test('removing a collected ingredient restores the inventory state', () {
    final notifier = GameNotifier();
    notifier.addIngredient('eggplant');

    notifier.removeIngredient('eggplant');

    expect(notifier.state.inventory, isEmpty);
    notifier.dispose();
  });

  testWidgets('tapping a basket item removes it from inventory', (
    WidgetTester tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(gameProvider.notifier).addIngredient('eggplant');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(
            body: Center(child: BasketDisplay(width: 250, height: 125)),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('basket-item-eggplant')));
    await tester.pump();

    expect(container.read(gameProvider).inventory, isEmpty);
  });

  testWidgets('pantry targets display their ingredient sprites', (
    WidgetTester tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    tester.view.physicalSize = const Size(672, 1496);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: PantryScreen()),
      ),
    );

    expect(find.text('Kuru bakliyat ve baharatları seç:'), findsNothing);
    expect(find.byType(TimerBar), findsNothing);

    for (final asset in [
      'rice.png',
      'tomatoJar.png',
      'upper_shelf_right.png',
      'second_shelf_left.png',
      'second_shelf_right.png',
      'sugar.png',
      'third_shelf_right.png',
      'bottom_shelf_left.png',
      'bottom_shelf_right.png',
    ]) {
      expect(find.image(AssetImage('assets/images/$asset')), findsOneWidget);
    }

    await tester.tap(find.byKey(const ValueKey('pantry-item-sugar')));
    await tester.pump();

    expect(container.read(gameProvider).inventory, contains('sugar'));
    expect(find.byKey(const ValueKey('basket-item-sugar')), findsOneWidget);
  });

  testWidgets('fridge hides the instruction banner and game timer', (
    WidgetTester tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: FridgeScreen()),
      ),
    );

    expect(find.text('Malzemelere dokunarak sepetine ekle:'), findsNothing);
    expect(find.byType(TimerBar), findsNothing);
  });

  testWidgets('counter items use four separate side slots', (
    WidgetTester tester,
  ) async {
    final previousSensorsPlatform = SensorsPlatform.instance;
    final accelerometerEvents =
        StreamController<AccelerometerEvent>.broadcast();
    SensorsPlatform.instance = _FakeSensorsPlatform(accelerometerEvents.stream);
    addTearDown(() async {
      SensorsPlatform.instance = previousSensorsPlatform;
      await accelerometerEvents.close();
    });

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(gameProvider.notifier).addIngredient('eggplant');
    container.read(gameProvider.notifier).addIngredient('rice');
    container.read(gameProvider.notifier).addIngredient('minced_meat');
    container.read(gameProvider.notifier).addIngredient('pepper');
    container.read(gameProvider.notifier).addIngredient('cheese');
    container.read(gameProvider.notifier).addIngredient('tomato_paste');
    tester.view.physicalSize = const Size(672, 1496);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: KitchenScreen()),
      ),
    );
    await tester.pump();
    expect(container.read(gameProvider).selectedRecipeId, isNull);
    expect(find.byIcon(Icons.menu_book), findsNothing);
    expect(find.text('KİTAPTAN SEÇ!'), findsNothing);
    expect(find.text('Buzdolabı'), findsNothing);
    expect(find.text('Dolap & Kiler'), findsNothing);
    expect(find.text('Hazırlık Tezgahı'), findsNothing);
    expect(find.text('Tarif Kitabı'), findsNothing);
    expect(find.byKey(const ValueKey('kitchen-hotspot-stove')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('kitchen-hotspot-prep')));
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(393, 852);
    await tester.pumpAndSettle();

    expect(find.byType(AppBar), findsNothing);
    expect(find.text('1. Oyma'), findsNothing);
    expect(find.text('MUTFAK TEZGAHINA DÖN'), findsNothing);
    expect(find.byKey(const ValueKey('basket-item-eggplant')), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/images/wooden_spoon.png')),
      findsOneWidget,
    );
    expect(
      find.image(const AssetImage('assets/images/metal_spoon.png')),
      findsOneWidget,
    );

    final dropArea = tester.getRect(
      find.byKey(const ValueKey('counter-drop-area')),
    );
    final basketEggplantStart = tester.getCenter(
      find.byKey(const ValueKey('basket-item-eggplant')),
    );
    final bowlDrop = Offset(
      dropArea.left + dropArea.width * 0.12,
      dropArea.top + dropArea.height * 0.6,
    );
    await tester.dragFrom(basketEggplantStart, bowlDrop - basketEggplantStart);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('basket-item-eggplant')), findsNothing);
    expect(
      find.image(const AssetImage('assets/images/eggplant.png')),
      findsOneWidget,
    );

    final boardDrop = Offset(
      dropArea.left + dropArea.width * 0.35,
      dropArea.top + dropArea.height * 0.65,
    );
    expect(find.byKey(const ValueKey('prep-knife')), findsNothing);
    expect(container.read(gameProvider).inventory, contains('eggplant'));

    final riceStart = tester.getCenter(
      find.byKey(const ValueKey('basket-item-rice')),
    );
    final counterDrop = Offset(
      dropArea.left + dropArea.width * 0.1,
      dropArea.top + dropArea.height * 0.65,
    );
    await tester.dragFrom(riceStart, counterDrop - riceStart);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('counter-placed-rice')), findsOneWidget);
    expect(find.byKey(const ValueKey('basket-item-rice')), findsNothing);

    for (final item in ['minced_meat', 'tomato_paste']) {
      final itemStart = tester.getCenter(
        find.byKey(ValueKey('basket-item-$item')),
      );
      final itemDrop = Offset(
        dropArea.left + dropArea.width * 0.9,
        dropArea.top + dropArea.height * 0.65,
      );
      await tester.dragFrom(itemStart, itemDrop - itemStart);
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey('counter-placed-$item')), findsOneWidget);
      expect(find.byKey(ValueKey('basket-item-$item')), findsNothing);
    }

    final rects = ['eggplant-bowl', 'rice', 'minced_meat', 'tomato_paste']
        .map(
          (item) => tester.getRect(
            item == 'eggplant-bowl'
                ? find.byKey(const ValueKey('eggplant-bowl'))
                : find.byKey(ValueKey('counter-placed-$item')),
          ),
        )
        .toList();
    for (var first = 0; first < rects.length; first++) {
      for (var second = first + 1; second < rects.length; second++) {
        expect(rects[first].overlaps(rects[second]), isFalse);
      }
    }
    expect(
      rects.where((rect) => rect.center.dx < dropArea.center.dx).length,
      2,
    );
    expect(
      rects.where((rect) => rect.center.dx > dropArea.center.dx).length,
      2,
    );

    for (final item in ['rice', 'minced_meat']) {
      await tester.tap(find.byKey(ValueKey('counter-placed-$item')));
      await tester.pump(const Duration(milliseconds: 100));
      final bowlScale = tester.widget<AnimatedScale>(
        find.byKey(const ValueKey('shelf-bowl-pulse')),
      );
      expect(bowlScale.scale, greaterThan(1));
    }

    final shelfBowlStart = tester.getCenter(
      find.byKey(const ValueKey('shelf-bowl-overlay')),
    );
    await tester.dragFrom(shelfBowlStart, boardDrop - shelfBowlStart);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('shelf-bowl-overlay')), findsNothing);
    expect(find.byKey(const ValueKey('board-bowl')), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/images/bowl.png')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Transform>(find.byKey(const ValueKey('board-bowl-art')))
          .transform
          .storage[0],
      1,
    );

    final meatCounterDrop = tester.getCenter(
      find.byKey(const ValueKey('counter-placed-minced_meat')),
    );
    final boardBowlCenter = tester.getCenter(
      find.byKey(const ValueKey('board-bowl')),
    );
    await tester.dragFrom(meatCounterDrop, boardBowlCenter - meatCounterDrop);
    await tester.pumpAndSettle();
    expect(
      find.image(const AssetImage('assets/images/fullBowlOfMeat.png')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Transform>(find.byKey(const ValueKey('board-bowl-art')))
          .transform
          .storage[0],
      1.4,
    );
    expect(
      find.byKey(const ValueKey('counter-placed-minced_meat')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('meat-counter-drop-hint')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('board-full-meat-bowl')), findsOneWidget);
    expect(
      tester
          .widget<Draggable<String>>(
            find.byKey(const ValueKey('board-full-meat-bowl')),
          )
          .dragAnchorStrategy,
      pointerDragAnchorStrategy,
    );

    final cheeseStart = tester.getCenter(
      find.byKey(const ValueKey('basket-item-cheese')),
    );
    await tester.dragFrom(cheeseStart, boardDrop - cheeseStart);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('counter-placed-cheese')), findsNothing);
    expect(find.byKey(const ValueKey('basket-item-cheese')), findsOneWidget);

    final fullMeatBowlCenter = tester.getCenter(
      find.byKey(const ValueKey('board-full-meat-bowl')),
    );
    await tester.dragFrom(
      fullMeatBowlCenter,
      meatCounterDrop - fullMeatBowlCenter,
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.byKey(const ValueKey('counter-placed-full-meat-bowl')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('board-bowl')), findsNothing);
    expect(find.byKey(const ValueKey('meat-counter-drop-hint')), findsNothing);
    expect(find.byKey(const ValueKey('eggplant-bowl-twitch')), findsOneWidget);
    expect(find.byKey(const ValueKey('oven-tray')), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/images/tray0.png')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('basket-item-cheese')), findsNothing);
    await tester.pumpAndSettle();

    for (var trayCount = 1; trayCount <= 2; trayCount++) {
      var bowlCenter = tester.getCenter(
        find.byKey(const ValueKey('eggplant-bowl')),
      );
      await tester.dragFrom(bowlCenter, boardDrop - bowlCenter);
      await tester.pumpAndSettle();
      expect(
        find.image(const AssetImage('assets/images/singleEggplant.png')),
        findsNothing,
      );
      expect(
        find.image(
          AssetImage(
            trayCount == 1
                ? 'assets/images/2_eggplantBowl.png'
                : 'assets/images/1_eggplantBowl.png',
          ),
        ),
        findsOneWidget,
      );

      final knifeStart = tester.getCenter(
        find.byKey(const ValueKey('prep-knife')),
      );
      await tester.dragFrom(knifeStart, boardDrop - knifeStart);
      await tester.pumpAndSettle();
      expect(
        find.image(const AssetImage('assets/images/halfed_eggplant.png.png')),
        findsOneWidget,
      );

      final cutEggplantCenter = tester.getCenter(
        find.byKey(const ValueKey('board-eggplant')),
      );
      final eggplantBowlCenter = tester.getCenter(
        find.byKey(const ValueKey('eggplant-bowl')),
      );
      await tester.dragFrom(
        cutEggplantCenter,
        eggplantBowlCenter - cutEggplantCenter,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('board-eggplant')), findsNothing);
      expect(
        find.image(const AssetImage('assets/images/cuttedEggplantBowl.png')),
        findsOneWidget,
      );

      bowlCenter = tester.getCenter(
        find.byKey(const ValueKey('eggplant-bowl')),
      );
      await tester.dragFrom(bowlCenter, boardDrop - bowlCenter);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('board-eggplant')), findsOneWidget);
      expect(
        find.image(const AssetImage('assets/images/singleEggplant.png')),
        findsOneWidget,
      );
      expect(
        find.image(
          AssetImage(
            trayCount == 1
                ? 'assets/images/2_eggplantBowl.png'
                : 'assets/images/1_eggplantBowl.png',
          ),
        ),
        findsOneWidget,
      );

      if (trayCount == 1) {
        final metalSpoonStart = tester.getCenter(
          find.byKey(const ValueKey('prep-metal-spoon')),
        );
        await tester.dragFrom(
          metalSpoonStart,
          meatCounterDrop - metalSpoonStart,
        );
        await tester.pumpAndSettle();
        expect(
          find.image(const AssetImage('assets/images/spoon_in_fullBowl.png')),
          findsOneWidget,
        );
      } else {
        expect(find.byKey(const ValueKey('prep-metal-spoon')), findsNothing);
        expect(
          find.image(const AssetImage('assets/images/spoon_in_halfBowl.png')),
          findsOneWidget,
        );
      }

      final fullSpoonStart = tester.getCenter(
        find.byKey(const ValueKey('filled-meat-spoon')),
      );
      final boardEggplantCenter = tester.getCenter(
        find.byKey(const ValueKey('board-eggplant')),
      );
      await tester.dragFrom(
        fullSpoonStart,
        boardEggplantCenter - fullSpoonStart,
      );
      await tester.pumpAndSettle();
      expect(
        find.image(const AssetImage('assets/images/stuffedEggplant.png')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('prep-metal-spoon')), findsNothing);
      expect(
        find.image(const AssetImage('assets/images/spoon_in_halfBowl.png')),
        findsOneWidget,
      );

      final stuffedEggplantCenter = tester.getCenter(
        find.byKey(const ValueKey('board-eggplant')),
      );
      final ovenTrayCenter = tester.getCenter(
        find.byKey(const ValueKey('oven-tray')),
      );
      await tester.dragFrom(
        stuffedEggplantCenter,
        ovenTrayCenter - stuffedEggplantCenter,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('board-eggplant')), findsNothing);
      expect(
        find.image(AssetImage('assets/images/tray$trayCount.png')),
        findsOneWidget,
      );
    }
    expect(
      find.image(const AssetImage('assets/images/tray2.png')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('eggplant-bowl')),
        matching: find.byType(Draggable<String>),
      ),
      findsNothing,
    );

    expect(find.byKey(const ValueKey('tomato-jar-for-tray')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('counter-placed-tomato_paste')),
      findsOneWidget,
    );
    final tomatoJarTwitch = tester.widget<AnimatedBuilder>(
      find.descendant(
        of: find.byKey(const ValueKey('counter-placed-tomato_paste')),
        matching: find.byType(AnimatedBuilder),
      ),
    );
    expect(tomatoJarTwitch.animation, isA<AnimationController>());

    final tomatoJarStart = tester.getCenter(
      find.byKey(const ValueKey('tomato-jar-for-tray')),
    );
    final tomatoJarTrayTarget = tester.getCenter(
      find.byKey(const ValueKey('tomato-jar-tray-target')),
    );
    await tester.dragFrom(tomatoJarStart, tomatoJarTrayTarget - tomatoJarStart);
    await tester.pumpAndSettle();
    expect(
      find.image(const AssetImage('assets/images/tray2.png')),
      findsOneWidget,
    );
    expect(
      find.image(const AssetImage('assets/images/seperate_tomatoJar.png')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Transform>(
            find.byKey(const ValueKey('tomato-jar-double-size')),
          )
          .transform
          .storage[0],
      2,
    );
    expect(find.text('Telefonu eğerek sosu dök'), findsOneWidget);

    accelerometerEvents.add(AccelerometerEvent(0, 0, 9.8));
    await tester.pump();
    accelerometerEvents.add(AccelerometerEvent(0, 5.2, 8.3));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(
      find.image(const AssetImage('assets/images/tomatosauceAddedTray.png')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('tomato-jar-for-tray')), findsNothing);
    expect(
      find.byKey(const ValueKey('counter-placed-tomato_paste')),
      findsNothing,
    );

    tester.view.physicalSize = const Size(672, 1496);
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const ValueKey('kitchen-sauced-tray')), findsOneWidget);
    expect(find.byKey(const ValueKey('oven-attention')), findsNothing);
    expect(
      find.image(const AssetImage('assets/images/oven.png')),
      findsNothing,
    );

    final kitchenTrayDrag = tester.widget<Draggable<String>>(
      find.descendant(
        of: find.byKey(const ValueKey('kitchen-sauced-tray')),
        matching: find.byType(Draggable<String>),
      ),
    );
    final trayFeedbackTransform =
        (kitchenTrayDrag.feedback as Material).child as Transform;
    final trayFeedbackSize = trayFeedbackTransform.child as SizedBox;
    expect(trayFeedbackSize.width, closeTo(590 * (672 / 1080), 0.01));

    await tester.tap(find.byKey(const ValueKey('kitchen-hotspot-stove')));
    await tester.pumpAndSettle();
    expect(
      find.image(const AssetImage('assets/images/openOvenKitchenScreen.jpeg')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('oven-drop-target')), findsOneWidget);

    final kitchenTrayStart = tester.getCenter(
      find.byKey(const ValueKey('kitchen-sauced-tray')),
    );
    final openOvenCenter = tester.getCenter(
      find.byKey(const ValueKey('oven-drop-target')),
    );
    await tester.dragFrom(kitchenTrayStart, openOvenCenter - kitchenTrayStart);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('kitchen-sauced-tray')), findsNothing);
    expect(
      find.image(const AssetImage('assets/images/trayInKitchenScreen.jpeg')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('kitchen-hotspot-stove')));
    await tester.pumpAndSettle();
    expect(
      find.image(const AssetImage('assets/images/kitchen_bg1.png')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('start-cooking-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('stop-cooking-button')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('start-cooking-button')),
        matching: find.byType(ClipOval),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('oven-cooking-timer')), findsNothing);
    expect(
      find.image(const AssetImage('assets/images/trayInKitchenScreen.jpeg')),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey('start-cooking-button')));
    await tester.pump();
    expect(
      find.image(const AssetImage('assets/images/ovenClosedKitchen.jpeg')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('oven-cooking-timer')), findsOneWidget);
    expect(find.byKey(const ValueKey('oven-cooking-spoon')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('oven-cooking-spoon'))),
      const Size(72, 120),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('oven-cooking-timer'))).width,
      closeTo(tester.view.physicalSize.width, 0.01),
    );

    await tester.pump(const Duration(seconds: 5));
    await tester.tap(find.byKey(const ValueKey('stop-cooking-button')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('cooking-success-dialog')),
      findsOneWidget,
    );
    expect(container.read(gameProvider).status, GameStatus.victory);
  });

  testWidgets('App launches to IntroScreen', (WidgetTester tester) async {
    // Wrap BeforeIftarApp in ProviderScope since IntroScreen uses Riverpod.
    await tester.pumpWidget(const ProviderScope(child: BeforeIftarApp()));

    expect(find.text('KOLTUKTA İFTARI BEKLERKEN...'), findsNothing);
    expect(find.text('Zzzz... (Karaktere Dokun)'), findsNothing);
    expect(
      find.byKey(const ValueKey('intro-character-hotspot')),
      findsOneWidget,
    );

    final livingRoomCanvas = tester.getRect(find.byType(FittedBox));
    await tester.tapAt(
      Offset(
        livingRoomCanvas.left + livingRoomCanvas.width * 0.52,
        livingRoomCanvas.top + livingRoomCanvas.height * 0.62,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(KitchenScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('kitchen-hotspot-prep')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('kitchen-hotspot-cookbook')),
      findsNothing,
    );
  });
}

class _FakeSensorsPlatform extends SensorsPlatform {
  _FakeSensorsPlatform(this.events);

  final Stream<AccelerometerEvent> events;

  @override
  Stream<AccelerometerEvent> accelerometerEventStream({
    Duration samplingPeriod = const Duration(milliseconds: 200),
  }) => events;
}
