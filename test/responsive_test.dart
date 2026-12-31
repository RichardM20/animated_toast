// The tests use the Material library of the oldest supported Flutter version.
// ignore_for_file: deprecated_member_use
import 'package:animated_toast/animated_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Checks that toasts fit and read well from small phones to wide desktops.
///
/// An overflow throws, so it fails any of these tests.
void main() {
  tearDown(() => AnimatedToast.configure(const AnimatedToastConfig()));

  Future<BuildContext> pumpApp(
    WidgetTester tester,
    Size size, {
    double textScale = 1,
    FakeViewPadding padding = FakeViewPadding.zero,
    TextDirection textDirection = TextDirection.ltr,
    bool boldText = false,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size
      ..padding = padding;
    addTearDown(tester.view.reset);
    late BuildContext result;
    await tester.pumpWidget(
      MaterialApp(
        builder:
            (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(textScale),
                boldText: boldText,
              ),
              child: Directionality(
                textDirection: textDirection,
                child: child!,
              ),
            ),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              result = context;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    return result;
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// The visible box of the toast that shows [text], without its margins.
  Rect boxOf(WidgetTester tester, Pattern text, {double spacing = 30}) {
    final rect = tester.getRect(
      find.ancestor(
        of: find.textContaining(text),
        matching: find.byType(AnimatedContainer),
      ),
    );
    return Rect.fromLTRB(
      rect.left,
      rect.top + spacing,
      rect.right,
      rect.bottom - spacing,
    );
  }

  const screens = {
    'small phone': Size(320, 568),
    'small phone, landscape': Size(568, 320),
    'phone': Size(390, 844),
    'phone, landscape': Size(844, 390),
    'tablet': Size(820, 1180),
    'tablet, landscape': Size(1180, 820),
    'desktop': Size(1920, 1080),
  };

  for (final MapEntry(key: name, value: size) in screens.entries) {
    for (final textScale in [1.0, 2.0, 3.0]) {
      for (final isAtTop in [true, false]) {
        testWidgets('$name, text x$textScale, '
            '${isAtTop ? 'top' : 'bottom'}', (tester) async {
          final padding =
              size.width < size.height
                  ? const FakeViewPadding(top: 47, bottom: 34)
                  : const FakeViewPadding(left: 47, right: 47, bottom: 21);
          final context = await pumpApp(
            tester,
            size,
            textScale: textScale,
            padding: padding,
          );
          AnimatedToast.show(
            context: context,
            messageData: MessageData(
              title: 'The payment failed again',
              subtitle: 'Your bank declined the card. ' * 8,
            ),
            type: AnimatedToastType.error,
            action: AnimatedToastAction(label: 'Try again', onPressed: () {}),
            position: AnimatedToastPosition(top: isAtTop),
            style: const AnimatedToastStyle(
              titleMaxLines: 3,
              subtitleMaxLines: 10,
            ),
          );
          await settle(tester);

          final box = boxOf(tester, 'The payment');
          final safe = Rect.fromLTRB(
            padding.left,
            padding.top,
            size.width - padding.right,
            size.height - padding.bottom,
          );
          expect(safe.expandToInclude(box), safe, reason: '$box in $safe');
          expect(box.width, lessThanOrEqualTo(560));

          final title = tester.getRect(find.textContaining('The payment'));
          final subtitle = tester.getRect(find.textContaining('Your bank'));
          final action = tester.getRect(find.text('Try again'));
          expect(title.top, greaterThanOrEqualTo(box.top));
          expect(subtitle.bottom, lessThanOrEqualTo(box.bottom));
          expect(title.width, greaterThan(60));
          expect(subtitle.right, lessThanOrEqualTo(action.left));
          expect(action.right, lessThanOrEqualTo(box.right));
        });
      }
    }

    testWidgets('$name, a queue stays on screen', (tester) async {
      AnimatedToast.configure(const AnimatedToastConfig(maxVisible: 10));
      final context = await pumpApp(tester, size, textScale: 1.5);
      final toasts = [
        for (var i = 0; i < 10; i++)
          AnimatedToast.show(
            context: context,
            messageData: MessageData(title: 'Toast $i', subtitle: 'Subtitle'),
          ),
      ];
      await settle(tester);

      final visible = toasts.where((toast) => toast.isVisible).length;
      expect(visible, inInclusiveRange(1, 9));
      final boxes = [
        for (var i = 0; i < visible; i++) boxOf(tester, 'Toast $i'),
      ];
      for (var i = 1; i < visible; i++) {
        expect(boxes[i].top, greaterThan(boxes[i - 1].bottom));
      }
      expect(boxes.last.bottom, lessThanOrEqualTo(size.height));

      // Each one gets its turn.
      for (final toast in toasts) {
        await settle(tester);
        expect(toast.phase, AnimatedToastPhase.expanded);
        toast.dismiss();
      }
      await settle(tester);
      expect(find.byType(AnimatedContainer), findsNothing);
    });
  }

  testWidgets('follows a rotation with several toasts', (tester) async {
    AnimatedToast.configure(const AnimatedToastConfig(maxVisible: 3));
    const portrait = Size(390, 844);
    final context = await pumpApp(tester, portrait);
    for (var i = 0; i < 3; i++) {
      AnimatedToast.show(
        context: context,
        messageData: MessageData(title: 'Toast $i', subtitle: 'Subtitle'),
      );
    }
    await settle(tester);
    final before = boxOf(tester, 'Toast 2');

    tester.view.physicalSize = portrait.flipped;
    await settle(tester);
    expect(boxOf(tester, 'Toast 0').center.dx, 844 / 2);
    expect(boxOf(tester, 'Toast 0').height, 84);

    tester.view.physicalSize = portrait;
    await settle(tester);
    expect(boxOf(tester, 'Toast 2'), before);
  });

  testWidgets('is mirrored in right-to-left languages', (tester) async {
    final context = await pumpApp(
      tester,
      const Size(390, 844),
      textDirection: TextDirection.rtl,
    );
    AnimatedToast.show(
      context: context,
      messageData: const MessageData(title: 'فشل الدفع'),
      type: AnimatedToastType.error,
      action: AnimatedToastAction(label: 'إعادة', onPressed: () {}),
    );
    await settle(tester);
    final icon = tester.getRect(find.byIcon(Icons.close));
    final title = tester.getRect(find.text('فشل الدفع'));
    final action = tester.getRect(find.text('إعادة'));
    expect(icon.left, greaterThan(title.right));
    expect(title.left, greaterThan(action.right));
  });

  testWidgets('a wide size does not leave the screen', (tester) async {
    final context = await pumpApp(tester, const Size(320, 568));
    AnimatedToast.show(
      context: context,
      messageData: MessageData(title: 'Title', subtitle: 'Long text ' * 20),
      size: const AnimatedToastSize(height: 60, minWidth: 60, maxWidth: 900),
    );
    await settle(tester);
    final box = boxOf(tester, 'Title');
    expect(box.width, 320);
    expect(box.height, 60);
    expect(
      tester.getRect(find.textContaining('Long text')).bottom,
      lessThanOrEqualTo(box.bottom),
    );
  });

  testWidgets('has room for bold text', (tester) async {
    final context = await pumpApp(
      tester,
      const Size(320, 568),
      textScale: 1.5,
      boldText: true,
    );
    AnimatedToast.show(
      context: context,
      messageData: MessageData(title: 'Title', subtitle: 'Long text ' * 20),
      style: const AnimatedToastStyle(subtitleMaxLines: 6),
    );
    await settle(tester);
    expect(
      tester.getRect(find.textContaining('Long text')).bottom,
      lessThanOrEqualTo(boxOf(tester, 'Title').bottom),
    );
  });

  testWidgets('large text gets more lines', (tester) async {
    final context = await pumpApp(tester, const Size(320, 568), textScale: 2);
    AnimatedToast.show(
      context: context,
      messageData: MessageData(title: 'Title ' * 9, subtitle: 'Long text ' * 9),
    );
    await settle(tester);
    expect(tester.widget<Text>(find.textContaining('Title')).maxLines, 2);
    expect(tester.widget<Text>(find.textContaining('Long text')).maxLines, 4);
  });
}
