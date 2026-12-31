import 'package:animated_toast/src/core/toast_entry.dart';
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

  /// Shows [entry] with [present] as soon as fewer than [maxVisible] toasts are
  /// on screen.
  void add(
    ToastEntry entry, {
    required int maxVisible,
    required double gap,
    required VoidCallback present,
  }) {
    entry.addGoneListener(
      ({required overlayGone}) => _remove(entry, overlayGone: overlayGone),
    );
    _waiting.add(_Place(entry, maxVisible, gap, present));
    _fill();
  }

  /// Returns how far from its usual place [entry] rests, to leave room for the
  /// toasts that came before.
  double offsetOf(ToastEntry entry) {
    var offset = 0.0;
    for (final place in _visible) {
      if (place.entry == entry) return offset;
      offset += place.height + place.gap;
    }
    return 0;
  }

  /// Records the [height] that [entry] takes on screen, without its margins.
  void setHeight(ToastEntry entry, double height) {
    for (final place in _visible) {
      if (place.entry != entry || place.height == height) continue;
      place.height = height;
      notifyListeners();
    }
  }

  void _fill() {
    while (_waiting.isNotEmpty && _visible.length < _waiting.first.maxVisible) {
      final place = _waiting.removeAt(0);
      _visible.add(place);
      place.present();
    }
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
  _Place(this.entry, this.maxVisible, this.gap, this.present);

  final ToastEntry entry;
  final int maxVisible;
  final double gap;
  final VoidCallback present;
  double height = 0;
}
