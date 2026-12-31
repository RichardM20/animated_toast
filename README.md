# Animated Toast for Flutter

Animated Toast is a Flutter package that provides highly customizable and animated toast messages for your Flutter applications.

## Preview

https://github.com/user-attachments/assets/f8ee5890-3ca0-4463-b84b-9383e7b4023a

> with simple animation

https://github.com/user-attachments/assets/54629dd1-cd9c-4bfd-9adf-a66f28f5870e


## 🚀 Features

- 🎨 Fully customizable in appearance and behavior.
- 🔄 Smooth animations with configurable directions (top, bottom, left, right).
- 📍 Flexible positioning on the screen.
- ⏳ Configurable display duration.
- 🛠️ Easy to implement and use.

## 📦 Installation

Add the following dependency to your `pubspec.yaml` file:

```yaml
dependencies:
  animated_toast: ^1.1.0
```

Then, run the following command to install the package:

```sh
flutter pub get
```

## 📝 Usage

Import the package in your Dart file:

```dart
import 'package:animated_toast/animated_toast.dart';
```

### Show a Toast

```dart
AnimatedToast.show(
  context: context,
  messageData: MessageData(
    title: 'Success',
    subtitle: 'Operation completed successfully.',
  ),
);
```

Set `expandAnimation` to `false` for a toast that enters already expanded:

```dart
AnimatedToast.show(
  context: context,
  expandAnimation: false,
  messageData: MessageData(
    title: 'Success',
    subtitle: 'Operation completed successfully.',
  ),
);
```

### Close a toast from code

Without a `displayDuration`, a toast stays until the user taps it. `show` returns
a handle that closes it from code:

```dart
final toast = AnimatedToast.show(
  context: context,
  messageData: MessageData(title: 'Uploading...'),
);

await upload();
toast.dismiss();
```

### Advanced Options

You can customize the position, style, and duration of the toast:

```dart
AnimatedToast.show(
  context: context,
  messageData: MessageData(
    title: 'Warning',
    subtitle: 'Check the details before proceeding.',
  ),
  position: AnimatedToastPosition(top: true),
  animationAlignment: AnimatedToastStartOf.left,
  duration: AnimatedToastDuration(
    begin: Duration(milliseconds: 500),
    displayDuration: Duration(seconds: 1),
  ),
);
```

## 📌 `AnimatedToast` API

## Methods:

- `AnimatedToast.show`: Displays an animated toast message and returns an `AnimatedToastHandle`.
- `AnimatedToast.simpleAnimation`: **Deprecated.** Use `AnimatedToast.show` with `expandAnimation: false`.

### Parameters:

- `context` *(required)*: Context in which the toast will be displayed.
- `messageData` *(required)*: Content of the toast message.
- `position` *(optional)*: Position on the screen.
- `size` *(optional)*: Size of the toast.
- `animationAlignment` *(optional)*: Animation start direction (default: the side where the toast rests).
- `style` *(optional)*: Custom style.
- `duration` *(optional)*: Animation duration (default: `300ms`).
- `onDismiss` *(optional)*: Callback that is called when the toast is dismissed.
- `expandAnimation` *(optional)*: Whether the toast enters small and then expands (default: `true`).

## 🔁 Migrating from 1.0.x to 1.1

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

## 🤝 Contributions

Contributions are welcome! If you have ideas or improvements, open an issue or submit a pull request on [GitHub](https://github.com/RichardM20/animated_toast).

## 📜 License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for more details.

## 📬 Contact

For questions or suggestions, contact us at [[richardoficial2020@gmail.com](mailto\:richardoficial2020@gmail.com)].
