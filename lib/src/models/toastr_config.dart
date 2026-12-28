import 'package:flutter/material.dart';
import 'toastr_type.dart';

/// Configuration class for toastr notifications.
///
/// Contains all settings for customizing the appearance, behavior,
/// and animation of toastr notifications. This class is immutable
/// and uses the copyWith pattern for creating modified versions.
///
/// Example:
/// ```dart
/// final config = ToastrConfig(
///   type: ToastrType.success,
///   message: 'Operation completed',
///   duration: Duration(seconds: 3),
///   position: ToastrPosition.topRight,
/// );
/// ```
class ToastrConfig {
  /// Creates a new ToastrConfig with the specified parameters.
  ///
  /// The [type] and [message] parameters are required.
  /// All other parameters have sensible defaults.
  const ToastrConfig({
    required this.type,
    required this.message,
    this.title,
    Duration? duration,
    @Deprecated('This option has no effect and will be removed in 3.0.0.')
    this.extendedTimeout,
    bool? dismissible,
    bool? showCloseButton,
    this.customIcon,
    this.backgroundColor,
    this.textColor,
    ToastrStyle? style,
    bool? useTypeColors,
    bool? showTypeIcons,
    Duration? showDuration,
    Duration? hideDuration,
    ToastrPosition? position,
    ToastrShowMethod? showMethod,
    ToastrHideMethod? hideMethod,
    Curve? showEasing,
    Curve? hideEasing,
    bool? showProgressBar,
    bool? preventDuplicates,
    this.duplicateKey,
    this.onTap,
    this.onDismiss,
    this.content,
    double? maxWidth,
    this.margin,
    this.accentColor,
    this.containerDecoration,
    ToastrTheme? theme,
    bool? reverseOrder,
    this.action,
    bool? enableHapticFeedback,
    HapticFeedbackType? hapticFeedbackType,
    SwipeDismissDirection? swipeDismissDirection,
    this.enterAnimationBuilder,
    this.exitAnimationBuilder,
    bool? compact,
    this.borderRadius,
    bool? avoidKeyboard,
    @Deprecated('This option has no effect and will be removed in 3.0.0.')
    this.stackOverlap,
    @Deprecated('This option has no effect and will be removed in 3.0.0.')
    bool? showCircularProgress,
    double? gutter,
    this.iconTheme,
    this.titleStyle,
    this.messageStyle,
  })  : _style = style ??
            (useTypeColors == null
                ? null
                : useTypeColors == true
                    ? ToastrStyle.filled
                    : ToastrStyle.translucent),
        _showTypeIcons = showTypeIcons,
        _duration = duration,
        _dismissible = dismissible,
        _showCloseButton = showCloseButton,
        _showDuration = showDuration,
        _hideDuration = hideDuration,
        _position = position,
        _showMethod = showMethod,
        _hideMethod = hideMethod,
        _showEasing = showEasing,
        _hideEasing = hideEasing,
        _showProgressBar = showProgressBar,
        _preventDuplicates = preventDuplicates,
        _maxWidth = maxWidth,
        _theme = theme,
        _reverseOrder = reverseOrder,
        _enableHapticFeedback = enableHapticFeedback,
        _hapticFeedbackType = hapticFeedbackType,
        _swipeDismissDirection = swipeDismissDirection,
        _compact = compact,
        _avoidKeyboard = avoidKeyboard,
        _showCircularProgress = showCircularProgress,
        _gutter = gutter;

  /// The type of toastr notification
  final ToastrType type;

  /// The message to display
  final String message;

  /// Optional title for the notification
  final String? title;

  /// Duration for which the toastr should be visible
  Duration get duration => _duration ?? const Duration(seconds: 5);
  final Duration? _duration;

  /// Extended timeout when hovering over the toast
  @Deprecated('This option has no effect and will be removed in 3.0.0.')
  final Duration? extendedTimeout;

  /// Whether the toastr can be dismissed by tapping
  bool get dismissible => _dismissible ?? true;
  final bool? _dismissible;

  /// Whether to show a close button
  bool get showCloseButton => _showCloseButton ?? false;
  final bool? _showCloseButton;

  /// Custom icon to override the default type icon
  final Widget? customIcon;

  /// Custom background color to override the default type color
  final Color? backgroundColor;

  /// Custom text color
  final Color? textColor;

  /// Visual style of the toast surface. Defaults to [ToastrStyle.card].
  ToastrStyle get style => _style ?? ToastrStyle.card;
  final ToastrStyle? _style;

  /// Whether the toast type's color is applied to the whole toast surface.
  ///
  /// Shorthand for [style]: passing `true` selects [ToastrStyle.filled] and
  /// `false` selects [ToastrStyle.translucent]. An explicit [style] wins.
  bool get useTypeColors => style == ToastrStyle.filled;

  final bool? _showTypeIcons;

  /// Whether to show the built-in icon for success, error, warning, and info
  /// toasts.
  ///
  /// When not set, icons are shown only with [ToastrStyle.card].
  bool get showTypeIcons => _showTypeIcons ?? style == ToastrStyle.card;

  /// Animation duration for show
  Duration get showDuration =>
      _showDuration ?? const Duration(milliseconds: 300);
  final Duration? _showDuration;

  /// Animation duration for hide
  Duration get hideDuration =>
      _hideDuration ?? const Duration(milliseconds: 400);
  final Duration? _hideDuration;

  /// Position of the toastr on screen
  ToastrPosition get position => _position ?? ToastrPosition.topRight;
  final ToastrPosition? _position;

  /// Show animation type
  ToastrShowMethod get showMethod => _showMethod ?? ToastrShowMethod.fadeIn;
  final ToastrShowMethod? _showMethod;

  /// Hide animation type
  ToastrHideMethod get hideMethod => _hideMethod ?? ToastrHideMethod.fadeOut;
  final ToastrHideMethod? _hideMethod;

  /// Show easing curve
  Curve get showEasing => _showEasing ?? Curves.easeOut;
  final Curve? _showEasing;

  /// Hide easing curve
  Curve get hideEasing => _hideEasing ?? Curves.easeIn;
  final Curve? _hideEasing;

  /// Whether to enable progress bar
  bool get showProgressBar => _showProgressBar ?? false;
  final bool? _showProgressBar;

  /// Whether the notification should prevent duplicates
  bool get preventDuplicates => _preventDuplicates ?? false;
  final bool? _preventDuplicates;

  /// Unique identifier for preventing duplicates
  final String? duplicateKey;

  /// Callback invoked when the toast is tapped (before dismiss)
  final VoidCallback? onTap;

  /// Callback invoked when the toast is dismissed (by any means)
  final VoidCallback? onDismiss;

  /// Custom widget content to display instead of the text message
  final Widget? content;

  /// Maximum width of the toast (default: 350)
  double get maxWidth => _maxWidth ?? 350;
  final double? _maxWidth;

  /// Custom margin/offset from screen edges
  final EdgeInsets? margin;

  /// Custom accent color for progress bar and icon background
  final Color? accentColor;

  /// Custom container decoration to override the default style
  final BoxDecoration? containerDecoration;

  /// Color theme for the toast (light, dark, or system)
  ToastrTheme get theme => _theme ?? ToastrTheme.system;
  final ToastrTheme? _theme;

  /// Whether new toasts should appear at the bottom of the stack
  bool get reverseOrder => _reverseOrder ?? false;
  final bool? _reverseOrder;

  /// Optional action button displayed inside the toast
  final ToastrAction? action;

  /// Whether to trigger haptic feedback when the toast appears
  bool get enableHapticFeedback => _enableHapticFeedback ?? false;
  final bool? _enableHapticFeedback;

  /// Type of haptic feedback to trigger
  HapticFeedbackType get hapticFeedbackType =>
      _hapticFeedbackType ?? HapticFeedbackType.light;
  final HapticFeedbackType? _hapticFeedbackType;

  /// Direction in which the toast can be swiped to dismiss
  SwipeDismissDirection get swipeDismissDirection =>
      _swipeDismissDirection ?? SwipeDismissDirection.horizontal;
  final SwipeDismissDirection? _swipeDismissDirection;

  /// Custom enter animation builder. Receives the child widget and animation value (0→1).
  final Widget Function(Widget child, Animation<double> animation)?
      enterAnimationBuilder;

  /// Custom exit animation builder. Receives the child widget and animation value (0→1).
  final Widget Function(Widget child, Animation<double> animation)?
      exitAnimationBuilder;

  /// Use compact layout with reduced padding, font and icon sizes.
  bool get compact => _compact ?? false;
  final bool? _compact;

  /// Custom border radius for the toast container.
  /// When set, overrides the default `BorderRadius.circular(8)`.
  final BorderRadius? borderRadius;

  /// Whether to automatically move the toast above the keyboard when it appears.
  bool get avoidKeyboard => _avoidKeyboard ?? true;
  final bool? _avoidKeyboard;

  /// Vertical overlap (in logical pixels) between stacked toasts at the same position.
  /// Positive values make toasts overlap by that amount.
  @Deprecated('This option has no effect and will be removed in 3.0.0.')
  final double? stackOverlap;

  /// Whether to show a circular countdown progress indicator instead of a linear bar.
  @Deprecated('This option has no effect and will be removed in 3.0.0.')
  bool get showCircularProgress => _showCircularProgress ?? false;
  final bool? _showCircularProgress;

  /// Spacing (in logical pixels) between stacked toasts at the same position.
  /// Mirrors react-hot-toast's `gutter` prop.
  double get gutter => _gutter ?? 8;
  final double? _gutter;

  /// Custom icon theme to override type-based icon colors.
  /// [ToastrIconTheme.primary] sets the circle/background color.
  /// [ToastrIconTheme.secondary] sets the checkmark/line color.
  final ToastrIconTheme? iconTheme;

  /// Custom [TextStyle] for the toast title.
  /// When set, overrides the default font size and weight.
  final TextStyle? titleStyle;

  /// Custom [TextStyle] for the toast message.
  /// When set, overrides the default font size, weight, and opacity.
  final TextStyle? messageStyle;

  /// Creates a copy of this config with updated values
  ToastrConfig copyWith({
    ToastrType? type,
    String? message,
    String? title,
    Duration? duration,
    Duration? extendedTimeout,
    bool? dismissible,
    bool? showCloseButton,
    Widget? customIcon,
    Color? backgroundColor,
    Color? textColor,
    ToastrStyle? style,
    bool? useTypeColors,
    bool? showTypeIcons,
    Duration? showDuration,
    Duration? hideDuration,
    ToastrPosition? position,
    ToastrShowMethod? showMethod,
    ToastrHideMethod? hideMethod,
    Curve? showEasing,
    Curve? hideEasing,
    bool? showProgressBar,
    bool? preventDuplicates,
    String? duplicateKey,
    VoidCallback? onTap,
    VoidCallback? onDismiss,
    Widget? content,
    double? maxWidth,
    EdgeInsets? margin,
    Color? accentColor,
    BoxDecoration? containerDecoration,
    ToastrTheme? theme,
    bool? reverseOrder,
    ToastrAction? action,
    bool? enableHapticFeedback,
    HapticFeedbackType? hapticFeedbackType,
    SwipeDismissDirection? swipeDismissDirection,
    Widget Function(Widget child, Animation<double> animation)?
        enterAnimationBuilder,
    Widget Function(Widget child, Animation<double> animation)?
        exitAnimationBuilder,
    bool? compact,
    BorderRadius? borderRadius,
    bool? avoidKeyboard,
    double? stackOverlap,
    bool? showCircularProgress,
    double? gutter,
    ToastrIconTheme? iconTheme,
    TextStyle? titleStyle,
    TextStyle? messageStyle,
  }) =>
      ToastrConfig(
        type: type ?? this.type,
        message: message ?? this.message,
        title: title ?? this.title,
        duration: duration ?? _duration,
        extendedTimeout: extendedTimeout ?? this.extendedTimeout,
        dismissible: dismissible ?? _dismissible,
        showCloseButton: showCloseButton ?? _showCloseButton,
        customIcon: customIcon ?? this.customIcon,
        backgroundColor: backgroundColor ?? this.backgroundColor,
        textColor: textColor ?? this.textColor,
        style: style ?? (useTypeColors == null ? _style : null),
        useTypeColors: useTypeColors,
        showTypeIcons: showTypeIcons ?? _showTypeIcons,
        showDuration: showDuration ?? _showDuration,
        hideDuration: hideDuration ?? _hideDuration,
        position: position ?? _position,
        showMethod: showMethod ?? _showMethod,
        hideMethod: hideMethod ?? _hideMethod,
        showEasing: showEasing ?? _showEasing,
        hideEasing: hideEasing ?? _hideEasing,
        showProgressBar: showProgressBar ?? _showProgressBar,
        preventDuplicates: preventDuplicates ?? _preventDuplicates,
        duplicateKey: duplicateKey ?? this.duplicateKey,
        onTap: onTap ?? this.onTap,
        onDismiss: onDismiss ?? this.onDismiss,
        content: content ?? this.content,
        maxWidth: maxWidth ?? _maxWidth,
        margin: margin ?? this.margin,
        accentColor: accentColor ?? this.accentColor,
        containerDecoration: containerDecoration ?? this.containerDecoration,
        theme: theme ?? _theme,
        reverseOrder: reverseOrder ?? _reverseOrder,
        action: action ?? this.action,
        enableHapticFeedback: enableHapticFeedback ?? _enableHapticFeedback,
        hapticFeedbackType: hapticFeedbackType ?? _hapticFeedbackType,
        swipeDismissDirection: swipeDismissDirection ?? _swipeDismissDirection,
        enterAnimationBuilder:
            enterAnimationBuilder ?? this.enterAnimationBuilder,
        exitAnimationBuilder: exitAnimationBuilder ?? this.exitAnimationBuilder,
        compact: compact ?? _compact,
        borderRadius: borderRadius ?? this.borderRadius,
        avoidKeyboard: avoidKeyboard ?? _avoidKeyboard,
        stackOverlap: stackOverlap ?? this.stackOverlap,
        showCircularProgress: showCircularProgress ?? _showCircularProgress,
        gutter: gutter ?? _gutter,
        iconTheme: iconTheme ?? this.iconTheme,
        titleStyle: titleStyle ?? this.titleStyle,
        messageStyle: messageStyle ?? this.messageStyle,
      );

  /// Returns this config with every value that was not set explicitly taken
  /// from [defaults].
  ToastrConfig withDefaults(ToastrConfig defaults) => defaults.copyWith(
        type: type,
        message: message,
        title: title,
        duration: _duration,
        extendedTimeout: extendedTimeout,
        dismissible: _dismissible,
        showCloseButton: _showCloseButton,
        customIcon: customIcon,
        backgroundColor: backgroundColor,
        textColor: textColor,
        style: _style,
        showTypeIcons: _showTypeIcons,
        showDuration: _showDuration,
        hideDuration: _hideDuration,
        position: _position,
        showMethod: _showMethod,
        hideMethod: _hideMethod,
        showEasing: _showEasing,
        hideEasing: _hideEasing,
        showProgressBar: _showProgressBar,
        preventDuplicates: _preventDuplicates,
        duplicateKey: duplicateKey,
        onTap: onTap,
        onDismiss: onDismiss,
        content: content,
        maxWidth: _maxWidth,
        margin: margin,
        accentColor: accentColor,
        containerDecoration: containerDecoration,
        theme: _theme,
        reverseOrder: _reverseOrder,
        action: action,
        enableHapticFeedback: _enableHapticFeedback,
        hapticFeedbackType: _hapticFeedbackType,
        swipeDismissDirection: _swipeDismissDirection,
        enterAnimationBuilder: enterAnimationBuilder,
        exitAnimationBuilder: exitAnimationBuilder,
        compact: _compact,
        borderRadius: borderRadius,
        avoidKeyboard: _avoidKeyboard,
        stackOverlap: stackOverlap,
        showCircularProgress: _showCircularProgress,
        gutter: _gutter,
        iconTheme: iconTheme,
        titleStyle: titleStyle,
        messageStyle: messageStyle,
      );

  /// Generates a key for duplicate detection
  String get key => duplicateKey ?? '$type:$title:$message';
}

/// Defines where the toastr should appear on screen
enum ToastrPosition {
  /// At the top left of the screen
  topLeft,

  /// At the top center of the screen
  topCenter,

  /// At the top right of the screen
  topRight,

  /// At the bottom left of the screen
  bottomLeft,

  /// At the bottom center of the screen
  bottomCenter,

  /// At the bottom right of the screen
  bottomRight,

  /// Centered on the screen
  center,
}

/// Show animation methods similar to original toastr
enum ToastrShowMethod {
  /// Fade in animation
  fadeIn,

  /// Slide down animation
  slideDown,

  /// Slide up animation
  slideUp,

  /// Slide left animation
  slideLeft,

  /// Slide right animation
  slideRight,

  /// Simple show animation
  show,
}

/// Hide animation methods similar to original toastr
enum ToastrHideMethod {
  /// Fade out animation
  fadeOut,

  /// Slide up animation
  slideUp,

  /// Slide down animation
  slideDown,

  /// Slide left animation
  slideLeft,

  /// Slide right animation
  slideRight,

  /// Simple hide animation
  hide,
}

/// Visual style of the toast surface
enum ToastrStyle {
  /// Neutral surface with a colored type icon. Adapts to light and dark themes.
  card,

  /// The type color fills the whole surface, with white text.
  filled,

  /// Translucent black surface with white text.
  translucent,
}

/// Color theme for toast notifications
enum ToastrTheme {
  /// Light theme: white background, dark text
  light,

  /// Dark theme: dark background, light text
  dark,

  /// System theme: automatically adapts to `Theme.of(context).brightness`
  system,
}

/// Direction in which a toast can be swiped to dismiss
enum SwipeDismissDirection {
  /// Swipe left or right to dismiss
  horizontal,

  /// Swipe up or down to dismiss
  vertical,

  /// Swipe in any direction to dismiss
  both,

  /// Disable swipe-to-dismiss
  none,
}

/// Type of haptic feedback to trigger
enum HapticFeedbackType {
  /// Light impact
  light,

  /// Medium impact
  medium,

  /// Heavy impact
  heavy,

  /// Selection click
  selection,
}

/// Action button configuration for toasts.
///
/// ```dart
/// Toastr.custom(ToastrConfig(
///   type: ToastrType.success,
///   message: 'Deleted',
///   action: ToastrAction(label: 'Undo', onPressed: () => restore()),
/// ));
/// ```
class ToastrAction {
  /// Creates a toast action button.
  const ToastrAction({
    required this.label,
    required this.onPressed,
    this.textColor,
    this.backgroundColor,
    this.dismissOnPressed = true,
  });

  /// Button label text
  final String label;

  /// Callback when button is pressed
  final VoidCallback onPressed;

  /// Custom text color for the button
  final Color? textColor;

  /// Custom background color for the button
  final Color? backgroundColor;

  /// Whether tapping the action also dismisses the toast
  final bool dismissOnPressed;
}

/// Icon theme configuration for toast types.
///
/// Mirrors react-hot-toast's `iconTheme` option — supports per-type primary
/// (circle/background) and secondary (checkmark/line) color overrides.
///
/// ```dart
/// Toastr.custom(ToastrConfig(
///   type: ToastrType.success,
///   message: 'Done!',
///   iconTheme: ToastrIconTheme(primary: Colors.green, secondary: Colors.white),
/// ));
/// ```
class ToastrIconTheme {
  /// Creates an icon theme with optional primary and secondary colors.
  const ToastrIconTheme({this.primary, this.secondary});

  /// Primary color for the icon circle/background.
  /// Defaults per type: success=#61D345, error=#FF4B4B, warning=#F59E0B, info=#3B82F6.
  final Color? primary;

  /// Secondary color for the icon checkmark/line.
  /// Defaults to white for success/error types.
  final Color? secondary;
}
