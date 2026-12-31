import 'package:animated_toast/src/models/toast_decoration_styles.dart';
import 'package:flutter/widgets.dart';

/// The leading part of a toast: the widget of the caller, a check or nothing.
class ToastLeading extends StatelessWidget {
  const ToastLeading({super.key, this.data});

  /// `Icons.check`, declared here so that the package does not depend on a
  /// Material library.
  static const IconData _checkIcon = IconData(
    0xe156,
    fontFamily: 'MaterialIcons',
  );

  final AnimatedToastLeadingData? data;

  @override
  Widget build(BuildContext context) {
    if (data?.withoutIcon ?? false) return const SizedBox.shrink();

    return data?.widget ??
        Container(
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
            color: Color(0xFF2196F3),
            shape: BoxShape.circle,
          ),
          child: const Icon(_checkIcon, color: Color(0xFFFFFFFF), size: 16),
        );
  }
}
