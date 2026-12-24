import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../audio/audio_manifest.dart';
import '../../audio/audio_service.dart';
import '../../logic/game_controller.dart';
import '../widgets/timer_bar.dart';
import '../widgets/leaderboard_dialog.dart';
import 'prep_screen.dart';
import 'fridge_screen.dart';
import 'pantry_screen.dart';
import 'intro_screen.dart';
import '../widgets/game_hint.dart';

class KitchenScreen extends ConsumerStatefulWidget {
  const KitchenScreen({super.key});

  @override
  ConsumerState<KitchenScreen> createState() => _KitchenScreenState();
}

class _KitchenScreenState extends ConsumerState<KitchenScreen>
    with TickerProviderStateMixin {
  // SET TO true TO SEE THE CLICKABLE BOXES HIGHLIGHTED OVER YOUR ARTWORK
  final bool _showDebugHitboxes = false;
  late final AnimationController _cookingProgressController;
  bool _hasSaucedTray = false;
  bool _isOvenOpen = false;
  bool _trayIsInOven = false;
  bool _isCooking = false;
  bool _hasStartedCooking = false;
  bool _ovenCooked = false;
  bool _roundEndAudioPlayed = false;
  bool _gameOverDialogShown = false;

  static const double _greenStopZoneStart = 0.46;
  static const double _greenStopZoneEnd = 0.53;

  @override
  void initState() {
    super.initState();
    _cookingProgressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..addStatusListener(_onCookingProgressStatusChanged);
  }

  @override
  void dispose() {
    _cookingProgressController.dispose();
    super.dispose();
  }

  void _onCookingProgressStatusChanged(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) {
      return;
    }

    setState(() => _isCooking = false);
    _playRoundEndAudio(won: false);
    _showGameOverDialog();
  }

  void _playSfx(AudioSfx sound) {
    unawaited(ref.read(audioServiceProvider.notifier).playSfx(sound));
  }

  void _playRoundEndAudio({required bool won}) {
    if (_roundEndAudioPlayed) return;
    _roundEndAudioPlayed = true;
    final audio = ref.read(audioServiceProvider.notifier);
    unawaited(
      audio.playSfxTwice(won ? AudioSfx.servingChime : AudioSfx.roundEnd),
    );
    unawaited(audio.playBgm(AudioBgm.roundSummary));
  }

  void _startOvenCooking() {
    if (!_trayIsInOven ||
        _isOvenOpen ||
        _isCooking ||
        _ovenCooked ||
        _cookingProgressController.isCompleted) {
      return;
    }

    setState(() {
      _isCooking = true;
      _hasStartedCooking = true;
    });
    _playSfx(AudioSfx.oilSizzle);
    _cookingProgressController.forward();
  }

  void _stopOvenCooking() {
    if (!_isCooking) {
      return;
    }

    final isInGreenZone =
        _cookingProgressController.value >= _greenStopZoneStart &&
        _cookingProgressController.value <= _greenStopZoneEnd;
    _cookingProgressController.stop();
    setState(() {
      _isCooking = false;
      _ovenCooked = isInGreenZone;
    });

    if (isInGreenZone) {
      ref.read(gameProvider.notifier).completeCooking();
      _showCookingSuccessDialog();
    }
  }

  void _showCookingSuccessDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('cooking-success-dialog'),
        title: const Text('YEMEK HAZIR!'),
        content: const Text('Zamanında durdurdun, yemeğin hazır.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('TAMAM'),
          ),
        ],
      ),
    );
  }

  Future<void> _openPrepScreen() async {
    final trayReady = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const PrepScreen()),
    );
    if (trayReady == true && mounted) {
      setState(() => _hasSaucedTray = true);
    }
  }

  void _openOven() {
    if (!_hasSaucedTray || _isCooking) {
      return;
    }
    setState(() => _isOvenOpen = !_isOvenOpen);
  }

  Widget _buildOvenCookingControls() {
    final canStart = !_isCooking && !_ovenCooked;
    final canStop = _isCooking;

    Widget imageButton({
      required String asset,
      required String key,
      required String label,
      required bool enabled,
      required VoidCallback onPressed,
    }) {
      return Semantics(
        button: true,
        label: label,
        enabled: enabled,
        child: GestureDetector(
          key: ValueKey(key),
          behavior: HitTestBehavior.opaque,
          onTap: enabled
              ? () {
                  _playSfx(AudioSfx.uiClick);
                  onPressed();
                }
              : null,
          child: Opacity(
            opacity: enabled ? 1 : 0.45,
            child: ClipOval(
              child: Image.asset(
                asset,
                width: 58,
                height: 58,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                imageButton(
                  asset: 'assets/images/start.png',
                  key: 'start-cooking-button',
                  label: 'Pişirmeyi başlat',
                  enabled: canStart,
                  onPressed: _startOvenCooking,
                ),
                const SizedBox(width: 20),
                imageButton(
                  asset: 'assets/images/stop.png',
                  key: 'stop-cooking-button',
                  label: 'Pişirmeyi durdur',
                  enabled: canStop,
                  onPressed: _stopOvenCooking,
                ),
              ],
            ),
          ),
          if (_hasStartedCooking) ...[
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: AspectRatio(
                aspectRatio: 1344 / 768,
                child: LayoutBuilder(
                  builder: (context, constraints) => Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          'assets/images/cookingTimer.png.png',
                          key: const ValueKey('oven-cooking-timer'),
                          fit: BoxFit.fill,
                        ),
                      ),
                      AnimatedBuilder(
                        animation: _cookingProgressController,
                        builder: (context, child) => Positioned(
                          left:
                              _cookingProgressController.value *
                              (constraints.maxWidth - 72),
                          top: constraints.maxHeight * 0.23,
                          width: 72,
                          height: 120,
                          child: child!,
                        ),
                        child: Image.asset(
                          'assets/images/wooden_spoon.png',
                          key: const ValueKey('oven-cooking-spoon'),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSaucedTray() {
    const traySize = Size(590, 222);
    final screenSize = MediaQuery.sizeOf(context);
    final canvasScale = math.min(
      screenSize.width / 1080,
      screenSize.height / 1920,
    );
    final feedbackSize = Size(
      traySize.width * canvasScale,
      traySize.height * canvasScale,
    );
    return Positioned(
      key: const ValueKey('kitchen-sauced-tray'),
      left: 440,
      bottom: 150,
      width: traySize.width,
      height: traySize.height,
      child: Draggable<String>(
        data: 'sauced_tray',
        dragAnchorStrategy: pointerDragAnchorStrategy,
        feedback: Material(
          color: Colors.transparent,
          child: Transform.translate(
            offset: Offset(-feedbackSize.width / 2, -feedbackSize.height / 2),
            child: SizedBox(
              key: const ValueKey('kitchen-sauced-tray-feedback'),
              width: feedbackSize.width,
              height: feedbackSize.height,
              child: Image.asset(
                'assets/images/tomatosauceAddedTray.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        childWhenDragging: const SizedBox.shrink(),
        child: Image.asset(
          'assets/images/tomatosauceAddedTray.png',
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  Widget _buildOvenDropTarget() {
    return Positioned(
      key: const ValueKey('oven-drop-target'),
      left: 20,
      top: 820,
      width: 350,
      height: 340,
      child: DragTarget<String>(
        onWillAcceptWithDetails: (details) =>
            details.data == 'sauced_tray' &&
            _hasSaucedTray &&
            _isOvenOpen &&
            !_trayIsInOven,
        onAcceptWithDetails: (details) {
          if (details.data != 'sauced_tray' ||
              !_hasSaucedTray ||
              !_isOvenOpen ||
              _trayIsInOven) {
            return;
          }
          setState(() => _trayIsInOven = true);
        },
        builder: (context, _, _) => const SizedBox.expand(),
      ),
    );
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
    if (_gameOverDialogShown) return;
    _gameOverDialogShown = true;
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
    // Listen for Game Over
    ref.listen<GameState>(gameProvider, (previous, next) {
      if (next.status == GameStatus.gameOver &&
          previous?.status != GameStatus.gameOver) {
        _playRoundEndAudio(won: false);
        _showGameOverDialog();
      } else if (next.status == GameStatus.victory &&
          previous?.status != GameStatus.victory) {
        _playRoundEndAudio(won: true);
      }

      if (previous != null &&
          previous.secondsRemaining > next.secondsRemaining &&
          next.secondsRemaining <= 10 &&
          next.status == GameStatus.running) {
        _playSfx(AudioSfx.countdownTick);
      }
    });
    final isMuted = ref.watch(audioServiceProvider);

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
                    Positioned.fill(
                      child: Image.asset(
                        _trayIsInOven && _isOvenOpen
                            ? 'assets/images/trayInKitchenScreen.jpeg'
                            : _isOvenOpen
                            ? 'assets/images/openOvenKitchenScreen.jpeg'
                            : _trayIsInOven && (_isCooking || _ovenCooked)
                            ? 'assets/images/ovenClosedKitchen.jpeg'
                            : 'assets/images/kitchen_bg1.png',
                        fit: BoxFit.fill,
                      ),
                    ),
                    if (_hasSaucedTray && !_trayIsInOven) _buildSaucedTray(),

                    // 1. REFRIGERATOR (Opens dedicated FridgeScreen)
                    _buildHotspot(
                      key: const ValueKey('kitchen-hotspot-fridge'),
                      left: 756,
                      top: 480,
                      width: 324,
                      height: 864,
                      onTap: _openFridge,
                    ),

                    // 2. CUPBOARDS / PANTRY (Opens dedicated PantryScreen)
                    _buildHotspot(
                      key: const ValueKey('kitchen-hotspot-pantry'),
                      left: 16,
                      top: 77,
                      width: 470,
                      height: 422,
                      onTap: _openPantry,
                    ),

                    // 3. PREPARATION COUNTER
                    _buildHotspot(
                      key: const ValueKey('kitchen-hotspot-prep'),
                      left: 486,
                      top: 634,
                      width: 238,
                      height: 307,
                      onTap: _openPrepScreen,
                    ),

                    if (_hasSaucedTray)
                      _buildHotspot(
                        key: const ValueKey('kitchen-hotspot-stove'),
                        left: 27,
                        top: 595,
                        width: 324,
                        height: 576,
                        onTap: _openOven,
                      ),
                    if (_isOvenOpen && !_trayIsInOven) _buildOvenDropTarget(),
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
                      const Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: TimerBar(),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: 'Skor Tablosu',
                        icon: const Icon(
                          Icons.emoji_events_rounded,
                          color: Colors.amber,
                          size: 28,
                        ),
                        onPressed: () {
                          _playSfx(AudioSfx.uiClick);
                          showDialog(
                            context: context,
                            builder: (_) => const LeaderboardDialog(),
                          );
                        },
                      ),
                      IconButton(
                        key: const ValueKey('audio-mute-toggle'),
                        tooltip: isMuted ? 'Sesi aç' : 'Sesi kapat',
                        icon: Icon(
                          isMuted
                              ? Icons.volume_off_rounded
                              : Icons.volume_up_rounded,
                          color: Colors.amber,
                          size: 26,
                        ),
                        onPressed: () {
                          _playSfx(AudioSfx.uiClick);
                          unawaited(
                            ref
                                .read(audioServiceProvider.notifier)
                                .toggleMute(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: MediaQuery.sizeOf(context).width - 24,
                  child: GameHint(
                    message: _ovenCooked
                        ? 'The meal is ready!'
                        : _trayIsInOven
                        ? 'Stop the timer in the green zone.'
                        : 'Collect ingredients, then prepare the dish at the counter.',
                  ),
                ),

                const Spacer(),
                if (_trayIsInOven && !_isOvenOpen) _buildOvenCookingControls(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Hotspot Helper Widget
  Widget _buildHotspot({
    required Key key,
    required double left,
    required double top,
    required double width,
    required double height,
    required VoidCallback onTap,
    bool isLocked = false,
  }) {
    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: GestureDetector(
        key: key,
        behavior: HitTestBehavior.opaque,
        onTap: () {
          _playSfx(AudioSfx.uiClick);
          onTap();
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _showDebugHitboxes
                ? (isLocked
                      ? Colors.red.withValues(alpha: 0.35)
                      : Colors.green.withValues(alpha: 0.35))
                : Colors.transparent,
            border: _showDebugHitboxes
                ? Border.all(color: isLocked ? Colors.red : Colors.greenAccent)
                : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}
