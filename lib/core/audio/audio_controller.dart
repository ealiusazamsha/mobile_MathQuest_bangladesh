import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../app/providers.dart';

/// Music bed contexts for the adventure.
enum MusicContext {
  splash,
  home,
  map,
  lesson,
  guardian,
  achievements,
  completion,
  silent,
}

/// Single source of truth for music, SFX, and narration.
///
/// Screens must not create their own [AudioPlayer] instances.
class AudioController with WidgetsBindingObserver {
  AudioController(this._ref) {
    WidgetsBinding.instance.addObserver(this);
    _music.onPlayerComplete.listen((_) {
      if (_musicContext != MusicContext.silent &&
          _musicContext != MusicContext.completion) {
        unawaited(_replayMusic());
      }
    });
  }

  final Ref _ref;
  final AudioPlayer _music = AudioPlayer(playerId: 'mq-music');
  final AudioPlayer _sfx = AudioPlayer(playerId: 'mq-sfx');
  final AudioPlayer _voice = AudioPlayer(playerId: 'mq-voice');
  final FlutterTts _tts = FlutterTts();

  MusicContext _musicContext = MusicContext.silent;
  bool _ducked = false;
  bool _disposed = false;
  bool _narrating = false;
  String? _currentVoiceAsset;
  String? _currentCaption;

  bool get isNarrating => _narrating;
  String? get currentCaption => _currentCaption;
  MusicContext get musicContext => _musicContext;

  AppSettings get _settings => _ref.read(appSettingsProvider);

  static String assetFor(MusicContext ctx) {
    switch (ctx) {
      case MusicContext.splash:
        return 'audio/music/splash_loop.wav';
      case MusicContext.home:
        return 'audio/music/home_loop.wav';
      case MusicContext.map:
        return 'audio/music/map_loop.wav';
      case MusicContext.lesson:
        return 'audio/music/lesson_loop.wav';
      case MusicContext.guardian:
        return 'audio/music/guardian_loop.wav';
      case MusicContext.achievements:
        return 'audio/music/achieve_loop.wav';
      case MusicContext.completion:
        return 'audio/music/achieve_loop.wav';
      case MusicContext.silent:
        return '';
    }
  }

  Future<void> setMusicContext(MusicContext context) async {
    if (_disposed) return;
    if (context == _musicContext &&
        context != MusicContext.silent &&
        context != MusicContext.completion) {
      return;
    }
    _musicContext = context;
    if (!_settings.musicEnabled ||
        _settings.musicVolume <= 0 ||
        context == MusicContext.silent) {
      await _music.stop();
      return;
    }
    await _music.stop();
    await _music.setReleaseMode(
      context == MusicContext.completion
          ? ReleaseMode.release
          : ReleaseMode.loop,
    );
    await _music.setVolume(_effectiveMusicVolume());
    await _music.play(AssetSource(assetFor(context)));
  }

  double _effectiveMusicVolume() {
    final base = _settings.musicVolume.clamp(0.0, 1.0);
    if (!_settings.musicEnabled) return 0;
    return _ducked ? base * 0.22 : base;
  }

  Future<void> _replayMusic() async {
    if (_disposed || _musicContext == MusicContext.silent) return;
    if (!_settings.musicEnabled) return;
    await _music.setVolume(_effectiveMusicVolume());
    await _music.play(AssetSource(assetFor(_musicContext)));
  }

  Future<void> applySettings() async {
    if (_disposed) return;
    await _music.setVolume(_effectiveMusicVolume());
    if (!_settings.musicEnabled) {
      await _music.pause();
    } else if (_musicContext != MusicContext.silent) {
      final st = _music.state;
      if (st != PlayerState.playing) {
        await setMusicContext(_musicContext);
      }
    }
  }

  Future<void> playSfx(String asset) async {
    if (_disposed ||
        !_settings.effectsEnabled ||
        _settings.effectsVolume <= 0) {
      return;
    }
    await _sfx.stop();
    await _sfx.setVolume(_settings.effectsVolume.clamp(0.0, 1.0));
    await _sfx.play(AssetSource(asset));
  }

  Future<void> playCorrect() => playSfx('audio/sfx/correct.wav');
  Future<void> playIncorrect() => playSfx('audio/sfx/incorrect.wav');
  Future<void> playReward() => playSfx('audio/sfx/reward.wav');
  Future<void> playTimerSoft() => playSfx('audio/sfx/timer_soft.wav');

  /// Plays bundled voice if present and non-silent; otherwise TTS fallback.
  Future<void> narrate({
    required String caption,
    String? assetPath,
    String languageCode = 'en',
  }) async {
    if (_disposed || !_settings.narrationEnabled) {
      _currentCaption = caption;
      return;
    }
    await stopNarration(restoreMusic: false);
    _narrating = true;
    _currentCaption = caption;
    _currentVoiceAsset = assetPath;
    _ducked = true;
    await _music.setVolume(_effectiveMusicVolume());

    var playedAsset = false;
    // Bangla bundled files are silence stubs until professional recording;
    // prefer on-device TTS while always showing captions.
    final preferTts = languageCode == 'bn';
    if (!preferTts && assetPath != null && assetPath.isNotEmpty) {
      try {
        await _voice.stop();
        await _voice.setVolume(_settings.narrationVolume.clamp(0.0, 1.0));
        await _voice.play(AssetSource(assetPath));
        playedAsset = true;
        // Bangla silence stubs are ~0.25s — treat short files as missing voice.
        await Future<void>.delayed(const Duration(milliseconds: 400));
        if (_voice.state != PlayerState.playing) {
          playedAsset = false;
        }
      } catch (e) {
        debugPrint('Voice asset failed: $e');
        playedAsset = false;
      }
    }

    if (!playedAsset) {
      try {
        await _tts.setLanguage(languageCode == 'bn' ? 'bn-BD' : 'en-US');
        await _tts.setSpeechRate(0.45);
        await _tts.setVolume(_settings.narrationVolume.clamp(0.0, 1.0));
        await _tts.speak(caption);
      } catch (e) {
        debugPrint('TTS unavailable: $e');
      }
    }
  }

  Future<void> stopNarration({bool restoreMusic = true}) async {
    _narrating = false;
    try {
      await _voice.stop();
    } catch (_) {}
    try {
      await _tts.stop();
    } catch (_) {}
    if (restoreMusic) {
      _ducked = false;
      await _music.setVolume(_effectiveMusicVolume());
    }
  }

  Future<void> skipNarration() => stopNarration(restoreMusic: true);

  Future<void> replayNarration() async {
    final caption = _currentCaption;
    if (caption == null) return;
    await narrate(
      caption: caption,
      assetPath: _currentVoiceAsset,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_disposed) return;
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        unawaited(_music.pause());
        unawaited(stopNarration(restoreMusic: false));
      case AppLifecycleState.resumed:
        if (_settings.musicEnabled && _musicContext != MusicContext.silent) {
          unawaited(_music.resume());
          unawaited(_music.setVolume(_effectiveMusicVolume()));
        }
    }
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    await stopNarration(restoreMusic: false);
    await _music.stop();
    await _sfx.stop();
    await _music.dispose();
    await _sfx.dispose();
    await _voice.dispose();
  }
}

final audioControllerProvider = Provider<AudioController>((ref) {
  final c = AudioController(ref);
  ref.onDispose(() => c.dispose());
  ref.listen(appSettingsProvider, (_, __) {
    unawaited(c.applySettings());
  });
  return c;
});
