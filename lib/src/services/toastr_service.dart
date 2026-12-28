import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/toastr_config.dart';
import '../models/toastr_type.dart';
import '../utils/toastr_validator.dart';
import '../widgets/toastr_widget.dart';

/// Determines how a new toast is handled when [ToastrService.maxVisible]
/// toasts are already on screen.
enum ToastrQueueStrategy {
  /// Keep the new toast in a first-in, first-out queue until space is free.
  queue,

  /// Ignore the new toast when the visible limit has been reached.
  dropNewest,

  /// Dismiss the oldest visible toast and display the new one immediately.
  dropOldest,
}

/// Internal model for an active or queued toast.
class _ToastEntry {
  _ToastEntry({required this.id, required this.config})
      : remaining = config.duration;

  final String id;
  ToastrConfig config;
  Timer? timer;
  Duration remaining;
  DateTime? timerStartedAt;
  bool isPausedByHover = false;
  bool isDismissing = false;
  bool dismissNotified = false;
}

/// Service to manage and display toastr notifications with stacking,
/// queueing, lifecycle awareness, and security features.
///
/// **Zero setup required.** Just install the package and call methods directly:
///
/// ```dart
/// Toastr.success('Done!');
/// Toastr.error('Something went wrong');
/// ```
///
/// The service automatically finds the app's overlay — no `BuildContext`,
/// no `navigatorKey`, and no `init()` needed.
class ToastrService with WidgetsBindingObserver {
  /// Factory constructor that returns the singleton instance
  factory ToastrService() => _instance;
  ToastrService._internal();
  static final ToastrService _instance = ToastrService._internal();

  /// Global instance for easy access
  static ToastrService get instance => _instance;

  /// Only one toast is visible at a time; later notifications are queued.
  int maxVisible = 1;

  /// Policy applied when [maxVisible] visible toasts are already displayed.
  ToastrQueueStrategy queueStrategy = ToastrQueueStrategy.queue;

  final List<_ToastEntry> _activeToasts = [];
  final List<_ToastEntry> _queuedToasts = [];
  final Set<String> _duplicateKeys = {};

  OverlayEntry? _containerEntry;
  bool _containerEntryWasMounted = false;

  WeakReference<OverlayState>? _cachedOverlay;

  bool _isAppInBackground = false;

  int _notificationCount = 0;
  DateTime _lastResetTime = DateTime.now();

  int _idCounter = 0;

  bool _lifecycleRegistered = false;

  void _ensureLifecycleRegistered() {
    if (!_lifecycleRegistered) {
      WidgetsBinding.instance.addObserver(this);
      _lifecycleRegistered = true;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _pauseAllTimers();
    } else if (state == AppLifecycleState.resumed) {
      _resumeAllTimers();
    }
  }

  void _pauseEntryTimer(_ToastEntry entry) {
    final timer = entry.timer;
    if (timer != null && timer.isActive) {
      timer.cancel();
      final startTime = entry.timerStartedAt;
      if (startTime != null) {
        final elapsed = DateTime.now().difference(startTime);
        final updated = entry.remaining - elapsed;
        entry
          ..timer = null
          ..remaining = updated > Duration.zero ? updated : Duration.zero
          ..timerStartedAt = null;
      } else {
        entry.timer = null;
      }
    }
  }

  void _pauseAllTimers() {
    _isAppInBackground = true;
    for (final entry in _activeToasts) {
      if (!entry.isDismissing) {
        _pauseEntryTimer(entry);
      }
    }
    _refreshContainer();
  }

  void _resumeAllTimers() {
    _isAppInBackground = false;
    for (final entry in List<_ToastEntry>.of(_activeToasts)) {
      if (!entry.isDismissing &&
          !entry.isPausedByHover &&
          entry.config.type != ToastrType.loading) {
        _startAutoDismissTimer(entry);
      }
    }
    _refreshContainer();
  }

  bool _isToastPaused(_ToastEntry entry) =>
      _isAppInBackground || entry.isPausedByHover;

  /// Finds the app's [OverlayState] by traversing the element tree.
  ///
  /// The result is cached via [WeakReference] to avoid a full tree walk on
  /// every [show] call. Returns `null` gracefully if called before the first
  /// frame or when no [Overlay] exists in the widget tree.
  OverlayState? _findOverlay() {
    final cached = _cachedOverlay?.target;
    if (cached != null && cached.mounted) return cached;

    final rootElement = WidgetsBinding.instance.rootElement;
    if (rootElement == null) {
      assert(() {
        debugPrint(
          'Toastr: No root element found. '
          'Ensure you call toastr methods after the app has been built '
          '(e.g. after the first frame).',
        );
        return true;
      }());
      return null;
    }

    OverlayState? overlay;
    void visitor(Element element) {
      if (overlay != null) return;
      if (element is StatefulElement && element.state is OverlayState) {
        overlay = element.state as OverlayState;
      } else {
        element.visitChildren(visitor);
      }
    }

    rootElement.visitChildren(visitor);
    if (overlay == null) {
      assert(() {
        debugPrint(
          'Toastr: No Overlay found in the widget tree. '
          'Ensure your app uses MaterialApp, CupertinoApp, or has an Overlay widget.',
        );
        return true;
      }());
      return null;
    }

    _cachedOverlay = WeakReference(overlay!);
    return overlay;
  }

  bool _ensureContainerInserted() {
    if (_containerEntry != null) return true;
    final overlay = _findOverlay();
    if (overlay == null) return false;

    final entry = OverlayEntry(
      builder: (_) => _ToastrContainer(service: this),
    );
    entry.addListener(() {
      if (identical(_containerEntry, entry) && entry.mounted) {
        _containerEntryWasMounted = true;
      }
    });
    _containerEntry = entry;
    _containerEntryWasMounted = false;
    overlay.insert(entry);
    return true;
  }

  /// Discards notifications owned by an overlay that has been unmounted.
  ///
  /// A service instance can outlive a [MaterialApp], for example in tests or
  /// when an app shell is rebuilt. In that case its [OverlayEntry] is no
  /// longer mounted, so retaining active or queued notifications would prevent
  /// the next toast from being inserted into the new overlay.
  void _discardUnmountedOverlayState() {
    final entry = _containerEntry;
    if (entry == null || !_containerEntryWasMounted || entry.mounted) return;

    for (final toast in _activeToasts) {
      toast.timer?.cancel();
    }
    _activeToasts.clear();
    _queuedToasts.clear();
    _duplicateKeys.clear();
    _containerEntry = null;
    _containerEntryWasMounted = false;
    _cachedOverlay = null;
  }

  void _removeContainerIfEmpty() {
    if (_activeToasts.isEmpty && _queuedToasts.isEmpty) {
      _containerEntry?.remove();
      _containerEntry = null;
      _containerEntryWasMounted = false;
    }
  }

  void _refreshContainer() {
    _containerEntry?.markNeedsBuild();
  }

  void _notifyDismissed(_ToastEntry entry) {
    if (entry.dismissNotified) return;
    entry.dismissNotified = true;
    entry.config.onDismiss?.call();
  }

  void _dequeueNextIfPossible() {
    while (_queuedToasts.isNotEmpty && activeCount < maxVisible) {
      final next = _queuedToasts.removeAt(0);
      _showToast(next);
    }
  }

  /// Show a toastr notification with the given configuration.
  ///
  /// Returns a unique toast ID that can be used to [dismiss] or [update] it,
  /// or an empty string if the toast was ignored (nothing to show,
  /// rate-limited, duplicate, dropped by queue strategy, or no [Overlay] is
  /// available). It never throws because of the content of the message.
  String show(ToastrConfig config) {
    _ensureLifecycleRegistered();
    _discardUnmountedOverlayState();

    final secureConfig = ToastrValidator.normalizeConfig(config);
    if (secureConfig == null) {
      _debugLog('ignored a toast without message, title or content.');
      return '';
    }

    if (_shouldThrottleNotifications()) {
      _debugLog('ignored a toast: more than 50 in the last minute.');
      return '';
    }

    if (secureConfig.preventDuplicates &&
        _duplicateKeys.contains(secureConfig.key)) {
      return '';
    }

    if (_containerEntry == null && _findOverlay() == null) {
      return '';
    }

    final toastId = 'toast_${_idCounter++}';
    final entry = _ToastEntry(id: toastId, config: secureConfig);

    if (activeCount >= ToastrSecurityConfig.maxActiveNotifications) {
      _removeOldestToast(showNext: false);
      _showToast(entry);
    } else if (activeCount < maxVisible) {
      _showToast(entry);
    } else {
      switch (queueStrategy) {
        case ToastrQueueStrategy.queue:
          _queuedToasts.add(entry);
        case ToastrQueueStrategy.dropNewest:
          return '';
        case ToastrQueueStrategy.dropOldest:
          _removeOldestToast(showNext: false);
          _showToast(entry);
      }
    }

    if (secureConfig.preventDuplicates) {
      _duplicateKeys.add(secureConfig.key);
    }
    if (secureConfig.enableHapticFeedback) {
      _triggerHaptic(secureConfig.hapticFeedbackType);
    }
    _notificationCount++;

    return toastId;
  }

  void _showToast(_ToastEntry entry) {
    if (!_ensureContainerInserted()) return;
    _activeToasts.add(entry);
    _refreshContainer();
    _startAutoDismissTimer(entry);
  }

  void _startAutoDismissTimer(_ToastEntry entry) {
    entry.timer?.cancel();

    if (entry.config.type == ToastrType.loading ||
        entry.isDismissing ||
        _isAppInBackground ||
        entry.isPausedByHover) {
      entry.timer = null;
      return;
    }

    if (entry.remaining <= Duration.zero) {
      entry.timer = null;
      dismiss(entry.id);
      return;
    }

    entry
      ..timerStartedAt = DateTime.now()
      ..timer = Timer(entry.remaining, () {
        dismiss(entry.id);
      });
  }

  /// Immediately removes a toast from the active list without waiting for an
  /// exit animation.
  void removeToast(String toastId, {bool showNext = true}) {
    final idx = _activeToasts.indexWhere((e) => e.id == toastId);
    if (idx == -1) return;

    final entry = _activeToasts.removeAt(idx);
    entry.timer?.cancel();

    if (entry.config.preventDuplicates) {
      _duplicateKeys.remove(entry.config.key);
    }
    _notifyDismissed(entry);

    if (showNext) {
      _dequeueNextIfPossible();
    }

    _refreshContainer();
    _removeContainerIfEmpty();
  }

  void _completeRemoval(String toastId) {
    final idx = _activeToasts.indexWhere((e) => e.id == toastId);
    if (idx == -1) return;

    final entry = _activeToasts.removeAt(idx);
    entry.timer?.cancel();

    if (entry.config.preventDuplicates) {
      _duplicateKeys.remove(entry.config.key);
    }
    _notifyDismissed(entry);

    _dequeueNextIfPossible();
    _refreshContainer();
    _removeContainerIfEmpty();
  }

  /// Dismiss a specific toast by its [id], playing its exit animation if it is
  /// currently displayed.
  void dismiss(String id) {
    if (id.isEmpty) return;

    final activeIdx = _activeToasts.indexWhere((e) => e.id == id);
    if (activeIdx != -1) {
      final entry = _activeToasts[activeIdx];
      if (entry.isDismissing) return;

      entry.timer?.cancel();
      entry
        ..isDismissing = true
        ..timer = null
        ..timerStartedAt = null;

      if (entry.config.preventDuplicates) {
        _duplicateKeys.remove(entry.config.key);
      }
      _notifyDismissed(entry);

      _dequeueNextIfPossible();
      _refreshContainer();
      return;
    }

    final queuedIdx = _queuedToasts.indexWhere((e) => e.id == id);
    if (queuedIdx != -1) {
      final entry = _queuedToasts.removeAt(queuedIdx);
      if (entry.config.preventDuplicates) {
        _duplicateKeys.remove(entry.config.key);
      }
      _notifyDismissed(entry);
      _removeContainerIfEmpty();
    }
  }

  /// Update an existing toast, visible or queued, identified by [id] with a new
  /// [config].
  ///
  /// Returns [id], or an empty string if the toast no longer exists. If
  /// [config] has nothing to show, the toast is dismissed.
  String update(String id, ToastrConfig config) {
    if (id.isEmpty) return '';

    final activeIdx =
        _activeToasts.indexWhere((e) => e.id == id && !e.isDismissing);
    final isActive = activeIdx != -1;
    final entry = isActive
        ? _activeToasts[activeIdx]
        : _queuedToasts.where((e) => e.id == id).firstOrNull;
    if (entry == null) return '';

    final secureConfig = ToastrValidator.normalizeConfig(config);
    if (secureConfig == null) {
      dismiss(id);
      return '';
    }

    if (entry.config.preventDuplicates) {
      _duplicateKeys.remove(entry.config.key);
    }

    entry.timer?.cancel();
    entry
      ..timer = null
      ..timerStartedAt = null
      ..config = secureConfig
      ..remaining = secureConfig.duration;

    if (secureConfig.preventDuplicates) {
      _duplicateKeys.add(secureConfig.key);
    }

    // A queued toast starts its timer when it becomes visible.
    if (!isActive) return id;

    if (secureConfig.enableHapticFeedback) {
      _triggerHaptic(secureConfig.hapticFeedbackType);
    }
    _startAutoDismissTimer(entry);
    _refreshContainer();
    return id;
  }

  /// Pause a specific toast's auto-dismiss timer (e.g. on hover).
  void pauseTimer(String id) {
    final entry = _activeToasts.where((e) => e.id == id).firstOrNull;
    if (entry == null || entry.isDismissing) return;

    entry.isPausedByHover = true;
    _pauseEntryTimer(entry);
    _refreshContainer();
  }

  /// Resume a specific toast's auto-dismiss timer.
  void resumeTimer(String id) {
    final entry = _activeToasts.where((e) => e.id == id).firstOrNull;
    if (entry == null || entry.isDismissing) return;

    entry.isPausedByHover = false;
    _startAutoDismissTimer(entry);
    _refreshContainer();
  }

  /// Clear all active and queued toastrs.
  void clearAll() {
    final toNotify = <_ToastEntry>[
      ..._activeToasts,
      ..._queuedToasts,
    ];
    for (final entry in _activeToasts) {
      entry.timer?.cancel();
    }
    _activeToasts.clear();
    _queuedToasts.clear();
    _duplicateKeys.clear();
    for (final entry in toNotify) {
      _notifyDismissed(entry);
    }
    _refreshContainer();
    _removeContainerIfEmpty();
  }

  /// Clear the last (most recent) active toastr.
  void clearLast() {
    for (var i = _activeToasts.length - 1; i >= 0; i--) {
      if (!_activeToasts[i].isDismissing) {
        dismiss(_activeToasts[i].id);
        return;
      }
    }
  }

  /// Get the number of currently active (non-dismissing) toastrs.
  int get activeCount => _activeToasts.where((e) => !e.isDismissing).length;

  /// Check if there are any active toastrs.
  bool get hasActiveToastrs => activeCount > 0;

  bool _shouldThrottleNotifications() {
    final now = DateTime.now();
    if (now.difference(_lastResetTime).inMinutes >= 1) {
      _notificationCount = 0;
      _lastResetTime = now;
    }
    return _notificationCount > 50;
  }

  void _removeOldestToast({bool showNext = true}) {
    final active = _activeToasts.where((e) => !e.isDismissing).toList();
    if (active.isNotEmpty) {
      final idx = active.indexWhere(
        (e) => e.config.type != ToastrType.loading,
      );
      removeToast(
        idx != -1 ? active[idx].id : active.first.id,
        showNext: showNext,
      );
    }
  }

  void _debugLog(String message) {
    if (kDebugMode) debugPrint('Toastr: $message');
  }

  void _triggerHaptic(HapticFeedbackType type) {
    switch (type) {
      case HapticFeedbackType.light:
        HapticFeedback.lightImpact();
        break;
      case HapticFeedbackType.medium:
        HapticFeedback.mediumImpact();
        break;
      case HapticFeedbackType.heavy:
        HapticFeedback.heavyImpact();
        break;
      case HapticFeedbackType.selection:
        HapticFeedback.selectionClick();
        break;
    }
  }

  /// Clean up resources and clear all active notifications.
  void dispose() {
    clearAll();
    if (_lifecycleRegistered) {
      WidgetsBinding.instance.removeObserver(this);
      _lifecycleRegistered = false;
    }
    _cachedOverlay = null;
    _idCounter = 0;
    _notificationCount = 0;
    _lastResetTime = DateTime.now();
  }

  /// Read-only view of active toasts for internal widgets in this library.
  List<_ToastEntry> get _toastEntries => List.unmodifiable(_activeToasts);
}

// =============================================================================
// Toast Container — single overlay widget that renders the entire toast stack
// =============================================================================

class _ToastrContainer extends StatelessWidget {
  const _ToastrContainer({required this.service});
  final ToastrService service;

  @override
  Widget build(BuildContext context) {
    if (service._toastEntries.isEmpty) {
      return const SizedBox.shrink();
    }

    final Map<ToastrPosition, List<_ToastEntry>> grouped = {};
    for (final entry in service._toastEntries) {
      grouped.putIfAbsent(entry.config.position, () => []).add(entry);
    }

    final padding = MediaQuery.paddingOf(context);
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return Stack(
      children: grouped.entries.map((mapEntry) {
        final position = mapEntry.key;
        final toasts = mapEntry.value;
        final reversed = toasts.isNotEmpty && toasts.first.config.reverseOrder;
        final orderedToasts = reversed ? toasts.reversed.toList() : toasts;

        final avoidKeyboard = toasts.any((t) => t.config.avoidKeyboard);
        final keyboardInset = avoidKeyboard ? viewInsets.bottom : 0.0;

        final top = padding.top + 16;
        final bottom = padding.bottom + keyboardInset + 16;
        final left = padding.left + 16;
        final right = padding.right + 16;

        final column = Column(
          mainAxisSize: MainAxisSize.min,
          children: orderedToasts
              .map(
                (entry) => _StackedToastrWidget(
                  key: ValueKey(entry.id),
                  entry: entry,
                  service: service,
                ),
              )
              .toList(),
        );

        switch (position) {
          case ToastrPosition.topLeft:
            return Positioned(top: top, left: left, child: column);
          case ToastrPosition.topCenter:
            return Positioned(
              top: top,
              left: left,
              right: right,
              child: Center(child: column),
            );
          case ToastrPosition.topRight:
            return Positioned(top: top, right: right, child: column);
          case ToastrPosition.bottomLeft:
            return Positioned(bottom: bottom, left: left, child: column);
          case ToastrPosition.bottomCenter:
            return Positioned(
              bottom: bottom,
              left: left,
              right: right,
              child: Center(child: column),
            );
          case ToastrPosition.bottomRight:
            return Positioned(bottom: bottom, right: right, child: column);
          case ToastrPosition.center:
            return Positioned.fill(
              child: Padding(
                padding: EdgeInsets.only(
                  left: left,
                  right: right,
                  top: top,
                  bottom: bottom,
                ),
                child: Center(child: column),
              ),
            );
        }
      }).toList(),
    );
  }
}

class _StackedToastrWidget extends StatelessWidget {
  const _StackedToastrWidget({
    required this.entry,
    required this.service,
    super.key,
  });

  final _ToastEntry entry;
  final ToastrService service;

  @override
  Widget build(BuildContext context) {
    final gutter = entry.config.gutter;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return AnimatedSize(
      duration:
          disableAnimations ? Duration.zero : const Duration(milliseconds: 230),
      curve: const Cubic(0.21, 1.02, 0.73, 1.0),
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.only(bottom: gutter),
        child: ToastrWidget(
          config: entry.config,
          managedByService: true,
          isDismissing: entry.isDismissing,
          isPaused: service._isToastPaused(entry),
          onDismiss: () => service.dismiss(entry.id),
          onDismissComplete: () => service._completeRemoval(entry.id),
          onHoverStart: () => service.pauseTimer(entry.id),
          onHoverEnd: () => service.resumeTimer(entry.id),
        ),
      ),
    );
  }
}
