import 'dart:math' as math;

import 'package:flutter/material.dart';

/// App-wide loading spinner: a blue Pac-Man chomping through a row of dots.
class PacmanLoader extends StatefulWidget {
  /// Height of the Pac-Man; the whole loader is about 2.4x as wide.
  final double size;
  final Color color;

  const PacmanLoader({
    super.key,
    this.size = 40,
    this.color = const Color(0xFF2F6BFF),
  });

  @override
  State<PacmanLoader> createState() => _PacmanLoaderState();
}

class _PacmanLoaderState extends State<PacmanLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size * 2.4,
          height: widget.size,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => CustomPaint(
              painter: _PacmanPainter(_controller.value, widget.color),
            ),
          ),
        ),
      ),
    );
  }
}

class _PacmanPainter extends CustomPainter {
  final double t; // 0..1, one dot-spacing per cycle
  final Color color;

  _PacmanPainter(this.t, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height / 2;
    final paint = Paint()..color = color;

    // Mouth: opens and closes once per cycle.
    final open = (math.sin(t * 2 * math.pi) + 1) / 2; // 0..1
    final mouth = 0.04 + open * 0.62; // radians each side of the x-axis
    canvas.drawArc(
      Rect.fromCircle(center: Offset(r, r), radius: r),
      mouth,
      2 * math.pi - 2 * mouth,
      true,
      paint,
    );

    // Dots slide left; the one reaching Pac-Man's mouth is "eaten" (shrinks).
    final spacing = size.height * 0.7;
    final dotR = size.height * 0.09;
    final first = r * 2 + spacing * 0.4;
    for (var i = 0; i < 4; i++) {
      final x = first + i * spacing - t * spacing;
      if (x > size.width) continue;
      final near = ((x - r * 1.6) / spacing).clamp(0.0, 1.0);
      if (x < r) continue;
      canvas.drawCircle(Offset(x, r), dotR * near.clamp(0.3, 1.0), paint);
    }
  }

  @override
  bool shouldRepaint(_PacmanPainter old) => old.t != t || old.color != color;
}
