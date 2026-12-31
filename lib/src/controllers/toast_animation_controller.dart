import 'dart:async';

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

  /// Returns the offset of a toast that enters from [startOf].
  ///
  /// The offset is a multiple of the size of what slides: the toast itself if it
  /// moves vertically, and the full width of the screen if it moves sideways.
  Animation<Offset> slide(AnimatedToastStartOf startOf) {
    final hidden = switch (startOf) {
      AnimatedToastStartOf.top => const Offset(0, -5),
      AnimatedToastStartOf.bottom => const Offset(0, 5),
      AnimatedToastStartOf.left => const Offset(-1.2, 0),
      AnimatedToastStartOf.right => const Offset(1.2, 0),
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
    cancelExpansion();
    _controller.reverse().whenComplete(onExited);
  }

  /// Keeps a toast that is leaving some other way from expanding.
  void cancelExpansion() => _expansionTimer?.cancel();

  void dispose() {
    _expansionTimer?.cancel();
    _curve.dispose();
    _controller.dispose();
  }
}
