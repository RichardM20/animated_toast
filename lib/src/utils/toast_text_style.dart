import 'package:flutter/widgets.dart';

/// Finds the body text style of the app without depending on a Material
/// library, so that toasts look right with both `package:flutter/material.dart`
/// and `package:material_ui`.
///
/// Every page-level Material or Cupertino widget, such as a `Scaffold`, puts
/// the body text style of the theme in a [DefaultTextStyle]. The outermost one
/// between [context] and the [overlay] is that style. A [context] that sits
/// above the `Scaffold`, such as the one of the page itself, finds it below.
TextStyle resolveToastTextStyle(BuildContext context, OverlayState overlay) {
  TextStyle? style;

  context.visitAncestorElements((element) {
    if (element == overlay.context) return false;
    final widget = element.widget;
    if (widget is DefaultTextStyle) style = widget.style;
    return true;
  });

  void visitDescendants(Element element) {
    if (style != null) return;
    final widget = element.widget;
    if (widget is DefaultTextStyle) {
      style = widget.style;
      return;
    }
    element.visitChildElements(visitDescendants);
  }

  if (style == null) context.visitChildElements(visitDescendants);

  return style ??
      TextStyle(
        // The icon color of a theme contrasts with its background, like its
        // text color.
        color: IconTheme.of(overlay.context).color ?? const Color(0xDD000000),
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        height: 1.43,
      );
}
