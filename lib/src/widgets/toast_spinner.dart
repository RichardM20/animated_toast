import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// An arc that turns while something is in progress.
class ToastSpinner extends StatefulWidget {
  const ToastSpinner({super.key, required this.color, required this.size});

  final Color color;
  final double size;

  @override
  State<ToastSpinner> createState() => _ToastSpinnerState();
}

class _ToastSpinnerState extends State<ToastSpinner>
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
    return RotationTransition(
      turns: _controller,
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _ArcPainter(widget.color),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 2.0;
    canvas.drawArc(
      (Offset.zero & size).deflate(strokeWidth),
      0,
      1.5 * math.pi,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = strokeWidth,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter oldDelegate) => oldDelegate.color != color;
}
