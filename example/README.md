# Toastr Flutter Example

This example app demonstrates the features of the `toastr_flutter` package.

## Running the example

```bash
cd example
flutter run
```

## Features demonstrated

### 1. Zero-setup preset methods (no `BuildContext` required)

```dart
import 'package:toastr_flutter/toastr.dart';

Toastr.success('Operation completed!');
Toastr.error('Something went wrong.');
Toastr.warning('Please check your input.');
Toastr.info('A new version is available.');
Toastr.blank('Plain notification without an icon.');
```

### 2. Loading & Promise API

```dart
// Manual loading toast
final id = Toastr.loading('Uploading file...');
await uploadFile();
Toastr.dismiss(id);

// Automatic Future tracking
await Toastr.promise(
  fetchData(),
  loading: 'Fetching data...',
  success: 'Data loaded!',
  error: 'Failed to load data',
);

// Or using the Future extension
await fetchData().withToastr(
  loading: 'Fetching...',
  success: 'Done!',
  error: 'Failed',
);
```

### 3. Global configuration & theming

```dart
Toastr.configure(
  position: ToastrPosition.bottomCenter,
  theme: ToastrTheme.system,
  compact: false,
  avoidKeyboard: true,
  maxVisible: 1,
  queueStrategy: ToastrQueueStrategy.queue,
);

// Restore all defaults (including nullable overrides)
Toastr.resetConfig();
```

### 4. Custom toasts

Use `Toastr.custom(ToastrConfig(...))` for full control over animations,
durations, easing curves, action buttons, swipe directions, custom icons,
progress bars, and dark/system themes.

### 5. Managing active notifications

- `Toastr.dismiss(id)` — dismiss a specific toast with its exit animation
- `Toastr.clearLast()` — dismiss the most recent toast
- `Toastr.clearAll()` — clear all active and queued toasts
