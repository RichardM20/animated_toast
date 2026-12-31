import 'package:animated_toast/src/models/toast_behavior.dart';
import 'package:animated_toast/src/models/toast_theme.dart';
import 'package:flutter/widgets.dart';

/// The settings that all the toasts of an app share.
///
/// Pass it to `AnimatedToast.configure`, usually in `main`.
class AnimatedToastConfig {
  /// Creates a configuration. Everything left out keeps its default behavior.
  const AnimatedToastConfig({
    this.navigatorKey,
    this.theme = const AnimatedToastTheme(),
    this.behavior = const AnimatedToastBehavior(),
    this.maxVisible,
    this.gap = 12,
  }) : assert(
         maxVisible == null || maxVisible > 0,
         'maxVisible must be greater than 0',
       );

  /// The key of the navigator of the app, to show toasts without a context.
  ///
  /// Give the same key to the `navigatorKey` of your `MaterialApp`.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The look of the toasts.
  final AnimatedToastTheme theme;

  /// How toasts react to the user, unless a toast sets its own behavior.
  final AnimatedToastBehavior behavior;

  /// How many toasts can be on screen at each edge, one after the other.
  ///
  /// The others wait for their turn. When null, all of them show at once and in
  /// the same place, so that the last one covers the rest.
  final int? maxVisible;

  /// The space between two toasts at the same edge. Needs [maxVisible].
  final double gap;
}
