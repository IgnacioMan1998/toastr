# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.8.0] - 2026-12-28

### Added

- `action` in every preset: `Toastr.success('Deleted', action: ...)`.
- `ToastrConfig.withDefaults()`.

### Changed

- `Toastr.custom()` now uses the values of `Toastr.configure()` for everything
  the config does not set. Custom toasts without a `position` now appear at the
  bottom center, like the presets.
- `Toastr.show()` shows a neutral toast. It no longer guesses the type from
  English words; pass `type` to choose one.
- The close button is always opt-in: `Toastr.promise` no longer forces it on
  errors.

### Fixed

- Showing a toast never throws because of its text or durations. Messages that
  look like HTML are shown as is, and out-of-range durations are clamped.
- A promise that settled while its loading toast was queued left that toast on
  screen forever.
- The result of a promise is shown even if the loading toast was dismissed.
- `showMethod` and `hideMethod` now control the animation.

### Deprecated

- `extendedTimeout`, `stackOverlap`, and `showCircularProgress`, which never had
  any effect.

## [2.7.0] - 2026-12-28

### Added

- **`ToastrStyle`**: `card`, `filled`, and `translucent` surfaces, available in
  `ToastrConfig` and `Toastr.configure()`.
- README guide for projects coming from `fluttertoast`.

### Changed

- **New default look**: toasts use `ToastrStyle.card`, a neutral surface with a
  colored type icon. Use `Toastr.configure(style: ToastrStyle.filled)` to keep
  the previous solid colors.
- The default theme is now `ToastrTheme.system`.
- `useTypeColors` is now a shorthand for `style`.

### Fixed

- Low contrast of the message under a title in filled toasts.
- Low contrast of the close icon on light surfaces.
- Text color now adapts to a custom `backgroundColor` in card and blank toasts.

## [2.6.0] - 2026-12-20

### Added

- **`ToastrTheme.system`**: Automatically adapts toast surface, border, text,
  and close-icon colors to `Theme.of(context).brightness`.
- **`Toastr.resetConfig()`**: Resets global configuration and queue settings
  (`maxVisible`, `queueStrategy`) back to defaults, including nullable overrides
  such as `margin`, `borderRadius`, `iconTheme`, `titleStyle`, and
  `messageStyle`.

### Fixed

- **Single auto-dismiss timer & lifecycle**: Consolidated the competing timers
  between `ToastrService` and `ToastrWidget` into a single source of truth.
  - Exit animations now play consistently on auto-dismiss, tap, swipe, close
    button, and programmatic `Toastr.dismiss(id)`.
  - `config.onDismiss` is now invoked **exactly once** on every dismissal path.
  - `ToastrType.loading` toasts never auto-dismiss.
  - Hover pause/resume tracks exact remaining duration across repeated hovers.
  - `didChangeAppLifecycleState` pauses and resumes both dismissal timers and
    progress indicators.
- **`Toastr.promise()` & `ToastrService.update()`**: Added `didUpdateWidget`
  handling in `ToastrWidget` so transitioning a toast (e.g. `loading` →
  `success` or `error`) re-triggers icon animations, resets/starts the progress
  bar, and applies the updated auto-dismiss duration.
- **Wired previously unused config properties**:
  - `avoidKeyboard` now lifts bottom-positioned toasts above
    `MediaQuery.viewInsetsOf(context).bottom`.
  - `ToastrTheme.dark` now applies proper dark surface, border, text, and close
    button colors (including `blank` and non-colorized toasts).
  - `compact` now applies tighter padding, font sizes, and icon/button density.
  - `showDuration`, `hideDuration`, `showEasing`, and `hideEasing` are now
    wired into the enter/exit animation controllers.
- **Layout, gestures, accessibility & performance**:
  - Removed duplicate `margin` application and the mixed-margin `assert` crash
    in stacked toasts.
  - Constrained toast max width safely within the viewport on narrow screens
    (`<382px`).
  - Fixed `SwipeDismissDirection.both` to track horizontal and vertical drag
    deltas independently without `AnimatedContainer` drag lag.
  - Made overlay discovery return gracefully instead of throwing in release
    mode when called before the first frame or without an `Overlay`.
  - Removed the hidden infinite `_LoaderIcon` animation underneath `success`
    and `error` icons.
  - Fixed `ToastrValidator` false positives on harmless strings like
    `'online=true'` or `'one=1'` while preserving HTML/script injection checks.
  - Added full `SafeArea` (left/right landscape insets), RTL
    (`EdgeInsetsDirectional`), and `MediaQuery.disableAnimationsOf(context)`
    support.
- **pub.dev & Flutter 3.27+ compatibility**:
  - Replaced `Matrix4.translateByDouble` / `scaleByDouble` with standard
    `Transform.translate` / `Transform.scale`.
  - Removed deprecated `package_api_docs` lint rule and fixed untyped `catch`
    in `Toastr.promise()`.
  - Updated SDK constraints to `sdk: '>=3.6.0 <4.0.0'` and
    `flutter: '>=3.27.0'`.

## [2.5.4] - 2026-10-25

### Changed

- Refined the default semantic palette to use clear, conventional colors:
  success `#2E7D32`, error `#C24141`, warning `#9A6700`, and info `#2563A8`.
- Restored the original neutral `blank` toast surface: white background, dark
  text, a subtle gray border, and a light close button.
- Updated the example and installation snippet to match this release.

### Fixed

- Rapid consecutive notifications are displayed in first-in, first-out order
  when the queue strategy is enabled.
- When an overlay is unmounted during a toast animation, the service now
  cancels stale timers and clears obsolete queue state so later notifications
  render in the replacement overlay.

### Tests

- Added regression coverage for rapid consecutive toasts and overlay cleanup
  during an in-progress animation.

## [2.5.3] - 2026-09-17

### Breaking changes

- Preset APIs (`success`, `error`, `warning`, `info`, `loading`, `blank`, and
  `show`) no longer accept `ToastrOptions`. Their common semantic controls are
  explicit named parameters; `message` remains the only required argument.
- `ToastrOptions` is no longer exported. Use `Toastr.custom(ToastrConfig(...))`
  for colors, animations, actions, gestures, custom content, and other advanced
  customization.

### Changed

- Updated the solid semantic palette: success `#166534`, error `#B91C1C`,
  warning `#B45309`, and info `#1D4ED8`.
- Updated the example and documentation to use the new preset and custom-toast
  API boundaries.

## [2.5.2] - 2026-09-06

### Added

- `String` helpers: `toastrSuccess`, `toastrError`, `toastrWarning`, `toastrInfo`, and `toastrLoading`.
- `Future.withToastr()` as a concise Promise API.
- `ToastrQueueStrategy` with `queue`, `dropNewest`, and `dropOldest` policies.
- Semantic tap actions for dismissible toasts and toast action buttons.

### Changed

- **Migration to a clearer default experience:** semantic toasts now use their
  type color as the full surface. Use `useTypeColors: false` to keep the
  translucent-black appearance.
- Built-in success, error, warning, and info icons are now opt-in. Add
  `showTypeIcons: true` when an icon is desired.
- Toasts are presented one at a time by default, with later notifications
  queued. Use `Toastr.configure(queueStrategy: ...)` to choose how new
  notifications are handled while a toast is visible.
- Refined the entry animation for a faster, lighter transition.
- Updated the default success, error, warning, and info colors for stronger
  contrast and a more consistent visual system.

### Migration

This release modernizes the default toast experience while preserving simple
opt-in controls. Review visual snapshots after upgrading: enable
`showTypeIcons` if your UI relies on built-in icons, or set
`useTypeColors: false` if it relies on the previous neutral surface.

### Fixed

- `maxVisible` again allows the configured number of simultaneous toasts.
- `customIcon` is rendered for every toast type, including blank toasts.

## [2.5.0] - 2026-05-25

### Added

- 🎨 **`titleStyle`**: Custom `TextStyle` for the toast title — `titleStyle: TextStyle(fontFamily: 'Poppins', fontSize: 16)`. Merged on top of defaults so only the fields you set are overridden.
- 📝 **`messageStyle`**: Custom `TextStyle` for the toast message — `messageStyle: TextStyle(fontFamily: 'Poppins', letterSpacing: 0.2)`. Same merge behavior.
- Both properties available on `ToastrOptions` and `ToastrConfig`.

### Changed

- 🔵 **Default position**: Changed from `topRight` to `bottomCenter` — better UX on mobile.
- 📐 **Border radius**: Increased from `8px` to `12px` for a more modern look. Still overridable via `borderRadius`.
- 🔤 **Typography hierarchy**: Title is now `15px / w700`; message is `13px / w400` with `75%` opacity when a title is present, giving a clear visual hierarchy.
- 🔘 **Action button style**: Replaced underline text with a pill-shaped container (`border-radius: 20px`, accent color at `12%` opacity) — consistent with modern mobile design.
- 📦 **`ToastrOptions`**: Unified optional-parameter object now passed as second argument to all helper methods, eliminating parameter duplication across the API.

## [2.4.0] - 2026-05-11

### Added

- 📦 **Compact mode**: Reduced-padding layout for dense UIs — `compact: true`
- 🔵 **Circular progress indicator**: Show a circular countdown ring instead of a linear bar — `showCircularProgress: true`
- ⌨️ **Keyboard avoidance**: Toast automatically slides above the soft keyboard when it appears — `avoidKeyboard: true` (default)
- 🎨 **`iconTheme`**: Override type-based icon colors independently — `iconTheme: ToastrIconTheme(primary: Colors.purple, secondary: Colors.white)`
- 📐 **`borderRadius`**: Custom border radius for the toast container — `borderRadius: BorderRadius.circular(16)`
- 🔢 **`gutter`**: Configurable spacing between stacked toasts (mirrors react-hot-toast's `gutter` prop) — `gutter: 12`
- 🔢 **`stackOverlap`**: Configurable vertical overlap between stacked toasts — `stackOverlap: 4`
- 🆕 **New type**: `ToastrIconTheme` class with `primary` and `secondary` color properties

## [2.3.0] - 2026-04-19

### Added

- 📚 **Toast stacking system**: Toasts now stack in a single overlay container instead of separate overlays — no more overlapping
- 📥 **Toast queue with `maxVisible`**: Configure max visible toasts (default 5). Excess toasts queue and appear when space opens — `Toastr.configure(maxVisible: 3)`
- 🔘 **Action buttons**: Add action buttons inside toasts — `Toastr.success('Deleted', action: ToastrAction(label: 'Undo', onPressed: () => restore()))`
- ♿ **Accessibility (a11y)**: Toasts wrapped in `Semantics(liveRegion: true)` with descriptive labels for screen readers
- 📳 **Haptic feedback**: Trigger haptic feedback on toast appearance — `enableHapticFeedback: true, hapticFeedbackType: HapticFeedbackType.heavy`
- ↕️ **Configurable swipe direction**: Control swipe-to-dismiss direction — `swipeDismissDirection: SwipeDismissDirection.vertical` (horizontal, vertical, both, none)
- 🎬 **Custom animation builders**: Provide custom enter/exit animations — `enterAnimationBuilder: (child, animation) => FadeTransition(...)`
- ⏸️ **Lifecycle awareness**: Timers pause when app goes to background and resume when app returns
- ⏯️ **Hover timer pause/resume**: Timer remaining is tracked precisely and resumes from where it left off
- 🆕 **New types**: `ToastrAction`, `SwipeDismissDirection` enum, `HapticFeedbackType` enum
- 🧪 **15 new tests** (91 total) covering all new features

### Changed

- `ToastrService` now uses a single overlay container with stacked toasts (was one overlay per toast)
- `ToastrService` is now a `WidgetsBindingObserver` for lifecycle-aware timer management
- Swipe-to-dismiss respects `swipeDismissDirection` config (was always horizontal)

## [2.2.0] - 2026-04-19

### Added

- 👆 **`onTap` callback**: Execute custom actions when a toast is tapped — `Toastr.success('Saved!', onTap: () => navigate())`
- 👋 **`onDismiss` callback**: Get notified when a toast is dismissed (by any means) — `Toastr.info('Done', onDismiss: () => cleanup())`
- 🎨 **`accentColor`**: Override the default type-based accent color for progress bar and icons — `accentColor: Colors.purple`
- 📐 **`maxWidth`**: Configurable max width (previously hardcoded at 350px) — `maxWidth: 500`
- 🧩 **`content` widget**: Provide a custom `Widget` to replace the default text — `content: Row(children: [Icon(...), Text(...)])`
- 📏 **`margin`**: Custom margin/offset from screen edges — `margin: EdgeInsets.only(top: 60)`
- 🌗 **`ToastrTheme`**: Dark theme support — `theme: ToastrTheme.dark` (bg `#1C1917`, text `#F5F5F4`)
- 🔄 **`reverseOrder`**: Stack new toasts above or below existing ones — `reverseOrder: true`
- 🎭 **`containerDecoration`**: Full `BoxDecoration` override for complete style control — `containerDecoration: BoxDecoration(...)`
- ⚙️ **Global config for new options**: `Toastr.configure(theme: ToastrTheme.dark, maxWidth: 500, margin: ..., reverseOrder: true)`
- 🧪 **15 new tests** (76 total) covering all new features

### Changed

- Close button color adapts to dark/light theme automatically
- Box shadow intensity adapts to dark/light theme
- Margin config now affects positioning offsets from screen edges

## [2.1.0] - 2026-04-19

### Added

- 🎬 **react-hot-toast animations**: Faithful recreation of all react-hot-toast animation sequences
  - **Enter**: `translateY(-200%) scale(0.6) opacity(0.5)` → `translateY(0) scale(1) opacity(1)`, 350ms `cubic-bezier(.21,1.02,.73,1)`
  - **Exit**: `scale(1) opacity(1)` → `translateY(-150%) scale(0.6) opacity(0)`, 400ms `cubic-bezier(.06,.71,.55,1)`
  - **Direction-aware**: Top toasts slide down from above, bottom toasts slide up from below
- ✅ **Animated success icon**: Circle scales in from 0 with 45° rotation (300ms, delay 100ms) + checkmark line draws progressively (200ms, delay 200ms)
- ❌ **Animated error icon**: Circle scales in (300ms, delay 100ms) + two X lines appear sequentially (150ms each, delays 150ms/180ms)
- 🔄 **Layered icon system**: Loader spinner underneath with status icon overlay (matches toast-icon.tsx architecture)
- 🎯 **AnimatedIconWrapper**: Warning, info, and custom icons scale in from 0.6 with opacity 0.4 (300ms, delay 120ms, `cubic-bezier(0.175, 0.885, 0.32, 1.275)`)
- 🍞 **Loading toast**: `Toastr.loading('Loading...')` — shows animated spinner, stays until dismissed
- 📨 **Blank toast**: `Toastr.blank('Message')` — plain text toast without icon
- 🔮 **Promise API**: `Toastr.promise(future, loading:, success:, error:)` — auto-transitions loading → success/error
- 🔖 **Toast IDs**: All methods return a `String` ID for programmatic control
- 🗑️ **Dismiss by ID**: `Toastr.dismiss(id)` — dismiss a specific toast, or `dismiss()` for all
- 🏷️ **`Toastr` alias**: Short alias class — `Toastr.success('Done!')`, `Toastr.promise(...)`, etc.

### Changed

- Replaced old `showMethod`/`hideMethod` animation system with fixed react-hot-toast-style enter/exit animations (config properties kept for API compatibility)
- Replaced `_showController`/`_hideController` with `_enterController`/`_exitController`
- Success/error icons now use animated `CustomPaint` + `Container` instead of static painters

### Fixed

- 🛡️ **Opacity assertion crash**: Clamped all opacity values to `[0.0, 1.0]` to prevent `Opacity` widget assertion failures from overshooting cubic-bezier curves

## [2.0.0] - 2026-04-18

### BREAKING CHANGES

- 🚀 **Zero-setup API**: Removed `BuildContext` from all methods — no context, no `init()`, no `navigatorKey` needed
  - `Toastr.success('Message')` instead of `Toastr.success(context, 'Message')`
  - `Toastr.custom(config)` instead of `Toastr.custom(context, config)`
  - `ToastrService.show(config)` instead of `ToastrService.show(config, context)`

### Added

- 🔍 **Auto overlay discovery**: Service automatically finds the app's `Overlay` from the widget tree via `WidgetsBinding.instance.rootElement` — no manual wiring required
- 🎨 **Modern UI redesign**: Completely rewritten toast widget with:
  - Light Tailwind-style backgrounds with colored accent stripe
  - Circular icon containers with multi-layer shadows
  - Gradient progress bar
  - Swipe-to-dismiss gesture (80px threshold)
  - Hover scale animation (1.02x)
- 🔧 **`Toastr.configure()`**: New method to set global defaults (position, duration, progress bar, etc.)
- ✅ **56 unit tests**: Comprehensive coverage for config, validator, helper, widget, and enums

### Fixed

- 🔒 **XSS sanitization regex**: Fixed double-escaped regex for inline event handlers with single quotes
- 🧹 **Memory leak**: Replaced non-cancellable `Future.delayed` with tracked `Timer` instances; timers cancelled on dismiss and `dispose()`
- 🎯 **Auto-detection false positives**: Word-boundary regex prevents "Error successfully handled" from being detected as error
- 🛡️ **Mutable `defaultConfig`**: Now private with read-only getter; only modifiable via `configure()`

### Removed

- `BuildContext` parameter from all public methods
- `improved_toastr_widget.dart` (dead code, was never exported)
- `ToastrService.init()` and `Toastr.init()` (no longer needed)

### Changed

- SDK constraint relaxed from `^3.9.0` to `>=3.4.0 <4.0.0`
- Flutter constraint set to `>=3.22.0`
- Updated deprecated `Color` API calls with `withValues(alpha:)` helper

### Migration

```dart
// Before (v1.x)
Toastr.success(context, 'Done!');
Toastr.custom(context, config);

// After (v2.0.0)
Toastr.success('Done!');
Toastr.custom(config);
```

## [1.0.0+7] - 2025-09-04

### Fixed

- 🖼️ **Screenshots Visibility on pub.dev**: Fixed images not displaying on pub.dev
  - Updated all screenshot paths from local `screenshots/` to GitHub Raw URLs
  - Changed image sources to use `https://raw.githubusercontent.com/IgnacioMan1998/toastr/main/screenshots/`
  - Ensures screenshots are publicly accessible and display correctly on pub.dev package page

### Enhanced

- 📦 **Package Distribution**: Improved package presentation on pub.dev
  - Screenshots now properly visible to potential users browsing pub.dev
  - Enhanced package discoverability with visual documentation
  - Professional appearance with working image gallery

### Technical

- 🔗 **URL Management**: Migrated from relative to absolute image URLs
  - All screenshot references now use GitHub Raw CDN
  - Improved reliability for documentation across different platforms
  - Future-proof image hosting solution

## [1.0.0+6] - 2025-09-04

### Changed

- 📄 **License Update**: Migrated from MIT License to Apache License 2.0
  - Updated LICENSE file to Apache License 2.0, January 2004
  - Updated README.md badges and license section to reflect Apache 2.0
  - Ensures better compatibility with enterprise and commercial usage

### Enhanced

- 🎨 **Documentation Visual Improvements**:
  - Added professional screenshot section with styled borders and shadows
  - Implemented responsive HTML tables for better screenshot presentation
  - Enhanced visual appeal with device-like gray borders (`#6B7280`)
  - Added comprehensive visual documentation for desktop and mobile experiences

### Fixed

- 🔧 **Badge and Link Corrections**:
  - Fixed malformed license badge syntax in README.md
  - Corrected all external links to point to proper Apache License resources
  - Ensured consistency between documentation and actual license file

### Technical

- 📦 **Package Metadata**:
  - Updated package version to 1.0.0+6
  - Maintained compatibility with existing API
  - No breaking changes - purely metadata and documentation updates

## [1.0.0+5]

### Fixed

- 🐛 **Static Analysis Issues**: Resolved all formatting and linting issues
  - Fixed Dart formatter compliance across all source files
  - Removed empty test files that were causing compilation errors
  - Improved code documentation and comments for better maintainability

### Enhanced

- 📝 **Documentation Improvements**:
  - Enhanced class-level documentation with comprehensive examples
  - Added detailed parameter descriptions and usage guidelines
  - Improved inline comments for better code readability
  - Updated README with more comprehensive API documentation

### Technical Improvements

- ✨ **Code Quality**:
  - Formatted all Dart files according to official style guide
  - Enhanced type safety and null safety compliance
  - Improved error handling and edge case coverage
  - Optimized import statements and dependency organization

### Package Metadata

- 📦 **pub.dev Optimization**:
  - Enhanced package description for better discoverability
  - Added relevant topics and keywords
  - Improved package metadata for better pub.dev scoring
  - Updated homepage and documentation links

## [1.0.0+3]

### BREAKING CHANGES

- 🔄 **Context-Based Architecture**: Reverted auto-initialization approach for better performance and security
  - All methods now require `BuildContext` parameter (similar to SnackBar)
  - `Toastr.success(context, 'message')` instead of `Toastr.success('message')`
  - Removes performance overhead and security vulnerabilities of auto-detection
  - No more manual initialization required - context passed directly to each method

### Changed

- **API Updates**: All Toastr methods now require BuildContext as first parameter:
  - `Toastr.show(context, message)`
  - `Toastr.success(context, message)`
  - `Toastr.error(context, message)`
  - `Toastr.warning(context, message)`
  - `Toastr.info(context, message)`
  - `Toastr.custom(context, config)`

### Removed

- Auto-initialization system and related methods
- Resource-intensive overlay detection
- Health check system (no longer needed)
- Smart auto-detection features (replaced with explicit context)
- `initialize()` method (no longer needed)
- `resetAutoInitialization()` method (no longer needed)
- `isHealthy` getter (no longer needed)

### Benefits of New Approach

- **Better Performance**: No background scanning or auto-detection overhead
- **Enhanced Security**: No automatic context detection reduces potential vulnerabilities
- **Simpler Architecture**: Direct context passing eliminates complex initialization logic
- **Improved Reliability**: No dependency on auto-detection mechanisms
- **Flutter-like API**: Consistent with SnackBar and other Flutter APIs

### Migration

Update your code to pass `BuildContext` as the first parameter:

```dart
// Before (v1.0.0+2)
Toastr.success('Message');
ToastrService.instance.initialize(Overlay.of(context)); // Manual initialization

// After (v1.0.0+3)
Toastr.success(context, 'Message'); // No initialization needed
```

## [1.0.0+2]

### Fixed

- 🐛 **Error notification issue**: Fixed `ArgumentError` exception when showing error notifications
  - Removed invalid default duration of 0 seconds that violated minimum duration security constraint
  - Error notifications now properly inherit the default duration (5 seconds) when not specified
- 🔒 **Security validation**: Enhanced duration validation to prevent configurations below minimum threshold (100ms)
- 📝 **Code documentation**: Added comprehensive documentation for all public members to eliminate warnings
- 🛠️ **Parameter ordering**: Fixed constructor parameter ordering to follow Flutter conventions (required parameters first)

### Enhanced

- 📚 **Complete API documentation**: All public classes, methods, and properties now have detailed documentation
- 🧹 **Code quality improvements**:
  - Replaced `print` statements with `debugPrint` for better production behavior
  - Enhanced exception handling with specific exception types
  - Improved code organization and formatting
- ✅ **Zero analysis warnings**: Achieved clean code analysis with no warnings or issues
- 🎯 **Better developer experience**: Improved IntelliSense and documentation tooltips in IDEs

### Technical Improvements

- Enhanced `Toastr.error()` method to use proper default duration
- Improved security validation in `ToastrValidator` with better error messaging
- Added proper imports for Flutter foundation framework
- Refined enum documentation for better API clarity

## [1.0.0+1]

### Added

- 📱 **Responsive design support**: Optimized layouts for mobile, tablet, and desktop devices
- 🎯 **Device-specific sizing**:
  - **Mobile**: Compact layout with appropriate touch targets
  - **Tablet**: Medium-sized notifications with enhanced readability
  - **Desktop**: Larger notifications with increased text and icon sizes
- 🔧 **Smart layout adjustments**:
  - Dynamic width constraints based on screen size
  - Responsive margins and padding
  - Scalable font sizes for better readability
  - Adaptive icon sizes (20px mobile, 24px tablet, 26px desktop)
  - Responsive close button sizing

### Enhanced

- 🎨 **Improved visual hierarchy**: Better text scaling across different devices
- 📐 **Adaptive spacing**: Container padding and margins adjust based on screen size
- 🎯 **Better touch targets**: Larger interactive elements on mobile devices
- 🖥️ **Desktop optimization**: Enhanced hover effects and larger content for desktop users

### Technical Improvements

- Added `ResponsiveDimensions` class for better dimension management
- Improved breakpoint logic (Mobile: <768px, Tablet: 768-1024px, Desktop: >1024px)
- Enhanced positioning service with responsive margins
- Better adaptation to high DPI displays

## [1.0.0]

### Added

- 🎉 **Initial release** of the Toastr Flutter package (published as `toastr_flutter`)
- ✨ **Four notification types**: success, error, warning, and info with predefined colors and icons
- 🎨 **Multiple positioning options**: topLeft, topCenter, topRight, bottomLeft, bottomCenter, bottomRight, and center
- 🎭 **Rich animation support**:
  - Show animations: fadeIn, slideDown, slideUp, slideLeft, slideRight, show
  - Hide animations: fadeOut, slideUp, slideDown, slideLeft, slideRight, hide
  - Customizable easing curves for both show and hide animations
- ⚙️ **Comprehensive configuration options**:
  - Custom titles and messages
  - Configurable duration and extended timeout
  - Dismissible notifications with tap-to-dismiss
  - Optional close button
  - Custom icons and colors (background and text)
  - Progress bar support
  - Duplicate prevention system
- 🔒 **Security features**:
  - Input validation and sanitization
  - Rate limiting to prevent spam
  - Maximum active notifications limit
  - Security event logging
- 🎯 **Easy-to-use API**:
  - Static helper methods: `Toastr.success()`, `Toastr.error()`, etc.
  - Full configuration support via `ToastrConfig` class
  - Global configuration management
  - Service-based architecture with `ToastrService`
- 🎪 **Interactive features**:
  - Hover effects with pause-on-hover functionality
  - Auto-dismiss with configurable timing
  - Manual dismissal support
  - Clear all notifications functionality
- 📱 **Flutter integration**:
  - Overlay-based rendering for optimal performance
  - Material Design compliance
  - Support for Flutter 3.0+ and Dart 3.9+
- 🧪 **Comprehensive testing**:
  - Unit tests for core functionality
  - Security validation tests
  - Error handling tests
- 📚 **Complete documentation**:
  - Detailed README with examples
  - API reference documentation
  - Working example application
- 🔧 **Developer experience**:
  - Type-safe configuration
  - Null-safety support
  - Lint-compliant code
  - Professional project structure

### Technical Details

- **Minimum Flutter version**: 3.0.0
- **Minimum Dart SDK**: 3.9.0
- **Dependencies**: Only Flutter SDK (no external dependencies)
- **Platform support**: All Flutter-supported platforms

### Example Usage

```dart
// Basic usage
Toastr.success('Operation completed successfully!');
Toastr.error('Something went wrong!');
Toastr.warning('Please check your input');
Toastr.info('Here is some useful information');

// Advanced usage with custom configuration
Toastr.custom(
  ToastrConfig(
    type: ToastrType.success,
    message: 'Custom notification',
    title: 'Success',
    duration: Duration(seconds: 5),
    position: ToastrPosition.bottomCenter,
    showMethod: ToastrShowMethod.slideUp,
    hideMethod: ToastrHideMethod.fadeOut,
    showProgressBar: true,
    showCloseButton: true,
  ),
);
```

### Documentation

- Comprehensive README with installation guide, usage examples, and API reference
- Working example application demonstrating all features
- Complete API documentation for all public classes and methods

---

## [Unreleased]

### Planned Features

- Custom animation curves support
- Sound effects for notifications
- Notification queuing system
- Theme integration with Flutter's ThemeData
- Accessibility improvements (screen reader support)
- Custom notification layouts
- Notification history/log
- Analytics and usage tracking options

---

**Note**: This changelog follows the [Keep a Changelog](https://keepachangelog.com/en/1.0.0/) format and [Semantic Versioning](https://semver.org/spec/v2.0.0.html) principles.
