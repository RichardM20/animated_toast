## 1.1.0

Existing code keeps working. See the
[migration guide](https://github.com/RichardM20/animated_toast#migrating-from-10x-to-11)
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

