import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;

class AudioService {
  static final AudioService _instance = AudioService._();
  static AudioService get instance => _instance;
  AudioService._();

  // Separate player per sound so overlapping matches don't cut each other off
  final _players = <String, AudioPlayer>{
    'match':     AudioPlayer(),
    'match_big': AudioPlayer(),
    'win':       AudioPlayer(),
    'fail':      AudioPlayer(),
  };

  bool soundEnabled = true;

  Future<void> init() async {
    try {
      for (final p in _players.values) {
        await p.setReleaseMode(ReleaseMode.stop);
      }
      // Pre-cache on mobile only — web browsers block audio until user gesture
      if (!kIsWeb) {
        await AudioCache.instance.loadAll([
          'sounds/match.mp3',
          'sounds/match_big.mp3',
          'sounds/win.mp3',
          'sounds/fail.mp3',
        ]);
      }
    } catch (e) {
      debugPrint('AudioService init error: $e');
    }
  }

  Future<void> playMatch({bool big = false}) =>
      _play(big ? 'match_big' : 'match', big ? 'match_big.mp3' : 'match.mp3');
  Future<void> playWin()  => _play('win',  'win.mp3');
  Future<void> playFail() => _play('fail', 'fail.mp3');

  Future<void> _play(String key, String file) async {
    if (!soundEnabled) return;
    try {
      final player = _players[key]!;
      // play() handles stop + restart internally in audioplayers 5.x
      await player.play(AssetSource('sounds/$file'));
    } catch (e) {
      debugPrint('AudioService [$file] error: $e');
    }
  }

  void dispose() {
    for (final p in _players.values) {
      p.dispose();
    }
  }
}
