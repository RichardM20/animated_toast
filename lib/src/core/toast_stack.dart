import 'dart:math' as math;

import 'package:animated_toast/src/core/toast_entry.dart';
import 'package:animated_toast/src/utils/safe_screen.dart';
import 'package:flutter/widgets.dart';

/// Gives each toast at one edge of an overlay its place, and makes the rest wait.
class ToastStack extends ChangeNotifier {
  ToastStack._(this._overlay);

  static final Expando<Map<bool, ToastStack>> _stacks = Expando();

  /// Returns the stack at the top or at the bottom of [overlay].
  static ToastStack of(OverlayState overlay, {required bool isAtTop}) {
    final stacks = _stacks[overlay] ??= {};
    return stacks[isAtTop] ??= ToastStack._(overlay);
  }

  final OverlayState _overlay;
  final List<_Place> _visible = [];
  final List<_Place> _waiting = [];

  /// The least free height that a toast needs to take a place, which grows with
  /// the text size.
  static const double _minRoom = 84;

  /// Shows [entry] with [present] as soon as fewer than [maxVisible] toasts are
  /// on screen and another one fits.
  void add(
    ToastEntry entry, {
    required int maxVisible,
    required double gap,
    required double margin,
    required VoidCallback present,
  }) {
    entry.addGoneListener(
      ({required overlayGone}) => _remove(entry, overlayGone: overlayGone),
    );
    _waiting.add(_Place(entry, maxVisible, gap, margin, present));
    _fill();
  }

  /// Returns how far from its usual place [entry] rests, to leave room for the
  /// toasts that came before.
  double offsetOf(ToastEntry entry) {
    var offset = 0.0;
    for (final place in _visible) {
      if (place.entry == entry) return offset;
      offset += (place.height ?? 0) + place.gap;
    }
    return 0;
  }

  /// Records the [height] that [entry] takes on screen, without its margins.
  void setHeight(ToastEntry entry, double height) {
    final index = _visible.indexWhere((place) => place.entry == entry);
    if (index == -1) return;
    if (_visible[index].height != height) {
      _visible[index].height = height;
      notifyListeners();
    }
    _fill();
  }

  void _fill() {
    while (_waiting.isNotEmpty &&
        _visible.length < _waiting.first.maxVisible &&
        _hasRoom) {
      final place = _waiting.removeAt(0);
      _visible.add(place);
      place.present();
    }
  }

  /// Whether another toast fits on screen.
  ///
  /// The height of a toast is known one frame after it takes its place, so the
  /// next one waits until then.
  bool get _hasRoom {
    if (_visible.isEmpty) return true;
    var used = 0.0;
    for (final place in _visible) {
      final height = place.height;
      if (height == null) return false;
      used += height + place.gap;
    }
    final context = _overlay.context;
    final next = math.max(
      MediaQuery.textScalerOf(context).scale(_minRoom),
      _visible.last.height!,
    );
    final margins = 2 * _visible.first.margin;
    return used + next + margins <= safeScreenOf(context).height;
  }

  void _remove(ToastEntry entry, {required bool overlayGone}) {
    _waiting.removeWhere((place) => place.entry == entry);
    _visible.removeWhere((place) => place.entry == entry);
    if (!overlayGone) return _afterRemoval();

    // The tree is being torn down, so nothing can be rebuilt until it is done.
    WidgetsBinding.instance.addPostFrameCallback((_) => _afterRemoval());
  }

  void _afterRemoval() {
    if (_overlay.mounted) {
      notifyListeners();
      _fill();
      return;
    }
    for (final place in _waiting.toList()) {
      place.entry.detach();
    }
  }
}

/// The place of one toast in a [ToastStack].
class _Place {
  _Place(this.entry, this.maxVisible, this.gap, this.margin, this.present);

  final ToastEntry entry;
  final int maxVisible;
  final double gap;
  final double margin;
  final VoidCallback present;

  /// The height on screen without margins, or null before the first layout.
  double? height;
}
