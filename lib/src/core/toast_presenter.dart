import 'package:animated_toast/src/animated_toast_handle.dart';
import 'package:animated_toast/src/core/toast_entry.dart';
import 'package:animated_toast/src/core/toast_stack.dart';
import 'package:animated_toast/src/models/toast_config.dart';
import 'package:animated_toast/src/models/toast_phase.dart';
import 'package:animated_toast/src/models/toast_sizes.dart';
import 'package:animated_toast/src/models/toast_start_of.dart';
import 'package:animated_toast/src/utils/toast_decoration.dart';
import 'package:animated_toast/src/utils/toast_text_style.dart';
import 'package:animated_toast/src/widgets/toast_body.dart';
import 'package:animated_toast/src/widgets/toast_widget.dart';
import 'package:flutter/widgets.dart';

/// Puts toasts on the overlay of the app, according to its configuration.
class ToastPresenter {
  /// The configuration of the toasts that are requested from now on.
  AnimatedToastConfig config = const AnimatedToastConfig();

  final Set<ToastEntry> _active = {};

  /// Shows the message of [entry].
  void presentMessage(
    MessageToastEntry entry, {
    required BuildContext? context,
    required Key? key,
    required AnimatedToastPosition position,
    required AnimatedToastStartOf? startOf,
    required Duration entryDuration,
    required bool startsExpanded,
    required AnimatedToastSize? size,
  }) {
    final theme = config.theme;
    _present(
      entry,
      context: context,
      key: key,
      position: position,
      startOf: startOf,
      entryDuration: entryDuration,
      startsExpanded: startsExpanded,
      builder: (context, appTextStyle, available) {
        final content = entry.content;
        final style = theme.resolve(type: content.type, style: content.style);
        return DefaultTextStyle(
          style:
              ToastDecoration.usesDefaultBackground(style.boxDecoration)
                  ? ToastTextStyle.readableOnWhite(appTextStyle)
                  : appTextStyle,
          child: ToastBody(
            content: content,
            style: style,
            isExpanded: entry.hasExpanded,
            margin: position.spacing,
            available: available,
            onDismiss: entry.dismiss,
            size: size,
          ),
        );
      },
    );
  }

  /// Shows what [builder] returns.
  void presentCustom(
    ToastEntry entry, {
    required BuildContext? context,
    required Key? key,
    required AnimatedToastPosition position,
    required AnimatedToastStartOf? startOf,
    required Duration entryDuration,
    required bool startsExpanded,
    required Widget Function(
      BuildContext context,
      AnimatedToastPhase phase,
      AnimatedToastControl toast,
    )
    builder,
  }) {
    _present(
      entry,
      context: context,
      key: key,
      position: position,
      startOf: startOf,
      entryDuration: entryDuration,
      startsExpanded: startsExpanded,
      builder:
          (context, appTextStyle, _) => DefaultTextStyle(
            style: appTextStyle,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: position.spacing),
              child: Builder(
                builder: (context) => builder(context, entry.phase, entry),
              ),
            ),
          ),
    );
  }

  /// Closes every toast, and empties the queue.
  void dismissAll() {
    // The waiting ones go first, so that they do not take the free places.
    final entries =
        _active.toList()..sort((a, b) => a.phase.index - b.phase.index);
    for (final entry in entries) {
      entry.dismiss();
    }
  }

  void _present(
    ToastEntry entry, {
    required BuildContext? context,
    required Key? key,
    required AnimatedToastPosition position,
    required AnimatedToastStartOf? startOf,
    required Duration entryDuration,
    required bool startsExpanded,
    required Widget Function(
      BuildContext context,
      TextStyle appTextStyle,
      Size available,
    )
    builder,
  }) {
    final overlay = _findOverlay(context);
    final appTextStyle = ToastTextStyle.ofApp(context, overlay);
    final maxVisible = config.maxVisible;
    final stack =
        maxVisible == null
            ? null
            : ToastStack.of(overlay, isAtTop: position.top);

    void present() => entry.present(
      overlay,
      phase:
          startsExpanded
              ? AnimatedToastPhase.expanded
              : AnimatedToastPhase.collapsed,
      builder:
          (context) => ToastWidget(
            key: key,
            entry: entry,
            position: position,
            entryDuration: entryDuration,
            startOf:
                startOf ??
                (position.top
                    ? AnimatedToastStartOf.top
                    : AnimatedToastStartOf.bottom),
            stack: stack,
            builder:
                (context, available) =>
                    builder(context, appTextStyle, available),
          ),
    );

    _active.add(entry);
    entry.addGoneListener(({required overlayGone}) => _active.remove(entry));
    if (stack == null) return present();
    stack.add(
      entry,
      maxVisible: maxVisible!,
      gap: config.gap,
      margin: position.spacing,
      present: present,
    );
  }

  OverlayState _findOverlay(BuildContext? context) {
    if (context != null) return Overlay.of(context);

    final overlay = config.navigatorKey?.currentState?.overlay;
    if (overlay != null) return overlay;
    throw FlutterError.fromParts([
      ErrorSummary('AnimatedToast has no context to show a toast.'),
      ErrorHint(
        'Pass a context, or pass a navigatorKey to AnimatedToast.configure and '
        'give the same key to your MaterialApp. The app must be on screen before '
        'the first toast.',
      ),
    ]);
  }
}
