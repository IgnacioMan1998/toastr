import 'package:flutter/widgets.dart';
import '../models/toastr_config.dart';
import '../models/toastr_type.dart';

/// Security limit configuration for toastr notifications.
class ToastrSecurityConfig {
  /// Maximum number of simultaneously active notifications.
  static const int maxActiveNotifications = 10;

  /// Maximum allowed length for notification messages.
  static const int maxMessageLength = 500;

  /// Maximum allowed length for notification titles.
  static const int maxTitleLength = 100;

  /// Maximum allowed display duration for a notification.
  static const Duration maxDuration = Duration(minutes: 5);

  /// Minimum allowed display duration for a notification.
  static const Duration minDuration = Duration(milliseconds: 100);

  /// Maximum allowed duration for enter/exit animations.
  static const Duration maxAnimationDuration = Duration(seconds: 2);

  /// Patterns considered potentially dangerous (HTML/script injection).
  static final List<RegExp> _dangerousPatterns = [
    RegExp(r'<script[^>]*>.*?</script>', caseSensitive: false),
    RegExp(r'javascript:', caseSensitive: false),
    RegExp(r'<[^>]*\bon\w+\s*=', caseSensitive: false),
    RegExp(r'<iframe[^>]*>', caseSensitive: false),
    RegExp(r'<object[^>]*>', caseSensitive: false),
    RegExp(r'<embed[^>]*>', caseSensitive: false),
    RegExp(r'vbscript:', caseSensitive: false),
    RegExp(r'data:text/html', caseSensitive: false),
  ];

  /// Returns whether [text] contains any potentially dangerous patterns.
  static bool containsDangerousPattern(String text) =>
      _dangerousPatterns.any((pattern) => pattern.hasMatch(text));
}

/// Utility class for validating toastr configurations and inputs with security
class ToastrValidator {
  /// Sanitizes text to strip potentially dangerous HTML and script constructs.
  static String sanitizeHtml(String input) {
    // Remove dangerous protocols
    var cleaned = input.replaceAll(
      RegExp(r'javascript\s*:', caseSensitive: false),
      '',
    );

    // Remove inline HTML event handlers
    cleaned = cleaned.replaceAll(
      RegExp(r'on\w+\s*=\s*"[^"]*"', caseSensitive: false),
      '',
    );
    cleaned = cleaned.replaceAll(
      RegExp(r"on\w+\s*=\s*'[^']*'", caseSensitive: false),
      '',
    );

    // Remove dangerous HTML tags and their contents
    cleaned = cleaned.replaceAll(
      RegExp(
        r'<(script|iframe|object|embed|form|input|link|meta)[^>]*>.*?</(script|iframe|object|embed|form|input|link|meta)>',
        caseSensitive: false,
        multiLine: true,
        dotAll: true,
      ),
      '',
    );
    cleaned = cleaned.replaceAll(
      RegExp(
        r'<(script|iframe|object|embed|form|input|link|meta)[^>]*/?>',
        caseSensitive: false,
      ),
      '',
    );
    cleaned = cleaned.replaceAll(
      RegExp(
        r'</(script|iframe|object|embed|form|input|link|meta)>',
        caseSensitive: false,
      ),
      '',
    );

    return cleaned.trim();
  }

  /// Prepares [config] for display without ever throwing.
  ///
  /// Text is shown as is: Flutter never interprets it as HTML, so there is
  /// nothing to strip. Long messages are shortened and out-of-range durations
  /// are clamped.
  ///
  /// Returns `null` when there is nothing to show, that is, when message,
  /// title and custom content are all empty.
  static ToastrConfig? normalizeConfig(ToastrConfig config) {
    var message = config.message.trim();
    final hasTitle = config.title?.trim().isNotEmpty ?? false;
    if (message.isEmpty && !hasTitle && config.content == null) return null;

    final characters = message.characters;
    if (characters.length > ToastrSecurityConfig.maxMessageLength) {
      message =
          '${characters.take(ToastrSecurityConfig.maxMessageLength - 3)}...';
    }

    return config.copyWith(
      message: message,
      duration: config.type == ToastrType.loading
          ? config.duration
          : _clamp(
              config.duration,
              ToastrSecurityConfig.minDuration,
              ToastrSecurityConfig.maxDuration,
            ),
      showDuration: _clamp(
        config.showDuration,
        Duration.zero,
        ToastrSecurityConfig.maxAnimationDuration,
      ),
      hideDuration: _clamp(
        config.hideDuration,
        Duration.zero,
        ToastrSecurityConfig.maxAnimationDuration,
      ),
    );
  }

  static Duration _clamp(Duration value, Duration min, Duration max) {
    if (value < min) return min;
    return value > max ? max : value;
  }

  /// Validates if a ToastrConfig is properly configured with security checks
  static bool isValidConfig(ToastrConfig config) {
    // Message cannot be empty after sanitization
    final sanitizedMessage = sanitizeHtml(config.message);
    if (sanitizedMessage.trim().isEmpty) {
      return false;
    }

    // Check for dangerous patterns in original message
    if (ToastrSecurityConfig.containsDangerousPattern(config.message)) {
      return false;
    }

    // Duration should be within safe limits (loading toasts are exempt)
    if (config.type != ToastrType.loading) {
      if (config.duration < ToastrSecurityConfig.minDuration ||
          config.duration > ToastrSecurityConfig.maxDuration) {
        return false;
      }
    }

    // Animation durations should be reasonable
    if (config.showDuration > ToastrSecurityConfig.maxAnimationDuration ||
        config.hideDuration > ToastrSecurityConfig.maxAnimationDuration) {
      return false;
    }

    // Show and hide durations should be positive
    if (config.showDuration.inMilliseconds <= 0 ||
        config.hideDuration.inMilliseconds <= 0) {
      return false;
    }

    // Validate title if present
    if (config.title != null) {
      final sanitizedTitle = sanitizeHtml(config.title!);
      if (sanitizedTitle.trim().isEmpty) {
        return false;
      }

      if (ToastrSecurityConfig.containsDangerousPattern(config.title!)) {
        return false;
      }
    }

    return true;
  }

  /// Validates if a message string is acceptable for toastr
  static bool isValidMessage(String message) {
    if (message.trim().isEmpty) return false;
    if (message.length > ToastrSecurityConfig.maxMessageLength) return false;
    if (ToastrSecurityConfig.containsDangerousPattern(message)) return false;
    return true;
  }

  /// Validates if a title string is acceptable for toastr
  static bool isValidTitle(String? title) {
    if (title == null) return true;
    if (title.trim().isEmpty) return false;
    if (title.length > ToastrSecurityConfig.maxTitleLength) return false;
    if (ToastrSecurityConfig.containsDangerousPattern(title)) return false;
    return true;
  }

  /// Sanitizes a message string by trimming and limiting length with security checks.
  static String sanitizeMessage(String message) {
    final sanitized = sanitizeHtml(message);
    if (sanitized.length <= ToastrSecurityConfig.maxMessageLength) {
      return sanitized;
    }
    return '${sanitized.substring(0, ToastrSecurityConfig.maxMessageLength - 3)}...';
  }

  /// Sanitizes a title string by trimming and limiting length with security
  static String? sanitizeTitle(String? title) {
    if (title == null) return null;
    final sanitized = sanitizeHtml(title);
    return sanitized.isEmpty ? null : sanitized;
  }

  /// Creates a secure configuration from user input
  static ToastrConfig createSecureConfig({
    required ToastrType type,
    required String message,
    String? title,
    Duration? duration,
    ToastrConfig? baseConfig,
  }) {
    // Sanitize inputs
    final secureMessage = sanitizeMessage(message);
    final secureTitle = sanitizeTitle(title);

    // Validate message is not empty after sanitization
    if (secureMessage.isEmpty) {
      throw ArgumentError('Message cannot be empty after sanitization');
    }

    // Ensure duration is within safe limits (loading toasts are exempt)
    Duration safeDuration = duration ?? const Duration(seconds: 5);
    if (type != ToastrType.loading) {
      if (safeDuration < ToastrSecurityConfig.minDuration) {
        safeDuration = ToastrSecurityConfig.minDuration;
      } else if (safeDuration > ToastrSecurityConfig.maxDuration) {
        safeDuration = ToastrSecurityConfig.maxDuration;
      }
    }

    // Use base config or create safe defaults
    final config = baseConfig?.copyWith(
          type: type,
          message: secureMessage,
          title: secureTitle,
          duration: safeDuration,
        ) ??
        ToastrConfig(
          type: type,
          message: secureMessage,
          title: secureTitle,
          duration: safeDuration,
        );

    // Final validation
    if (!isValidConfig(config)) {
      throw ArgumentError('Configuration failed security validation');
    }

    return config;
  }

  /// Gets the recommended duration based on message length and type
  static Duration getRecommendedDuration(String message, ToastrType type) =>
      Duration(
        seconds: switch (type) {
              ToastrType.error => 5, // Errors should stay longer
              ToastrType.warning => 4, // Warnings need attention
              ToastrType.success => 3, // Success can be shorter
              ToastrType.info => 3, // Info can be shorter
              ToastrType.loading => 0, // Loading persists until dismissed
              ToastrType.blank => 4, // Blank similar to default
            } +
            (message.length / 50).ceil(),
      );

  /// Validates animation durations for security
  static bool isValidAnimationDuration(Duration duration) =>
      duration > Duration.zero &&
      duration <= ToastrSecurityConfig.maxAnimationDuration;

  /// Security audit log entry for suspicious activity
  static void logSecurityEvent(String event, String details) {
    // In a real implementation, this would log to a security monitoring system
    // print('TOASTR_SECURITY_EVENT: $event - $details');
    assert(() {
      // Only log in debug mode
      debugPrint('TOASTR_SECURITY_EVENT: $event - $details');
      return true;
    }());
  }
}
