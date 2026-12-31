import 'dart:async';
import 'dart:math' as math;

import 'package:animated_toast/src/models/toast_start_of.dart';
import 'package:flutter/widgets.dart';

/// Slides a toast in and out of the screen.
class ToastAnimationController {
  ToastAnimationController({
    required TickerProvider vsync,
    required Duration duration,
  }) : _controller = AnimationController(vsync: vsync, duration: duration) {
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
  }

  /// The pause between the end of the entry and the expansion of the toast.
  static const Duration _expansionDelay = Duration(milliseconds: 100);

  final AnimationController _controller;
  late final CurvedAnimation _curve;
  Timer? _expansionTimer;

  /// The least distance that a toast travels, as a multiple of its own size.
  static const double _minTravel = 5;

  /// Returns the offset of a toast, as a multiple of its own size.
  ///
  /// A toast of the given [width] that enters from [startOf] starts out of a
  /// screen that is [screenWidth] wide.
  Animation<Offset> slide({
    required AnimatedToastStartOf startOf,
    required double width,
    required double screenWidth,
  }) {
    // The toast is centered, so its near edge must cross half of the screen and
    // half of the toast.
    final horizontal = math.max(_minTravel, (screenWidth / width + 1) / 2);
    final hidden = switch (startOf) {
      AnimatedToastStartOf.top => const Offset(0, -_minTravel),
      AnimatedToastStartOf.bottom => const Offset(0, _minTravel),
      AnimatedToastStartOf.left => Offset(-horizontal, 0),
      AnimatedToastStartOf.right => Offset(horizontal, 0),
    };
    return Tween<Offset>(begin: hidden, end: Offset.zero).animate(_curve);
  }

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
