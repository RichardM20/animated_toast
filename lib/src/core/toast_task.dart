import 'package:animated_toast/src/core/toast_entry.dart';
import 'package:animated_toast/src/models/toast_action.dart';
import 'package:animated_toast/src/models/toast_behavior.dart';
import 'package:animated_toast/src/models/toast_text_data.dart';
import 'package:animated_toast/src/models/toast_type.dart';

/// The behavior of a toast while its task runs. If the user could close it, the
/// result would go unnoticed.
const AnimatedToastBehavior lockedBehavior = AnimatedToastBehavior(
  tapToDismiss: false,
  swipeToDismiss: false,
);

/// Shows the result of [task] in [entry], which then follows [behavior].
Future<void> followTask<T>(
  Future<T> task, {
  required MessageToastEntry entry,
  required AnimatedToastBehavior behavior,
  required MessageData Function(T value) success,
  required MessageData Function(Object error) error,
  required AnimatedToastAction? Function(Object error)? errorAction,
  required Duration? resultDuration,
}) async {
  final (value, failure) = await task.then<(T?, Object?)>(
    (value) => (value, null),
    onError: (Object error) => (null, error),
  );

  entry.behavior = behavior;
  try {
    entry.update(
      messageData: failure == null ? success(value as T) : error(failure),
      type:
          failure == null ? AnimatedToastType.success : AnimatedToastType.error,
      action: failure == null ? null : errorAction?.call(failure),
      displayDuration: resultDuration,
    );
  } catch (_) {
    // A message that cannot be built must not leave the spinner on screen.
    entry.dismiss();
    rethrow;
  }
}
