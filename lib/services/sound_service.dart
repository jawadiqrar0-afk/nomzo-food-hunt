import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

enum SfxType {
  tap,
  coin,
  hint,
  found,
  chestOpen,
  hit,
  damage,
  win,
  lose,
  levelUp,
}

class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  final Map<SfxType, String> _assetMap = {
    SfxType.tap: 'audio/tap.wav',
    SfxType.coin: 'audio/coin.wav',
    SfxType.hint: 'audio/hint.wav',
    SfxType.found: 'audio/found.wav',
    SfxType.chestOpen: 'audio/chest_open.wav',
    SfxType.hit: 'audio/hit.wav',
    SfxType.damage: 'audio/damage.wav',
    SfxType.win: 'audio/win.wav',
    SfxType.lose: 'audio/lose.wav',
    SfxType.levelUp: 'audio/level_up.wav',
  };

  AudioPlayer? _player;
  bool soundEnabled = true;
  bool vibrationEnabled = true;
  bool disabledForTesting = false;

  Future<void> play(SfxType type) async {
    if (vibrationEnabled && !disabledForTesting) {
      try {
        switch (type) {
          case SfxType.hit:
          case SfxType.damage:
          case SfxType.chestOpen:
            HapticFeedback.mediumImpact();
          case SfxType.win:
          case SfxType.levelUp:
            HapticFeedback.heavyImpact();
          default:
            HapticFeedback.lightImpact();
        }
      } catch (_) {}
    }

    if (!soundEnabled || disabledForTesting) return;
    final assetPath = _assetMap[type];
    if (assetPath == null) return;

    try {
      _player ??= AudioPlayer();
      await _player!.stop();
      await _player!.play(AssetSource(assetPath));
    } catch (_) {
      // Gracefully ignore audio errors on headless/test devices
    }
  }

  Future<void> dispose() async {
    try {
      await _player?.dispose();
    } catch (_) {}
    _player = null;
  }
}
