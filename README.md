# Toastr Flutter

Toast notifications for Flutter with no `BuildContext` required, smooth animations, Promise API, and keyboard avoidance.

[![pub package](https://img.shields.io/pub/v/toastr_flutter.svg)](https://pub.dev/packages/toastr_flutter)

## Install

```yaml
dependencies:
  toastr_flutter: ^2.8.0
```

```bash
flutter pub get
```

## Quick start

```dart
import 'package:toastr_flutter/toastr.dart';

Toastr.success('Profile saved');
Toastr.error('Could not save profile');
Toastr.warning('Check your connection');
Toastr.info('A new version is available');
```

No setup is required for most apps. For nested navigators, use:

```dart
MaterialApp(builder: Toastr.builder, home: const HomeScreen());
```

## Promise API

```dart
final profile = await Toastr.promise(
  api.saveProfile(),
  loading: 'Saving profile...',
  success: 'Profile saved',
  error: 'Could not save profile',
);
```

Or:

```dart
await api.saveProfile().withToastr(
  loading: 'Saving...',
  success: 'Saved',
  error: 'Failed',
);
```

`loading` and `promise` show a loader while the operation is pending.

## Preset toasts

Preset toasts keep a focused API: `message` is required and the common
semantic controls are named optional parameters.

```dart
Toastr.warning(
  'Review the required fields',
  title: 'Attention',
  position: ToastrPosition.topRight,
  duration: const Duration(seconds: 6),
  showProgressBar: true,
  showCloseButton: true,
);
```

Add a button with `action`:

```dart
Toastr.success(
  'Message deleted',
  action: ToastrAction(label: 'Undo', onPressed: restore),
);
```

The close button is off by default. Turn it on for one toast with
`showCloseButton: true`, or for all of them with
`Toastr.configure(showCloseButton: true)`.

For colors, animations, custom content, gestures, and every other advanced
setting, use `Toastr.custom(ToastrConfig(...))`. Anything the config does not
set comes from `Toastr.configure()`.

## Styles

| Style | Look |
| --- | --- |
| `ToastrStyle.card` (default) | Neutral surface with a colored icon. Follows the app's light or dark theme. |
| `ToastrStyle.filled` | The type color fills the toast. |
| `ToastrStyle.translucent` | Translucent black surface. |

```dart
Toastr.configure(style: ToastrStyle.filled);

// Reset all global defaults (including nullable overrides like margin).
Toastr.resetConfig();
```

### Upgrading from 2.6

The default style is now `card`, type icons are shown with it, and the default
theme is `ToastrTheme.system`. To keep the previous look:

```dart
Toastr.configure(style: ToastrStyle.filled, theme: ToastrTheme.light);
```

`useTypeColors` still works: `true` selects `filled` and `false` selects
`translucent`.

## Coming from fluttertoast

| fluttertoast | toastr_flutter |
| --- | --- |
| `Fluttertoast.showToast(msg: 'Hi')` | `Toastr.show('Hi')` |
| `gravity: ToastGravity.TOP` | `position: ToastrPosition.topCenter` |
| `timeInSecForIosWeb: 3` | `duration: const Duration(seconds: 3)` |
| `backgroundColor`, `textColor` | `Toastr.custom(ToastrConfig(...))` |
| `FToast().init(context)` + `showToast(child: ...)` | `Toastr.custom(ToastrConfig(content: ...))` |
| `Fluttertoast.cancel()` | `Toastr.clearAll()` |

Toasts are drawn by Flutter, so they look the same on Android, iOS, web, macOS,
Windows and Linux. They are only visible while your app is on screen: if you
need a native Android toast that shows over other apps, use `fluttertoast`.

## Queue

When several notifications are created together, choose their handling policy:

```dart
Toastr.configure(queueStrategy: ToastrQueueStrategy.queue);
```

Available policies are `queue`, `dropNewest`, and `dropOldest`.

## String helpers

```dart
'Profile saved'.toastrSuccess();
'Check your connection'.toastrWarning();
```

## Custom toasts

```dart
Toastr.custom(
  ToastrConfig(
    type: ToastrType.error,
    message: 'Payment failed',
    title: 'Try again',
    action: ToastrAction(
      label: 'Retry',
      onPressed: retryPayment,
    ),
  ),
);
```

```dart
final id = Toastr.loading('Uploading...');
await uploadFile();
Toastr.dismiss(id);
```

## State management

```dart
Future<void> save() => repository.save().withToastr(
  loading: 'Saving...',
  success: 'Saved',
  error: 'Failed',
);
```

## Demo

```bash
cd example
flutter run -d chrome
```

![Toastr Flutter notifications in action](screenshots/desktop02.png)

## License

Apache-2.0
