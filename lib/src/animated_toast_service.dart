import 'package:animated_toast/src/animated_toast_handle.dart';
import 'package:animated_toast/src/models/toast_decoration_styles.dart';
import 'package:animated_toast/src/models/toast_duration.dart';
import 'package:animated_toast/src/models/toast_sizes.dart';
import 'package:animated_toast/src/models/toast_start_of.dart';
import 'package:animated_toast/src/models/toast_text_data.dart';
import 'package:animated_toast/src/toast_entry.dart';
import 'package:animated_toast/src/utils/toast_decoration.dart';
import 'package:animated_toast/src/utils/toast_text_style.dart';
import 'package:animated_toast/src/widgets/toast_widget.dart';
import 'package:flutter/widgets.dart';

/// Displays animated toast messages.
abstract class AnimatedToast {
  /// Displays an animated toast message above the current screen.
  ///
  /// The toast closes when the user taps it, when the `displayDuration` of
  /// [duration] has passed, or when [AnimatedToastHandle.dismiss] is called on
  /// the returned handle.
  ///
  /// - [context]: A context below the overlay in which to display the toast.
  /// - [messageData]: The text to display.
  /// - [key]: A key for the toast widget.
  /// - [position]: Where the toast rests. Defaults to the top of the screen.
  /// - [size]: The dimensions of the toast.
  /// - [animationAlignment]: The side from which the toast enters. Defaults to
  ///   the side where it rests, according to [position].
  /// - [style]: The appearance of the toast.
  /// - [duration]: How long the toast takes to enter, 300 milliseconds by
  ///   default, and how long it stays. By default it stays until it is tapped.
  /// - [onDismiss]: Called once the toast has closed.
  /// - [expandAnimation]: Whether the toast enters as a small shape that then
  ///   expands. If false, it enters already expanded.
  ///
  /// ```dart
  /// AnimatedToast.show(
  ///   context: context,
  ///   messageData: MessageData(title: 'Hello, World!'),
  /// );
  /// ```
  static AnimatedToastHandle show({
    Key? key,
    required BuildContext context,
    required MessageData messageData,
    AnimatedToastPosition position = const AnimatedToastPosition(top: true),
    AnimatedToastSize? size,
    AnimatedToastStartOf? animationAlignment,
    AnimatedToastStyle? style,
    AnimatedToastDuration duration = const AnimatedToastDuration(
      begin: Duration(milliseconds: 300),
    ),
    void Function()? onDismiss,
    bool expandAnimation = true,
  }) {
    final overlay = Overlay.of(context);
    final appTextStyle = ToastTextStyle.ofApp(context, overlay);
    final textStyle =
        ToastDecoration.usesDefaultBackground(style?.boxDecoration)
            ? ToastTextStyle.readableOnWhite(appTextStyle)
            : appTextStyle;

    late final ToastEntry entry;
    entry = ToastEntry(
      onDismiss: onDismiss,
      builder:
          (context) => ToastWidget(
            key: key,
            entry: entry,
            messageData: messageData,
            textStyle: textStyle,
            position: position,
            size: size,
            startOf:
                animationAlignment ??
                (position.top
                    ? AnimatedToastStartOf.top
                    : AnimatedToastStartOf.bottom),
            style: style,
            duration: duration,
            expandAnimation: expandAnimation,
          ),
    );

    overlay.insert(entry.overlayEntry);
    return entry;
  }

  /// Displays a toast that enters already expanded.
  ///
  /// Use [show] with `expandAnimation: false` instead. Running
  /// `dart fix --apply` makes the change.
  @Deprecated(
    'Use AnimatedToast.show with expandAnimation: false instead. '
    'Run "dart fix --apply" to migrate. '
    'This method will be removed in 2.0.0.',
  )
  static AnimatedToastHandle simpleAnimation({
    Key? key,
    required BuildContext context,
    required MessageData messageData,
    AnimatedToastPosition position = const AnimatedToastPosition(top: true),
    AnimatedToastSize? size,
    AnimatedToastStartOf? animationAlignment,
    AnimatedToastStyle? style,
    AnimatedToastDuration duration = const AnimatedToastDuration(
      begin: Duration(milliseconds: 300),
    ),
    void Function()? onDismiss,
  }) {
    return show(
      key: key,
      context: context,
      messageData: messageData,
      position: position,
      size: size,
      animationAlignment: animationAlignment,
      style: style,
      duration: duration,
      onDismiss: onDismiss,
      expandAnimation: false,
    );
  }
}
