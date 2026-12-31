import 'dart:async';

import 'package:animated_toast/src/models/toast_start_of.dart';
import 'package:flutter/widgets.dart';

/// Slides a toast in and out of the screen.
class ToastAnimationController {
  ToastAnimationController({
    required TickerProvider vsync,
    required Duration duration,
    required AnimatedToastStartOf startOf,
  }) : _controller = AnimationController(vsync: vsync, duration: duration) {
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    position = Tween<Offset>(
      begin: _hiddenOffset(startOf),
      end: Offset.zero,
    ).animate(_curve);
  }

  /// The pause between the end of the entry and the expansion of the toast.
  static const Duration _expansionDelay = Duration(milliseconds: 100);

  final AnimationController _controller;
  late final CurvedAnimation _curve;
  Timer? _expansionTimer;

  /// The offset of the toast, as a multiple of its own size.
  late final Animation<Offset> position;

  static Offset _hiddenOffset(AnimatedToastStartOf startOf) =>
      switch (startOf) {
        AnimatedToastStartOf.top => const Offset(0, -5),
        AnimatedToastStartOf.bottom => const Offset(0, 5),
        AnimatedToastStartOf.left => const Offset(-5, 0),
        AnimatedToastStartOf.right => const Offset(5, 0),
      };

  /// Slides the toast in.
  ///
  /// Calls [onEntered] when it arrives and [onExpand] a moment later. Neither is
  /// called if the toast starts to leave first.
  void enter({
    required VoidCallback onEntered,
    required VoidCallback onExpand,
  }) {
    _controller.forward().whenComplete(() {
      _expansionTimer = Timer(_expansionDelay, onExpand);
      onEntered();
    });
  }

  /// Slides the toast out from wherever it is, then calls [onExited].
  void exit({required VoidCallback onExited}) {
    _expansionTimer?.cancel();
    _controller.reverse().whenComplete(onExited);
  }

  void dispose() {
    _expansionTimer?.cancel();
    _curve.dispose();
    _controller.dispose();
  }
}
