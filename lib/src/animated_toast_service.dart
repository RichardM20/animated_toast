import 'dart:async';

import 'package:animated_toast/src/animated_toast_handle.dart';
import 'package:animated_toast/src/core/toast_entry.dart';
import 'package:animated_toast/src/core/toast_presenter.dart';
import 'package:animated_toast/src/core/toast_task.dart';
import 'package:animated_toast/src/models/toast_action.dart';
import 'package:animated_toast/src/models/toast_behavior.dart';
import 'package:animated_toast/src/models/toast_config.dart';
import 'package:animated_toast/src/models/toast_content.dart';
import 'package:animated_toast/src/models/toast_decoration_styles.dart';
import 'package:animated_toast/src/models/toast_duration.dart';
import 'package:animated_toast/src/models/toast_phase.dart';
import 'package:animated_toast/src/models/toast_sizes.dart';
import 'package:animated_toast/src/models/toast_start_of.dart';
import 'package:animated_toast/src/models/toast_text_data.dart';
import 'package:animated_toast/src/models/toast_type.dart';
import 'package:flutter/widgets.dart';

/// Displays animated toast messages.
abstract class AnimatedToast {
  static final ToastPresenter _presenter = ToastPresenter();

  /// Sets what all the toasts of the app share: their look, how many show at
  /// once, how they react to the user and how they show without a context.
  ///
  /// Applies to the toasts that are requested later. Each call replaces the
  /// whole configuration.
  ///
  /// ```dart
  /// final navigatorKey = GlobalKey<NavigatorState>();
  ///
  /// void main() {
  ///   AnimatedToast.configure(
  ///     AnimatedToastConfig(navigatorKey: navigatorKey, maxVisible: 3),
  ///   );
  ///   runApp(MaterialApp(navigatorKey: navigatorKey, home: const Home()));
  /// }
  /// ```
  static void configure(AnimatedToastConfig config) {
    _presenter.config = config;
  }

  /// Closes every toast, including those that wait for their turn.
  static void dismissAll() => _presenter.dismissAll();

  /// Displays an animated toast message above the current screen.
  ///
  /// The toast closes when the user taps it or swipes it away, when the
  /// `displayDuration` of [duration] has passed, or when
  /// [AnimatedToastHandle.dismiss] is called on the returned handle.
  ///
  /// - [context]: A context below the overlay in which to display the toast. Can
  ///   be left out if [configure] received a `navigatorKey`.
  /// - [messageData]: The text to display.
  /// - [type]: What the toast tells, which sets its icon and its colors. Without
  ///   a type, the toast shows a check on blue.
  /// - [action]: A button, such as "Undo".
  /// - [key]: A key for the toast widget.
  /// - [position]: Where the toast rests. Defaults to the top of the screen.
  /// - [size]: The dimensions of the toast.
  /// - [animationAlignment]: The side from which the toast enters. Defaults to
  ///   the side where it rests, according to [position].
  /// - [style]: The appearance of the toast, which goes over the theme.
  /// - [behavior]: How the toast reacts to the user. Defaults to the behavior
  ///   given to [configure].
  /// - [duration]: How long the toast takes to enter, 300 milliseconds by
  ///   default, and how long it stays. By default it stays until it is closed.
  /// - [onDismiss]: Called once the toast has closed.
  /// - [expandAnimation]: Whether the toast enters as a small shape that then
  ///   expands. If false, it enters already expanded.
  ///
  /// ```dart
  /// AnimatedToast.show(
  ///   context: context,
  ///   type: AnimatedToastType.error,
  ///   messageData: const MessageData(title: 'The payment failed'),
  ///   action: AnimatedToastAction(label: 'Retry', onPressed: pay),
  /// );
  /// ```
  static AnimatedToastHandle show({
    Key? key,
    BuildContext? context,
    required MessageData messageData,
    AnimatedToastType? type,
    AnimatedToastAction? action,
    AnimatedToastPosition position = const AnimatedToastPosition(top: true),
    AnimatedToastSize? size,
    AnimatedToastStartOf? animationAlignment,
    AnimatedToastStyle? style,
    AnimatedToastBehavior? behavior,
    AnimatedToastDuration duration = const AnimatedToastDuration(
      begin: Duration(milliseconds: 300),
    ),
    void Function()? onDismiss,
    bool expandAnimation = true,
  }) {
    final entry = MessageToastEntry(
      content: ToastContent(
        message: messageData,
        type: type,
        style: style,
        action: action,
      ),
      behavior: behavior ?? _presenter.config.behavior,
      displayDuration: duration.displayDuration,
      onDismiss: onDismiss,
    );
    _presenter.presentMessage(
      entry,
      context: context,
      key: key,
      position: position,
      startOf: animationAlignment,
      entryDuration: duration.begin,
      startsExpanded: !expandAnimation,
      size: size,
    );
    return entry;
  }

  /// Displays a toast with a design of your own.
  ///
  /// The [builder] returns the whole toast. The package takes care of the rest:
  /// where it rests, how it enters and leaves, the queue, the countdown and the
  /// gestures.
  ///
  /// The [builder] receives the phase of the toast and a control to close it. It
  /// runs again each time that the phase changes, so animated widgets such as
  /// [AnimatedContainer] can animate from [AnimatedToastPhase.collapsed] to
  /// [AnimatedToastPhase.expanded].
  ///
  /// The other parameters work as in [show].
  ///
  /// ```dart
  /// AnimatedToast.custom(
  ///   context: context,
  ///   builder: (context, phase, toast) => MyCard(
  ///     isOpen: phase == AnimatedToastPhase.expanded,
  ///     onClose: toast.dismiss,
  ///   ),
  /// );
  /// ```
  static AnimatedToastControl custom({
    Key? key,
    BuildContext? context,
    required Widget Function(
      BuildContext context,
      AnimatedToastPhase phase,
      AnimatedToastControl toast,
    )
    builder,
    AnimatedToastPosition position = const AnimatedToastPosition(top: true),
    AnimatedToastStartOf? animationAlignment,
    AnimatedToastBehavior? behavior,
    AnimatedToastDuration duration = const AnimatedToastDuration(
      begin: Duration(milliseconds: 300),
    ),
    void Function()? onDismiss,
    bool expandAnimation = true,
  }) {
    final entry = ToastEntry(
      behavior: behavior ?? _presenter.config.behavior,
      displayDuration: duration.displayDuration,
      onDismiss: onDismiss,
    );
    _presenter.presentCustom(
      entry,
      context: context,
      key: key,
      position: position,
      startOf: animationAlignment,
      entryDuration: duration.begin,
      startsExpanded: !expandAnimation,
      builder: builder,
    );
    return entry;
  }

  /// Displays a toast that follows a [task] until it ends.
  ///
  /// The toast shows a spinner while the [task] runs, and then expands with the
  /// message of [success] or [error]. With a [loading] message it is expanded
  /// from the start. The user cannot close it before the [task] ends.
  ///
  /// The result stays for [resultDuration], or until the user closes it if that
  /// is null. The [errorAction] adds a button to the message of an error, such
  /// as "Retry".
  ///
  /// An error of the [task] is not reported again, so await the same future if
  /// you need to handle it. The other parameters work as in [show].
  ///
  /// ```dart
  /// AnimatedToast.task(
  ///   uploadPhoto(),
  ///   context: context,
  ///   success: (photo) => MessageData(title: '${photo.name} is online'),
  ///   error: (error) => const MessageData(title: 'The upload failed'),
  /// );
  /// ```
  static AnimatedToastHandle task<T>(
    Future<T> task, {
    Key? key,
    BuildContext? context,
    required MessageData Function(T value) success,
    required MessageData Function(Object error) error,
    MessageData? loading,
    AnimatedToastAction? Function(Object error)? errorAction,
    Duration? resultDuration = const Duration(seconds: 3),
    AnimatedToastPosition position = const AnimatedToastPosition(top: true),
    AnimatedToastSize? size,
    AnimatedToastStartOf? animationAlignment,
    AnimatedToastStyle? style,
    AnimatedToastBehavior? behavior,
    Duration entryDuration = const Duration(milliseconds: 300),
    void Function()? onDismiss,
  }) {
    final entry = MessageToastEntry(
      content: ToastContent(
        message: loading ?? const MessageData(title: ''),
        type: AnimatedToastType.loading,
        style: style,
      ),
      behavior: lockedBehavior,
      expandsByItself: loading != null,
      onDismiss: onDismiss,
    );
    _presenter.presentMessage(
      entry,
      context: context,
      key: key,
      position: position,
      startOf: animationAlignment,
      entryDuration: entryDuration,
      startsExpanded: false,
      size: size,
    );
    unawaited(
      followTask(
        task,
        entry: entry,
        behavior: behavior ?? _presenter.config.behavior,
        success: success,
        error: error,
        errorAction: errorAction,
        resultDuration: resultDuration,
      ),
    );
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
