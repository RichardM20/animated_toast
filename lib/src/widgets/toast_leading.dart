import 'package:animated_toast/src/models/toast_decoration_styles.dart';
import 'package:animated_toast/src/models/toast_type.dart';
import 'package:animated_toast/src/utils/toast_type_look.dart';
import 'package:animated_toast/src/widgets/toast_spinner.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The leading part of a toast: the widget of the caller, the icon of the toast
/// type or nothing.
class ToastLeading extends StatelessWidget {
  const ToastLeading({super.key, this.data, this.type});

  static const Color _defaultColor = Color(0xFF2196F3);
  static const Color _iconColor = Color(0xFFFFFFFF);
  static const double _iconSize = 16;

  final AnimatedToastLeadingData? data;
  final AnimatedToastType? type;

  @override
  Widget build(BuildContext context) {
    if (data?.withoutIcon ?? false) return const SizedBox.shrink();

    final custom = data?.widget;
    if (custom != null) return custom;

    final look = ToastTypeLook.of(type);
    final icon = (look ?? ToastTypeLook.success).icon;
    // Keeps its size even if a wide padding leaves little room for it in the
    // collapsed toast.
    return OverflowBox(
      minWidth: 0,
      minHeight: 0,
      maxWidth: double.infinity,
      maxHeight: double.infinity,
      fit: OverflowBoxFit.deferToChild,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: look?.color ?? _defaultColor,
          shape: BoxShape.circle,
        ),
        child:
            icon == null
                ? const ToastSpinner(color: _iconColor, size: _iconSize)
                : Icon(icon, color: _iconColor, size: _iconSize),
      ),
    );
  }
}
