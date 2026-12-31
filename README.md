# animated_toast

Tell your users how a task is going without blocking the screen. A small circle waits while a photo uploads or a payment goes through, and expands into a card with the result.

![A circle with a spinner waits at the top of the screen. When the upload ends, it expands into a card that says "Photo uploaded".](screenshots/task.gif)

```dart
AnimatedToast.task(
  uploadPhoto(),
  context: context,
  success: (photo) => MessageData(title: '${photo.name} uploaded'),
  error: (error) => const MessageData(title: 'The upload failed'),
  errorAction: (error) => AnimatedToastAction(label: 'Retry', onPressed: retry),
);
```

It also shows simple messages, queues them so that none covers another, and lets you draw the whole toast yourself.

## Installation

```sh
flutter pub add animated_toast
```

The package requires Flutter 3.29 or later and has no other dependencies. It works with `package:flutter/material.dart`, `package:material_ui` and apps that use neither. The icons need `uses-material-design: true` in the `flutter` section of your `pubspec.yaml`, which new Flutter projects already have.

## Show a message

```dart
import 'package:animated_toast/animated_toast.dart';

AnimatedToast.show(
  context: context,
  type: AnimatedToastType.success,
  messageData: const MessageData(
    title: 'Saved',
    subtitle: 'Your changes are online.',
  ),
  action: AnimatedToastAction(label: 'Undo', onPressed: undo),
  duration: const AnimatedToastDuration(
    begin: Duration(milliseconds: 300),
    displayDuration: Duration(seconds: 3),
  ),
);
```

![Three toasts, one below the other: a success with an Undo button, an error with a Retry button and a warning.](screenshots/types.png)

The types are `success`, `error`, `warning`, `info` and `loading`. Without a `displayDuration`, a toast stays until the user taps it or swipes it away.

## Set up the app once

`AnimatedToast.configure` sets what all your toasts share. Every part is optional.

```dart
final navigatorKey = GlobalKey<NavigatorState>();

void main() {
  AnimatedToast.configure(
    AnimatedToastConfig(
      navigatorKey: navigatorKey,
      maxVisible: 3,
      behavior: const AnimatedToastBehavior(pauseOnInteraction: true),
      theme: const AnimatedToastTheme(
        style: AnimatedToastStyle(maxWidth: 420, subtitleMaxLines: 4),
        types: {
          AnimatedToastType.error: AnimatedToastStyle(
            boxDecoration: AnimatedToastBoxDecoration(
              finalBackgroundColor: Color(0xFFFFEBEE),
            ),
          ),
        },
      ),
    ),
  );
  runApp(MaterialApp(navigatorKey: navigatorKey, home: const HomePage()));
}
```

| Setting | What it does |
| --- | --- |
| `maxVisible` | Shows up to that many toasts at each edge, one after the other. The rest, and those that do not fit on screen, wait for their turn. Without it, toasts at the same edge cover each other. |
| `gap` | The space between two toasts. |
| `navigatorKey` | Lets you show toasts without a `context`, for example from a repository or a bloc. |
| `theme` | The style of all toasts and of each type. The `style` of a toast goes over it. |
| `behavior` | Whether a tap or a swipe closes a toast, and whether it stays while the user holds it or points at it. |

`AnimatedToast.dismissAll()` closes every toast, including those that wait.

## Draw your own toast

`AnimatedToast.custom` takes a `builder` that returns the whole toast. The package still handles the position, the entry and exit, the queue, the countdown and the gestures.

```dart
AnimatedToast.custom(
  context: context,
  builder: (context, phase, toast) => AnimatedContainer(
    duration: const Duration(milliseconds: 300),
    width: phase == AnimatedToastPhase.collapsed ? 56 : 320,
    height: 56,
    color: Colors.indigo,
    child: IncomingCall(onReject: toast.dismiss),
  ),
);
```

The `builder` runs again each time that the `phase` changes: `collapsed`, `expanded` and `closing`.

## Change or close a toast from code

`show` and `task` return an `AnimatedToastHandle`:

```dart
final toast = AnimatedToast.show(
  context: context,
  type: AnimatedToastType.loading,
  messageData: const MessageData(title: 'Uploading 1 of 3'),
);

toast.update(messageData: const MessageData(title: 'Uploading 2 of 3'));
toast.dismiss();
```

`toast.phase` tells whether it waits in the queue, is on screen or has closed.

## Parameters of `AnimatedToast.show`

| Parameter | Default | Description |
| --- | --- | --- |
| `messageData` | Required | The title, the subtitle and their text styles. |
| `context` | From the `navigatorKey` | A context below the `Navigator` of your app. |
| `type` | None, a check on blue | The icon and the colors. |
| `action` | None | A button inside the toast. |
| `position` | Top, 30 from the edge | Where the toast rests. |
| `animationAlignment` | The side where it rests | The side from which the toast enters. |
| `duration` | Enters in 300 ms, stays until closed | How long the toast takes to enter and how long it stays. |
| `expandAnimation` | `true` | Whether the toast enters small and then expands. |
| `style` | White, 80% of the screen width up to 560 | The decoration, texts, line limits, maximum width, leading widget and expansion. |
| `size` | Fits the text | A fixed height, and the width before and after expanding. |
| `behavior` | From `configure` | How the toast reacts to the user. |
| `onDismiss` | None | Called once the toast has closed. |
| `key` | None | The key of the toast widget. |

Toasts adapt to the screen: they stay clear of notches and the keyboard, grow with the text size of the system, and are mirrored in right-to-left languages.

See the [API reference](https://pub.dev/documentation/animated_toast/latest/) for every option.

## Migrating to 2.0.0

Version 2.0.0 removes `AnimatedToast.simpleAnimation`, which was deprecated in 1.1.0. If you do not use it, change the version in your `pubspec.yaml` and you are done:

```yaml
dependencies:
  animated_toast: ^2.0.0
```

If you use it, get the new version and let Dart change your code:

```sh
flutter pub get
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

If you come from 1.0.x, you will also notice this:

- Users can swipe toasts away. To turn that off, pass `AnimatedToastBehavior(swipeToDismiss: false)` to `configure`.
- On screens wider than 700, toasts are at most 560 wide. To change it, set `maxWidth` in the theme.
- A toast at the bottom enters from the bottom unless you set `animationAlignment`.
- A custom leading widget that needs a `Material` ancestor, such as an `InkWell`, must be wrapped in `Material(type: MaterialType.transparency)`.

## Contributing

Report bugs and suggest changes in the [issues](https://github.com/RichardM20/animated_toast/issues) of the repository. Run `flutter test` and `flutter analyze` before you open a pull request. The tests in `test/compatibility_test.dart` guard the behavior that existing users rely on.

## License

MIT. See [LICENSE](LICENSE).

## Contact

[richardoficial2020@gmail.com](mailto:richardoficial2020@gmail.com)
