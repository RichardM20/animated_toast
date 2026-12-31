import 'dart:async';

import 'package:flutter/foundation.dart';

/// Counts down the time that a toast stays, except while something holds it.
class ToastCountdown {
  ToastCountdown({required this.onDone});

  final VoidCallback onDone;
  final Set<Object> _holds = {};
  Duration? _duration;
  Timer? _timer;

  /// Counts [duration] from now, or stops counting if it is null.
  void start(Duration? duration) {
    _duration = duration;
    _restart();
  }

  /// Stops the count until [release] is called with the same [reason].
  void hold(Object reason) {
    _holds.add(reason);
    _timer?.cancel();
  }

  /// Ends a [hold]. The count starts again once nothing else holds it.
  void release(Object reason) {
    if (_holds.remove(reason)) _restart();
  }

  /// Stops counting for good.
  void cancel() {
    _duration = null;
    _timer?.cancel();
  }

  void _restart() {
    _timer?.cancel();
    final duration = _duration;
    if (duration != null && _holds.isEmpty) _timer = Timer(duration, onDone);
  }
}
