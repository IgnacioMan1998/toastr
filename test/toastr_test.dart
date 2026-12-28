import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastr_flutter/toastr.dart';

void main() {
  // ===== ToastrConfig Tests =====
  group('ToastrConfig', () {
    test('creates with required parameters', () {
      const config = ToastrConfig(
        type: ToastrType.success,
        message: 'Hello',
      );
      expect(config.type, ToastrType.success);
      expect(config.message, 'Hello');
      expect(config.title, isNull);
      expect(config.duration, const Duration(seconds: 5));
      expect(config.position, ToastrPosition.topRight);
      expect(config.showMethod, ToastrShowMethod.fadeIn);
      expect(config.hideMethod, ToastrHideMethod.fadeOut);
      expect(config.showProgressBar, isFalse);
      expect(config.showCloseButton, isFalse);
      expect(config.dismissible, isTrue);
      expect(config.preventDuplicates, isFalse);
      expect(config.style, ToastrStyle.card);
      expect(config.useTypeColors, isFalse);
      expect(config.showTypeIcons, isTrue);
    });

    test('copyWith preserves unchanged values', () {
      const original = ToastrConfig(
        type: ToastrType.success,
        message: 'Original',
        title: 'Title',
        duration: Duration(seconds: 3),
        position: ToastrPosition.bottomLeft,
      );
      final copy = original.copyWith(message: 'Updated');
      expect(copy.message, 'Updated');
      expect(copy.type, ToastrType.success);
      expect(copy.title, 'Title');
      expect(copy.duration, const Duration(seconds: 3));
      expect(copy.position, ToastrPosition.bottomLeft);
    });

    test('copyWith overrides specified values', () {
      const original = ToastrConfig(
        type: ToastrType.info,
        message: 'Test',
      );
      final copy = original.copyWith(
        type: ToastrType.error,
        showCloseButton: true,
        showProgressBar: true,
        position: ToastrPosition.bottomCenter,
      );
      expect(copy.type, ToastrType.error);
      expect(copy.message, 'Test');
      expect(copy.showCloseButton, isTrue);
      expect(copy.showProgressBar, isTrue);
      expect(copy.position, ToastrPosition.bottomCenter);
      expect(copy.style, ToastrStyle.card);
    });

    test('copyWith overrides useTypeColors', () {
      const original = ToastrConfig(
        type: ToastrType.success,
        message: 'Saved',
      );
      final filled = original.copyWith(useTypeColors: true);
      expect(filled.style, ToastrStyle.filled);
      expect(filled.showTypeIcons, isFalse);
      expect(filled.copyWith(message: 'Again').style, ToastrStyle.filled);

      final translucent = original.copyWith(useTypeColors: false);
      expect(translucent.style, ToastrStyle.translucent);
      expect(
        translucent.copyWith(style: ToastrStyle.card).style,
        ToastrStyle.card,
      );
    });

    test('key generates correct duplicate key', () {
      const config = ToastrConfig(
        type: ToastrType.success,
        message: 'Hello',
        title: 'Title',
      );
      expect(config.key, 'ToastrType.success:Title:Hello');
    });

    test('key uses duplicateKey when provided', () {
      const config = ToastrConfig(
        type: ToastrType.success,
        message: 'Hello',
        duplicateKey: 'custom-key',
      );
      expect(config.key, 'custom-key');
    });
  });

  // ===== ToastrType Tests =====
  group('ToastrType', () {
    test('each type has a default icon', () {
      expect(ToastrType.success.defaultIcon, Icons.check);
      expect(ToastrType.error.defaultIcon, Icons.error);
      expect(ToastrType.warning.defaultIcon, Icons.warning);
      expect(ToastrType.info.defaultIcon, Icons.info);
      expect(ToastrType.loading.defaultIcon, Icons.hourglass_empty);
      expect(ToastrType.blank.defaultIcon, Icons.chat_bubble_outline);
    });

    test('has all expected values', () {
      expect(ToastrType.values, hasLength(6));
    });
  });

  // ===== ToastrValidator Tests =====
  group('ToastrValidator', () {
    group('sanitizeHtml', () {
      test('removes script tags', () {
        final result = ToastrValidator.sanitizeHtml(
          'Hello <script>alert("xss")</script> World',
        );
        expect(result, 'Hello  World');
      });

      test('removes javascript: protocol', () {
        final result = ToastrValidator.sanitizeHtml('javascript:alert(1)');
        expect(result, 'alert(1)');
      });

      test('removes inline event handlers with double quotes', () {
        final result = ToastrValidator.sanitizeHtml(
          'Hello <div onclick="alert(1)">click</div>',
        );
        expect(result.contains('onclick'), isFalse);
      });

      test('removes inline event handlers with single quotes', () {
        final result = ToastrValidator.sanitizeHtml(
          "Hello <div onmouseover='steal()'>hover</div>",
        );
        expect(result.contains('onmouseover'), isFalse);
      });

      test('removes iframe tags', () {
        final result = ToastrValidator.sanitizeHtml(
          'Safe <iframe src="evil.com"></iframe> content',
        );
        expect(result.contains('iframe'), isFalse);
      });

      test('removes self-closing dangerous tags', () {
        final result = ToastrValidator.sanitizeHtml(
          'Hello <embed src="evil.swf"/> World',
        );
        expect(result.contains('embed'), isFalse);
      });

      test('preserves safe text', () {
        const input = 'Hello World! This is safe.';
        expect(ToastrValidator.sanitizeHtml(input), input);
      });

      test('trims whitespace', () {
        expect(ToastrValidator.sanitizeHtml('  Hello  '), 'Hello');
      });
    });

    group('isValidConfig', () {
      test('accepts valid config', () {
        const config = ToastrConfig(
          type: ToastrType.success,
          message: 'Valid message',
          duration: Duration(seconds: 3),
        );
        expect(ToastrValidator.isValidConfig(config), isTrue);
      });

      test('rejects empty message', () {
        const config = ToastrConfig(
          type: ToastrType.success,
          message: '',
        );
        expect(ToastrValidator.isValidConfig(config), isFalse);
      });

      test('rejects message with only dangerous content', () {
        const config = ToastrConfig(
          type: ToastrType.success,
          message: '<script>alert("xss")</script>',
        );
        expect(ToastrValidator.isValidConfig(config), isFalse);
      });

      test('rejects duration below minimum', () {
        const config = ToastrConfig(
          type: ToastrType.success,
          message: 'Hello',
          duration: Duration(milliseconds: 50),
        );
        expect(ToastrValidator.isValidConfig(config), isFalse);
      });

      test('rejects duration above maximum', () {
        const config = ToastrConfig(
          type: ToastrType.success,
          message: 'Hello',
          duration: Duration(minutes: 10),
        );
        expect(ToastrValidator.isValidConfig(config), isFalse);
      });

      test('rejects animation duration above max', () {
        const config = ToastrConfig(
          type: ToastrType.success,
          message: 'Hello',
          showDuration: Duration(seconds: 5),
        );
        expect(ToastrValidator.isValidConfig(config), isFalse);
      });

      test('rejects dangerous title', () {
        const config = ToastrConfig(
          type: ToastrType.success,
          message: 'Hello',
          title: '<script>alert("xss")</script>',
        );
        expect(ToastrValidator.isValidConfig(config), isFalse);
      });
    });

    group('isValidMessage', () {
      test('accepts valid message', () {
        expect(ToastrValidator.isValidMessage('Hello World'), isTrue);
      });

      test('rejects empty message', () {
        expect(ToastrValidator.isValidMessage(''), isFalse);
      });

      test('rejects whitespace-only message', () {
        expect(ToastrValidator.isValidMessage('   '), isFalse);
      });

      test('rejects message exceeding max length', () {
        final longMessage = 'a' * 501;
        expect(ToastrValidator.isValidMessage(longMessage), isFalse);
      });

      test('rejects dangerous message', () {
        expect(
          ToastrValidator.isValidMessage('<script>alert(1)</script>'),
          isFalse,
        );
      });
    });

    group('isValidTitle', () {
      test('accepts null title', () {
        expect(ToastrValidator.isValidTitle(null), isTrue);
      });

      test('accepts valid title', () {
        expect(ToastrValidator.isValidTitle('My Title'), isTrue);
      });

      test('rejects empty title', () {
        expect(ToastrValidator.isValidTitle(''), isFalse);
      });

      test('rejects title exceeding max length', () {
        final longTitle = 'a' * 101;
        expect(ToastrValidator.isValidTitle(longTitle), isFalse);
      });
    });

    group('sanitizeMessage', () {
      test('truncates long messages with ellipsis', () {
        final longMessage = 'a' * 600;
        final result = ToastrValidator.sanitizeMessage(longMessage);
        expect(result.length, 500);
        expect(result.endsWith('...'), isTrue);
      });

      test('preserves short messages', () {
        expect(ToastrValidator.sanitizeMessage('Short'), 'Short');
      });
    });

    group('createSecureConfig', () {
      test('creates config with sanitized values', () {
        final config = ToastrValidator.createSecureConfig(
          type: ToastrType.success,
          message: '  Hello World  ',
          title: '  Title  ',
        );
        expect(config.message, 'Hello World');
        expect(config.title, 'Title');
        expect(config.type, ToastrType.success);
      });

      test('clamps duration to safe range', () {
        final config = ToastrValidator.createSecureConfig(
          type: ToastrType.info,
          message: 'Test',
          duration: const Duration(minutes: 10),
        );
        expect(config.duration, ToastrSecurityConfig.maxDuration);
      });

      test('throws on empty message after sanitization', () {
        expect(
          () => ToastrValidator.createSecureConfig(
            type: ToastrType.info,
            message: '<script>alert(1)</script>',
          ),
          throwsArgumentError,
        );
      });
    });
  });

  // ===== ToastrSecurityConfig Tests =====
  group('ToastrSecurityConfig', () {
    test('detects dangerous script patterns', () {
      expect(
        ToastrSecurityConfig.containsDangerousPattern(
          '<script>alert(1)</script>',
        ),
        isTrue,
      );
    });

    test('detects javascript: protocol', () {
      expect(
        ToastrSecurityConfig.containsDangerousPattern('javascript:void(0)'),
        isTrue,
      );
    });

    test('detects inline HTML event handlers', () {
      expect(
        ToastrSecurityConfig.containsDangerousPattern(
          '<div onclick="alert(1)">',
        ),
        isTrue,
      );
      expect(
        ToastrSecurityConfig.containsDangerousPattern(
          '<img onerror=alert(1)>',
        ),
        isTrue,
      );
    });

    test('allows harmless key=value strings like online=true and one=1', () {
      expect(
        ToastrSecurityConfig.containsDangerousPattern('online=true'),
        isFalse,
      );
      expect(
        ToastrSecurityConfig.containsDangerousPattern('one=1'),
        isFalse,
      );
      expect(ToastrValidator.isValidMessage('Status: online=true'), isTrue);
      expect(ToastrValidator.isValidMessage('Count: one=1'), isTrue);
    });

    test('detects iframe', () {
      expect(
        ToastrSecurityConfig.containsDangerousPattern('<iframe src="x">'),
        isTrue,
      );
    });

    test('does not flag safe text', () {
      expect(
        ToastrSecurityConfig.containsDangerousPattern('Hello World!'),
        isFalse,
      );
    });
  });

  // ===== Toastr Tests =====
  group('Toastr', () {
    group('defaultConfig', () {
      test('has sensible defaults', () {
        final config = Toastr.defaultConfig;
        expect(config.position, ToastrPosition.bottomCenter);
        expect(config.duration, const Duration(seconds: 5));
        expect(config.showMethod, ToastrShowMethod.fadeIn);
        expect(config.hideMethod, ToastrHideMethod.fadeOut);
        expect(config.showProgressBar, isFalse);
        expect(config.showCloseButton, isFalse);
      });
    });

    group('configure', () {
      tearDown(Toastr.resetConfig);

      test('updates position', () {
        Toastr.configure(position: ToastrPosition.bottomCenter);
        expect(
          Toastr.defaultConfig.position,
          ToastrPosition.bottomCenter,
        );
      });

      test('updates multiple values', () {
        Toastr.configure(
          showProgressBar: true,
          showCloseButton: true,
          duration: const Duration(seconds: 10),
        );
        expect(Toastr.defaultConfig.showProgressBar, isTrue);
        expect(Toastr.defaultConfig.showCloseButton, isTrue);
        expect(
          Toastr.defaultConfig.duration,
          const Duration(seconds: 10),
        );
      });
    });
  });

  // ===== ToastrWidget Tests =====
  group('ToastrWidget', () {
    Widget buildTestWidget({
      ToastrConfig config = const ToastrConfig(
        type: ToastrType.success,
        message: 'Test message',
      ),
      VoidCallback? onDismiss,
    }) =>
        MaterialApp(
          home: Scaffold(
            body: ToastrWidget(
              config: config,
              onDismiss: onDismiss,
            ),
          ),
        );

    testWidgets('renders message text', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Test message'), findsOneWidget);
    });

    testWidgets('renders title when provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        config: const ToastrConfig(
          type: ToastrType.success,
          message: 'Message',
          title: 'My Title',
        ),
      ));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('My Title'), findsOneWidget);
      expect(find.text('Message'), findsOneWidget);
    });

    testWidgets('does not render title when null', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pump(const Duration(milliseconds: 150));
      // Only message should be present, no title
      expect(find.text('Test message'), findsOneWidget);
    });

    testWidgets('renders close button when configured', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        config: const ToastrConfig(
          type: ToastrType.error,
          message: 'Error!',
          showCloseButton: true,
        ),
      ));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    });

    testWidgets('does not render close button by default', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byIcon(Icons.close_rounded), findsNothing);
    });

    testWidgets('filled style does not render type icons by default',
        (tester) async {
      for (final type in ToastrType.values) {
        await tester.pumpWidget(buildTestWidget(
          config: ToastrConfig(
            type: type,
            message: 'Test',
            style: ToastrStyle.filled,
          ),
        ));
        await tester.pump(const Duration(milliseconds: 150));
        expect(find.byIcon(Icons.priority_high_rounded), findsNothing);
        expect(find.byIcon(Icons.info_outline_rounded), findsNothing);
      }
    });

    testWidgets('renders a type icon when explicitly enabled', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        config: const ToastrConfig(
          type: ToastrType.info,
          message: 'Details available',
          showTypeIcons: true,
        ),
      ));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
    });

    testWidgets('tap dismisses when dismissible', (tester) async {
      var dismissed = false;
      await tester.pumpWidget(buildTestWidget(
        config: const ToastrConfig(
          type: ToastrType.info,
          message: 'Tap me',
          dismissible: true,
        ),
        onDismiss: () => dismissed = true,
      ));
      // Wait for enter animation (350ms) to complete so widget is on-screen
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Tap me'));
      await tester.pumpAndSettle();
      expect(dismissed, isTrue);
    });

    testWidgets('renders progress bar when configured', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        config: const ToastrConfig(
          type: ToastrType.success,
          message: 'Progress',
          showProgressBar: true,
        ),
      ));
      await tester.pump(const Duration(milliseconds: 150));
      // The progress bar container should exist
      expect(find.text('Progress'), findsOneWidget);
    });

    testWidgets('renders a custom icon regardless of showTypeIcons',
        (tester) async {
      await tester.pumpWidget(buildTestWidget(
        config: const ToastrConfig(
          type: ToastrType.success,
          message: 'Custom',
          customIcon: Icon(Icons.star, key: Key('custom-icon')),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byKey(const Key('custom-icon')), findsOneWidget);
    });
    testWidgets('loading type shows its message and spinner', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        config: const ToastrConfig(
          type: ToastrType.loading,
          message: 'Loading...',
        ),
      ));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Loading...'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('blank type shows no icon', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        config: const ToastrConfig(
          type: ToastrType.blank,
          message: 'Plain text',
        ),
      ));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Plain text'), findsOneWidget);
      // No icon should be rendered (only SizedBox.shrink)
      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('blank type renders a custom icon', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        config: const ToastrConfig(
          type: ToastrType.blank,
          message: 'With emoji',
          customIcon: Icon(Icons.emoji_emotions, key: Key('emoji-icon')),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byKey(const Key('emoji-icon')), findsOneWidget);
    });
  });

  // ===== Validator Loading Duration Tests =====
  group('ToastrValidator loading type', () {
    test('accepts loading config with very long duration', () {
      const config = ToastrConfig(
        type: ToastrType.loading,
        message: 'Loading...',
        duration: Duration(days: 365),
      );
      expect(ToastrValidator.isValidConfig(config), isTrue);
    });

    test('still rejects non-loading config with long duration', () {
      const config = ToastrConfig(
        type: ToastrType.success,
        message: 'Success',
        duration: Duration(minutes: 10),
      );
      expect(ToastrValidator.isValidConfig(config), isFalse);
    });
  });

  // ===== Enum Tests =====
  group('Enums', () {
    test('ToastrPosition has all expected values', () {
      expect(ToastrPosition.values, contains(ToastrPosition.topLeft));
      expect(ToastrPosition.values, contains(ToastrPosition.topCenter));
      expect(ToastrPosition.values, contains(ToastrPosition.topRight));
      expect(ToastrPosition.values, contains(ToastrPosition.bottomLeft));
      expect(ToastrPosition.values, contains(ToastrPosition.bottomCenter));
      expect(ToastrPosition.values, contains(ToastrPosition.bottomRight));
      expect(ToastrPosition.values, contains(ToastrPosition.center));
    });

    test('ToastrShowMethod has all expected values', () {
      expect(ToastrShowMethod.values, hasLength(6));
    });

    test('ToastrHideMethod has all expected values', () {
      expect(ToastrHideMethod.values, hasLength(6));
    });
  });

  // ===== New Features Tests (v2.2.0) =====
  group('ToastrConfig new properties', () {
    test('defaults for new properties', () {
      const config = ToastrConfig(
        type: ToastrType.success,
        message: 'Test',
      );
      expect(config.onTap, isNull);
      expect(config.onDismiss, isNull);
      expect(config.content, isNull);
      expect(config.maxWidth, 350);
      expect(config.margin, isNull);
      expect(config.accentColor, isNull);
      expect(config.containerDecoration, isNull);
      expect(config.theme, ToastrTheme.system);
      expect(config.reverseOrder, isFalse);
    });

    test('copyWith preserves new properties', () {
      void onTapCalled() {}
      void onDismissCalled() {}
      final config = ToastrConfig(
        type: ToastrType.success,
        message: 'Test',
        onTap: onTapCalled,
        onDismiss: onDismissCalled,
        maxWidth: 500,
        margin: const EdgeInsets.all(20),
        accentColor: Colors.purple,
        theme: ToastrTheme.dark,
        reverseOrder: true,
      );
      final copy = config.copyWith(message: 'Updated');
      expect(copy.onTap, onTapCalled);
      expect(copy.onDismiss, onDismissCalled);
      expect(copy.maxWidth, 500);
      expect(copy.margin, const EdgeInsets.all(20));
      expect(copy.accentColor, Colors.purple);
      expect(copy.theme, ToastrTheme.dark);
      expect(copy.reverseOrder, isTrue);
    });

    test('copyWith overrides new properties', () {
      const config = ToastrConfig(
        type: ToastrType.info,
        message: 'Test',
      );
      final copy = config.copyWith(
        maxWidth: 600,
        theme: ToastrTheme.dark,
        reverseOrder: true,
        accentColor: Colors.red,
        margin: const EdgeInsets.only(top: 40),
      );
      expect(copy.maxWidth, 600);
      expect(copy.theme, ToastrTheme.dark);
      expect(copy.reverseOrder, isTrue);
      expect(copy.accentColor, Colors.red);
      expect(copy.margin, const EdgeInsets.only(top: 40));
    });
  });

  group('ToastrTheme', () {
    test('has light, dark, and system values', () {
      expect(ToastrTheme.values, hasLength(3));
      expect(ToastrTheme.values, contains(ToastrTheme.light));
      expect(ToastrTheme.values, contains(ToastrTheme.dark));
      expect(ToastrTheme.values, contains(ToastrTheme.system));
    });
  });

  group('ToastrWidget new features', () {
    Widget buildApp({required ToastrConfig config}) => MaterialApp(
          home: Scaffold(
            body: Center(
              child: ToastrWidget(config: config),
            ),
          ),
        );

    BoxDecoration surfaceOf(WidgetTester tester) => tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .first
        .decoration! as BoxDecoration;

    Color? textColorOf(WidgetTester tester, String text) =>
        tester.widget<Text>(find.text(text)).style?.color;

    testWidgets('card style is neutral and shows the type icon',
        (tester) async {
      await tester.pumpWidget(buildApp(
        config: const ToastrConfig(
          type: ToastrType.info,
          title: 'Title',
          message: 'Message',
        ),
      ));
      await tester.pump(const Duration(milliseconds: 350));

      expect(surfaceOf(tester).color, const Color(0xFFFFFFFF));
      expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
      expect(textColorOf(tester, 'Title'), const Color(0xFF1E293B));
      expect(textColorOf(tester, 'Message'), const Color(0xFF475569));
    });

    testWidgets('card style uses a dark surface in dark theme', (tester) async {
      await tester.pumpWidget(buildApp(
        config: const ToastrConfig(
          type: ToastrType.success,
          message: 'Message',
          theme: ToastrTheme.dark,
        ),
      ));
      await tester.pump(const Duration(milliseconds: 350));

      expect(surfaceOf(tester).color, const Color(0xFF1C1917));
      expect(textColorOf(tester, 'Message'), const Color(0xFFF5F5F4));
    });

    testWidgets('card text stays readable on a custom dark background',
        (tester) async {
      await tester.pumpWidget(buildApp(
        config: const ToastrConfig(
          type: ToastrType.success,
          message: 'Message',
          backgroundColor: Color(0xFF4C1D95),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 350));

      expect(textColorOf(tester, 'Message'), const Color(0xFFF5F5F4));
    });

    testWidgets('translucent style keeps the black surface', (tester) async {
      await tester.pumpWidget(buildApp(
        config: const ToastrConfig(
          type: ToastrType.success,
          message: 'Message',
          useTypeColors: false,
        ),
      ));
      await tester.pump(const Duration(milliseconds: 350));

      expect(surfaceOf(tester).color, const Color(0xCC000000));
    });

    testWidgets('filled style uses the type color in dark theme',
        (tester) async {
      await tester.pumpWidget(buildApp(
        config: const ToastrConfig(
          type: ToastrType.success,
          message: 'Dark toast',
          style: ToastrStyle.filled,
          theme: ToastrTheme.dark,
        ),
      ));
      await tester.pump(const Duration(milliseconds: 350));

      final container = tester
          .widgetList<AnimatedContainer>(
            find.byType(AnimatedContainer),
          )
          .first;
      final decoration = container.decoration as BoxDecoration?;
      expect(decoration?.color, const Color(0xFF2E7D32));
    });

    testWidgets('blank type preserves its original light surface',
        (tester) async {
      await tester.pumpWidget(buildApp(
        config: const ToastrConfig(
          type: ToastrType.blank,
          message: 'Neutral toast',
        ),
      ));
      await tester.pump(const Duration(milliseconds: 350));

      final container = tester
          .widgetList<AnimatedContainer>(
            find.byType(AnimatedContainer),
          )
          .first;
      final decoration = container.decoration as BoxDecoration?;
      expect(decoration?.color, const Color(0xFFFFFFFF));
    });

    testWidgets('custom maxWidth is applied', (tester) async {
      await tester.pumpWidget(buildApp(
        config: const ToastrConfig(
          type: ToastrType.info,
          message: 'Wide toast',
          maxWidth: 500,
        ),
      ));
      await tester.pump(const Duration(milliseconds: 350));

      final container = tester
          .widgetList<AnimatedContainer>(
            find.byType(AnimatedContainer),
          )
          .first;
      expect(container.constraints?.maxWidth, 500);
    });

    testWidgets('custom content widget replaces message text', (tester) async {
      await tester.pumpWidget(buildApp(
        config: const ToastrConfig(
          type: ToastrType.blank,
          message: 'Ignored',
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.star, size: 16),
              SizedBox(width: 4),
              Text('Custom content'),
            ],
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Custom content'), findsOneWidget);
      // The message text 'Ignored' should not appear as a standalone Text widget
      // since content overrides the message column
    });

    testWidgets('onTap callback is called', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(buildApp(
        config: ToastrConfig(
          type: ToastrType.info,
          message: 'Tap me',
          onTap: () {
            tapped = true;
          },
        ),
      ));
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(find.text('Tap me'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('onDismiss callback is called when toast exits',
        (tester) async {
      bool dismissed = false;
      await tester.pumpWidget(buildApp(
        config: ToastrConfig(
          type: ToastrType.info,
          message: 'Dismiss me',
          onDismiss: () => dismissed = true,
          dismissible: true,
        ),
      ));
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(find.text('Dismiss me'));
      await tester.pump(); // process tap → starts exit animation
      await tester
          .pump(const Duration(milliseconds: 500)); // exit animation completes
      await tester.pump(); // .then() callback fires
      expect(dismissed, isTrue);
    });

    testWidgets('containerDecoration overrides default style', (tester) async {
      await tester.pumpWidget(buildApp(
        config: ToastrConfig(
          type: ToastrType.success,
          message: 'Styled toast',
          containerDecoration: BoxDecoration(
            color: Colors.blue,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 350));

      final container = tester
          .widgetList<AnimatedContainer>(
            find.byType(AnimatedContainer),
          )
          .first;
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.color, Colors.blue);
    });

    testWidgets('custom margin is applied', (tester) async {
      await tester.pumpWidget(buildApp(
        config: const ToastrConfig(
          type: ToastrType.info,
          message: 'Margined toast',
          margin: EdgeInsets.all(20),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 350));

      final container = tester
          .widgetList<AnimatedContainer>(
            find.byType(AnimatedContainer),
          )
          .first;
      expect(container.margin, const EdgeInsets.all(20));
    });
  });

  group('Toastr configure new options', () {
    tearDown(Toastr.resetConfig);

    test('configure sets maxWidth', () {
      Toastr.configure(maxWidth: 500);
      expect(Toastr.defaultConfig.maxWidth, 500);
    });

    test('configure sets theme', () {
      Toastr.configure(theme: ToastrTheme.dark);
      expect(Toastr.defaultConfig.theme, ToastrTheme.dark);
    });

    test('configure sets reverseOrder', () {
      Toastr.configure(reverseOrder: true);
      expect(Toastr.defaultConfig.reverseOrder, isTrue);
    });

    test('configure sets margin', () {
      Toastr.configure(margin: const EdgeInsets.all(32));
      expect(Toastr.defaultConfig.margin, const EdgeInsets.all(32));
    });
  });

  // ===== New Features Tests (v2.3.0) =====
  group('ToastrConfig v2.3.0 properties', () {
    test('defaults for v2.3.0 properties', () {
      const config = ToastrConfig(
        type: ToastrType.success,
        message: 'Test',
      );
      expect(config.action, isNull);
      expect(config.enableHapticFeedback, isFalse);
      expect(config.hapticFeedbackType, HapticFeedbackType.light);
      expect(config.swipeDismissDirection, SwipeDismissDirection.horizontal);
      expect(config.enterAnimationBuilder, isNull);
      expect(config.exitAnimationBuilder, isNull);
    });

    test('copyWith preserves v2.3.0 properties', () {
      const config = ToastrConfig(
        type: ToastrType.success,
        message: 'Test',
        enableHapticFeedback: true,
        hapticFeedbackType: HapticFeedbackType.heavy,
        swipeDismissDirection: SwipeDismissDirection.vertical,
        action: ToastrAction(
          label: 'Undo',
          onPressed: _noOp,
        ),
      );
      final copy = config.copyWith(message: 'Updated');
      expect(copy.enableHapticFeedback, isTrue);
      expect(copy.hapticFeedbackType, HapticFeedbackType.heavy);
      expect(copy.swipeDismissDirection, SwipeDismissDirection.vertical);
      expect(copy.action?.label, 'Undo');
    });

    test('copyWith overrides v2.3.0 properties', () {
      const config = ToastrConfig(
        type: ToastrType.info,
        message: 'Test',
      );
      final copy = config.copyWith(
        enableHapticFeedback: true,
        hapticFeedbackType: HapticFeedbackType.medium,
        swipeDismissDirection: SwipeDismissDirection.none,
      );
      expect(copy.enableHapticFeedback, isTrue);
      expect(copy.hapticFeedbackType, HapticFeedbackType.medium);
      expect(copy.swipeDismissDirection, SwipeDismissDirection.none);
    });
  });

  group('ToastrAction', () {
    test('creates with required parameters', () {
      const action = ToastrAction(label: 'Retry', onPressed: _noOp);
      expect(action.label, 'Retry');
      expect(action.textColor, isNull);
      expect(action.backgroundColor, isNull);
      expect(action.dismissOnPressed, isTrue);
    });

    test('creates with all parameters', () {
      const action = ToastrAction(
        label: 'Undo',
        onPressed: _noOp,
        textColor: Colors.white,
        backgroundColor: Colors.red,
        dismissOnPressed: false,
      );
      expect(action.label, 'Undo');
      expect(action.textColor, Colors.white);
      expect(action.backgroundColor, Colors.red);
      expect(action.dismissOnPressed, isFalse);
    });
  });

  group('SwipeDismissDirection', () {
    test('has all expected values', () {
      expect(SwipeDismissDirection.values, hasLength(4));
      expect(SwipeDismissDirection.values,
          contains(SwipeDismissDirection.horizontal));
      expect(SwipeDismissDirection.values,
          contains(SwipeDismissDirection.vertical));
      expect(
          SwipeDismissDirection.values, contains(SwipeDismissDirection.both));
      expect(
          SwipeDismissDirection.values, contains(SwipeDismissDirection.none));
    });
  });

  group('HapticFeedbackType', () {
    test('has all expected values', () {
      expect(HapticFeedbackType.values, hasLength(4));
      expect(HapticFeedbackType.values, contains(HapticFeedbackType.light));
      expect(HapticFeedbackType.values, contains(HapticFeedbackType.medium));
      expect(HapticFeedbackType.values, contains(HapticFeedbackType.heavy));
      expect(HapticFeedbackType.values, contains(HapticFeedbackType.selection));
    });
  });

  group('ToastrWidget v2.3.0 features', () {
    Widget buildApp({required ToastrConfig config, VoidCallback? onDismiss}) =>
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ToastrWidget(config: config, onDismiss: onDismiss),
            ),
          ),
        );

    testWidgets('renders action button when provided', (tester) async {
      await tester.pumpWidget(buildApp(
        config: const ToastrConfig(
          type: ToastrType.success,
          message: 'Deleted',
          action: ToastrAction(label: 'Undo', onPressed: _noOp),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Undo'), findsOneWidget);
    });

    testWidgets('action button callback is called', (tester) async {
      bool pressed = false;
      await tester.pumpWidget(buildApp(
        config: ToastrConfig(
          type: ToastrType.info,
          message: 'Action toast',
          action: ToastrAction(
            label: 'Do it',
            onPressed: () => pressed = true,
            dismissOnPressed: false,
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Do it'));
      await tester.pump();
      expect(pressed, isTrue);
    });

    testWidgets('semantics widget wraps toast', (tester) async {
      await tester.pumpWidget(buildApp(
        config: const ToastrConfig(
          type: ToastrType.error,
          message: 'Something failed',
          title: 'Error Title',
        ),
      ));
      await tester.pump(const Duration(milliseconds: 350));

      // Verify Semantics widget is in the tree
      expect(find.byType(Semantics), findsWidgets);
    });

    testWidgets('swipe none disables horizontal swipe', (tester) async {
      bool dismissed = false;
      await tester.pumpWidget(buildApp(
        config: const ToastrConfig(
          type: ToastrType.info,
          message: 'No swipe',
          swipeDismissDirection: SwipeDismissDirection.none,
          dismissible: true,
        ),
        onDismiss: () => dismissed = true,
      ));
      await tester.pump(const Duration(milliseconds: 350));

      // Try horizontal swipe — should NOT dismiss because direction is none
      await tester.drag(find.text('No swipe'), const Offset(200, 0));
      await tester.pumpAndSettle();
      expect(dismissed, isFalse);
    });
  });

  group('Toastr configure v2.3.0 options', () {
    tearDown(Toastr.resetConfig);
    test('configure sets haptic feedback', () {
      Toastr.configure(enableHapticFeedback: true);
      expect(Toastr.defaultConfig.enableHapticFeedback, isTrue);
      Toastr.configure(enableHapticFeedback: false);
    });

    test('configure sets haptic type', () {
      Toastr.configure(hapticFeedbackType: HapticFeedbackType.heavy);
      expect(
        Toastr.defaultConfig.hapticFeedbackType,
        HapticFeedbackType.heavy,
      );
      Toastr.configure(hapticFeedbackType: HapticFeedbackType.light);
    });

    test('configure sets swipe direction', () {
      Toastr.configure(
        swipeDismissDirection: SwipeDismissDirection.vertical,
      );
      expect(
        Toastr.defaultConfig.swipeDismissDirection,
        SwipeDismissDirection.vertical,
      );
      Toastr.configure(
        swipeDismissDirection: SwipeDismissDirection.horizontal,
      );
    });

    test('configure sets maxVisible', () {
      Toastr.configure(maxVisible: 3);
      expect(ToastrService.instance.maxVisible, 3);
      Toastr.configure(maxVisible: 1);
    });

    testWidgets('maxVisible allows the configured number of active toasts',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      final service = ToastrService.instance
        ..clearAll()
        ..maxVisible = 3
        ..queueStrategy = ToastrQueueStrategy.queue;

      for (var index = 0; index < 3; index++) {
        service.show(ToastrConfig(
          type: ToastrType.info,
          message: 'Toast $index',
        ));
      }
      await tester.pump();

      expect(service.activeCount, 3);
      service
        ..clearAll()
        ..maxVisible = 1;
    });

    test('configure sets queue strategy', () {
      Toastr.configure(queueStrategy: ToastrQueueStrategy.dropOldest);
      expect(
        ToastrService.instance.queueStrategy,
        ToastrQueueStrategy.dropOldest,
      );
      Toastr.configure(queueStrategy: ToastrQueueStrategy.queue);
    });
  });

  group('ToastrService queue and overlay lifecycle', () {
    testWidgets('shows rapid consecutive toasts in first-in, first-out order',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      final service = ToastrService.instance
        ..clearAll()
        ..maxVisible = 1
        ..queueStrategy = ToastrQueueStrategy.queue;

      final first = service.show(const ToastrConfig(
        type: ToastrType.info,
        message: 'First toast',
        duration: Duration(seconds: 2),
      ));
      final second = service.show(const ToastrConfig(
        type: ToastrType.info,
        message: 'Second toast',
        duration: Duration(seconds: 2),
      ));
      final third = service.show(const ToastrConfig(
        type: ToastrType.info,
        message: 'Third toast',
        duration: Duration(seconds: 2),
      ));
      await tester.pump();

      expect(service.activeCount, 1);
      expect(find.text('First toast'), findsOneWidget);

      service.dismiss(first);
      await tester.pump();
      expect(find.text('Second toast'), findsOneWidget);

      service.dismiss(second);
      await tester.pump();
      expect(find.text('Third toast'), findsOneWidget);

      service.dismiss(third);
      await tester.pump();
      expect(service.activeCount, 0);
    });

    testWidgets('recovers after its overlay is disposed mid-animation',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      final service = ToastrService.instance
        ..clearAll()
        ..maxVisible = 1
        ..show(const ToastrConfig(
          type: ToastrType.info,
          message: 'Leaving screen',
          duration: Duration(seconds: 2),
        ));
      await tester.pump(const Duration(milliseconds: 50));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      service.show(const ToastrConfig(
        type: ToastrType.info,
        message: 'New screen toast',
        duration: Duration(seconds: 2),
      ));
      await tester.pump();

      expect(find.text('New screen toast'), findsOneWidget);
      service.clearAll();
    });
  });

  // ===== v2.6.0 Fixes & Features Tests =====
  group('v2.6.0 fixes and features', () {
    tearDown(() {
      ToastrService.instance.clearAll();
      Toastr.resetConfig();
    });

    test('Toastr.resetConfig restores defaults and clears nullable overrides',
        () {
      Toastr.configure(
        position: ToastrPosition.topLeft,
        duration: const Duration(seconds: 12),
        margin: const EdgeInsets.all(24),
        borderRadius: BorderRadius.circular(20),
        theme: ToastrTheme.dark,
        style: ToastrStyle.filled,
        compact: true,
        maxVisible: 4,
        queueStrategy: ToastrQueueStrategy.dropOldest,
      );

      Toastr.resetConfig();

      expect(Toastr.defaultConfig.position, ToastrPosition.bottomCenter);
      expect(Toastr.defaultConfig.duration, const Duration(seconds: 5));
      expect(Toastr.defaultConfig.margin, isNull);
      expect(Toastr.defaultConfig.borderRadius, isNull);
      expect(Toastr.defaultConfig.theme, ToastrTheme.system);
      expect(Toastr.defaultConfig.compact, isFalse);
      expect(ToastrService.instance.maxVisible, 1);
      expect(ToastrService.instance.queueStrategy, ToastrQueueStrategy.queue);
    });

    testWidgets('onDismiss fires exactly once on auto-dismiss', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      var dismissCount = 0;

      Toastr.success(
        'Auto dismiss test',
        duration: const Duration(milliseconds: 200),
        onDismiss: () => dismissCount++,
      );
      await tester.pump();
      expect(find.text('Auto dismiss test'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      expect(dismissCount, 1);
      expect(ToastrService.instance.activeCount, 0);
    });

    testWidgets('onDismiss fires exactly once on manual tap dismiss',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      var dismissCount = 0;

      Toastr.info(
        'Tap to dismiss',
        duration: const Duration(seconds: 5),
        onDismiss: () => dismissCount++,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(find.text('Tap to dismiss'));
      await tester.pumpAndSettle();

      expect(dismissCount, 1);
      expect(ToastrService.instance.activeCount, 0);
    });

    testWidgets('onDismiss fires exactly once on programmatic dismiss',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      var dismissCount = 0;

      final id = Toastr.info(
        'Programmatic dismiss',
        duration: const Duration(seconds: 5),
        onDismiss: () => dismissCount++,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      Toastr.dismiss(id);
      await tester.pumpAndSettle();

      expect(dismissCount, 1);
      expect(ToastrService.instance.activeCount, 0);
    });

    testWidgets('Toastr.promise transitions from loading to success',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      final completer = Completer<String>();

      final future = Toastr.promise<String>(
        completer.future,
        loading: 'Saving...',
        successBuilder: (data) => 'Saved $data',
        successDuration: const Duration(milliseconds: 300),
      );
      await tester.pump();
      expect(find.text('Saving...'), findsOneWidget);

      completer.complete('profile');
      final result = await future;
      await tester.pump();

      expect(result, 'profile');
      expect(find.text('Saved profile'), findsOneWidget);

      // Auto-dismisses after successDuration
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(ToastrService.instance.activeCount, 0);
    });

    testWidgets('Future.withToastr transitions from loading to error',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      final completer = Completer<String>();

      final future = completer.future.withToastr(
        loading: 'Working...',
        errorBuilder: (e) => 'Failed: $e',
        errorDuration: const Duration(milliseconds: 300),
      );
      await tester.pump();
      expect(find.text('Working...'), findsOneWidget);

      completer.completeError('network');
      await expectLater(future, throwsA('network'));
      await tester.pump();

      expect(find.text('Failed: network'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(ToastrService.instance.activeCount, 0);
    });

    testWidgets('ToastrService.update transitions loading toast and dismisses',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      final id = Toastr.loading('Uploading...');
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Uploading...'), findsOneWidget);

      ToastrService.instance.update(
        id,
        const ToastrConfig(
          type: ToastrType.success,
          message: 'Upload complete',
          duration: Duration(milliseconds: 250),
          showProgressBar: true,
        ),
      );
      await tester.pump();
      expect(find.text('Upload complete'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(ToastrService.instance.activeCount, 0);
    });

    testWidgets('ToastrTheme.dark applies dark surface to blank toast',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: ToastrWidget(
                config: ToastrConfig(
                  type: ToastrType.blank,
                  message: 'Dark blank',
                  theme: ToastrTheme.dark,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 350));

      final container = tester
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .first;
      final decoration = container.decoration as BoxDecoration?;
      expect(decoration?.color, const Color(0xFF1C1917));
    });

    testWidgets('ToastrTheme.system adapts to light and dark ThemeData',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: const Scaffold(
            body: Center(
              child: ToastrWidget(
                config: ToastrConfig(
                  type: ToastrType.blank,
                  message: 'System dark',
                  theme: ToastrTheme.system,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 350));

      var container = tester
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .first;
      expect(
        (container.decoration as BoxDecoration?)?.color,
        const Color(0xFF1C1917),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          home: const Scaffold(
            body: Center(
              child: ToastrWidget(
                config: ToastrConfig(
                  type: ToastrType.blank,
                  message: 'System light',
                  theme: ToastrTheme.system,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 350));

      container = tester
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .first;
      expect(
        (container.decoration as BoxDecoration?)?.color,
        const Color(0xFFFFFFFF),
      );
    });

    testWidgets('avoidKeyboard lifts bottom toast above viewInsets.bottom',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              viewInsets: const EdgeInsets.only(bottom: 300),
            ),
            child: child!,
          ),
          home: const Scaffold(),
        ),
      );

      Toastr.custom(
        const ToastrConfig(
          type: ToastrType.info,
          message: 'Above keyboard',
          position: ToastrPosition.bottomCenter,
          avoidKeyboard: true,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      final screenHeight =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      final toastBottom = tester.getBottomLeft(find.text('Above keyboard')).dy;
      // Keyboard inset is 300 -> toast must be above screenHeight - 300.
      expect(toastBottom, lessThan(screenHeight - 300));
      Toastr.clearAll();
      await tester.pump();
    });

    testWidgets('compact mode renders with tighter layout than normal mode',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                ToastrWidget(
                  key: ValueKey('normal'),
                  config: ToastrConfig(
                    type: ToastrType.info,
                    message: 'Normal toast',
                    compact: false,
                  ),
                ),
                ToastrWidget(
                  key: ValueKey('compact'),
                  config: ToastrConfig(
                    type: ToastrType.info,
                    message: 'Compact toast',
                    compact: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 350));

      final normalSize = tester.getSize(find.byKey(const ValueKey('normal')));
      final compactSize = tester.getSize(find.byKey(const ValueKey('compact')));
      expect(compactSize.height, lessThan(normalSize.height));
    });

    testWidgets('SwipeDismissDirection.both supports horizontal and vertical',
        (tester) async {
      var dismissedH = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ToastrWidget(
                config: const ToastrConfig(
                  type: ToastrType.info,
                  message: 'Swipe both H',
                  swipeDismissDirection: SwipeDismissDirection.both,
                ),
                onDismiss: () => dismissedH = true,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.drag(find.text('Swipe both H'), const Offset(150, 0));
      await tester.pumpAndSettle();
      expect(dismissedH, isTrue);

      var dismissedV = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ToastrWidget(
                key: const ValueKey('vertical-test'),
                config: const ToastrConfig(
                  type: ToastrType.info,
                  message: 'Swipe both V',
                  swipeDismissDirection: SwipeDismissDirection.both,
                ),
                onDismiss: () => dismissedV = true,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.drag(find.text('Swipe both V'), const Offset(0, -150));
      await tester.pumpAndSettle();
      expect(dismissedV, isTrue);
    });

    testWidgets('does not overflow horizontally on narrow screens',
        (tester) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
      Toastr.info(
        'A fairly long notification message that should wrap cleanly on narrow screens',
        position: ToastrPosition.topRight,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(tester.takeException(), isNull);
      Toastr.clearAll();
      await tester.pump();
    });

    testWidgets('returns empty id gracefully when no Overlay is mounted',
        (tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      final id = Toastr.success('No overlay');
      expect(id, isEmpty);
      expect(tester.takeException(), isNull);
      Toastr.clearAll();
      await tester.pump();
    });
  });

  group('v2.8.0 usability', () {
    Future<void> pumpHost(WidgetTester tester) async {
      // Also resets the rate limit shared by the whole test file.
      ToastrService.instance.dispose();
      Toastr.resetConfig();
      await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    }

    Future<void> cleanUp(WidgetTester tester) async {
      Toastr.clearAll();
      Toastr.resetConfig();
      await tester.pumpAndSettle();
    }

    ToastrConfig shownConfig(WidgetTester tester) =>
        tester.widget<ToastrWidget>(find.byType(ToastrWidget)).config;

    testWidgets('shows server text that looks like HTML without throwing',
        (tester) async {
      await pumpHost(tester);
      const message = 'Unexpected <script>x</script> in javascript: url';

      Toastr.error(message);
      await tester.pump();

      expect(find.text(message), findsOneWidget);
      await cleanUp(tester);
    });

    testWidgets('ignores a toast with nothing to show', (tester) async {
      await pumpHost(tester);

      expect(Toastr.error('  '), isEmpty);
      expect(tester.takeException(), isNull);
      await cleanUp(tester);
    });

    testWidgets('clamps out-of-range durations instead of throwing',
        (tester) async {
      await pumpHost(tester);

      Toastr.info('Long', duration: const Duration(hours: 1));
      await tester.pump();

      expect(shownConfig(tester).duration, ToastrSecurityConfig.maxDuration);
      await cleanUp(tester);
    });

    testWidgets('custom uses global values unless the config sets them',
        (tester) async {
      await pumpHost(tester);
      Toastr.configure(
        style: ToastrStyle.filled,
        position: ToastrPosition.topCenter,
      );

      Toastr.custom(const ToastrConfig(
        type: ToastrType.info,
        message: 'Custom',
        position: ToastrPosition.center,
      ));
      await tester.pump();

      expect(shownConfig(tester).style, ToastrStyle.filled);
      expect(shownConfig(tester).position, ToastrPosition.center);
      await cleanUp(tester);
    });

    testWidgets('show is neutral unless a type is given', (tester) async {
      await pumpHost(tester);

      Toastr.show('Error al guardar');
      await tester.pump();

      expect(shownConfig(tester).type, ToastrType.blank);
      await cleanUp(tester);
    });

    testWidgets('presets accept an action', (tester) async {
      await pumpHost(tester);
      var undone = false;

      Toastr.success(
        'Deleted',
        action: ToastrAction(label: 'Undo', onPressed: () => undone = true),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Undo'));

      expect(undone, isTrue);
      await cleanUp(tester);
    });

    testWidgets('a failed promise has no close button unless configured',
        (tester) async {
      await pumpHost(tester);

      await expectLater(
        Toastr.promise<void>(Future<void>.error('boom'), error: 'Failed'),
        throwsA('boom'),
      );
      await tester.pump();

      expect(find.text('Failed'), findsOneWidget);
      expect(shownConfig(tester).showCloseButton, isFalse);
      await cleanUp(tester);
    });

    testWidgets('a promise that settles while queued shows its result',
        (tester) async {
      await pumpHost(tester);
      final first = Toastr.info('First');
      await tester.pump();

      await Toastr.promise<void>(
        Future<void>.value(),
        loading: 'Saving',
        success: 'Saved',
      );
      Toastr.dismiss(first);
      await tester.pump();

      expect(find.text('Saved'), findsOneWidget);
      expect(find.text('Saving'), findsNothing);
      await cleanUp(tester);
    });

    testWidgets('showMethod decides where the toast comes from',
        (tester) async {
      Future<Offset> initialOffset(ToastrShowMethod method) async {
        await tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: Center(
              child: ToastrWidget(
                key: ValueKey(method),
                config: ToastrConfig(
                  type: ToastrType.blank,
                  message: 'Move',
                  showMethod: method,
                ),
              ),
            ),
          ),
        ));
        final start = tester.getCenter(find.text('Move'));
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump(const Duration(milliseconds: 400));
        return start - tester.getCenter(find.text('Move'));
      }

      expect((await initialOffset(ToastrShowMethod.slideDown)).dy, lessThan(0));
      expect(
          (await initialOffset(ToastrShowMethod.slideUp)).dy, greaterThan(0));
      expect(
        (await initialOffset(ToastrShowMethod.slideLeft)).dx,
        greaterThan(0),
      );
      expect(await initialOffset(ToastrShowMethod.show), Offset.zero);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}

void _noOp() {}
