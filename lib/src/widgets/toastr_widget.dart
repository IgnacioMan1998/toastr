import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/toastr_config.dart';
import '../models/toastr_type.dart';

/// Toast widget faithful to react-hot-toast styling.
///
/// Source reference: https://github.com/timolins/react-hot-toast
///
/// - White background (`#fff`), dark text (`#363636`) for neutral/blank toasts
/// - `border-radius: 12px`, `padding: 8px 10px`
/// - `max-width: 350px` (clamped safely to viewport width on narrow screens)
/// - Success: 20px circle with animated checkmark
/// - Error: 20px circle with animated X
/// - Loader: 12px border spinner (`#e0e0e0` / `#616161`)
/// - Blank: no icon
class ToastrWidget extends StatefulWidget {
  /// Creates a toastr widget with the given [config] and optional callbacks.
  const ToastrWidget({
    required this.config,
    super.key,
    this.onDismiss,
    this.onHoverStart,
    this.onHoverEnd,
    this.isDismissing = false,
    this.isPaused = false,
    this.managedByService = false,
    this.onDismissComplete,
  });

  /// Configuration for this toastr notification.
  final ToastrConfig config;

  /// Callback invoked when the toastr is dismissed.
  final VoidCallback? onDismiss;

  /// Callback when the user starts hovering (for timer pause).
  final VoidCallback? onHoverStart;

  /// Callback when the user stops hovering (for timer resume).
  final VoidCallback? onHoverEnd;

  /// Whether an external controller (such as `ToastrService`) has initiated
  /// dismissal and this widget should play its exit animation.
  final bool isDismissing;

  /// Whether countdown progress is currently paused (e.g. hover or background).
  final bool isPaused;

  /// Whether auto-dismiss timing and `config.onDismiss` invocation are managed
  /// externally by `ToastrService`.
  final bool managedByService;

  /// Callback invoked after the exit animation finishes.
  final VoidCallback? onDismissComplete;

  @override
  State<ToastrWidget> createState() => _ToastrWidgetState();
}

class _ToastrWidgetState extends State<ToastrWidget>
    with TickerProviderStateMixin {
  // --- Toast enter/exit animation controllers ---
  late AnimationController _enterController;
  late Animation<double> _enterScale;
  late Animation<double> _enterOpacity;
  late Animation<Offset> _enterOffset;

  late AnimationController _exitController;
  late Animation<double> _exitScale;
  late Animation<double> _exitOpacity;
  late Animation<Offset> _exitOffset;

  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  // --- Icon animation controllers ---
  late AnimationController _iconCircleController;
  late Animation<double> _iconCircleScale;
  late Animation<double> _iconCircleOpacity;

  late AnimationController _checkmarkController;
  late Animation<double> _checkmarkWidth;
  late Animation<double> _checkmarkHeight;
  late Animation<double> _checkmarkOpacity;

  late AnimationController _errorLine1Controller;
  late Animation<double> _errorLine1Scale;
  late Animation<double> _errorLine1Opacity;
  late AnimationController _errorLine2Controller;
  late Animation<double> _errorLine2Scale;
  late Animation<double> _errorLine2Opacity;

  late AnimationController _iconWrapperController;
  late Animation<double> _iconWrapperScale;
  late Animation<double> _iconWrapperOpacity;

  bool _isHovering = false;
  bool _isDismissing = false;
  bool _hasStarted = false;
  bool _disableAnimations = false;

  Timer? _autoDismissTimer;
  DateTime? _timerStartedAt;
  late Duration _remainingDuration;
  final List<Timer> _delayTimers = [];

  double _dragOffsetX = 0;
  double _dragOffsetY = 0;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _remainingDuration = widget.config.duration;
    _setupAnimations();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations != _disableAnimations) {
      _disableAnimations = disableAnimations;
      _syncAnimationDurations();
    }

    if (!_hasStarted) {
      _hasStarted = true;
      if (widget.isDismissing) {
        _playExitAnimation();
      } else {
        _startShowAnimation();
        if (!widget.managedByService) {
          _scheduleStandaloneAutoDismiss();
        }
      }
    }
  }

  @override
  void didUpdateWidget(covariant ToastrWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isDismissing && !oldWidget.isDismissing) {
      _playExitAnimation();
      return;
    }

    final isTop = widget.config.position.name.startsWith('top');
    final factor = isTop ? 1.0 : -1.0;

    if (oldWidget.config.showDuration != widget.config.showDuration ||
        oldWidget.config.showEasing != widget.config.showEasing ||
        oldWidget.config.showMethod != widget.config.showMethod ||
        oldWidget.config.position != widget.config.position) {
      _enterController.duration = _enterDuration;
      _buildEnterAnimations(factor);
    }

    if (oldWidget.config.hideDuration != widget.config.hideDuration ||
        oldWidget.config.hideEasing != widget.config.hideEasing ||
        oldWidget.config.hideMethod != widget.config.hideMethod ||
        oldWidget.config.position != widget.config.position) {
      _exitController.duration = _exitDuration;
      _buildExitAnimations(factor);
    }

    if (oldWidget.config.type != widget.config.type ||
        oldWidget.config.customIcon != widget.config.customIcon) {
      _cancelDelayTimers();
      _iconCircleController.reset();
      _checkmarkController.reset();
      _errorLine1Controller.reset();
      _errorLine2Controller.reset();
      _iconWrapperController.reset();
      _startIconAnimations();
    }

    final durationOrTypeChanged =
        oldWidget.config.duration != widget.config.duration ||
            oldWidget.config.type != widget.config.type ||
            oldWidget.config.showProgressBar != widget.config.showProgressBar;

    if (durationOrTypeChanged) {
      _progressController
        ..stop()
        ..duration = widget.config.duration
        ..value = 0.0;
      if (widget.config.showProgressBar &&
          widget.config.type != ToastrType.loading &&
          !widget.isPaused &&
          !_isHovering &&
          !_isDismissing) {
        _progressController.forward();
      }

      if (!widget.managedByService &&
          (oldWidget.config.duration != widget.config.duration ||
              oldWidget.config.type != widget.config.type)) {
        _autoDismissTimer?.cancel();
        _timerStartedAt = null;
        _remainingDuration = widget.config.duration;
        _scheduleStandaloneAutoDismiss();
      }
    } else if (widget.isPaused != oldWidget.isPaused) {
      if (widget.isPaused) {
        _progressController.stop();
      } else if (widget.config.showProgressBar &&
          widget.config.type != ToastrType.loading &&
          !_isDismissing) {
        _progressController.forward();
      }
    }
  }

  void _syncAnimationDurations() {
    _enterController.duration = _enterDuration;
    _exitController.duration = _exitDuration;
    _iconCircleController.duration =
        _disableAnimations ? Duration.zero : const Duration(milliseconds: 300);
    _checkmarkController.duration =
        _disableAnimations ? Duration.zero : const Duration(milliseconds: 200);
    _errorLine1Controller.duration =
        _disableAnimations ? Duration.zero : const Duration(milliseconds: 150);
    _errorLine2Controller.duration =
        _disableAnimations ? Duration.zero : const Duration(milliseconds: 150);
    _iconWrapperController.duration =
        _disableAnimations ? Duration.zero : const Duration(milliseconds: 300);
  }

  Duration get _enterDuration =>
      _disableAnimations || widget.config.showMethod == ToastrShowMethod.show
          ? Duration.zero
          : widget.config.showDuration;

  Duration get _exitDuration =>
      _disableAnimations || widget.config.hideMethod == ToastrHideMethod.hide
          ? Duration.zero
          : widget.config.hideDuration;

  void _buildEnterAnimations(double factor) {
    final enterCurve = widget.config.showEasing;
    _enterScale = Tween<double>(begin: 0.96, end: 1.0).animate(
      CurvedAnimation(parent: _enterController, curve: enterCurve),
    );
    _enterOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _enterController, curve: enterCurve),
    );
    _enterOffset = Tween<Offset>(
      begin: switch (widget.config.showMethod) {
        ToastrShowMethod.fadeIn => Offset(0, factor * -12),
        ToastrShowMethod.slideDown => const Offset(0, -100),
        ToastrShowMethod.slideUp => const Offset(0, 100),
        ToastrShowMethod.slideLeft => const Offset(100, 0),
        ToastrShowMethod.slideRight => const Offset(-100, 0),
        ToastrShowMethod.show => Offset.zero,
      },
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _enterController, curve: enterCurve));
  }

  void _buildExitAnimations(double factor) {
    final exitCurve = widget.config.hideEasing;
    _exitScale = Tween<double>(begin: 1.0, end: 0.6).animate(
      CurvedAnimation(parent: _exitController, curve: exitCurve),
    );
    _exitOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _exitController, curve: exitCurve),
    );
    _exitOffset = Tween<Offset>(
      begin: Offset.zero,
      end: switch (widget.config.hideMethod) {
        ToastrHideMethod.fadeOut => Offset(0, factor * -150),
        ToastrHideMethod.slideUp => const Offset(0, -150),
        ToastrHideMethod.slideDown => const Offset(0, 150),
        ToastrHideMethod.slideLeft => const Offset(-150, 0),
        ToastrHideMethod.slideRight => const Offset(150, 0),
        ToastrHideMethod.hide => Offset.zero,
      },
    ).animate(CurvedAnimation(parent: _exitController, curve: exitCurve));
  }

  void _setupAnimations() {
    final isTop = widget.config.position.name.startsWith('top');
    final factor = isTop ? 1.0 : -1.0;

    _enterController = AnimationController(
      duration: _enterDuration,
      vsync: this,
    );
    _buildEnterAnimations(factor);

    _exitController = AnimationController(
      duration: _exitDuration,
      vsync: this,
    );
    _buildExitAnimations(factor);

    _progressController = AnimationController(
      duration: widget.config.duration,
      vsync: this,
    );
    _progressAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.linear),
    );

    _iconCircleController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    const iconCircleCurve = Cubic(0.175, 0.885, 0.32, 1.275);
    _iconCircleScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _iconCircleController, curve: iconCircleCurve),
    );
    _iconCircleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _iconCircleController, curve: Curves.easeOut),
    );

    _checkmarkController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _checkmarkOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 40),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 60),
    ]).animate(_checkmarkController);
    _checkmarkWidth = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 40),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 60),
    ]).animate(_checkmarkController);
    _checkmarkHeight = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 60),
    ]).animate(_checkmarkController);

    _errorLine1Controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _errorLine1Scale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _errorLine1Controller, curve: Curves.easeOut),
    );
    _errorLine1Opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _errorLine1Controller, curve: Curves.easeOut),
    );

    _errorLine2Controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _errorLine2Scale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _errorLine2Controller, curve: Curves.easeOut),
    );
    _errorLine2Opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _errorLine2Controller, curve: Curves.easeOut),
    );

    _iconWrapperController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _iconWrapperScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _iconWrapperController,
        curve: const Cubic(0.175, 0.885, 0.32, 1.275),
      ),
    );
    _iconWrapperOpacity = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _iconWrapperController, curve: Curves.easeOut),
    );
  }

  void _startShowAnimation() {
    _enterController.forward();
    if (widget.config.showProgressBar &&
        widget.config.type != ToastrType.loading &&
        !widget.isPaused) {
      _progressController.forward();
    }
    _startIconAnimations();
  }

  void _cancelDelayTimers() {
    for (final timer in _delayTimers) {
      timer.cancel();
    }
    _delayTimers.clear();
  }

  void _scheduleDelay(int milliseconds, VoidCallback callback) {
    if (_disableAnimations) {
      callback();
      return;
    }
    _delayTimers.add(
      Timer(Duration(milliseconds: milliseconds), () {
        if (mounted) callback();
      }),
    );
  }

  void _startIconAnimations() {
    final type = widget.config.type;

    if (type == ToastrType.success || type == ToastrType.error) {
      _scheduleDelay(100, _iconCircleController.forward);
    }

    if (type == ToastrType.success) {
      _scheduleDelay(200, _checkmarkController.forward);
    }

    if (type == ToastrType.error) {
      _scheduleDelay(150, _errorLine1Controller.forward);
      _scheduleDelay(180, _errorLine2Controller.forward);
    }

    if (widget.config.customIcon != null ||
        type == ToastrType.warning ||
        type == ToastrType.info) {
      _scheduleDelay(120, _iconWrapperController.forward);
    }
  }

  void _scheduleStandaloneAutoDismiss() {
    _autoDismissTimer?.cancel();
    if (widget.config.type == ToastrType.loading ||
        _isDismissing ||
        _isHovering) {
      return;
    }
    if (_remainingDuration <= Duration.zero) {
      _dismiss();
      return;
    }
    _timerStartedAt = DateTime.now();
    _autoDismissTimer = Timer(_remainingDuration, () {
      if (mounted && !_isDismissing && !_isHovering) {
        _dismiss();
      }
    });
  }

  void _pauseStandaloneTimer() {
    final timer = _autoDismissTimer;
    if (timer != null && timer.isActive) {
      timer.cancel();
      _autoDismissTimer = null;
      final startTime = _timerStartedAt;
      if (startTime != null) {
        final elapsed = DateTime.now().difference(startTime);
        final updated = _remainingDuration - elapsed;
        _remainingDuration = updated > Duration.zero ? updated : Duration.zero;
        _timerStartedAt = null;
      }
    }
  }

  void _onHover(bool hovering) {
    if (!mounted) return;
    setState(() => _isHovering = hovering);

    if (widget.managedByService) {
      if (hovering) {
        widget.onHoverStart?.call();
      } else {
        widget.onHoverEnd?.call();
      }
      return;
    }

    if (hovering) {
      _pauseStandaloneTimer();
      _progressController.stop();
      widget.onHoverStart?.call();
    } else {
      _scheduleStandaloneAutoDismiss();
      if (widget.config.showProgressBar &&
          widget.config.type != ToastrType.loading) {
        _progressController.forward();
      }
      widget.onHoverEnd?.call();
    }
  }

  void _playExitAnimation() {
    if (_isDismissing) return;
    if (mounted) {
      setState(() => _isDismissing = true);
    } else {
      _isDismissing = true;
    }
    _autoDismissTimer?.cancel();
    _progressController.stop();

    _exitController.forward().then((_) {
      if (mounted) {
        if (!widget.managedByService) {
          widget.config.onDismiss?.call();
          widget.onDismiss?.call();
        }
        widget.onDismissComplete?.call();
      }
    });
  }

  void _dismiss() {
    if (_isDismissing) return;
    if (widget.managedByService) {
      widget.onDismiss?.call();
      return;
    }
    _playExitAnimation();
  }

  void _handleTap() {
    widget.config.onTap?.call();
    if (widget.config.dismissible) _dismiss();
  }

  bool _isDarkTheme(BuildContext context) {
    switch (widget.config.theme) {
      case ToastrTheme.light:
        return false;
      case ToastrTheme.dark:
        return true;
      case ToastrTheme.system:
        return Theme.of(context).brightness == Brightness.dark;
    }
  }

  bool get _isBlank => widget.config.type == ToastrType.blank;

  /// Neutral surface: the card style, plus blank toasts in every style.
  bool get _isCard => _isBlank || widget.config.style == ToastrStyle.card;

  bool get _isFilled => !_isBlank && widget.config.style == ToastrStyle.filled;

  /// Whether the card surface is dark. A custom background decides by its own
  /// brightness, so text and icons stay readable on any color.
  bool _isDarkSurface(BuildContext context) {
    final decoration = widget.config.containerDecoration;
    final color =
        decoration != null ? decoration.color : widget.config.backgroundColor;
    if (color != null) {
      return ThemeData.estimateBrightnessForColor(color) == Brightness.dark;
    }
    if (decoration?.gradient != null && !_isBlank) return true;
    return _isDarkTheme(context);
  }

  // --- Icon builders ---

  Widget _buildIcon(bool isDark) {
    if (widget.config.customIcon != null) {
      return AnimatedBuilder(
        animation: _iconWrapperScale,
        builder: (context, child) => Transform.scale(
          scale: _iconWrapperScale.value,
          child: Opacity(
            opacity: _iconWrapperOpacity.value.clamp(0.0, 1.0),
            child: child,
          ),
        ),
        child: SizedBox(
          width: 20,
          height: 20,
          child: widget.config.customIcon,
        ),
      );
    }

    if (widget.config.type == ToastrType.blank) {
      return const SizedBox.shrink();
    }

    if (widget.config.type == ToastrType.loading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: Center(
          child: _LoaderIcon(
            primary: _iconPrimary(isDark),
            secondary: _iconSecondary(isDark),
          ),
        ),
      );
    }

    if (widget.config.type == ToastrType.success ||
        widget.config.type == ToastrType.error) {
      return SizedBox(
        width: 20,
        height: 20,
        child: _buildAnimatedStatusIcon(isDark),
      );
    }

    return AnimatedBuilder(
      animation: _iconWrapperScale,
      builder: (context, child) => Transform.scale(
        scale: _iconWrapperScale.value,
        child: Opacity(
          opacity: _iconWrapperOpacity.value.clamp(0.0, 1.0),
          child: child,
        ),
      ),
      child: SizedBox(
        width: 20,
        height: 20,
        child: _buildSimpleIcon(isDark),
      ),
    );
  }

  Widget _buildAnimatedStatusIcon(bool isDark) {
    if (widget.config.type == ToastrType.success) {
      return _buildAnimatedCheckmark(isDark);
    }
    return _buildAnimatedError(isDark);
  }

  Widget _buildAnimatedCheckmark(bool isDark) => AnimatedBuilder(
        animation: _iconCircleScale,
        builder: (context, _) => Opacity(
          opacity: _iconCircleOpacity.value.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: _iconCircleScale.value,
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: _iconPrimary(isDark),
                  shape: BoxShape.circle,
                ),
                child: AnimatedBuilder(
                  animation: _checkmarkWidth,
                  builder: (context, _) => Opacity(
                    opacity: _checkmarkOpacity.value.clamp(0.0, 1.0),
                    child: CustomPaint(
                      size: const Size(20, 20),
                      painter: _AnimatedCheckPaint(
                        widthFactor: _checkmarkWidth.value,
                        heightFactor: _checkmarkHeight.value,
                        color: _iconSecondary(isDark),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _buildAnimatedError(bool isDark) => AnimatedBuilder(
        animation: _iconCircleScale,
        builder: (context, _) => Opacity(
          opacity: _iconCircleOpacity.value.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: _iconCircleScale.value,
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: _iconPrimary(isDark),
                  shape: BoxShape.circle,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _errorLine1Scale,
                      builder: (context, _) => Opacity(
                        opacity: _errorLine1Opacity.value.clamp(0.0, 1.0),
                        child: Transform.scale(
                          scale: _errorLine1Scale.value,
                          child: Container(
                            width: 12,
                            height: 2,
                            decoration: BoxDecoration(
                              color: _iconSecondary(isDark),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ),
                    ),
                    AnimatedBuilder(
                      animation: _errorLine2Scale,
                      builder: (context, _) => Opacity(
                        opacity: _errorLine2Opacity.value.clamp(0.0, 1.0),
                        child: Transform.scale(
                          scale: _errorLine2Scale.value,
                          child: Transform.rotate(
                            angle: math.pi / 2,
                            child: Container(
                              width: 12,
                              height: 2,
                              decoration: BoxDecoration(
                                color: _iconSecondary(isDark),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  Widget _buildSimpleIcon(bool isDark) {
    switch (widget.config.type) {
      case ToastrType.warning:
        return Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: _iconPrimary(isDark),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.priority_high_rounded,
            size: 14,
            color: _iconSecondary(isDark),
          ),
        );
      case ToastrType.info:
        return Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: _iconPrimary(isDark),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.info_outline_rounded,
            size: 14,
            color: _iconSecondary(isDark),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildCloseButton(Color closeColor) {
    if (!widget.config.showCloseButton) return const SizedBox.shrink();

    final isCompact = widget.config.compact;
    final buttonSize = isCompact ? 32.0 : 44.0;
    final iconSize = isCompact ? 16.0 : 18.0;

    return Semantics(
      button: true,
      label: 'Dismiss notification',
      child: GestureDetector(
        onTap: _dismiss,
        child: SizedBox(
          width: buttonSize,
          height: buttonSize,
          child: Icon(Icons.close_rounded, size: iconSize, color: closeColor),
        ),
      ),
    );
  }

  Widget _buildProgressBar(bool isDark) {
    if (!widget.config.showProgressBar) return const SizedBox.shrink();

    final trackColor = isDark || !_isCard
        ? Colors.white.withValues(alpha: 0.2)
        : const Color(0xFFE5E7EB);

    return AnimatedBuilder(
      animation: _progressAnimation,
      builder: (context, _) => Container(
        height: 2,
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(12),
            bottomRight: Radius.circular(12),
          ),
          color: trackColor,
        ),
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: _progressAnimation.value,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              color: _getAccentColor(isDark),
            ),
          ),
        ),
      ),
    );
  }

  Color _iconPrimary(bool isDark) {
    if (widget.config.iconTheme?.primary != null) {
      return widget.config.iconTheme!.primary!;
    }
    if (_isFilled) return Colors.white;
    if (_isCard && !_isBlank) {
      return isDark ? _typeColorOnDark() : _typeColor();
    }
    if (isDark) {
      return const Color(0xFFA8A29E);
    }
    return const Color(0xFF737373);
  }

  Color _typeColor() {
    switch (widget.config.type) {
      case ToastrType.success:
        return const Color(0xFF2E7D32);
      case ToastrType.error:
        return const Color(0xFFC24141);
      case ToastrType.warning:
        return const Color(0xFF9A6700);
      case ToastrType.info:
        return const Color(0xFF2563A8);
      case ToastrType.loading:
        return const Color(0xFF475569);
      case ToastrType.blank:
        return const Color(0xFF737373);
    }
  }

  /// Lighter variants of [_typeColor] that stay readable on a dark surface.
  Color _typeColorOnDark() {
    switch (widget.config.type) {
      case ToastrType.success:
        return const Color(0xFF6FCF7C);
      case ToastrType.error:
        return const Color(0xFFF28B82);
      case ToastrType.warning:
        return const Color(0xFFF2C14E);
      case ToastrType.info:
        return const Color(0xFF7DB4F0);
      case ToastrType.loading:
      case ToastrType.blank:
        return const Color(0xFFA8A29E);
    }
  }

  Color _iconSecondary(bool isDark) {
    if (widget.config.iconTheme?.secondary != null) {
      return widget.config.iconTheme!.secondary!;
    }
    if (_isFilled) return _typeColor();
    if (_isCard && isDark) {
      return widget.config.type == ToastrType.loading
          ? const Color(0xFF3F3B37)
          : const Color(0xFF1C1917);
    }
    switch (widget.config.type) {
      case ToastrType.loading:
        return const Color(0xFFE0E0E0);
      default:
        return Colors.white;
    }
  }

  Color _getAccentColor(bool isDark) {
    if (widget.config.accentColor != null) return widget.config.accentColor!;
    return _iconPrimary(isDark);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _isCard ? _isDarkSurface(context) : _isDarkTheme(context);
    final isCompact = widget.config.compact;

    final Color defaultBgColor;
    final Color defaultTextColor;
    final Color borderColor;
    final Color closeColor;

    if (_isCard) {
      defaultBgColor =
          isDark ? const Color(0xFF1C1917) : const Color(0xFFFFFFFF);
      defaultTextColor =
          isDark ? const Color(0xFFF5F5F4) : const Color(0xFF1E293B);
      borderColor = isDark ? const Color(0xFF3F3B37) : const Color(0xFFE2E8F0);
      closeColor = isDark ? const Color(0xFFA8A29E) : const Color(0xFF64748B);
    } else if (_isFilled) {
      defaultBgColor = _typeColor();
      defaultTextColor = Colors.white;
      borderColor = Colors.white.withValues(alpha: isDark ? 0.24 : 0.32);
      closeColor = Colors.white.withValues(alpha: 0.75);
    } else {
      defaultBgColor =
          isDark ? const Color(0xFF1C1917) : const Color(0xCC000000);
      defaultTextColor = isDark ? const Color(0xFFF5F5F4) : Colors.white;
      borderColor = isDark
          ? const Color(0xFF3F3B37)
          : Colors.white.withValues(alpha: 0.22);
      closeColor = isDark
          ? const Color(0xFFA8A29E)
          : Colors.white.withValues(alpha: 0.65);
    }

    final bgColor = widget.config.backgroundColor ?? defaultBgColor;
    final textColor = widget.config.textColor ?? defaultTextColor;

    // The message is softer than the title only where contrast allows it.
    final Color messageColor;
    if (widget.config.title == null || _isFilled) {
      messageColor = textColor;
    } else if (_isCard && widget.config.textColor == null) {
      messageColor = isDark ? const Color(0xFFC4BEB9) : const Color(0xFF475569);
    } else {
      messageColor = textColor.withValues(alpha: 0.75);
    }

    final swipeDir = widget.config.swipeDismissDirection;
    final canSwipeH = widget.config.dismissible &&
        (swipeDir == SwipeDismissDirection.horizontal ||
            swipeDir == SwipeDismissDirection.both);
    final canSwipeV = widget.config.dismissible &&
        (swipeDir == SwipeDismissDirection.vertical ||
            swipeDir == SwipeDismissDirection.both);

    final mediaQuery = MediaQuery.maybeOf(context);
    final double effectiveMaxWidth;
    if (mediaQuery != null) {
      final horizontalInset = mediaQuery.padding.horizontal +
          (widget.config.margin?.horizontal ?? 0) +
          32;
      final availableWidth =
          math.max(0.0, mediaQuery.size.width - horizontalInset);
      effectiveMaxWidth = math.min(widget.config.maxWidth, availableWidth);
    } else {
      effectiveMaxWidth = widget.config.maxWidth;
    }

    final outerPadding = isCompact
        ? const EdgeInsetsDirectional.symmetric(horizontal: 8, vertical: 4)
        : const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 8);
    final textPadding = isCompact
        ? const EdgeInsetsDirectional.symmetric(horizontal: 4, vertical: 2)
        : const EdgeInsetsDirectional.symmetric(horizontal: 8, vertical: 4);
    final iconGap = isCompact ? 6.0 : 8.0;
    final titleFontSize = isCompact ? 13.0 : 15.0;
    final messageFontSize = isCompact ? 12.0 : 13.0;

    Widget toast = GestureDetector(
      onHorizontalDragStart:
          canSwipeH ? (_) => setState(() => _isDragging = true) : null,
      onHorizontalDragUpdate: canSwipeH
          ? (details) => setState(() => _dragOffsetX += details.delta.dx)
          : null,
      onHorizontalDragEnd: canSwipeH
          ? (_) {
              if (_dragOffsetX.abs() > 80) {
                setState(() => _isDragging = false);
                _dismiss();
              } else {
                setState(() {
                  _isDragging = false;
                  _dragOffsetX = 0;
                });
              }
            }
          : null,
      onHorizontalDragCancel: canSwipeH
          ? () => setState(() {
                _isDragging = false;
                _dragOffsetX = 0;
              })
          : null,
      onVerticalDragStart:
          canSwipeV ? (_) => setState(() => _isDragging = true) : null,
      onVerticalDragUpdate: canSwipeV
          ? (details) => setState(() => _dragOffsetY += details.delta.dy)
          : null,
      onVerticalDragEnd: canSwipeV
          ? (_) {
              if (_dragOffsetY.abs() > 80) {
                setState(() => _isDragging = false);
                _dismiss();
              } else {
                setState(() {
                  _isDragging = false;
                  _dragOffsetY = 0;
                });
              }
            }
          : null,
      onVerticalDragCancel: canSwipeV
          ? () => setState(() {
                _isDragging = false;
                _dragOffsetY = 0;
              })
          : null,
      onTap: _handleTap,
      child: MouseRegion(
        onEnter: (_) => _onHover(true),
        onExit: (_) => _onHover(false),
        child: AnimatedContainer(
          duration: _isDragging || _disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 200),
          transform: Matrix4.translationValues(_dragOffsetX, _dragOffsetY, 0),
          constraints: BoxConstraints(maxWidth: effectiveMaxWidth),
          margin:
              widget.config.margin ?? const EdgeInsets.symmetric(vertical: 4),
          decoration: widget.config.containerDecoration ??
              BoxDecoration(
                color: bgColor,
                borderRadius:
                    widget.config.borderRadius ?? BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),
          child: ClipRRect(
            borderRadius:
                widget.config.borderRadius ?? BorderRadius.circular(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: outerPadding,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.config.customIcon != null ||
                          widget.config.type == ToastrType.loading ||
                          (widget.config.showTypeIcons &&
                              (widget.config.type == ToastrType.success ||
                                  widget.config.type == ToastrType.error ||
                                  widget.config.type == ToastrType.warning ||
                                  widget.config.type == ToastrType.info))) ...[
                        _buildIcon(isDark),
                        SizedBox(width: iconGap),
                      ],
                      Flexible(
                        child: Padding(
                          padding: textPadding,
                          child: widget.config.content ??
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (widget.config.title != null) ...[
                                    Text(
                                      widget.config.title!,
                                      style: TextStyle(
                                        fontSize: titleFontSize,
                                        fontWeight: FontWeight.w700,
                                        height: 1.3,
                                        decoration: TextDecoration.none,
                                      )
                                          .merge(widget.config.titleStyle)
                                          .copyWith(
                                            color: widget
                                                    .config.titleStyle?.color ??
                                                textColor,
                                          ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: isCompact ? 1 : 2),
                                  ],
                                  if (widget.config.message.isNotEmpty)
                                    Text(
                                      widget.config.message,
                                      style: TextStyle(
                                        fontSize: messageFontSize,
                                        fontWeight: FontWeight.w400,
                                        color: messageColor,
                                        height: 1.3,
                                        decoration: TextDecoration.none,
                                      )
                                          .merge(widget.config.messageStyle)
                                          .copyWith(
                                            color: widget.config.messageStyle
                                                    ?.color ??
                                                messageColor,
                                          ),
                                    ),
                                ],
                              ),
                        ),
                      ),
                      if (widget.config.action != null)
                        _buildActionButton(isDark),
                      _buildCloseButton(closeColor),
                    ],
                  ),
                ),
                _buildProgressBar(isDark),
              ],
            ),
          ),
        ),
      ),
    );

    // Enter animation — or use custom builder if provided
    if (widget.config.enterAnimationBuilder != null) {
      toast = AnimatedBuilder(
        animation: _enterController,
        builder: (context, child) {
          if (_isDismissing) return child!;
          return widget.config.enterAnimationBuilder!(child!, _enterController);
        },
        child: toast,
      );
    } else {
      toast = AnimatedBuilder(
        animation: _enterController,
        builder: (context, child) {
          if (_isDismissing) return child!;
          return Opacity(
            opacity: _enterOpacity.value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: _enterOffset.value,
              child: Transform.scale(
                scale: _enterScale.value,
                child: child,
              ),
            ),
          );
        },
        child: toast,
      );
    }

    // Exit animation — or use custom builder if provided
    if (_isDismissing) {
      if (widget.config.exitAnimationBuilder != null) {
        toast = AnimatedBuilder(
          animation: _exitController,
          builder: (context, child) =>
              widget.config.exitAnimationBuilder!(child!, _exitController),
          child: toast,
        );
      } else {
        toast = AnimatedBuilder(
          animation: _exitController,
          builder: (context, child) => Opacity(
            opacity: _exitOpacity.value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: _exitOffset.value,
              child: Transform.scale(
                scale: _exitScale.value,
                child: child,
              ),
            ),
          ),
          child: toast,
        );
      }
    }

    final semanticLabel = _buildSemanticLabel();

    return Semantics(
      label: semanticLabel,
      liveRegion: true,
      button: widget.config.dismissible,
      onTap: widget.config.dismissible ? _dismiss : null,
      child: Material(color: Colors.transparent, child: toast),
    );
  }

  String _buildSemanticLabel() {
    final parts = <String>[];
    final type = widget.config.type;
    if (type != ToastrType.blank) {
      parts.add(type.name);
    }
    if (widget.config.title != null) {
      parts.add(widget.config.title!);
    }
    if (widget.config.message.isNotEmpty) {
      parts.add(widget.config.message);
    }
    if (widget.config.action != null) {
      parts.add('Action: ${widget.config.action!.label}');
    }
    return parts.join('. ');
  }

  Widget _buildActionButton(bool isDark) {
    final action = widget.config.action!;
    final isCompact = widget.config.compact;
    final accentColor = action.textColor ?? _getAccentColor(isDark);
    final bgColor =
        action.backgroundColor ?? accentColor.withValues(alpha: 0.12);
    return Padding(
      padding: EdgeInsetsDirectional.only(start: isCompact ? 6 : 10),
      child: Semantics(
        button: true,
        label: action.label,
        child: GestureDetector(
          onTap: () {
            action.onPressed();
            if (action.dismissOnPressed) _dismiss();
          },
          child: Container(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: isCompact ? 8 : 10,
              vertical: isCompact ? 3 : 5,
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              action.label,
              style: TextStyle(
                fontSize: isCompact ? 11 : 12,
                fontWeight: FontWeight.w600,
                color: accentColor,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _cancelDelayTimers();
    _enterController.dispose();
    _exitController.dispose();
    _progressController.dispose();
    _iconCircleController.dispose();
    _checkmarkController.dispose();
    _errorLine1Controller.dispose();
    _errorLine2Controller.dispose();
    _iconWrapperController.dispose();
    super.dispose();
  }
}

// =============================================================================
// Custom painters faithful to react-hot-toast icon components
// =============================================================================

/// Animated checkmark paint matching checkmark.tsx:
/// Inside 20px circle rotated 45deg, draws border-right + border-bottom
/// positioned at bottom:6px, left:6px, width:6px, height:10px
class _AnimatedCheckPaint extends CustomPainter {
  _AnimatedCheckPaint({
    required this.widthFactor,
    required this.heightFactor,
    required this.color,
  });

  final double widthFactor;
  final double heightFactor;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final borderW = size.width * 0.1;
    final vLeft = size.width * 0.5;
    final vTop = size.height * 0.2;
    final fullVH = size.height * 0.5;
    final hLeft = size.width * 0.3;
    final hTop = size.height * 0.6;
    final fullHW = size.width * 0.3;

    final currentHeight = fullVH * heightFactor;
    final currentWidth = fullHW * widthFactor;

    final paint = Paint()..color = color;

    final vGap = fullVH - currentHeight;
    canvas
      ..drawRect(
        Rect.fromLTWH(vLeft, vTop + vGap, borderW, currentHeight),
        paint,
      )
      ..drawRect(
        Rect.fromLTWH(hLeft, hTop, currentWidth, borderW),
        paint,
      );
  }

  @override
  bool shouldRepaint(covariant _AnimatedCheckPaint oldDelegate) =>
      oldDelegate.widthFactor != widthFactor ||
      oldDelegate.heightFactor != heightFactor ||
      oldDelegate.color != color;
}

/// Border-based spinner matching loader.tsx:
/// 12px, border: 2px solid #e0e0e0, border-right-color: #616161
/// animation: rotate 1s linear infinite
class _LoaderIcon extends StatefulWidget {
  const _LoaderIcon({required this.primary, required this.secondary});

  final Color primary;
  final Color secondary;

  @override
  State<_LoaderIcon> createState() => _LoaderIconState();
}

class _LoaderIconState extends State<_LoaderIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.rotate(
          angle: _controller.value * 2 * math.pi,
          child: child,
        ),
        child: CustomPaint(
          size: const Size(12, 12),
          painter: _LoaderPaint(
            primary: widget.primary,
            secondary: widget.secondary,
          ),
        ),
      );
}

class _LoaderPaint extends CustomPainter {
  _LoaderPaint({required this.primary, required this.secondary});

  final Color primary;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 2.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final basePaint = Paint()
      ..color = secondary
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, basePaint);

    final accentPaint = Paint()
      ..color = primary
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, -math.pi / 4, math.pi / 2, false, accentPaint);
  }

  @override
  bool shouldRepaint(covariant _LoaderPaint oldDelegate) =>
      oldDelegate.primary != primary || oldDelegate.secondary != secondary;
}
