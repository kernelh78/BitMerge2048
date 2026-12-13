import 'dart:math';
import 'package:flutter/material.dart';
import '../game/game_state.dart';

/// 합쳐진 자리에서 튀는 불꽃. 콤보 배율이 높을수록 많이, 멀리 튄다.
class MergeBurst extends StatefulWidget {
  final GameState state;
  final double cellSize;
  final List<Color> colors;

  const MergeBurst({
    super.key,
    required this.state,
    required this.cellSize,
    required this.colors,
  });

  @override
  State<MergeBurst> createState() => _MergeBurstState();
}

class _MergeBurstState extends State<MergeBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  final _rng = Random();
  List<_Spark> _sparks = const [];

  @override
  void initState() {
    super.initState();
    _ctrl.value = 1; // 처음에는 아무것도 그리지 않음
  }

  @override
  void didUpdateWidget(MergeBurst old) {
    super.didUpdateWidget(old);
    if (identical(old.state, widget.state)) return;
    final merged = widget.state.mergedTiles;
    if (merged.isEmpty) {
      _ctrl.value = 1;
      return;
    }
    final level = widget.state.multiplier;
    final center = widget.cellSize / 2;
    _sparks = [
      for (final tile in merged)
        for (int i = 0; i < 4 + level * 2; i++)
          _Spark(
            origin: Offset(
              tile.col * widget.cellSize + center,
              tile.row * widget.cellSize + center,
            ),
            angle: _rng.nextDouble() * 2 * pi,
            distance: widget.cellSize *
                (0.5 + _rng.nextDouble() * (0.2 + level * 0.12)),
            radius: 1.5 + _rng.nextDouble() * (1 + level * 0.4),
            color: widget.colors[_rng.nextInt(widget.colors.length)],
          ),
    ];
    _ctrl.forward(from: 0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(painter: _BurstPainter(_ctrl, _sparks)),
      ),
    );
  }
}

class _Spark {
  final Offset origin;
  final double angle;
  final double distance;
  final double radius;
  final Color color;

  const _Spark({
    required this.origin,
    required this.angle,
    required this.distance,
    required this.radius,
    required this.color,
  });
}

class _BurstPainter extends CustomPainter {
  final Animation<double> progress;
  final List<_Spark> sparks;

  _BurstPainter(this.progress, this.sparks) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t >= 1) return;
    final travel = Curves.easeOutCubic.transform(t);
    final paint = Paint();
    for (final s in sparks) {
      paint.color = s.color.withValues(alpha: 1 - t);
      canvas.drawCircle(
        s.origin + Offset.fromDirection(s.angle, s.distance * travel),
        s.radius * (1 - t * 0.5),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.sparks != sparks;
}
