import 'package:flutter/widgets.dart';

/// Returns the size of the screen without notches, system bars and the keyboard.
///
/// The [context] must be above any [SafeArea], which hides those insets from the
/// widgets inside it.
Size safeScreenOf(BuildContext context) {
  final insets =
      MediaQuery.paddingOf(context) +
      EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom);
  return insets.deflateSize(MediaQuery.sizeOf(context));
}
