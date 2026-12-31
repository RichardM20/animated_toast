import 'package:animated_toast/src/models/toast_content.dart';
import 'package:animated_toast/src/models/toast_decoration_styles.dart';
import 'package:animated_toast/src/utils/toast_layout.dart';
import 'package:flutter/widgets.dart';

/// The title and the subtitle of a toast.
class ToastMessage extends StatelessWidget {
  const ToastMessage({
    super.key,
    required this.content,
    required this.style,
    required this.layout,
  });

  final ToastContent content;
  final AnimatedToastStyle style;
  final ToastLayout layout;

  @override
  Widget build(BuildContext context) {
    final subtitle = content.message.subtitle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: ToastLayout.textSpacing,
      children: [
        Text(
          content.message.title,
          style: ToastLayout.titleStyle(content, style),
          overflow: TextOverflow.ellipsis,
          maxLines: layout.titleMaxLines,
        ),
        // Without a subtitle, the empty box keeps the title where it was in
        // earlier versions.
        if (subtitle == null)
          const SizedBox.shrink()
        else
          Text(
            subtitle,
            style: ToastLayout.subtitleStyle(content, style),
            overflow: TextOverflow.ellipsis,
            maxLines: layout.subtitleMaxLines,
          ),
      ],
    );
  }
}
