import 'dart:math';
import '../models/board_cell.dart';
import '../models/gem_type.dart';
import '../models/special_type.dart';

typedef Pos = ({int r, int c});

class SpecialCreation {
  final SpecialType type;
  final Pos pos;
  const SpecialCreation(this.type, this.pos);
}

class BoardEngine {
  final int rows;
  final int cols;
  final int gemTypes;
  late List<List<BoardCell?>> board;
  final _rand = Random();

  BoardEngine({this.rows = 8, this.cols = 8, this.gemTypes = 5}) {
    _init();
  }

  void _init() {
    board = _freshBoard();
    int attempts = 0;
    while (findMatches().isNotEmpty && attempts < 100) {
      board = _freshBoard();
      attempts++;
    }
  }

  List<List<BoardCell?>> _freshBoard() =>
      List.generate(rows, (_) => List.generate(cols, (_) => _randCell()));

  BoardCell _randCell() {
    final available = GemType.values.take(gemTypes).toList();
    return BoardCell(available[_rand.nextInt(available.length)]);
  }

  // ── Swap ──────────────────────────────────────────────────────────────────

  /// Returns matches if swap is valid, empty if invalid. Does NOT activate specials.
  List<Pos> trySwap(int r1, int c1, int r2, int c2) {
    _swap(r1, c1, r2, c2);
    final matches = findMatches();
    if (matches.isEmpty) _swap(r1, c1, r2, c2);
    return matches;
  }

  void _swap(int r1, int c1, int r2, int c2) {
    final tmp = board[r1][c1];
    board[r1][c1] = board[r2][c2];
    board[r2][c2] = tmp;
  }

  // ── Match Detection ────────────────────────────────────────────────────────

  List<Pos> findMatches() {
    final matched = <Pos>{};

    // Horizontal
    for (int r = 0; r < rows; r++) {
      int start = 0;
      while (start < cols) {
        int end = start + 1;
        while (end < cols &&
            board[r][end] != null &&
            board[r][start] != null &&
            board[r][end]!.gemType == board[r][start]!.gemType) {
          end++;
        }
        if (end - start >= 3) {
          for (int c = start; c < end; c++) matched.add((r: r, c: c));
        }
        start = end;
      }
    }

    // Vertical
    for (int c = 0; c < cols; c++) {
      int start = 0;
      while (start < rows) {
        int end = start + 1;
        while (end < rows &&
            board[end][c] != null &&
            board[start][c] != null &&
            board[end][c]!.gemType == board[start][c]!.gemType) {
          end++;
        }
        if (end - start >= 3) {
          for (int r = start; r < end; r++) matched.add((r: r, c: c));
        }
        start = end;
      }
    }

    return matched.toList();
  }

  // ── Special Creation Detection ─────────────────────────────────────────────

  /// Call BEFORE clearAndRefill. Returns what special to place and where.
  SpecialCreation? detectSpecial(List<Pos> matches, Pos swapA, Pos swapB) {
    if (matches.length >= 6) {
      return SpecialCreation(SpecialType.disco, swapA);
    }

    // Find all horizontal and vertical runs in the match set
    final hRuns = _findRuns(matches, horizontal: true);
    final vRuns = _findRuns(matches, horizontal: false);

    // Check for cross (L or T) — a pos in both an H and V run
    for (final hr in hRuns) {
      for (final vr in vRuns) {
        final cross = hr.toSet().intersection(vr.toSet());
        if (cross.isNotEmpty) {
          final crossPos = cross.first;
          if (hr.length >= 4 || vr.length >= 4) {
            return SpecialCreation(SpecialType.lightning, crossPos);
          }
          return SpecialCreation(SpecialType.meteor, crossPos);
        }
      }
    }

    // Single long run
    for (final run in [...hRuns, ...vRuns]) {
      if (run.length >= 5) {
        return SpecialCreation(SpecialType.rainbow, _bestPos(run, swapA, swapB));
      }
      if (run.length == 4) {
        final isH = hRuns.contains(run);
        final type = isH ? SpecialType.rocketH : SpecialType.rocketV;
        return SpecialCreation(type, _bestPos(run, swapA, swapB));
      }
    }

    // Magic Heart: 2×2 square of hearts
    for (final pos in matches) {
      if (_is2x2HeartSquare(pos, matches)) {
        return SpecialCreation(SpecialType.magicHeart, pos);
      }
    }

    return null;
  }

  List<List<Pos>> _findRuns(List<Pos> matches, {required bool horizontal}) {
    final matchSet = matches.toSet();
    final visited = <Pos>{};
    final runs = <List<Pos>>[];

    for (final pos in matches) {
      if (visited.contains(pos)) continue;
      final run = <Pos>[pos];
      visited.add(pos);

      if (horizontal) {
        // Extend left
        var c = pos.c - 1;
        while (c >= 0 && matchSet.contains((r: pos.r, c: c))) {
          run.insert(0, (r: pos.r, c: c));
          visited.add((r: pos.r, c: c));
          c--;
        }
        // Extend right
        c = pos.c + 1;
        while (c < cols && matchSet.contains((r: pos.r, c: c))) {
          run.add((r: pos.r, c: c));
          visited.add((r: pos.r, c: c));
          c++;
        }
      } else {
        // Extend up
        var r = pos.r - 1;
        while (r >= 0 && matchSet.contains((r: r, c: pos.c))) {
          run.insert(0, (r: r, c: pos.c));
          visited.add((r: r, c: pos.c));
          r--;
        }
        // Extend down
        r = pos.r + 1;
        while (r < rows && matchSet.contains((r: r, c: pos.c))) {
          run.add((r: r, c: pos.c));
          visited.add((r: r, c: pos.c));
          r++;
        }
      }

      if (run.length >= 3) runs.add(run);
    }
    return runs;
  }

  // Prefer placing special at the swap position
  Pos _bestPos(List<Pos> run, Pos a, Pos b) {
    if (run.contains(a)) return a;
    if (run.contains(b)) return b;
    return run[run.length ~/ 2];
  }

  bool _is2x2HeartSquare(Pos p, List<Pos> matches) {
    final matchSet = matches.toSet();
    if (board[p.r][p.c]?.gemType != GemType.heart) return false;
    for (final dr in [0, -1]) {
      for (final dc in [0, -1]) {
        final corners = [
          (r: p.r + dr,     c: p.c + dc),
          (r: p.r + dr + 1, c: p.c + dc),
          (r: p.r + dr,     c: p.c + dc + 1),
          (r: p.r + dr + 1, c: p.c + dc + 1),
        ];
        if (corners.every((c) =>
            c.r >= 0 && c.r < rows && c.c >= 0 && c.c < cols &&
            matchSet.contains(c))) {
          return true;
        }
      }
    }
    return false;
  }

  // ── Place Special After Clear ──────────────────────────────────────────────

  void placeSpecial(SpecialCreation creation) {
    final r = creation.pos.r;
    final c = creation.pos.c;
    if (board[r][c] == null) {
      // Cell was cleared; fill with a gem + special
      final cell = _randCell().withSpecial(creation.type);
      board[r][c] = cell;
    } else {
      board[r][c] = board[r][c]!.withSpecial(creation.type);
    }
  }

  // ── Special Activation ────────────────────────────────────────────────────

  /// Activate the special at [specialPos] targeting [targetPos].
  /// Returns all positions to clear (does NOT clear them).
  Set<Pos> activateSpecial(Pos specialPos, Pos targetPos) {
    final cell = board[specialPos.r][specialPos.c];
    if (cell == null || !cell.isSpecial) return {};

    switch (cell.special!) {
      case SpecialType.rainbow:
        final color = board[targetPos.r][targetPos.c]?.gemType ?? cell.gemType;
        return _allOfColor(color)..add(specialPos);

      case SpecialType.disco:
        final all = <Pos>{};
        for (int r = 0; r < rows; r++) {
          for (int c = 0; c < cols; c++) {
            all.add((r: r, c: c));
          }
        }
        return all;

      case SpecialType.rocketH:
        final cells = <Pos>{};
        for (int c = 0; c < cols; c++) cells.add((r: specialPos.r, c: c));
        return cells;

      case SpecialType.rocketV:
        final cells = <Pos>{};
        for (int r = 0; r < rows; r++) cells.add((r: r, c: specialPos.c));
        return cells;

      case SpecialType.lightning:
        return _chainLightning(specialPos, 8);

      case SpecialType.meteor:
        return _areaAround(specialPos, 2); // 5×5

      case SpecialType.magicHeart:
        return _convertNeighborsToHeart(specialPos);
    }
  }

  Set<Pos> _allOfColor(GemType type) {
    final result = <Pos>{};
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (board[r][c]?.gemType == type) result.add((r: r, c: c));
      }
    }
    return result;
  }

  Set<Pos> _chainLightning(Pos start, int count) {
    final result = <Pos>{start};
    final all = <Pos>[];
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (board[r][c] != null) all.add((r: r, c: c));
      }
    }
    all.shuffle(_rand);
    for (final pos in all) {
      if (result.length >= count) break;
      result.add(pos);
    }
    return result;
  }

  Set<Pos> _areaAround(Pos center, int radius) {
    final result = <Pos>{};
    for (int dr = -radius; dr <= radius; dr++) {
      for (int dc = -radius; dc <= radius; dc++) {
        final r = center.r + dr;
        final c = center.c + dc;
        if (r >= 0 && r < rows && c >= 0 && c < cols) {
          result.add((r: r, c: c));
        }
      }
    }
    return result;
  }

  Set<Pos> _convertNeighborsToHeart(Pos center) {
    // Converts neighbors to heartRed; returns special pos for removal only
    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        final r = center.r + dr;
        final c = center.c + dc;
        if (r >= 0 && r < rows && c >= 0 && c < cols && board[r][c] != null) {
          board[r][c] = BoardCell(GemType.heart);
        }
      }
    }
    return {center}; // only remove the special itself
  }

  // ── Clear + Gravity + Fill ─────────────────────────────────────────────────

  Map<GemType, int> clearAndRefill(List<Pos> matches) {
    final collected = <GemType, int>{};
    for (final m in matches) {
      final t = board[m.r][m.c]?.gemType;
      if (t != null) {
        collected[t] = (collected[t] ?? 0) + 1;
        board[m.r][m.c] = null;
      }
    }
    _applyGravity();
    _fillFromTop();
    return collected;
  }

  void _applyGravity() {
    for (int c = 0; c < cols; c++) {
      int writeRow = rows - 1;
      for (int r = rows - 1; r >= 0; r--) {
        if (board[r][c] != null) {
          board[writeRow][c] = board[r][c];
          if (writeRow != r) board[r][c] = null;
          writeRow--;
        }
      }
      while (writeRow >= 0) {
        board[writeRow][c] = null;
        writeRow--;
      }
    }
  }

  void _fillFromTop() {
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (board[r][c] == null) board[r][c] = _randCell();
      }
    }
  }

  // ── Valid Move Check ───────────────────────────────────────────────────────

  bool hasAnyValidMove() {
    // A cell with a special is always a valid move
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (board[r][c]?.isSpecial == true) return true;
      }
    }
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (c < cols - 1) {
          _swap(r, c, r, c + 1);
          final m = findMatches();
          _swap(r, c, r, c + 1);
          if (m.isNotEmpty) return true;
        }
        if (r < rows - 1) {
          _swap(r, c, r + 1, c);
          final m = findMatches();
          _swap(r, c, r + 1, c);
          if (m.isNotEmpty) return true;
        }
      }
    }
    return false;
  }
}
