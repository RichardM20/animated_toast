/// What a toast tells the user, which sets its icon and its colors.
enum AnimatedToastType {
  /// Something went well. Shows a check on green.
  success,

  /// Something failed. Shows a cross on red.
  error,

  /// Something needs attention. Shows an exclamation mark on orange.
  warning,

  /// Something to know. Shows an "i" on blue.
  info,

  /// Something is in progress. Shows a spinner on blue.
  loading,
}
