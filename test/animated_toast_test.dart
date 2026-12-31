import 'package:animated_toast/animated_toast.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// Pumps an app that uses no Material or Cupertino widget.
  Future<BuildContext> pumpApp(
    WidgetTester tester, {
    TextScaler textScaler = TextScaler.noScaling,
    Color iconColor = const Color(0xFF000000),
  }) async {
    late BuildContext result;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        builder:
            (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: textScaler),
              child: IconTheme(
                data: IconThemeData(color: iconColor),
                child: child!,
              ),
            ),
        pageRouteBuilder:
            <T>(settings, builder) => PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (context, _, _) => builder(context),
            ),
        home: Builder(
          builder: (context) {
            result = context;
            return const SizedBox();
          },
        ),
      ),
    );
    return result;
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
  }

  final message = MessageData(title: 'Title', subtitle: 'Subtitle');

  TextStyle titleStyle(WidgetTester tester) =>
      tester
          .widget<RichText>(
            find.descendant(
              of: find.text('Title'),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!;

  group('handle', () {
    testWidgets('dismiss closes the toast once', (tester) async {
      final context = await pumpApp(tester);
      var dismissed = 0;
      final toast = AnimatedToast.show(
        context: context,
        messageData: message,
        onDismiss: () => dismissed++,
      );
      await settle(tester);
      expect(toast.isVisible, isTrue);

      toast.dismiss();
      toast.dismiss();
      await tester.pump();
      await tester.tap(find.text('Title'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Title'), findsNothing);
      expect(toast.isVisible, isFalse);

      toast.dismiss();
      expect(dismissed, 1);
    });

    testWidgets('dismiss works before the first frame', (tester) async {
      final context = await pumpApp(tester);
      var dismissed = 0;
      final toast = AnimatedToast.show(
        context: context,
        messageData: message,
        onDismiss: () => dismissed++,
      );
      toast.dismiss();
      await tester.pumpAndSettle();
      expect(find.text('Title'), findsNothing);
      expect(dismissed, 1);
    });

    testWidgets('dismiss works during the entry animation', (tester) async {
      final context = await pumpApp(tester);
      final toast = AnimatedToast.show(context: context, messageData: message);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      toast.dismiss();
      await tester.pumpAndSettle();
      expect(find.text('Title'), findsNothing);
    });
  });

  testWidgets('leaves no timer behind when the app goes away', (tester) async {
    final context = await pumpApp(tester);
    final toast = AnimatedToast.show(
      context: context,
      messageData: message,
      duration: const AnimatedToastDuration(
        begin: Duration(milliseconds: 300),
        displayDuration: Duration(minutes: 1),
      ),
    );
    await settle(tester);
    await tester.pumpWidget(const SizedBox());
    expect(toast.isVisible, isFalse);
    toast.dismiss();
    // The test framework fails this test if a timer is still pending.
  });

  testWidgets('expandAnimation: false enters expanded', (tester) async {
    final context = await pumpApp(tester);
    AnimatedToast.show(
      context: context,
      messageData: message,
      expandAnimation: false,
    );
    await tester.pump();
    expect(tester.getSize(find.byType(AnimatedContainer)).width, 560);
  });

  testWidgets('enters from the side where it rests', (tester) async {
    final context = await pumpApp(tester);
    AnimatedToast.show(
      context: context,
      messageData: message,
      position: const AnimatedToastPosition(top: false),
    );
    await tester.pump();
    expect(
      tester.getRect(find.byType(AnimatedContainer)).top,
      greaterThan(600),
    );
    await settle(tester);
  });

  testWidgets('fits its text at large text sizes', (tester) async {
    final context = await pumpApp(
      tester,
      textScaler: const TextScaler.linear(2),
    );
    AnimatedToast.show(
      context: context,
      messageData: MessageData(title: 'Title', subtitle: 'Long text ' * 30),
    );
    // An overflow would throw and fail the test.
    await settle(tester);
    expect(
      tester.getSize(find.byType(AnimatedContainer)).height,
      greaterThanOrEqualTo(84 * 2 + 60),
    );
  });

  testWidgets('light text is darkened only on the default background', (
    tester,
  ) async {
    const white = Color(0xFFFFFFFF);
    final context = await pumpApp(tester, iconColor: white);
    final toast = AnimatedToast.show(context: context, messageData: message);
    await settle(tester);
    expect(titleStyle(tester).color, const Color(0xDD000000));
    toast.dismiss();
    await tester.pumpAndSettle();

    AnimatedToast.show(
      context: context,
      messageData: message,
      style: const AnimatedToastStyle(
        boxDecoration: AnimatedToastBoxDecoration(color: Color(0xFF000000)),
      ),
    );
    await settle(tester);
    expect(titleStyle(tester).color, white);
  });

  testWidgets('is announced by screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    final context = await pumpApp(tester);
    AnimatedToast.show(context: context, messageData: message);
    await settle(tester);
    expect(
      tester.getSemantics(find.text('Title')),
      matchesSemantics(
        label: 'Title\nSubtitle',
        isLiveRegion: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  for (final side in [AnimatedToastStartOf.left, AnimatedToastStartOf.right]) {
    testWidgets('starts off screen on wide screens, from the ${side.name}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final context = await pumpApp(tester);
      AnimatedToast.show(
        context: context,
        messageData: message,
        animationAlignment: side,
      );
      await tester.pump();
      final rect = tester.getRect(find.byType(AnimatedContainer));
      expect(rect.overlaps(const Rect.fromLTWH(0, 0, 1920, 1080)), isFalse);
      await settle(tester);
    });
  }

  testWidgets('a toast at the bottom stays above the keyboard', (tester) async {
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 600);
    addTearDown(tester.view.reset);
    final context = await pumpApp(tester);
    AnimatedToast.show(
      context: context,
      messageData: message,
      position: const AnimatedToastPosition(top: false),
    );
    await settle(tester);
    expect(tester.getRect(find.byType(AnimatedContainer)).bottom, 300);
  });

  test('decorations with different state colors are not equal', () {
    const red = Color(0xFFFF0000);
    const a = AnimatedToastBoxDecoration(initialBackgroundColor: red);
    const b = AnimatedToastBoxDecoration(finalBackgroundColor: red);
    expect(a, isNot(b));
    expect(
      a,
      const AnimatedToastBoxDecoration().copyWith(initialBackgroundColor: red),
    );
  });
}
