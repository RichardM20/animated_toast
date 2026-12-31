import 'package:animated_toast/src/models/toast_action.dart';
import 'package:animated_toast/src/models/toast_decoration_styles.dart';
import 'package:animated_toast/src/models/toast_text_data.dart';
import 'package:animated_toast/src/models/toast_type.dart';

/// Everything that a toast with a message shows.
class ToastContent {
  const ToastContent({
    required this.message,
    this.type,
    this.style,
    this.action,
  });

  final MessageData message;
  final AnimatedToastType? type;
  final AnimatedToastStyle? style;
  final AnimatedToastAction? action;
}
