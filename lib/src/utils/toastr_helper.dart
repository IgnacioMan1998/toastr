import 'package:flutter/material.dart';

import '../models/toastr_config.dart';
import '../models/toastr_type.dart';
import '../services/toastr_service.dart';

/// Helper class with convenient methods for showing different types of toastrs.
///
/// **Zero setup required.** Just call static methods from anywhere:
///
/// ```dart
/// Toastr.success('Operation completed!');
/// Toastr.error(
///   'Something went wrong!',
///   position: ToastrPosition.bottomCenter,
/// );
/// Toastr.loading('Please wait...');
/// Toastr.promise(myFuture, loading: 'Loading...', success: 'Done!', error: 'Failed');
/// ```
///
/// All methods return a `String` toast ID that can be used
/// with [dismiss] or [update].
class Toastr {
  static final ToastrService _service = ToastrService.instance;

  static const ToastrConfig _initialDefaultConfig = ToastrConfig(
    type: ToastrType.info,
    message: '',
    position: ToastrPosition.bottomCenter,
    duration: Duration(seconds: 5),
    showDuration: Duration(milliseconds: 300),
    hideDuration: Duration(milliseconds: 400),
    showMethod: ToastrShowMethod.fadeIn,
    hideMethod: ToastrHideMethod.fadeOut,
    showProgressBar: false,
    showCloseButton: false,
    preventDuplicates: false,
  );

  /// Default configuration used as base for all toastrs.
  ///
  /// Use [configure] to change global defaults safely, or [resetConfig] to
  /// restore the initial defaults.
  static ToastrConfig _defaultConfig = _initialDefaultConfig;

  /// Returns the current default configuration (read-only).
  static ToastrConfig get defaultConfig => _defaultConfig;

  // ---------------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------------

  /// Creates a semantic toast from the supported preset parameters.
  ///
  /// Full appearance and behaviour customization belongs to [custom] through
  /// [ToastrConfig].
  static ToastrConfig _presetConfig(
    ToastrType type,
    String message, {
    String? title,
    Duration? duration,
    ToastrPosition? position,
    bool? showProgressBar,
    bool? showCloseButton,
    bool? preventDuplicates,
    VoidCallback? onTap,
    VoidCallback? onDismiss,
  }) =>
      _defaultConfig.copyWith(
        type: type,
        message: message,
        title: title,
        duration: duration,
        position: position,
        showProgressBar: showProgressBar,
        showCloseButton: showCloseButton,
        preventDuplicates: preventDuplicates,
        onTap: onTap,
        onDismiss: onDismiss,
      );

  static String _showPreset(
    ToastrType type,
    String message, {
    String? title,
    Duration? duration,
    ToastrPosition? position,
    bool? showProgressBar,
    bool? showCloseButton,
    bool? preventDuplicates,
    VoidCallback? onTap,
    VoidCallback? onDismiss,
  }) =>
      _service.show(_presetConfig(
        type,
        message,
        title: title,
        duration: duration,
        position: position,
        showProgressBar: showProgressBar,
        showCloseButton: showCloseButton,
        preventDuplicates: preventDuplicates,
        onTap: onTap,
        onDismiss: onDismiss,
      ));

  /// Auto-detect toast type from message content.
  ///
  /// Uses word-boundary matching to avoid false positives like
  /// "Error successfully handled" being detected as error.
  /// Only matches when keywords appear as standalone words.
  /// Defaults to [ToastrType.info] when no match is found.
  static ToastrType _detectTypeFromMessage(String message) {
    final lowerMessage = message.toLowerCase();

    bool hasWord(String word) => RegExp('\\b$word\\b').hasMatch(lowerMessage);

    if (lowerMessage.startsWith('success') ||
        hasWord('succeeded') ||
        hasWord('completed') ||
        hasWord('created')) {
      return ToastrType.success;
    }

    if (hasWord('error') ||
        hasWord('failed') ||
        hasWord('failure') ||
        hasWord('invalid')) {
      return ToastrType.error;
    }

    if (hasWord('warning') || hasWord('caution') || hasWord('attention')) {
      return ToastrType.warning;
    }

    return ToastrType.info;
  }

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Quick method to show a toast with just a message (auto-detects type from
  /// message content). Pass [type] to override detection.
  ///
  /// Returns the toast ID.
  static String show(
    String message, {
    ToastrType? type,
    String? title,
    Duration? duration,
    ToastrPosition? position,
    bool? showProgressBar,
    bool? showCloseButton,
    bool? preventDuplicates,
    VoidCallback? onTap,
    VoidCallback? onDismiss,
  }) =>
      _showPreset(
        type ?? _detectTypeFromMessage(message),
        message,
        title: title,
        duration: duration,
        position: position,
        showProgressBar: showProgressBar,
        showCloseButton: showCloseButton,
        preventDuplicates: preventDuplicates,
        onTap: onTap,
        onDismiss: onDismiss,
      );

  /// Show a success toastr. Returns the toast ID.
  static String success(String message,
          {String? title,
          Duration? duration,
          ToastrPosition? position,
          bool? showProgressBar,
          bool? showCloseButton,
          bool? preventDuplicates,
          VoidCallback? onTap,
          VoidCallback? onDismiss}) =>
      _showPreset(ToastrType.success, message,
          title: title,
          duration: duration,
          position: position,
          showProgressBar: showProgressBar,
          showCloseButton: showCloseButton,
          preventDuplicates: preventDuplicates,
          onTap: onTap,
          onDismiss: onDismiss);

  /// Show an error toastr. Returns the toast ID.
  static String error(String message,
          {String? title,
          Duration? duration,
          ToastrPosition? position,
          bool? showProgressBar,
          bool? showCloseButton,
          bool? preventDuplicates,
          VoidCallback? onTap,
          VoidCallback? onDismiss}) =>
      _showPreset(ToastrType.error, message,
          title: title,
          duration: duration,
          position: position,
          showProgressBar: showProgressBar,
          showCloseButton: showCloseButton,
          preventDuplicates: preventDuplicates,
          onTap: onTap,
          onDismiss: onDismiss);

  /// Show a warning toastr. Returns the toast ID.
  static String warning(String message,
          {String? title,
          Duration? duration,
          ToastrPosition? position,
          bool? showProgressBar,
          bool? showCloseButton,
          bool? preventDuplicates,
          VoidCallback? onTap,
          VoidCallback? onDismiss}) =>
      _showPreset(ToastrType.warning, message,
          title: title,
          duration: duration,
          position: position,
          showProgressBar: showProgressBar,
          showCloseButton: showCloseButton,
          preventDuplicates: preventDuplicates,
          onTap: onTap,
          onDismiss: onDismiss);

  /// Show an info toastr. Returns the toast ID.
  static String info(String message,
          {String? title,
          Duration? duration,
          ToastrPosition? position,
          bool? showProgressBar,
          bool? showCloseButton,
          bool? preventDuplicates,
          VoidCallback? onTap,
          VoidCallback? onDismiss}) =>
      _showPreset(ToastrType.info, message,
          title: title,
          duration: duration,
          position: position,
          showProgressBar: showProgressBar,
          showCloseButton: showCloseButton,
          preventDuplicates: preventDuplicates,
          onTap: onTap,
          onDismiss: onDismiss);

  /// Show a loading toastr with an animated spinner.
  ///
  /// Loading toasts persist until manually dismissed or updated.
  /// Returns the toast ID — use it with [dismiss] or [update].
  ///
  /// ```dart
  /// final id = Toastr.loading('Uploading...');
  /// await uploadFile();
  /// Toastr.dismiss(id);
  /// ```
  static String loading(String message,
          {String? title,
          ToastrPosition? position,
          bool? showCloseButton,
          VoidCallback? onTap,
          VoidCallback? onDismiss}) =>
      _service.show(
        _presetConfig(ToastrType.loading, message,
                title: title,
                position: position,
                showCloseButton: showCloseButton,
                onTap: onTap,
                onDismiss: onDismiss)
            .copyWith(
          duration: const Duration(days: 365),
          showProgressBar: false,
          preventDuplicates: false,
          showCloseButton: showCloseButton ?? false,
        ),
      );

  /// Show a blank toastr (plain text, no icon). Returns the toast ID.
  static String blank(String message,
          {String? title,
          Duration? duration,
          ToastrPosition? position,
          bool? showProgressBar,
          bool? showCloseButton,
          bool? preventDuplicates,
          VoidCallback? onTap,
          VoidCallback? onDismiss}) =>
      _showPreset(ToastrType.blank, message,
          title: title,
          duration: duration,
          position: position,
          showProgressBar: showProgressBar,
          showCloseButton: showCloseButton,
          preventDuplicates: preventDuplicates,
          onTap: onTap,
          onDismiss: onDismiss);

  /// Show a toast that automatically tracks a [Future].
  ///
  /// Displays a loading toast, then updates to success or error
  /// based on the Future's result — just like react-hot-toast's `toast.promise()`.
  ///
  /// ```dart
  /// final result = await Toastr.promise(
  ///   fetchData(),
  ///   loading: 'Fetching data...',
  ///   success: 'Data loaded!',
  ///   error: 'Failed to load data',
  /// );
  /// ```
  ///
  /// You can also provide functions for dynamic messages:
  /// ```dart
  /// await Toastr.promise<User>(
  ///   fetchUser(),
  ///   loading: 'Loading user...',
  ///   successBuilder: (user) => 'Welcome, ${user.name}!',
  ///   errorBuilder: (e) => 'Error: ${e.toString()}',
  /// );
  /// ```
  static Future<T> promise<T>(
    Future<T> future, {
    String loading = 'Loading...',
    String success = 'Success!',
    String error = 'Something went wrong',
    String Function(T data)? successBuilder,
    String Function(Object error)? errorBuilder,
    ToastrPosition? position,
    Duration? successDuration,
    Duration? errorDuration,
  }) async {
    final toastId = Toastr.loading(
      loading,
      position: position,
    );

    try {
      final result = await future;
      final successMsg = successBuilder?.call(result) ?? success;
      _service.update(
        toastId,
        _defaultConfig.copyWith(
          type: ToastrType.success,
          message: successMsg,
          duration: successDuration ?? const Duration(seconds: 2),
          position: position,
        ),
      );
      return result;
    } on Object catch (e) {
      final errorMsg = errorBuilder?.call(e) ?? error;
      _service.update(
        toastId,
        _defaultConfig.copyWith(
          type: ToastrType.error,
          message: errorMsg,
          duration: errorDuration ?? const Duration(seconds: 4),
          position: position,
          showCloseButton: true,
        ),
      );
      rethrow;
    }
  }

  /// A [TransitionBuilder] that provides an explicit [Overlay] for Toastr.
  ///
  /// Recommended for apps with nested navigators, go_router, or any setup
  /// where the automatic overlay discovery may be unreliable. Pass it to
  /// [MaterialApp.builder]:
  ///
  /// ```dart
  /// MaterialApp(
  ///   builder: Toastr.builder,
  ///   home: const HomeScreen(),
  /// )
  /// ```
  ///
  /// The zero-setup mode (no `builder` needed) still works for most apps.
  static TransitionBuilder get builder =>
      (BuildContext context, Widget? child) => Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (_) => child ?? const SizedBox.shrink(),
              ),
            ],
          );

  /// Show a custom toastr with full configuration options.
  ///
  /// Returns the toast ID.
  static String custom(ToastrConfig config) => _service.show(config);

  /// Dismiss a specific toast by its [id].
  ///
  /// If no [id] is provided, dismisses all toasts.
  static void dismiss([String? id]) {
    if (id == null) {
      _service.clearAll();
    } else {
      _service.dismiss(id);
    }
  }

  /// Clear all active toastrs.
  static void clearAll() => _service.clearAll();

  /// Clear the last (most recent) toastr.
  static void clearLast() => _service.clearLast();

  /// Configure global defaults for all toastrs.
  static void configure({
    ToastrPosition? position,
    Duration? duration,
    Duration? showDuration,
    Duration? hideDuration,
    ToastrShowMethod? showMethod,
    ToastrHideMethod? hideMethod,
    bool? showProgressBar,
    bool? showCloseButton,
    bool? preventDuplicates,
    double? maxWidth,
    EdgeInsets? margin,
    ToastrTheme? theme,
    bool? reverseOrder,
    bool? enableHapticFeedback,
    HapticFeedbackType? hapticFeedbackType,
    SwipeDismissDirection? swipeDismissDirection,
    bool? compact,
    BorderRadius? borderRadius,
    bool? avoidKeyboard,
    double? stackOverlap,
    bool? showCircularProgress,
    double? gutter,
    ToastrIconTheme? iconTheme,
    TextStyle? titleStyle,
    TextStyle? messageStyle,
    ToastrStyle? style,
    bool? useTypeColors,
    bool? showTypeIcons,
    int? maxVisible,
    ToastrQueueStrategy? queueStrategy,
  }) {
    assert(maxVisible == null || maxVisible > 0,
        'maxVisible must be greater than zero');
    _defaultConfig = _defaultConfig.copyWith(
      position: position,
      duration: duration,
      showDuration: showDuration,
      hideDuration: hideDuration,
      showMethod: showMethod,
      hideMethod: hideMethod,
      showProgressBar: showProgressBar,
      showCloseButton: showCloseButton,
      preventDuplicates: preventDuplicates,
      maxWidth: maxWidth,
      margin: margin,
      theme: theme,
      reverseOrder: reverseOrder,
      enableHapticFeedback: enableHapticFeedback,
      hapticFeedbackType: hapticFeedbackType,
      swipeDismissDirection: swipeDismissDirection,
      compact: compact,
      borderRadius: borderRadius,
      avoidKeyboard: avoidKeyboard,
      stackOverlap: stackOverlap,
      showCircularProgress: showCircularProgress,
      gutter: gutter,
      iconTheme: iconTheme,
      titleStyle: titleStyle,
      messageStyle: messageStyle,
      style: style,
      useTypeColors: useTypeColors,
      showTypeIcons: showTypeIcons,
    );
    if (maxVisible != null) {
      _service.maxVisible = maxVisible;
    }
    if (queueStrategy != null) {
      _service.queueStrategy = queueStrategy;
    }
  }

  /// Resets global configuration and queue settings back to their defaults.
  ///
  /// This also clears nullable overrides such as `margin`, `borderRadius`,
  /// `iconTheme`, `titleStyle`, and `messageStyle`.
  static void resetConfig() {
    _defaultConfig = _initialDefaultConfig;
    _service
      ..maxVisible = 1
      ..queueStrategy = ToastrQueueStrategy.queue;
  }
}
