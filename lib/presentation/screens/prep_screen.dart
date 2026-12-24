import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../audio/audio_manifest.dart';
import '../../audio/audio_service.dart';
import '../../logic/game_controller.dart';
import '../widgets/basket_display.dart';
import '../widgets/game_hint.dart';
import '../widgets/swipe_back_layer.dart';

class PrepScreen extends ConsumerStatefulWidget {
  const PrepScreen({super.key});

  @override
  ConsumerState<PrepScreen> createState() => _PrepScreenState();
}

class _PrepScreenState extends ConsumerState<PrepScreen>
    with TickerProviderStateMixin {
  final GlobalKey _counterCanvasKey = GlobalKey();
  final Map<String, int> _placedItems = {};
  Timer? _shelfBowlResetTimer;
  Timer? _cutGateFeedbackTimer;
  bool _cutGateFeedbackVisible = false;
  late final AnimationController _meatBowlAttentionController;
  late final AnimationController _eggplantBowlTwitchController;
  late final AnimationController _metalSpoonTwitchController;
  late final AnimationController _tomatoJarTwitchController;
  late final AnimationController _tomatoJarPourController;
  StreamSubscription<AccelerometerEvent>? _sauceTiltSubscription;
  AccelerometerEvent? _sauceTiltBaseline;
  double _shelfBowlScale = 1;
  int _remainingEggplants = 0;
  int _preparedEggplantsRemaining = 0;
  int _stuffedEggplantsCount = 0;
  int _meatBowlScoopCount = 0;
  int _meatBowlSpoonStage = 0;
  int? _eggplantBowlSlot;
  int? _meatCounterSlot;
  bool _hasBoardEggplant = false;
  bool _isEggplantCut = false;
  bool _isPreparedEggplantOnBoard = false;
  bool _isEggplantStuffed = false;
  bool _shelfBowlOnBoard = false;
  bool _hasMeatInBowl = false;
  bool _meatBowlOnCounter = false;
  bool _hasPreparedEggplantBowl = false;
  bool _tomatoJarNearTray = false;
  bool _isPouringSauce = false;
  bool _hasSauceOnTray = false;

  static const Size _counterSceneSize = Size(756, 1344);
  static const Rect _counterSourceRect = Rect.fromLTRB(0, 630, 756, 1018);
  static const Rect _cuttingBoardSourceRect = Rect.fromLTRB(158, 713, 600, 970);
  static const Rect _shelfBowlSourceRect = Rect.fromLTRB(255, 195, 385, 290);
  static const Rect _knifeSourceRect = Rect.fromLTRB(200, 640, 550, 710);
  static const Rect _woodenSpoonSourceRect = Rect.fromLTRB(29, 310, 85, 475);
  static const Rect _metalSpoonSourceRect = Rect.fromLTRB(186, 308, 244, 520);
  static const int _counterSlotCount = 4;
  static const double _counterItemScale = 1.7;
  static const double _shelfBowlSizeScale = 1.4;
  static const double _eggplantBowlScale = 2;
  static const double _fullMeatBowlScale = 1.4;
  static const double _knifeScale = 6;
  static const int _initialEggplantCount = 3;
  static const int _eggplantsToStuff = 2;
  static const double _sauceTiltThreshold = 5;
  static const String _basketEggplant = 'eggplant';
  static const String _bowlEggplant = 'bowl_eggplant';
  static const String _shelfBowl = 'shelf_bowl';
  static const String _prepKnife = 'prep_knife';
  static const String _mincedMeat = 'minced_meat';
  static const String _cutEggplant = 'cut_eggplant';
  static const String _fullMeatBowl = 'full_meat_bowl';
  static const String _preparedEggplant = 'prepared_eggplant';
  static const String _metalSpoon = 'metal_spoon';
  static const String _filledMeatSpoon = 'filled_meat_spoon';
  static const String _stuffedEggplant = 'stuffed_eggplant';
  static const String _tomatoJarForTray = 'tomato_jar_for_tray';

  @override
  void initState() {
    super.initState();
    final progress = ref.read(gameProvider).prepProgress;
    _placedItems.addAll(progress.placedItems);
    _remainingEggplants = progress.remainingEggplants;
    _preparedEggplantsRemaining = progress.preparedEggplantsRemaining;
    _stuffedEggplantsCount = progress.stuffedEggplantsCount;
    _meatBowlScoopCount = progress.meatBowlScoopCount;
    _meatBowlSpoonStage = progress.meatBowlSpoonStage;
    _eggplantBowlSlot = progress.eggplantBowlSlot;
    _meatCounterSlot = progress.meatCounterSlot;
    _hasBoardEggplant = progress.hasBoardEggplant;
    _isEggplantCut = progress.isEggplantCut;
    _isPreparedEggplantOnBoard = progress.isPreparedEggplantOnBoard;
    _isEggplantStuffed = progress.isEggplantStuffed;
    _shelfBowlOnBoard = progress.shelfBowlOnBoard;
    _hasMeatInBowl = progress.hasMeatInBowl;
    _meatBowlOnCounter = progress.meatBowlOnCounter;
    _hasPreparedEggplantBowl = progress.hasPreparedEggplantBowl;
    _tomatoJarNearTray = progress.tomatoJarNearTray;
    _hasSauceOnTray = progress.hasSauceOnTray;

    _meatBowlAttentionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _eggplantBowlTwitchController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _metalSpoonTwitchController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _tomatoJarTwitchController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _tomatoJarPourController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    if (_tomatoJarNearTray && !_hasSauceOnTray) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _startSauceTiltListener();
      });
    }
  }

  void _savePrepProgress() {
    ref
        .read(gameProvider.notifier)
        .savePrepProgress(
          PrepProgress(
            placedItems: Map.unmodifiable(_placedItems),
            remainingEggplants: _remainingEggplants,
            preparedEggplantsRemaining: _preparedEggplantsRemaining,
            stuffedEggplantsCount: _stuffedEggplantsCount,
            meatBowlScoopCount: _meatBowlScoopCount,
            meatBowlSpoonStage: _meatBowlSpoonStage,
            eggplantBowlSlot: _eggplantBowlSlot,
            meatCounterSlot: _meatCounterSlot,
            hasBoardEggplant: _hasBoardEggplant,
            isEggplantCut: _isEggplantCut,
            isPreparedEggplantOnBoard: _isPreparedEggplantOnBoard,
            isEggplantStuffed: _isEggplantStuffed,
            shelfBowlOnBoard: _shelfBowlOnBoard,
            hasMeatInBowl: _hasMeatInBowl,
            meatBowlOnCounter: _meatBowlOnCounter,
            hasPreparedEggplantBowl: _hasPreparedEggplantBowl,
            tomatoJarNearTray: _tomatoJarNearTray,
            hasSauceOnTray: _hasSauceOnTray,
          ),
        );
  }

  @override
  void dispose() {
    _shelfBowlResetTimer?.cancel();
    _cutGateFeedbackTimer?.cancel();
    _sauceTiltSubscription?.cancel();
    _meatBowlAttentionController.dispose();
    _eggplantBowlTwitchController.dispose();
    _metalSpoonTwitchController.dispose();
    _tomatoJarTwitchController.dispose();
    _tomatoJarPourController.dispose();
    super.dispose();
  }

  void _startSauceTiltListener() {
    _sauceTiltBaseline = null;
    _sauceTiltSubscription?.cancel();
    _sauceTiltSubscription = accelerometerEventStream().listen((event) {
      if (!mounted || !_tomatoJarNearTray || _isPouringSauce) {
        return;
      }

      final baseline = _sauceTiltBaseline;
      if (baseline == null) {
        _sauceTiltBaseline = event;
        return;
      }

      final dx = event.x - baseline.x;
      final dy = event.y - baseline.y;
      final dz = event.z - baseline.z;
      final tiltChange = math.sqrt(dx * dx + dy * dy + dz * dz);
      if (tiltChange >= _sauceTiltThreshold) {
        _playSfx(AudioSfx.tiltWarning);
        _pourSauce();
      }
    });
  }

  void _pourSauce() {
    if (!_tomatoJarNearTray || _isPouringSauce || _hasSauceOnTray) {
      return;
    }

    _sauceTiltSubscription?.cancel();
    setState(() => _isPouringSauce = true);
    unawaited(
      _tomatoJarPourController.forward(from: 0).then((_) {
        if (!mounted) {
          return;
        }
        setState(() {
          _hasSauceOnTray = true;
          _tomatoJarNearTray = false;
          _isPouringSauce = false;
          _placedItems.remove('tomato_paste');
        });
        _playSfx(AudioSfx.oilSizzle);
      }),
    );
  }

  void _playSfx(AudioSfx sound) {
    unawaited(ref.read(audioServiceProvider.notifier).playSfx(sound));
  }

  void _animateShelfBowl() {
    if (_shelfBowlOnBoard) {
      return;
    }

    _shelfBowlResetTimer?.cancel();
    setState(() {
      _shelfBowlScale = _shelfBowlScale > 1 ? 1.3 : 1.24;
    });
    _shelfBowlResetTimer = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        setState(() => _shelfBowlScale = 1);
      }
    });
  }

  Widget _buildOvenTray() {
    final asset = _hasSauceOnTray
        ? 'assets/images/tomatosauceAddedTray.png'
        : 'assets/images/tray$_stuffedEggplantsCount.png';
    return LayoutBuilder(
      builder: (context, constraints) {
        final jarSize = math.min(constraints.maxHeight * 0.78, 100.0);
        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            DragTarget<String>(
              key: const ValueKey('oven-tray'),
              onWillAcceptWithDetails: (details) =>
                  details.data == _stuffedEggplant &&
                  _hasBoardEggplant &&
                  _isEggplantStuffed &&
                  _stuffedEggplantsCount < _eggplantsToStuff,
              onAcceptWithDetails: (details) {
                if (details.data != _stuffedEggplant ||
                    !_hasBoardEggplant ||
                    !_isEggplantStuffed ||
                    _stuffedEggplantsCount >= _eggplantsToStuff) {
                  return;
                }

                HapticFeedback.lightImpact();
                _playSfx(AudioSfx.ingredientPlace);
                setState(() {
                  _stuffedEggplantsCount++;
                  _hasBoardEggplant = false;
                  _isEggplantCut = false;
                  _isPreparedEggplantOnBoard = false;
                  _isEggplantStuffed = false;
                  _meatBowlSpoonStage = _meatBowlScoopCount > 0 ? 1 : 0;
                });
                if (_stuffedEggplantsCount == _eggplantsToStuff) {
                  _tomatoJarTwitchController.forward(from: 0);
                }
              },
              builder: (context, _, _) => AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Image.asset(
                  asset,
                  key: ValueKey(asset),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            if (_stuffedEggplantsCount == _eggplantsToStuff &&
                !_hasSauceOnTray &&
                !_tomatoJarNearTray)
              Positioned(
                right: 4,
                top: 4,
                bottom: 4,
                width: jarSize + 26,
                child: DragTarget<String>(
                  key: const ValueKey('tomato-jar-tray-target'),
                  onWillAcceptWithDetails: (details) =>
                      details.data == _tomatoJarForTray &&
                      !_hasSauceOnTray &&
                      !_tomatoJarNearTray &&
                      !_isPouringSauce &&
                      _placedItems.containsKey('tomato_paste'),
                  onAcceptWithDetails: (details) {
                    if (details.data != _tomatoJarForTray ||
                        _hasSauceOnTray ||
                        _tomatoJarNearTray ||
                        !_placedItems.containsKey('tomato_paste')) {
                      return;
                    }
                    HapticFeedback.lightImpact();
                    _playSfx(AudioSfx.ingredientPlace);
                    _tomatoJarTwitchController
                      ..stop()
                      ..value = 0;
                    setState(() {
                      _tomatoJarNearTray = true;
                      _placedItems.remove('tomato_paste');
                    });
                    _startSauceTiltListener();
                  },
                  builder: (context, candidates, _) => Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(
                        alpha: candidates.isNotEmpty ? 0.45 : 0.2,
                      ),
                      border: Border.all(
                        color: Colors.amber.shade900,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: candidates.isNotEmpty
                        ? const Icon(Icons.add, color: Colors.brown, size: 30)
                        : const Text(
                            'Sosu buraya bırak',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.brown,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                  ),
                ),
              ),
            if (_tomatoJarNearTray && !_hasSauceOnTray)
              Positioned(
                right: 8,
                top: 4,
                bottom: 4,
                width: jarSize + 18,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: AnimatedBuilder(
                        animation: _tomatoJarPourController,
                        builder: (context, child) => Transform.rotate(
                          angle: -_tomatoJarPourController.value * math.pi / 2,
                          child: Transform.scale(
                            key: const ValueKey('tomato-jar-double-size'),
                            scale: 2,
                            alignment: Alignment.bottomRight,
                            child: child,
                          ),
                        ),
                        child: Image.asset(
                          'assets/images/seperate_tomatoJar.png',
                          key: const ValueKey('tomato-jar-pouring'),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const Text(
                      'Telefonu eğerek sosu dök',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.brown,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cutCount = ref.watch(gameProvider).cutEggplantsCount;
    return SwipeBackLayer(
      child: PopScope<bool>(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            _savePrepProgress();
            Navigator.of(context).pop(_hasSauceOnTray);
          }
        },
        child: Scaffold(
          backgroundColor: const Color(0xFFF6F8F5),
          body: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(child: _buildCounterDropArea()),
                Positioned(
                  top: 8,
                  left: 12,
                  right: 12,
                  child: GameHint(message: _prepHint(cutCount)),
                ),
                if (_cutGateFeedbackVisible)
                  const Positioned(
                    top: 62,
                    left: 12,
                    right: 12,
                    child: IgnorePointer(
                      child: Text(
                        'Cut all 3 eggplants before preparing the filling.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF4E342E),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: SizedBox(
              height: 125,
              width: double.infinity,
              child: _meatBowlOnCounter
                  ? _buildOvenTray()
                  : LayoutBuilder(
                      builder: (context, constraints) => BasketDisplay(
                        width: constraints.maxWidth,
                        height: 125,
                        enableItemDragging: true,
                        hiddenItems: {
                          ..._placedItems.keys,
                          if (_eggplantBowlSlot != null) _basketEggplant,
                        },
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  String _prepHint(int cutCount) {
    if (cutCount < 3) {
      return 'Cut all 3 eggplants first ($cutCount/3). Drag each cut one back to the bowl.';
    }
    if (!_shelfBowlOnBoard) {
      return 'Drag the wooden bowl onto the cutting board.';
    }
    if (!_hasMeatInBowl) {
      return 'Pick up the bowl to add the minced meat.';
    }
    if (!_meatBowlOnCounter) {
      return 'Move the filled bowl to the counter.';
    }
    if (_isEggplantStuffed) {
      return 'Drag the stuffed eggplant onto the tray.';
    }
    if (_isEggplantCut && !_isPreparedEggplantOnBoard) {
      return 'Return the cut eggplant to its bowl.';
    }
    if (_hasBoardEggplant && !_isEggplantStuffed) {
      return 'Grab the spoon and fill the eggplant.';
    }
    if (_preparedEggplantsRemaining > 0) {
      return 'Grab a prepared eggplant from its bowl.';
    }
    if (_stuffedEggplantsCount == _eggplantsToStuff) {
      return 'Drag the tomato jar beside the tray, then tilt your device.';
    }
    return 'Drag an eggplant from its bowl onto the board.';
  }

  void _showCutGateFeedback() {
    if (_cutGateFeedbackVisible) return;
    setState(() => _cutGateFeedbackVisible = true);
    _cutGateFeedbackTimer?.cancel();
    _cutGateFeedbackTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _cutGateFeedbackVisible = false);
    });
  }

  Widget _buildCounterDropArea() {
    return DragTarget<String>(
      key: const ValueKey('counter-drop-area'),
      onWillAcceptWithDetails: _canAcceptCounterDrop,
      onAcceptWithDetails: _onCounterItemDropped,
      builder: (context, _, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final canvasSize = Size(
              constraints.maxWidth,
              constraints.maxHeight,
            );
            final slots = _counterSlotRects(canvasSize);

            return Stack(
              key: _counterCanvasKey,
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/cuttingBoard_bg.jpeg',
                    fit: BoxFit.cover,
                  ),
                ),
                _buildSpoon(
                  'assets/images/wooden_spoon.png',
                  _woodenSpoonSourceRect,
                  canvasSize,
                  'prep-wooden-spoon',
                ),
                _buildSpoon(
                  'assets/images/metal_spoon.png',
                  _metalSpoonSourceRect,
                  canvasSize,
                  'prep-metal-spoon',
                ),
                if (!_shelfBowlOnBoard) _buildShelfBowlPulse(canvasSize),
                if (_shelfBowlOnBoard && !_meatBowlOnCounter)
                  _buildBoardBowl(
                    _sceneRectOnCanvas(_cuttingBoardSourceRect, canvasSize),
                  ),
                if (_hasMeatInBowl &&
                    !_meatBowlOnCounter &&
                    _meatCounterSlot != null &&
                    _meatCounterSlot! < slots.length)
                  _buildMeatCounterDropHint(slots[_meatCounterSlot!]),
                if (_meatBowlOnCounter &&
                    _meatCounterSlot != null &&
                    _meatCounterSlot! < slots.length)
                  _buildCounterFullMeatBowl(slots[_meatCounterSlot!]),
                if (_eggplantBowlSlot != null &&
                    _eggplantBowlSlot! < slots.length)
                  _buildEggplantBowl(slots[_eggplantBowlSlot!]),
                if (_hasBoardEggplant)
                  _buildBoardEggplant(
                    _sceneRectOnCanvas(_cuttingBoardSourceRect, canvasSize),
                  ),
                if (_hasBoardEggplant && !_isEggplantCut)
                  _buildDraggableKnife(
                    _sceneRectOnCanvas(_knifeSourceRect, canvasSize),
                  ),
                ..._placedItems.entries.map((entry) {
                  if (BasketDisplay.assetForItem(entry.key) == null &&
                      BasketDisplay.labelForItem(entry.key) == null) {
                    return const SizedBox.shrink();
                  }
                  if (entry.value >= slots.length) {
                    return const SizedBox.shrink();
                  }
                  final slotRect = slots[entry.value];

                  return Positioned.fromRect(
                    key: ValueKey('counter-placed-${entry.key}'),
                    rect: slotRect,
                    child: _buildPlacedCounterItem(entry.key, slotRect.width),
                  );
                }),
              ],
            );
          },
        );
      },
    );
  }

  bool _canAcceptCounterDrop(DragTargetDetails<String> details) {
    final item = details.data;
    if (ref.read(gameProvider).cutEggplantsCount < 3 &&
        !{
          _basketEggplant,
          _bowlEggplant,
          _prepKnife,
          _cutEggplant,
        }.contains(item)) {
      _showCutGateFeedback();
      return false;
    }
    final box = _counterCanvasBox;
    if (box == null) {
      return false;
    }

    if (item == _mincedMeat && _placedItems.containsKey(_mincedMeat)) {
      return _shelfBowlOnBoard && !_hasMeatInBowl;
    }
    if (item == _fullMeatBowl) {
      return _hasMeatInBowl && !_meatBowlOnCounter && _meatCounterSlot != null;
    }
    if (item == _preparedEggplant) {
      return ref.read(gameProvider).cutEggplantsCount >= 3 &&
          _remainingEggplants == 0 &&
          _meatBowlOnCounter &&
          _preparedEggplantsRemaining > 0 &&
          !_hasBoardEggplant &&
          _stuffedEggplantsCount < _eggplantsToStuff;
    }
    if (item == _metalSpoon) {
      return _meatBowlOnCounter &&
          _isPreparedEggplantOnBoard &&
          _hasBoardEggplant &&
          !_isEggplantStuffed &&
          _meatBowlSpoonStage == 0 &&
          _meatBowlScoopCount < _eggplantsToStuff;
    }
    if (item == _filledMeatSpoon) {
      return _meatBowlOnCounter &&
          _isPreparedEggplantOnBoard &&
          _hasBoardEggplant &&
          !_isEggplantStuffed &&
          _meatBowlSpoonStage == 1;
    }
    if (item == _cutEggplant) {
      return _eggplantBowlSlot != null &&
          _hasBoardEggplant &&
          _isEggplantCut &&
          !_isPreparedEggplantOnBoard;
    }
    if (item == _basketEggplant) {
      return _eggplantBowlSlot == null &&
          _nearestAvailableSlotIndex(
                Offset.zero,
                _counterSlotRects(box.size),
              ) !=
              null;
    }
    if (item == _bowlEggplant) {
      return _eggplantBowlSlot != null &&
          _remainingEggplants > 0 &&
          !_hasBoardEggplant;
    }
    if (item == _prepKnife) {
      return _hasBoardEggplant && !_isEggplantCut;
    }
    if (item == _shelfBowl) {
      return !_shelfBowlOnBoard;
    }

    final isKnownItem =
        BasketDisplay.assetForItem(item) != null ||
        BasketDisplay.labelForItem(item) != null;

    return isKnownItem &&
        item != 'eggplant' &&
        !_placedItems.containsKey(item) &&
        _nearestAvailableSlotIndex(Offset.zero, _counterSlotRects(box.size)) !=
            null;
  }

  void _onCounterItemDropped(DragTargetDetails<String> details) {
    final box = _counterCanvasBox;
    final localOffset = _counterLocalOffset(details.offset);
    if (box == null || localOffset == null) {
      return;
    }

    if (details.data == _basketEggplant) {
      final slots = _counterSlotRects(box.size);
      final slotIndex = _nearestAvailableSlotIndex(localOffset, slots);
      if (slotIndex == null) {
        return;
      }

      HapticFeedback.lightImpact();
      _playSfx(AudioSfx.ingredientPlace);
      setState(() {
        _eggplantBowlSlot = slotIndex;
        _remainingEggplants = _initialEggplantCount;
      });
      return;
    }

    final boardRect = _sceneRectOnCanvas(_cuttingBoardSourceRect, box.size);
    if (details.data == _mincedMeat &&
        _placedItems.containsKey(_mincedMeat) &&
        boardRect.contains(localOffset)) {
      HapticFeedback.lightImpact();
      _playSfx(AudioSfx.ingredientPlace);
      setState(() {
        _meatCounterSlot = _placedItems.remove(_mincedMeat);
        _hasMeatInBowl = true;
      });
      _meatBowlAttentionController.forward(from: 0);
      return;
    }

    if (details.data == _fullMeatBowl) {
      final meatCounterSlot = _meatCounterSlot;
      final slots = _counterSlotRects(box.size);
      if (meatCounterSlot == null ||
          meatCounterSlot >= slots.length ||
          !slots[meatCounterSlot].contains(localOffset)) {
        return;
      }

      _meatBowlAttentionController
        ..stop()
        ..value = 0;
      _playSfx(AudioSfx.ingredientPlace);
      setState(() => _meatBowlOnCounter = true);
      _eggplantBowlTwitchController.forward(from: 0);
      return;
    }

    if (details.data == _preparedEggplant) {
      if (!boardRect.contains(localOffset)) {
        return;
      }

      HapticFeedback.lightImpact();
      _playSfx(AudioSfx.ingredientPlace);
      setState(() {
        _preparedEggplantsRemaining--;
        _hasPreparedEggplantBowl = _preparedEggplantsRemaining > 0;
        _hasBoardEggplant = true;
        _isEggplantCut = true;
        _isPreparedEggplantOnBoard = true;
        _isEggplantStuffed = false;
        _meatBowlSpoonStage = _meatBowlScoopCount > 0 ? 1 : 0;
      });
      _metalSpoonTwitchController.forward(from: 0);
      return;
    }

    if (details.data == _metalSpoon) {
      final meatCounterSlot = _meatCounterSlot;
      final slots = _counterSlotRects(box.size);
      if (meatCounterSlot == null ||
          meatCounterSlot >= slots.length ||
          !slots[meatCounterSlot].contains(localOffset)) {
        return;
      }

      HapticFeedback.lightImpact();
      _playSfx(AudioSfx.ingredientPlace);
      _metalSpoonTwitchController.stop();
      setState(() => _meatBowlSpoonStage = 1);
      return;
    }

    if (details.data == _filledMeatSpoon) {
      if (!boardRect.contains(localOffset)) {
        return;
      }

      HapticFeedback.mediumImpact();
      _playSfx(AudioSfx.ingredientPlace);
      setState(() {
        _meatBowlSpoonStage = 1;
        _meatBowlScoopCount++;
        _isEggplantStuffed = true;
      });
      return;
    }

    if (details.data == _cutEggplant) {
      final eggplantBowlSlot = _eggplantBowlSlot;
      final slots = _counterSlotRects(box.size);
      if (eggplantBowlSlot == null ||
          eggplantBowlSlot >= slots.length ||
          !slots[eggplantBowlSlot].contains(localOffset)) {
        return;
      }

      HapticFeedback.lightImpact();
      _playSfx(AudioSfx.ingredientPlace);
      setState(() {
        _preparedEggplantsRemaining++;
        _hasBoardEggplant = false;
        _isEggplantCut = false;
        _isPreparedEggplantOnBoard = false;
        _hasPreparedEggplantBowl = true;
      });
      return;
    }

    if (details.data == _bowlEggplant) {
      if (!boardRect.contains(localOffset)) {
        return;
      }

      HapticFeedback.lightImpact();
      _playSfx(AudioSfx.ingredientPlace);
      setState(() {
        _remainingEggplants--;
        _hasBoardEggplant = true;
        _isEggplantCut = false;
        _isPreparedEggplantOnBoard = false;
        _isEggplantStuffed = false;
      });
      return;
    }
    if (details.data == _prepKnife) {
      final boardRect = _sceneRectOnCanvas(_cuttingBoardSourceRect, box.size);
      if (!boardRect.contains(localOffset)) {
        return;
      }

      HapticFeedback.mediumImpact();
      _playSfx(AudioSfx.knifeChop);
      ref.read(gameProvider.notifier).recordEggplantCut();
      setState(() => _isEggplantCut = true);
      return;
    }
    if (details.data == _shelfBowl) {
      final boardRect = _sceneRectOnCanvas(_cuttingBoardSourceRect, box.size);
      if (!boardRect.contains(localOffset)) {
        return;
      }

      HapticFeedback.lightImpact();
      _playSfx(AudioSfx.ingredientPlace);
      _shelfBowlResetTimer?.cancel();
      setState(() {
        _shelfBowlOnBoard = true;
        _shelfBowlScale = 1;
      });
      return;
    }

    final slots = _counterSlotRects(box.size);
    if (!slots.any((slot) => slot.contains(localOffset))) {
      return;
    }

    final availableSlotIndex = _nearestAvailableSlotIndex(localOffset, slots);
    if (availableSlotIndex == null) {
      return;
    }

    HapticFeedback.lightImpact();
    _playSfx(AudioSfx.ingredientPlace);
    setState(() {
      _placedItems[details.data] = availableSlotIndex;
    });
  }

  int? _nearestAvailableSlotIndex(Offset dropOffset, List<Rect> slots) {
    final occupiedSlots = _placedItems.values.toSet();
    if (_eggplantBowlSlot != null) {
      occupiedSlots.add(_eggplantBowlSlot!);
    }
    if (_meatCounterSlot != null) {
      occupiedSlots.add(_meatCounterSlot!);
    }
    if (occupiedSlots.length >= _counterSlotCount) {
      return null;
    }

    int? nearestIndex;
    var nearestDistance = double.infinity;

    for (var index = 0; index < slots.length; index++) {
      if (occupiedSlots.contains(index)) {
        continue;
      }

      final distance = (slots[index].center - dropOffset).distanceSquared;
      if (distance < nearestDistance) {
        nearestIndex = index;
        nearestDistance = distance;
      }
    }

    return nearestIndex;
  }

  RenderBox? get _counterCanvasBox {
    final renderObject = _counterCanvasKey.currentContext?.findRenderObject();
    return renderObject is RenderBox ? renderObject : null;
  }

  Offset? _counterLocalOffset(Offset globalOffset) {
    final box = _counterCanvasBox;
    return box?.globalToLocal(globalOffset);
  }

  Rect _sceneRectOnCanvas(Rect sceneRect, Size canvasSize) {
    final horizontalScale = canvasSize.width / _counterSceneSize.width;
    final verticalScale = canvasSize.height / _counterSceneSize.height;
    final scale = horizontalScale > verticalScale
        ? horizontalScale
        : verticalScale;
    final renderedWidth = _counterSceneSize.width * scale;
    final renderedHeight = _counterSceneSize.height * scale;
    final imageOffset = Offset(
      (canvasSize.width - renderedWidth) / 2,
      (canvasSize.height - renderedHeight) / 2,
    );

    return Rect.fromLTRB(
      imageOffset.dx + sceneRect.left * scale,
      imageOffset.dy + sceneRect.top * scale,
      imageOffset.dx + sceneRect.right * scale,
      imageOffset.dy + sceneRect.bottom * scale,
    );
  }

  List<Rect> _counterSlotRects(Size canvasSize) {
    final counterRect = _sceneRectOnCanvas(
      _counterSourceRect,
      canvasSize,
    ).intersect(Offset.zero & canvasSize);
    final boardRect = _sceneRectOnCanvas(_cuttingBoardSourceRect, canvasSize);
    final leftSpace = boardRect.left - counterRect.left;
    final rightSpace = counterRect.right - boardRect.right;
    final sideSpace = leftSpace < rightSpace ? leftSpace : rightSpace;
    final slotSize =
        (sideSpace < counterRect.height / 2
            ? sideSpace
            : counterRect.height / 2) *
        0.9;
    if (slotSize <= 0) {
      return const [];
    }

    final verticalGap = (counterRect.height - slotSize * 2) / 3;
    final leftCenter = (counterRect.left + boardRect.left) / 2;
    final rightCenter = (boardRect.right + counterRect.right) / 2;
    final firstTop = counterRect.top + verticalGap;
    final secondTop = firstTop + slotSize + verticalGap;

    return [
      Rect.fromLTWH(leftCenter - slotSize / 2, firstTop, slotSize, slotSize),
      Rect.fromLTWH(leftCenter - slotSize / 2, secondTop, slotSize, slotSize),
      Rect.fromLTWH(rightCenter - slotSize / 2, firstTop, slotSize, slotSize),
      Rect.fromLTWH(rightCenter - slotSize / 2, secondTop, slotSize, slotSize),
    ];
  }

  Widget _buildPlacedItem(String item, double size) {
    final imageAsset = switch (item) {
      'eggplant' => 'assets/images/eggplant.png',
      'tomato_paste' => 'assets/images/seperate_tomatoJar.png',
      _ => BasketDisplay.assetForItem(item),
    };
    if (imageAsset != null) {
      return Image.asset(imageAsset, fit: BoxFit.contain);
    }

    final label = BasketDisplay.labelForItem(item);
    if (label == null) {
      return const SizedBox.shrink();
    }

    return Container(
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

  Widget _buildPlacedCounterItem(String item, double size) {
    final itemImage = Transform.scale(
      scale: _counterItemScale,
      child: _buildPlacedItem(item, size),
    );

    if (item == 'tomato_paste' &&
        _stuffedEggplantsCount == _eggplantsToStuff &&
        !_hasSauceOnTray) {
      return Draggable<String>(
        key: const ValueKey('tomato-jar-for-tray'),
        data: _tomatoJarForTray,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        onDragStarted: SwipeBackLayer.dragStarted,
        onDragEnd: (_) => SwipeBackLayer.dragEnded(),
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: size,
            height: size,
            child: Transform.scale(
              scale: _counterItemScale,
              child: _buildPlacedItem(item, size),
            ),
          ),
        ),
        childWhenDragging: Opacity(opacity: 0.35, child: itemImage),
        child: AnimatedBuilder(
          animation: _tomatoJarTwitchController,
          builder: (context, child) {
            final progress = _tomatoJarTwitchController.value;
            final twitch = math.sin(progress * math.pi * 6) * (1 - progress);
            return Transform.translate(
              offset: Offset(twitch * 4, 0),
              child: Transform.rotate(
                angle: twitch * 0.07,
                child: Transform.scale(
                  scale: 1 + progress * 0.12,
                  child: child,
                ),
              ),
            );
          },
          child: itemImage,
        ),
      );
    }

    if (item == 'rice' || item == 'minced_meat') {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          _playSfx(AudioSfx.uiClick);
          _animateShelfBowl();
        },
        child: item == _mincedMeat && _shelfBowlOnBoard && !_hasMeatInBowl
            ? Draggable<String>(
                data: _mincedMeat,
                dragAnchorStrategy: pointerDragAnchorStrategy,
                onDragStarted: SwipeBackLayer.dragStarted,
                onDragEnd: (_) => SwipeBackLayer.dragEnded(),
                feedback: Material(
                  color: Colors.transparent,
                  child: SizedBox(
                    width: size,
                    height: size,
                    child: Image.asset(
                      'assets/images/meat.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                childWhenDragging: Opacity(opacity: 0.35, child: itemImage),
                child: itemImage,
              )
            : itemImage,
      );
    }

    return IgnorePointer(child: itemImage);
  }

  Widget _buildSpoon(
    String asset,
    Rect sourceRect,
    Size canvasSize,
    String key,
  ) {
    final source = _sceneRectOnCanvas(sourceRect, canvasSize);
    if (key == 'prep-metal-spoon' &&
        (_meatBowlSpoonStage > 0 || _meatBowlScoopCount > 0)) {
      return const SizedBox.shrink();
    }

    final canGrabMetalSpoon =
        key == 'prep-metal-spoon' &&
        _meatBowlOnCounter &&
        _isPreparedEggplantOnBoard &&
        _hasBoardEggplant &&
        !_isEggplantStuffed &&
        _meatBowlSpoonStage == 0 &&
        _meatBowlScoopCount < _eggplantsToStuff;
    if (canGrabMetalSpoon) {
      return Positioned.fromRect(
        key: ValueKey(key),
        rect: source,
        child: Draggable<String>(
          data: _metalSpoon,
          dragAnchorStrategy: pointerDragAnchorStrategy,
          onDragStarted: SwipeBackLayer.dragStarted,
          onDragEnd: (_) => SwipeBackLayer.dragEnded(),
          feedback: Material(
            color: Colors.transparent,
            child: Transform.translate(
              offset: Offset(-source.width / 2, -source.height / 2),
              child: SizedBox(
                width: source.width,
                height: source.height,
                child: Image.asset(asset, fit: BoxFit.cover),
              ),
            ),
          ),
          childWhenDragging: Opacity(
            opacity: 0.35,
            child: Image.asset(asset, fit: BoxFit.cover),
          ),
          child: AnimatedBuilder(
            animation: _metalSpoonTwitchController,
            builder: (context, child) {
              final progress = _metalSpoonTwitchController.value;
              final twitch = math.sin(progress * math.pi * 6) * (1 - progress);
              return Transform.rotate(
                angle: twitch * 0.08,
                child: Transform.scale(
                  scale: 1 + progress * 0.15,
                  child: child,
                ),
              );
            },
            child: Image.asset(asset, fit: BoxFit.cover),
          ),
        ),
      );
    }

    return Positioned.fromRect(
      key: ValueKey(key),
      rect: source,
      child: IgnorePointer(child: Image.asset(asset, fit: BoxFit.cover)),
    );
  }

  Widget _buildShelfBowlPulse(Size canvasSize) {
    final sourceRegion = _sceneRectOnCanvas(_shelfBowlSourceRect, canvasSize);
    final region = Rect.fromCenter(
      center: sourceRegion.center,
      width: sourceRegion.width * _shelfBowlSizeScale,
      height: sourceRegion.height * _shelfBowlSizeScale,
    );

    return Positioned.fromRect(
      key: const ValueKey('shelf-bowl-overlay'),
      rect: region,
      child: Draggable<String>(
        data: _shelfBowl,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        onDragStarted: SwipeBackLayer.dragStarted,
        onDragEnd: (_) => SwipeBackLayer.dragEnded(),
        feedback: Material(
          color: Colors.transparent,
          child: Transform.translate(
            offset: Offset(-region.width / 2, -region.height / 2),
            child: Image.asset(
              'assets/images/bowl.png',
              width: region.width,
              height: region.height,
              fit: BoxFit.contain,
            ),
          ),
        ),
        childWhenDragging: const SizedBox.shrink(),
        child: AnimatedScale(
          key: const ValueKey('shelf-bowl-pulse'),
          scale: _shelfBowlScale,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutBack,
          child: Image.asset('assets/images/bowl.png', fit: BoxFit.contain),
        ),
      ),
    );
  }

  Widget _buildBoardBowl(Rect boardRect) {
    final size = boardRect.height * 0.7 * 2;
    final rect = Rect.fromCenter(
      center: boardRect.center,
      width: size,
      height: size,
    );
    final asset = _hasMeatInBowl
        ? 'assets/images/fullBowlOfMeat.png'
        : 'assets/images/bowl.png';

    final bowlArt = Transform.scale(
      key: const ValueKey('board-bowl-art'),
      scale: _hasMeatInBowl ? _fullMeatBowlScale : 1,
      child: Image.asset(asset, fit: BoxFit.contain),
    );
    final animatedBowlArt = _hasMeatInBowl
        ? AnimatedBuilder(
            animation: _meatBowlAttentionController,
            child: bowlArt,
            builder: (context, child) => Transform.scale(
              scale: 1 + _meatBowlAttentionController.value * 0.08,
              child: child,
            ),
          )
        : bowlArt;
    final boardBowlChild = _hasMeatInBowl
        ? Draggable<String>(
            key: const ValueKey('board-full-meat-bowl'),
            data: _fullMeatBowl,
            dragAnchorStrategy: pointerDragAnchorStrategy,
            onDragStarted: SwipeBackLayer.dragStarted,
            onDragEnd: (_) => SwipeBackLayer.dragEnded(),
            feedback: Material(
              color: Colors.transparent,
              child: Transform.translate(
                offset: Offset(-size / 2, -size / 2),
                child: SizedBox(
                  width: size,
                  height: size,
                  child: Transform.scale(
                    scale: _fullMeatBowlScale,
                    child: Image.asset(asset, fit: BoxFit.contain),
                  ),
                ),
              ),
            ),
            childWhenDragging: Opacity(opacity: 0.35, child: animatedBowlArt),
            child: animatedBowlArt,
          )
        : IgnorePointer(child: animatedBowlArt);

    return Positioned.fromRect(
      key: const ValueKey('board-bowl'),
      rect: rect,
      child: boardBowlChild,
    );
  }

  Widget _buildCounterFullMeatBowl(Rect slotRect) {
    final asset = _meatBowlSpoonStage == 1
        ? _meatBowlScoopCount == 0
              ? 'assets/images/spoon_in_fullBowl.png'
              : 'assets/images/spoon_in_halfBowl.png'
        : _meatBowlScoopCount == 0
        ? 'assets/images/fullBowlOfMeat.png'
        : _meatBowlScoopCount < _eggplantsToStuff
        ? 'assets/images/halfFullBowlOfMeat.png'
        : 'assets/images/bowl.png';
    final bowlImage = Transform.scale(
      scale: _counterItemScale * _fullMeatBowlScale,
      child: Image.asset(asset, fit: BoxFit.contain),
    );
    final canTakeSpoonFromBowl =
        _meatBowlSpoonStage == 1 &&
        _hasBoardEggplant &&
        _isPreparedEggplantOnBoard &&
        !_isEggplantStuffed;
    final bowlChild = canTakeSpoonFromBowl
        ? Stack(
            fit: StackFit.expand,
            children: [
              IgnorePointer(child: bowlImage),
              Draggable<String>(
                key: const ValueKey('filled-meat-spoon'),
                data: _filledMeatSpoon,
                dragAnchorStrategy: pointerDragAnchorStrategy,
                onDragStarted: SwipeBackLayer.dragStarted,
                onDragEnd: (_) => SwipeBackLayer.dragEnded(),
                feedback: Material(
                  color: Colors.transparent,
                  child: Transform.translate(
                    offset: Offset(
                      -slotRect.width * 0.8 / 2,
                      -slotRect.height * 0.65 / 2,
                    ),
                    child: SizedBox(
                      width: slotRect.width * 0.8,
                      height: slotRect.height * 0.65,
                      child: Image.asset(
                        'assets/images/filledSpoon.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                childWhenDragging: const ColoredBox(
                  color: Colors.transparent,
                  child: SizedBox.expand(),
                ),
                child: const ColoredBox(
                  color: Colors.transparent,
                  child: SizedBox.expand(),
                ),
              ),
            ],
          )
        : IgnorePointer(child: bowlImage);

    return Positioned.fromRect(
      key: const ValueKey('counter-placed-full-meat-bowl'),
      rect: slotRect,
      child: bowlChild,
    );
  }

  Widget _buildMeatCounterDropHint(Rect slotRect) {
    return Positioned.fromRect(
      key: const ValueKey('meat-counter-drop-hint'),
      rect: slotRect,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _meatBowlAttentionController,
          builder: (context, child) => Transform.scale(
            scale: 0.92 + _meatBowlAttentionController.value * 0.08,
            child: child,
          ),
          child: Container(
            margin: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: const Color(0x66FFC107),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.shade800, width: 2),
            ),
            child: Icon(
              Icons.arrow_downward_rounded,
              color: Colors.amber.shade900,
              size: 30,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEggplantBowl(Rect rect) {
    final asset = _remainingEggplants > 0
        ? switch (_remainingEggplants) {
            3 => 'assets/images/eggplant.png',
            2 => 'assets/images/2_eggplantBowl.png',
            1 => 'assets/images/1_eggplantBowl.png',
            _ => 'assets/images/0_eggplantBowl.png',
          }
        : _hasPreparedEggplantBowl && _preparedEggplantsRemaining > 0
        ? 'assets/images/cuttedEggplantBowl.png'
        : 'assets/images/0_eggplantBowl.png';
    Widget bowlImage() {
      final image = Transform.scale(
        scale: _eggplantBowlScale,
        child: Image.asset(asset, fit: BoxFit.contain),
      );
      if (!_eggplantBowlTwitchController.isAnimating) {
        return image;
      }

      return AnimatedBuilder(
        key: const ValueKey('eggplant-bowl-twitch'),
        animation: _eggplantBowlTwitchController,
        child: image,
        builder: (context, child) {
          final progress = _eggplantBowlTwitchController.value;
          final twitch = math.sin(progress * math.pi * 6) * (1 - progress);
          return Transform.translate(
            offset: Offset(twitch * 5, 0),
            child: Transform.rotate(
              key: const ValueKey('eggplant-bowl-twitch-rotation'),
              angle: twitch * 0.08,
              child: child,
            ),
          );
        },
      );
    }

    final hasPreparedEggplant =
        _hasPreparedEggplantBowl &&
        _preparedEggplantsRemaining > 0 &&
        _remainingEggplants == 0 &&
        ref.read(gameProvider).cutEggplantsCount >= 3 &&
        _stuffedEggplantsCount < _eggplantsToStuff;
    final canDragRawEggplant =
        _remainingEggplants > 0 &&
        !_hasBoardEggplant &&
        _stuffedEggplantsCount < _eggplantsToStuff;
    final canDragEggplant = hasPreparedEggplant || canDragRawEggplant;
    final eggplantPayload = hasPreparedEggplant
        ? _preparedEggplant
        : _bowlEggplant;
    final eggplantFeedbackAsset = hasPreparedEggplant
        ? 'assets/images/singleEggplant.png'
        : 'assets/images/single_eggplant.png';

    return Positioned.fromRect(
      key: const ValueKey('eggplant-bowl'),
      rect: rect,
      child: !canDragEggplant
          ? bowlImage()
          : Draggable<String>(
              data: eggplantPayload,
              dragAnchorStrategy: pointerDragAnchorStrategy,
              onDragStarted: SwipeBackLayer.dragStarted,
              onDragEnd: (_) => SwipeBackLayer.dragEnded(),
              feedback: Material(
                color: Colors.transparent,
                child: SizedBox(
                  width: rect.width * 0.7,
                  height: rect.height * 0.9,
                  child: Transform.translate(
                    offset: Offset(
                      -rect.width * 0.7 / 2,
                      -rect.height * 0.9 / 2,
                    ),
                    child: Image.asset(
                      eggplantFeedbackAsset,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              childWhenDragging: Opacity(opacity: 0.35, child: bowlImage()),
              child: bowlImage(),
            ),
    );
  }

  Widget _buildBoardEggplant(Rect boardRect) {
    final asset = _isEggplantStuffed
        ? 'assets/images/stuffedEggplant.png'
        : _isPreparedEggplantOnBoard
        ? 'assets/images/singleEggplant.png'
        : _isEggplantCut
        ? 'assets/images/halfed_eggplant.png.png'
        : 'assets/images/single_eggplant.png';
    final rect = Rect.fromCenter(
      center: boardRect.center,
      width: boardRect.width * 0.58,
      height: boardRect.height * 0.82,
    );

    final eggplantImage = Image.asset(asset, fit: BoxFit.contain);
    final canDragStuffedEggplant = _isEggplantStuffed;
    final canReturnCutEggplant = _isEggplantCut && !_isPreparedEggplantOnBoard;
    return Positioned.fromRect(
      key: const ValueKey('board-eggplant'),
      rect: rect,
      child: canDragStuffedEggplant || canReturnCutEggplant
          ? Draggable<String>(
              data: canDragStuffedEggplant ? _stuffedEggplant : _cutEggplant,
              dragAnchorStrategy: pointerDragAnchorStrategy,
              onDragStarted: SwipeBackLayer.dragStarted,
              onDragEnd: (_) => SwipeBackLayer.dragEnded(),
              feedback: Material(
                color: Colors.transparent,
                child: Transform.translate(
                  offset: Offset(-rect.width / 2, -rect.height / 2),
                  child: SizedBox(
                    width: rect.width,
                    height: rect.height,
                    child: Image.asset(asset, fit: BoxFit.contain),
                  ),
                ),
              ),
              childWhenDragging: Opacity(opacity: 0.35, child: eggplantImage),
              child: eggplantImage,
            )
          : IgnorePointer(child: eggplantImage),
    );
  }

  Widget _buildDraggableKnife(Rect rect) {
    return Positioned.fromRect(
      key: const ValueKey('prep-knife'),
      rect: rect,
      child: Draggable<String>(
        data: _prepKnife,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        onDragStarted: SwipeBackLayer.dragStarted,
        onDragEnd: (_) => SwipeBackLayer.dragEnded(),
        feedback: Material(
          color: Colors.transparent,
          child: Transform.translate(
            offset: Offset(-rect.width / 2, -rect.height / 2),
            child: Transform.scale(
              scale: _knifeScale,
              child: Image.asset(
                'assets/images/knive.png',
                width: rect.width,
                height: rect.height,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        childWhenDragging: const SizedBox.shrink(),
        child: Transform.scale(
          scale: _knifeScale,
          child: Image.asset('assets/images/knive.png', fit: BoxFit.contain),
        ),
      ),
    );
  }
}
