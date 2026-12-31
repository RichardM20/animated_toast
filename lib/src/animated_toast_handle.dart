/// Controls a toast that `AnimatedToast.show` displayed.
///
/// ```dart
/// final toast = AnimatedToast.show(
///   context: context,
///   messageData: MessageData(title: 'Uploading...'),
/// );
///
/// await upload();
/// toast.dismiss();
/// ```
abstract interface class AnimatedToastHandle {
  /// Whether the toast is still on screen, including while it is closing.
  bool get isVisible;

  /// Closes the toast with its exit animation, then calls `onDismiss`.
  ///
  /// Does nothing if the toast is already closing or closed.
  void dismiss();
}
