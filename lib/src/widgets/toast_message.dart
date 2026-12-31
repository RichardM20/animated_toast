import 'package:animated_toast/src/models/toast_text_data.dart';
import 'package:flutter/widgets.dart';

/// The title and the subtitle of a toast.
class ToastMessage extends StatelessWidget {
  const ToastMessage({super.key, required this.data});

  final MessageData data;

  @override
  Widget build(BuildContext context) {
    final subtitle = data.subtitle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 2,
      children: [
        Text(
          data.title,
          style: data.titleStyle,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
        // Without a subtitle, the empty box keeps the title where it was in
        // earlier versions.
        if (subtitle == null)
          const SizedBox.shrink()
        else
          Text(
            subtitle,
            style: data.subtitleStyle,
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
      ],
    );
  }
}
