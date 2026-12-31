# animated_toast

Animated toast messages for Flutter. A toast slides in from any side of the screen, expands to show its text, and closes by itself, with a tap or from your code.

## Preview

https://github.com/user-attachments/assets/f8ee5890-3ca0-4463-b84b-9383e7b4023a

With `expandAnimation: false`:

https://github.com/user-attachments/assets/54629dd1-cd9c-4bfd-9adf-a66f28f5870e

## Features

- Enters from the top, bottom, left or right.
- Expands after it enters, or enters already expanded.
- Closes after a set time, with a tap or from code.
- Custom colors, borders, shadows, size, text styles and leading widget.
- Follows the text style of your app and the text size of the system.
- Announced by screen readers.
- No dependencies other than Flutter. Works with `package:flutter/material.dart`, `package:material_ui` and apps that use neither.

## Installation

```sh
flutter pub add animated_toast
```

The package requires Flutter 3.29 or later. The default check icon needs `uses-material-design: true` in the `flutter` section of your `pubspec.yaml`, which new Flutter projects already have.

## Usage

### Show a toast

```dart
import 'package:animated_toast/animated_toast.dart';

AnimatedToast.show(
  context: context,
  messageData: const MessageData(
    title: 'Success',
    subtitle: 'Operation completed successfully.',
  ),
);
```

The toast stays on screen until the user taps it.

### Close it after some time

```dart
AnimatedToast.show(
  context: context,
  messageData: const MessageData(title: 'Saved'),
  duration: const AnimatedToastDuration(
    begin: Duration(milliseconds: 300),
    displayDuration: Duration(seconds: 2),
  ),
);
```

### Close it from code

`show` returns an `AnimatedToastHandle`:

```dart
final toast = AnimatedToast.show(
  context: context,
  messageData: const MessageData(title: 'Uploading...'),
);

await upload();
toast.dismiss();
```

### Change where it appears

```dart
AnimatedToast.show(
  context: context,
  messageData: const MessageData(title: 'New message'),
  position: const AnimatedToastPosition(top: false, spacing: 16),
  animationAlignment: AnimatedToastStartOf.left,
);
```

### Change how it looks

```dart
AnimatedToast.show(
  context: context,
  messageData: const MessageData(
    title: 'No connection',
    titleStyle: TextStyle(color: Colors.white),
  ),
  style: const AnimatedToastStyle(
    boxDecoration: AnimatedToastBoxDecoration(
      initialBackgroundColor: Colors.red,
      finalBackgroundColor: Colors.black,
    ),
    leadingData: AnimatedToastLeadingData(
      widget: Icon(Icons.wifi_off, color: Colors.white),
    ),
  ),
);
```

## Parameters of `AnimatedToast.show`

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `context` | `BuildContext` | Required | A context below the `Navigator` of your app. |
| `messageData` | `MessageData` | Required | The title, the subtitle and their text styles. |
| `position` | `AnimatedToastPosition` | Top, 30 from the edge | Where the toast rests. |
| `animationAlignment` | `AnimatedToastStartOf?` | The side where it rests | The side from which the toast enters. |
| `duration` | `AnimatedToastDuration` | Enters in 300 ms, stays until tapped | How long the toast takes to enter and how long it stays. |
| `expandAnimation` | `bool` | `true` | Whether the toast enters small and then expands. |
| `size` | `AnimatedToastSize?` | 80% of the screen width | The height, and the width before and after expanding. |
| `style` | `AnimatedToastStyle?` | White with a check icon | The decoration, padding and leading widget. |
| `onDismiss` | `void Function()?` | None | Called once the toast has closed. |
| `key` | `Key?` | None | The key of the toast widget. |

See the [API reference](https://pub.dev/documentation/animated_toast/latest/) for every option.

## Migrating from 1.0.x to 1.1

Your code keeps working after the upgrade. Only `AnimatedToast.simpleAnimation` is deprecated, and it stays available until 2.0.0. To replace it everywhere, run:

```sh
dart fix --apply
```

That makes this change:

```dart
// Before
AnimatedToast.simpleAnimation(
  context: context,
  messageData: MessageData(title: 'Success'),
);

// After
AnimatedToast.show(
  context: context,
  messageData: MessageData(title: 'Success'),
  expandAnimation: false,
);
```

If you pass a custom leading widget that needs a `Material` ancestor, such as an `InkWell`, wrap it in `Material(type: MaterialType.transparency)`.

## Contributing

Report bugs and suggest changes in the [issues](https://github.com/RichardM20/animated_toast/issues) of the repository. Run `flutter test` and `flutter analyze` before you open a pull request. The tests in `test/compatibility_test.dart` guard the behavior that existing users rely on.

## License

MIT. See [LICENSE](LICENSE).

## Contact

[richardoficial2020@gmail.com](mailto:richardoficial2020@gmail.com)
