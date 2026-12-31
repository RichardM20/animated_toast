## 2.0.0

Removes what 1.1.0 deprecated. If your code shows no deprecation warnings with
version 1.2.0, you do not have to change anything.

### Removed

- **Breaking:** `AnimatedToast.simpleAnimation`. Use `AnimatedToast.show` with
  `expandAnimation: false`, or run `dart fix --apply`. See the
  [migration guide](https://github.com/RichardM20/animated_toast#migrating-to-200).

## 1.2.0

Existing code keeps working. The new features are options. What changes without
asking for it is under "Changed".

### Added

- `AnimatedToast.task` follows a `Future`: a circle with a spinner that expands
  with the result.
- `AnimatedToast.custom` shows a toast with a design of your own.
- `AnimatedToast.configure` sets a theme, a behavior and a queue for the whole
  app. With `maxVisible`, toasts no longer cover each other, and those that do
  not fit on screen wait.
- Toasts can be shown without a `context`, through a `navigatorKey`.
- `AnimatedToastType` sets the icon and the colors of a toast.
- `AnimatedToastAction` adds a button to a toast.
- `AnimatedToastHandle.update` changes a toast that is on screen, and `phase`
  tells in which moment of its life it is.
- `AnimatedToastBehavior` sets whether a toast closes with a tap or a swipe, and
  whether it stays while the user holds it or points at it.
- `AnimatedToastStyle` accepts a maximum width, line limits, text styles, and
  the duration and the curve of the expansion.
- `AnimatedToast.dismissAll` closes every toast.

### Changed

- On screens wider than 700, a toast is at most 560 wide instead of 80% of the
  screen. Set `maxWidth` to change it.
- Users can swipe a toast away. Set `swipeToDismiss` to `false` to avoid it.
- A toast without a `size` grows if its text needs more height, up to the height
  of the screen. With a large system text size, it shows more lines.
- In right-to-left languages, the icon is on the right and the text follows it.
- A toast that enters from the left or right always travels the width of the
  screen, so its speed can differ from earlier versions.

### Fixed

- A toast with a fixed `size` ends long text with an ellipsis instead of
  overflowing, and never gets wider than the screen.

## 1.1.0

Existing code keeps working. See the
[migration guide](https://github.com/RichardM20/animated_toast/tree/v1.2.0#migrating-from-10x)
for the one deprecated method.

### Added

- `AnimatedToast.show` returns an `AnimatedToastHandle`, with `dismiss()` to
  close the toast from code and `isVisible` to know whether it is on screen.
- `AnimatedToast.show` accepts `expandAnimation`. Set it to `false` for a toast
  that enters already expanded.
- Screen readers announce toasts.
- `MessageData` has a `const` constructor.

### Deprecated

- `AnimatedToast.simpleAnimation`. Use `AnimatedToast.show` with
  `expandAnimation: false`, or run `dart fix --apply`. It will be removed in
  2.0.0.

### Changed

- The package no longer imports `package:flutter/material.dart`, which Flutter
  has deprecated. It works in apps that use it and in apps that use
  `package:material_ui`.
- Toasts no longer sit inside a `Material` widget. If your custom leading widget
  needs one, such as an `InkWell`, wrap it in
  `Material(type: MaterialType.transparency)`.
- Without `animationAlignment`, a toast enters from the side where it rests.
  Before, toasts at the bottom crossed the screen from the top.
- The documentation covers the whole public API.

### Fixed

- Text no longer overflows at large system text sizes, unless you set `size`.
- Text is readable on the default white background in dark themes.
- A toast at the bottom stays above the keyboard.
- On wide screens, a toast that enters from the left or right starts out of the
  screen instead of appearing in the middle of it.
- `AnimatedToastBoxDecoration` compares its two background colors in `==`.
- No timers stay pending when the app or a widget test ends before the toast.

## 1.0.3

- New method: simpleAnimation added

## 1.0.2

### Description

- onDimiss action added
- example preview added

## 1.0.1

### Description

- Internal adjustments with GitHub Actions.

## 1.0.0

### Description

- Initial release of the animated toast package.

