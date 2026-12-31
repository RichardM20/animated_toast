import 'package:animated_toast/src/animated_toast_handle.dart';
import 'package:animated_toast/src/models/toast_action.dart';
import 'package:animated_toast/src/models/toast_behavior.dart';
import 'package:animated_toast/src/models/toast_content.dart';
import 'package:animated_toast/src/models/toast_decoration_styles.dart';
import 'package:animated_toast/src/models/toast_phase.dart';
import 'package:animated_toast/src/models/toast_text_data.dart';
import 'package:animated_toast/src/models/toast_type.dart';
import 'package:flutter/widgets.dart';

/// What a [ToastEntry] asks of the widget that shows it.
abstract interface class ToastView {
  /// Runs the exit animation, then removes the entry.
  void close();

  /// Shows the entry as it is now, expanded.
  ///
  /// Starts the countdown again if [restartCountdown] is true.
  void refresh({required bool restartCountdown});
}

/// Called when a toast is gone, together with its overlay if [overlayGone].
typedef ToastGoneListener = void Function({required bool overlayGone});

/// The state of one toast, from when it is requested until it is gone.
class ToastEntry implements AnimatedToastControl {
  ToastEntry({
    required this.behavior,
    this.displayDuration,
    this.expandsByItself = true,
    this.onDismiss,
  });

  /// How the toast reacts to the user.
  AnimatedToastBehavior behavior;

  /// How long the toast stays, or null if it stays until it is closed.
  Duration? displayDuration;

  /// Whether the toast expands once it is in place, without an update.
  bool expandsByItself;

  final VoidCallback? onDismiss;

  /// The widget that shows the toast, while it is mounted.
  ToastView? view;

  final List<ToastGoneListener> _goneListeners = [];
  OverlayEntry? _overlayEntry;
  bool _hasExpanded = false;
  AnimatedToastPhase _phase = AnimatedToastPhase.waiting;

  @override
  AnimatedToastPhase get phase => _phase;
  set phase(AnimatedToastPhase value) {
    if (_phase == AnimatedToastPhase.closed) return;
    _phase = value;
    if (value == AnimatedToastPhase.expanded) _hasExpanded = true;
  }

  /// Whether the toast expanded, even if it is already leaving.
  bool get hasExpanded => _hasExpanded;

  @override
  bool get isVisible =>
      _phase != AnimatedToastPhase.waiting &&
      _phase != AnimatedToastPhase.closed;

  bool get _isLeaving =>
      _phase == AnimatedToastPhase.closing ||
      _phase == AnimatedToastPhase.closed;

  /// Puts the toast on the [overlay].
  void present(
    OverlayState overlay, {
    required WidgetBuilder builder,
    required AnimatedToastPhase phase,
  }) {
    this.phase = phase;
    overlay.insert(_overlayEntry = OverlayEntry(builder: builder));
  }

  @override
  void dismiss() {
    if (_isLeaving) return;
    final view = this.view;
    // Without a view, the toast waits or was not built yet, so there is nothing
    // to animate.
    view == null ? remove() : view.close();
  }

  /// Takes the toast off the screen and notifies [onDismiss].
  void remove() {
    if (_phase == AnimatedToastPhase.closed) return;
    _phase = AnimatedToastPhase.closed;
    _overlayEntry
      ?..remove()
      ..dispose();
    _notifyGone(overlayGone: false);
    onDismiss?.call();
  }

  /// Records that the overlay itself went away together with the toast.
  void detach() {
    view = null;
    if (_phase == AnimatedToastPhase.closed) return;
    _phase = AnimatedToastPhase.closed;
    _notifyGone(overlayGone: true);
  }

  /// Calls [listener] once, when the toast is gone for any reason.
  void addGoneListener(ToastGoneListener listener) =>
      _goneListeners.add(listener);

  void _notifyGone({required bool overlayGone}) {
    for (final listener in _goneListeners) {
      listener(overlayGone: overlayGone);
    }
  }
}

/// A [ToastEntry] that shows a message, which can change.
class MessageToastEntry extends ToastEntry implements AnimatedToastHandle {
  MessageToastEntry({
    required this.content,
    required super.behavior,
    super.displayDuration,
    super.expandsByItself,
    super.onDismiss,
  });

  /// What the toast shows now.
  ToastContent content;

  @override
  void update({
    MessageData? messageData,
    AnimatedToastType? type,
    AnimatedToastStyle? style,
    AnimatedToastAction? action,
    Duration? displayDuration,
  }) {
    if (_isLeaving) return;
    content = ToastContent(
      message: messageData ?? content.message,
      type: type ?? content.type,
      style: style ?? content.style,
      action: action,
    );
    if (displayDuration != null) this.displayDuration = displayDuration;
    expandsByItself = true;
    view?.refresh(restartCountdown: displayDuration != null);
  }
}
