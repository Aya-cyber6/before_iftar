import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local/database_helper.dart';
import '../logic/game_controller.dart';
import 'audio_manifest.dart';

class AudioService extends StateNotifier<bool> with WidgetsBindingObserver {
  AudioService() : super(false) {
    WidgetsBinding.instance.addObserver(this);
    _ready = _restoreMuteSetting();
  }

  late final Future<void> _ready;
  static final AudioContext _sharedAudioContext = AudioContextConfig(
    focus: AudioContextConfigFocus.mixWithOthers,
  ).build();
  final AudioPlayer _bgmPlayer = AudioPlayer();
  final Map<AudioSfx, AudioPool> _sfxPools = {};
  final Set<StopFunction> _activeSfxStops = {};
  final Set<String> _missingAssets = {};
  AudioBgm? _currentBgm;
  bool _resumeBgmOnLifecycle = false;
  bool _isDisposed = false;
  int _bgmRequest = 0;

  Future<void> playBgm(AudioBgm track) async {
    await _ready;
    if (_isDisposed) return;
    if (_currentBgm == track && _bgmPlayer.state == PlayerState.playing) {
      return;
    }
    _currentBgm = track;
    final request = ++_bgmRequest;
    if (state || !await _assetExists(track.assetPath)) {
      return;
    }

    try {
      await _bgmPlayer.stop();
      if (request != _bgmRequest || state) return;
      await _bgmPlayer.setAudioContext(_sharedAudioContext);
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.setSource(AssetSource(track.assetPath));
      await _bgmPlayer.resume();
    } on Object catch (error, stackTrace) {
      _logFailure('BGM ${track.assetPath}', error, stackTrace);
    }
  }

  Future<void> stopBgm() async {
    if (_isDisposed) return;
    _currentBgm = null;
    final request = ++_bgmRequest;
    await _ready;
    if (_isDisposed || request != _bgmRequest) return;

    try {
      await _bgmPlayer.stop();
    } on Object catch (error, stackTrace) {
      _logFailure('stop BGM', error, stackTrace);
    }
  }

  Future<void> playSfx(AudioSfx sound) async {
    await _ready;
    if (_isDisposed) return;
    if (state || !await _assetExists(sound.assetPath)) {
      return;
    }
    if (_isDisposed) return;

    try {
      var pool = _sfxPools[sound];
      if (pool == null) {
        pool = await AudioPool.create(
          source: AssetSource(sound.assetPath),
          minPlayers: 1,
          maxPlayers: 4,
          playerMode: PlayerMode.lowLatency,
          audioContext: _sharedAudioContext,
        );
        if (_isDisposed || state) {
          await pool.dispose();
          return;
        }
        _sfxPools[sound] = pool;
      }

      final stop = await pool.start();
      _activeSfxStops.add(stop);
      Timer(sound.poolReleaseDelay, () {
        unawaited(_stopSfx(stop, sound));
      });
    } on Object catch (error, stackTrace) {
      _logFailure('SFX ${sound.assetPath}', error, stackTrace);
    }
  }

  Future<void> playSfxTwice(AudioSfx sound) async {
    await playSfx(sound);
    await Future<void>.delayed(
      sound.poolReleaseDelay + const Duration(milliseconds: 100),
    );
    await playSfx(sound);
  }

  Future<void> toggleMute() async {
    await _ready;
    if (_isDisposed) return;
    state = !state;
    try {
      await DatabaseHelper.instance.setAudioMuted(state);
    } on Object catch (error, stackTrace) {
      _logFailure('save mute preference', error, stackTrace);
    }
    if (_isDisposed) return;

    if (state) {
      _bgmRequest++;
      try {
        await _bgmPlayer.stop();
      } on Object catch (error, stackTrace) {
        _logFailure('stop BGM while muted', error, stackTrace);
      }
      await _disposeSfxPools();
    } else {
      final track = _currentBgm;
      if (track != null) unawaited(playBgm(track));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _resumeBgmOnLifecycle =
          _resumeBgmOnLifecycle ||
          (!this.state && _bgmPlayer.state == PlayerState.playing);
      unawaited(_stopActiveSfx());
      if (_resumeBgmOnLifecycle) {
        unawaited(
          _bgmPlayer.pause().catchError((Object error, StackTrace stackTrace) {
            _logFailure('pause BGM', error, stackTrace);
          }),
        );
      }
    } else if (state == AppLifecycleState.resumed &&
        _resumeBgmOnLifecycle &&
        !this.state) {
      _resumeBgmOnLifecycle = false;
      unawaited(
        _bgmPlayer.resume().catchError((Object error, StackTrace stackTrace) {
          _logFailure('resume BGM', error, stackTrace);
        }),
      );
    }
  }

  Future<void> _restoreMuteSetting() async {
    try {
      final isMuted = await DatabaseHelper.instance.isAudioMuted();
      if (!_isDisposed) state = isMuted;
    } on Object catch (error, stackTrace) {
      _logFailure('load mute preference', error, stackTrace);
    }
  }

  Future<bool> _assetExists(String path) async {
    final bundlePath = 'assets/$path';
    try {
      await rootBundle.load(bundlePath);
      return true;
    } on Object catch (error, stackTrace) {
      if (_missingAssets.add(bundlePath)) {
        _logFailure('audio asset unavailable: $bundlePath', error, stackTrace);
      }
      return false;
    }
  }

  Future<void> _disposeSfxPools() async {
    final pools = _sfxPools.values.toList();
    _sfxPools.clear();
    for (final pool in pools) {
      try {
        await pool.dispose();
      } on Object catch (error, stackTrace) {
        _logFailure('dispose SFX pool', error, stackTrace);
      }
    }
  }

  Future<void> _stopActiveSfx() async {
    for (final stop in _activeSfxStops.toList()) {
      await _stopSfx(stop, null);
    }
  }

  Future<void> _stopSfx(StopFunction stop, AudioSfx? sound) async {
    _activeSfxStops.remove(stop);
    try {
      await stop();
    } on Object catch (error, stackTrace) {
      _logFailure(
        'stop SFX${sound == null ? '' : ' ${sound.assetPath}'}',
        error,
        stackTrace,
      );
    }
  }

  void _logFailure(String action, Object error, StackTrace stackTrace) {
    debugPrint('[AudioService] $action failed: $error');
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_disposeSfxPools());
    unawaited(
      _bgmPlayer.dispose().catchError((Object error, StackTrace stackTrace) {
        _logFailure('dispose BGM player', error, stackTrace);
      }),
    );
    super.dispose();
  }
}

final audioServiceProvider = StateNotifierProvider<AudioService, bool>((ref) {
  final service = AudioService();
  ref.listen<GameState>(gameProvider, (previous, next) {
    if (previous != null &&
        previous.inventory.isEmpty &&
        next.inventory.isNotEmpty) {
      unawaited(service.stopBgm());
    }
  });
  return service;
});
