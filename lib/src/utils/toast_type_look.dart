import 'package:animated_toast/src/models/toast_type.dart';
import 'package:flutter/widgets.dart';

/// The default icon and color of a toast type.
///
/// The icons are declared here so that the package does not depend on a Material
/// library.
enum ToastTypeLook {
  /// The look of [AnimatedToastType.success].
  success(Color(0xFF2E7D32), IconData(0xe156, fontFamily: _icons)),

  /// The look of [AnimatedToastType.error].
  error(Color(0xFFC62828), IconData(0xe16a, fontFamily: _icons)),

  /// The look of [AnimatedToastType.warning].
  warning(Color(0xFFB45309), IconData(0xe4ec, fontFamily: _icons)),

  /// The look of [AnimatedToastType.info].
  info(Color(0xFF1565C0), IconData(0xe33d, fontFamily: _icons)),

  /// The look of [AnimatedToastType.loading], which has a spinner for an icon.
  loading(Color(0xFF1565C0), null);

  const ToastTypeLook(this.color, this.icon);

  static const String _icons = 'MaterialIcons';

  /// The color of the collapsed toast and of the badge behind the icon.
  final Color color;

  /// The icon, or null if the type shows a spinner.
  final IconData? icon;

  /// Returns the look of [type], or null for a toast without a type.
  static ToastTypeLook? of(AnimatedToastType? type) => switch (type) {
    null => null,
    AnimatedToastType.success => success,
    AnimatedToastType.error => error,
    AnimatedToastType.warning => warning,
    AnimatedToastType.info => info,
    AnimatedToastType.loading => loading,
  };
}
