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
    this.duration = const Duration(seconds: 5),
    this.extendedTimeout,
    this.dismissible = true,
    this.showCloseButton = false,
    this.customIcon,
    this.backgroundColor,
    this.textColor,
    ToastrStyle? style,
    bool? useTypeColors,
    bool? showTypeIcons,
    this.showDuration = const Duration(milliseconds: 300),
    this.hideDuration = const Duration(milliseconds: 400),
    this.position = ToastrPosition.topRight,
    this.showMethod = ToastrShowMethod.fadeIn,
    this.hideMethod = ToastrHideMethod.fadeOut,
    this.showEasing = Curves.easeOut,
    this.hideEasing = Curves.easeIn,
    this.showProgressBar = false,
    this.preventDuplicates = false,
    this.duplicateKey,
    this.onTap,
    this.onDismiss,
    this.content,
    this.maxWidth = 350,
    this.margin,
    this.accentColor,
    this.containerDecoration,
    this.theme = ToastrTheme.system,
    this.reverseOrder = false,
    this.action,
    this.enableHapticFeedback = false,
    this.hapticFeedbackType = HapticFeedbackType.light,
    this.swipeDismissDirection = SwipeDismissDirection.horizontal,
    this.enterAnimationBuilder,
    this.exitAnimationBuilder,
    this.compact = false,
    this.borderRadius,
    this.avoidKeyboard = true,
    this.stackOverlap,
    this.showCircularProgress = false,
    this.gutter = 8,
    this.iconTheme,
    this.titleStyle,
    this.messageStyle,
  })  : style = style ??
            (useTypeColors == null
                ? ToastrStyle.card
                : useTypeColors == true
                    ? ToastrStyle.filled
                    : ToastrStyle.translucent),
        _showTypeIcons = showTypeIcons;

  /// The type of toastr notification
  final ToastrType type;

  /// The message to display
  final String message;

  /// Optional title for the notification
  final String? title;

  /// Duration for which the toastr should be visible
  final Duration duration;

  /// Extended timeout when hovering over the toast
  final Duration? extendedTimeout;

  /// Whether the toastr can be dismissed by tapping
  final bool dismissible;

  /// Whether to show a close button
  final bool showCloseButton;

  /// Custom icon to override the default type icon
  final Widget? customIcon;

  /// Custom background color to override the default type color
  final Color? backgroundColor;

  /// Custom text color
  final Color? textColor;

  /// Visual style of the toast surface. Defaults to [ToastrStyle.card].
  final ToastrStyle style;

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
  final Duration showDuration;

  /// Animation duration for hide
  final Duration hideDuration;

  /// Position of the toastr on screen
  final ToastrPosition position;

  /// Show animation type
  final ToastrShowMethod showMethod;

  /// Hide animation type
  final ToastrHideMethod hideMethod;

  /// Show easing curve
  final Curve showEasing;

  /// Hide easing curve
  final Curve hideEasing;

  /// Whether to enable progress bar
  final bool showProgressBar;

  /// Whether the notification should prevent duplicates
  final bool preventDuplicates;

  /// Unique identifier for preventing duplicates
  final String? duplicateKey;

  /// Callback invoked when the toast is tapped (before dismiss)
  final VoidCallback? onTap;

  /// Callback invoked when the toast is dismissed (by any means)
  final VoidCallback? onDismiss;

  /// Custom widget content to display instead of the text message
  final Widget? content;

  /// Maximum width of the toast (default: 350)
  final double maxWidth;

  /// Custom margin/offset from screen edges
  final EdgeInsets? margin;

  /// Custom accent color for progress bar and icon background
  final Color? accentColor;

  /// Custom container decoration to override the default style
  final BoxDecoration? containerDecoration;

  /// Color theme for the toast (light, dark, or system)
  final ToastrTheme theme;

  /// Whether new toasts should appear at the bottom of the stack
  final bool reverseOrder;

  /// Optional action button displayed inside the toast
  final ToastrAction? action;

  /// Whether to trigger haptic feedback when the toast appears
  final bool enableHapticFeedback;

  /// Type of haptic feedback to trigger
  final HapticFeedbackType hapticFeedbackType;

  /// Direction in which the toast can be swiped to dismiss
  final SwipeDismissDirection swipeDismissDirection;

  /// Custom enter animation builder. Receives the child widget and animation value (0→1).
  final Widget Function(Widget child, Animation<double> animation)?
      enterAnimationBuilder;

  /// Custom exit animation builder. Receives the child widget and animation value (0→1).
  final Widget Function(Widget child, Animation<double> animation)?
      exitAnimationBuilder;

  /// Use compact layout with reduced padding, font and icon sizes.
  final bool compact;

  /// Custom border radius for the toast container.
  /// When set, overrides the default `BorderRadius.circular(8)`.
  final BorderRadius? borderRadius;

  /// Whether to automatically move the toast above the keyboard when it appears.
  final bool avoidKeyboard;

  /// Vertical overlap (in logical pixels) between stacked toasts at the same position.
  /// Positive values make toasts overlap by that amount.
  final double? stackOverlap;

  /// Whether to show a circular countdown progress indicator instead of a linear bar.
  final bool showCircularProgress;

  /// Spacing (in logical pixels) between stacked toasts at the same position.
  /// Mirrors react-hot-toast's `gutter` prop.
  final double gutter;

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
        duration: duration ?? this.duration,
        extendedTimeout: extendedTimeout ?? this.extendedTimeout,
        dismissible: dismissible ?? this.dismissible,
        showCloseButton: showCloseButton ?? this.showCloseButton,
        customIcon: customIcon ?? this.customIcon,
        backgroundColor: backgroundColor ?? this.backgroundColor,
        textColor: textColor ?? this.textColor,
        style: style ?? (useTypeColors == null ? this.style : null),
        useTypeColors: useTypeColors,
        showTypeIcons: showTypeIcons ?? _showTypeIcons,
        showDuration: showDuration ?? this.showDuration,
        hideDuration: hideDuration ?? this.hideDuration,
        position: position ?? this.position,
        showMethod: showMethod ?? this.showMethod,
        hideMethod: hideMethod ?? this.hideMethod,
        showEasing: showEasing ?? this.showEasing,
        hideEasing: hideEasing ?? this.hideEasing,
        showProgressBar: showProgressBar ?? this.showProgressBar,
        preventDuplicates: preventDuplicates ?? this.preventDuplicates,
        duplicateKey: duplicateKey ?? this.duplicateKey,
        onTap: onTap ?? this.onTap,
        onDismiss: onDismiss ?? this.onDismiss,
        content: content ?? this.content,
        maxWidth: maxWidth ?? this.maxWidth,
        margin: margin ?? this.margin,
        accentColor: accentColor ?? this.accentColor,
        containerDecoration: containerDecoration ?? this.containerDecoration,
        theme: theme ?? this.theme,
        reverseOrder: reverseOrder ?? this.reverseOrder,
        action: action ?? this.action,
        enableHapticFeedback: enableHapticFeedback ?? this.enableHapticFeedback,
        hapticFeedbackType: hapticFeedbackType ?? this.hapticFeedbackType,
        swipeDismissDirection:
            swipeDismissDirection ?? this.swipeDismissDirection,
        enterAnimationBuilder:
            enterAnimationBuilder ?? this.enterAnimationBuilder,
        exitAnimationBuilder: exitAnimationBuilder ?? this.exitAnimationBuilder,
        compact: compact ?? this.compact,
        borderRadius: borderRadius ?? this.borderRadius,
        avoidKeyboard: avoidKeyboard ?? this.avoidKeyboard,
        stackOverlap: stackOverlap ?? this.stackOverlap,
        showCircularProgress: showCircularProgress ?? this.showCircularProgress,
        gutter: gutter ?? this.gutter,
        iconTheme: iconTheme ?? this.iconTheme,
        titleStyle: titleStyle ?? this.titleStyle,
        messageStyle: messageStyle ?? this.messageStyle,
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
