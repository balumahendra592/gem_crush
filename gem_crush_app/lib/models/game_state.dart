import 'gem_type.dart';
import 'level.dart';

class GameState {
  // Session state — resets on app restart
  int currentLevel = 1;
  int lives = 5;

  // Level state — resets each level start
  int score = 0;
  int movesLeft = 20;
  Map<GemType, int> targets = {};
  Map<GemType, int> collected = {};
  int combo = 0;

  bool get levelComplete =>
      targets.entries.every((e) => (collected[e.key] ?? 0) >= e.value);

  bool get outOfMoves => movesLeft <= 0;

  int get progressPercent {
    final total = targets.values.fold(0, (a, b) => a + b);
    final done = collected.values.fold(0, (a, b) => a + b);
    if (total == 0) return 0;
    return ((done / total) * 100).clamp(0, 100).round();
  }

  void startLevel(Level level) {
    score = 0;
    movesLeft = level.moves;
    targets = Map.from(level.targets);
    collected = {};
    combo = 0;
  }

  void recordMatch(List<GemType> gems, {bool isChain = false}) {
    if (isChain) {
      combo++;
    } else {
      combo = 0;
    }
    final baseScore = gems.length * 30;
    final comboBonus = combo * 10;
    score += baseScore + comboBonus;
    for (final gem in gems) {
      collected[gem] = (collected[gem] ?? 0) + 1;
    }
  }

  void useMove() => movesLeft--;

  void loseLife() => lives = (lives - 1).clamp(0, 5);

  void gainLife() => lives = (lives + 1).clamp(0, 5);
}
