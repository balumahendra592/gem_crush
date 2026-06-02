import 'gem_type.dart';

class Level {
  final int number;
  final int moves;
  final int rows;
  final int cols;
  final int gemTypes;
  final Map<GemType, int> targets;
  final int scoreGoal;

  const Level({
    required this.number,
    required this.moves,
    this.rows = 8,
    this.cols = 8,
    this.gemTypes = 5,
    required this.targets,
    required this.scoreGoal,
  });

  int starsForScore(int score) {
    if (score >= scoreGoal) return 3;
    if (score >= (scoreGoal * 0.7).toInt()) return 2;
    return 1;
  }
}
