import 'package:flutter/material.dart';
import '../logic/board_engine.dart';
import 'gem_tile.dart';

typedef Pos = ({int r, int c});

class GemGrid extends StatefulWidget {
  final BoardEngine engine;
  final Set<Pos> matchedCells;
  final Function(Pos from, Pos to) onSwap;
  final bool busy;
  final double cellSize;

  const GemGrid({
    required this.engine,
    required this.onSwap,
    this.matchedCells = const {},
    this.busy = false,
    this.cellSize = 44,
    super.key,
  });

  @override
  State<GemGrid> createState() => _GemGridState();
}

class _GemGridState extends State<GemGrid> {
  Pos? _dragging;
  Offset _dragOffset = Offset.zero;
  Offset _startLocal = Offset.zero;

  // Tile size including GemTile's internal padding
  double get _tileSize => widget.cellSize * 1.08;
  // Grid border padding
  static const double _gridPad = 6.0;

  Pos? _cellAt(Offset local) {
    final c = ((local.dx - _gridPad) / _tileSize).floor();
    final r = ((local.dy - _gridPad) / _tileSize).floor();
    if (r >= 0 && r < widget.engine.rows && c >= 0 && c < widget.engine.cols) {
      return (r: r, c: c);
    }
    return null;
  }

  void _onPanStart(DragStartDetails d) {
    if (widget.busy) return;
    final pos = _cellAt(d.localPosition);
    if (pos == null) return;
    setState(() {
      _dragging = pos;
      _startLocal = d.localPosition;
      _dragOffset = Offset.zero;
    });
  }

  void _onPanUpdate(DragUpdateDetails d) {
    if (_dragging == null) return;
    final raw = d.localPosition - _startLocal;
    // Clamp drag so the gem can move at most 1 cell visually
    final maxD = _tileSize * 0.85;
    setState(() {
      _dragOffset = Offset(
        raw.dx.clamp(-maxD, maxD),
        raw.dy.clamp(-maxD, maxD),
      );
    });
  }

  void _onPanEnd(DragEndDetails d) {
    if (_dragging == null) return;

    final from = _dragging!;
    final dx = _dragOffset.dx;
    final dy = _dragOffset.dy;
    final threshold = widget.cellSize * 0.28;

    Pos? target;
    if (dx.abs() > dy.abs() && dx.abs() > threshold) {
      final nc = from.c + (dx > 0 ? 1 : -1);
      if (nc >= 0 && nc < widget.engine.cols) target = (r: from.r, c: nc);
    } else if (dy.abs() > threshold) {
      final nr = from.r + (dy > 0 ? 1 : -1);
      if (nr >= 0 && nr < widget.engine.rows) target = (r: nr, c: from.c);
    }

    setState(() {
      _dragging = null;
      _dragOffset = Offset.zero;
    });

    if (target != null) widget.onSwap(from, target);
  }

  void _onPanCancel() {
    if (_dragging == null) return;
    setState(() {
      _dragging = null;
      _dragOffset = Offset.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: GestureDetector(
        onPanStart: _onPanStart,
        onPanUpdate: _onPanUpdate,
        onPanEnd: _onPanEnd,
        onPanCancel: _onPanCancel,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFF4F8), Color(0xFFFFE4EF)],
            ),
            border: Border.all(color: const Color(0xFFFFAACC), width: 2.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF69B4).withValues(alpha: 0.30),
                blurRadius: 24,
                spreadRadius: 2,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(_gridPad),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(widget.engine.rows, (r) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(widget.engine.cols, (c) {
                  final cell = widget.engine.board[r][c];
                  final isDragging =
                      _dragging?.r == r && _dragging?.c == c;
                  final isMatched =
                      widget.matchedCells.contains((r: r, c: c));

                  Widget tile = AnimatedOpacity(
                    opacity: isMatched ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 180),
                    child: GemTile(
                      key: ValueKey(
                          'gem_${r}_${c}_${cell?.gemType.name}_${cell?.special?.name}'),
                      cell: cell,
                      isSelected: isDragging,
                      size: widget.cellSize,
                      animate: cell != null,
                    ),
                  );

                  if (isDragging) {
                    tile = Transform.translate(
                      offset: _dragOffset,
                      child: tile,
                    );
                  }

                  return tile;
                }),
              );
            }),
          ),
        ),
      ),
    );
  }
}
