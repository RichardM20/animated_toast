import 'package:animated_toast/src/models/toast_action.dart';
import 'package:animated_toast/src/models/toast_decoration_styles.dart';
import 'package:animated_toast/src/models/toast_phase.dart';
import 'package:animated_toast/src/models/toast_text_data.dart';
import 'package:animated_toast/src/models/toast_type.dart';

/// Closes a toast and tells in which moment of its life it is.
abstract interface class AnimatedToastControl {
  /// The moment of its life in which the toast is.
  AnimatedToastPhase get phase;

  /// Whether the toast is on screen, including while it is closing.
  bool get isVisible;

  /// Closes the toast with its exit animation, then calls `onDismiss`.
  ///
  /// A toast that waits for its turn leaves the queue. Does nothing if the toast
  /// is already closing or closed.
  void dismiss();
}

/// Controls a toast that `AnimatedToast.show` displayed.
///
/// ```dart
/// final toast = AnimatedToast.show(
///   context: context,
///   messageData: const MessageData(title: 'Uploading...'),
///   type: AnimatedToastType.loading,
/// );
///
/// await upload();
/// toast.update(
///   messageData: const MessageData(title: 'Uploaded'),
///   type: AnimatedToastType.success,
///   displayDuration: const Duration(seconds: 2),
/// );
/// ```
abstract interface class AnimatedToastHandle implements AnimatedToastControl {
  /// Changes what the toast shows, without closing it.
  ///
  /// [messageData], [type] and [style] stay as they are if they are left out.
  /// The [action] belongs to the message, so leaving it out removes the button.
  /// A [displayDuration] starts to count now. Without it, a countdown that was
  /// running goes on.
  ///
  /// Does nothing if the toast is already closing or closed.
  void update({
    MessageData? messageData,
    AnimatedToastType? type,
    AnimatedToastStyle? style,
    AnimatedToastAction? action,
    Duration? displayDuration,
  });
}
