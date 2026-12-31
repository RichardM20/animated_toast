// These tests only use the API that version 2.0.0 shares with version 1.0.3.
// They guard what users see when they upgrade.
//
// The tests use the Material library of the oldest supported Flutter version.
// ignore_for_file: deprecated_member_use
import 'package:animated_toast/animated_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// Pumps an app and returns a context inside or above its `Scaffold`.
  Future<BuildContext> pumpApp(
    WidgetTester tester, {
    ThemeData? theme,
    bool aboveScaffold = false,
    bool inAppBar = false,
  }) async {
    // On wider screens, toasts are narrower than in version 1.0.3.
    tester.view.physicalSize = const Size(700, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late BuildContext result;
    Widget capture({Widget? child}) => Builder(
      builder: (context) {
        result = context;
        return child ?? const SizedBox();
      },
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home:
            aboveScaffold
                ? capture(child: const Scaffold(body: Text('page')))
                : inAppBar
                ? Scaffold(appBar: AppBar(title: capture()))
                : Scaffold(body: capture()),
      ),
    );
    return result;
  }

  TextStyle styleOf(WidgetTester tester, String text) =>
      tester
          .widget<RichText>(
            find.descendant(
              of: find.text(text),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!;

  BoxDecoration decorationOf(WidgetTester tester) =>
      tester
              .widget<AnimatedContainer>(find.byType(AnimatedContainer))
              .decoration!
          as BoxDecoration;

  Finder toastBox() => find.byType(AnimatedContainer);

  testWidgets('show expands and stays until it is tapped', (tester) async {
    final context = await pumpApp(tester);
    var dismissed = 0;
    AnimatedToast.show(
      context: context,
      messageData: MessageData(title: 'Title', subtitle: 'Subtitle'),
      onDismiss: () => dismissed++,
    );
    await tester.pump();
    expect(tester.getSize(toastBox()), const Size(84, 84 + 60));
    expect(decorationOf(tester).color, isSameColorAs(Colors.blueAccent));

    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(tester.getSize(toastBox()), const Size(560, 84 + 60));
    expect(decorationOf(tester).color, isSameColorAs(Colors.white));
    expect(find.byIcon(Icons.check), findsOneWidget);

    await tester.pump(const Duration(minutes: 1));
    expect(find.text('Title'), findsOneWidget);

    await tester.tap(find.text('Title'));
    await tester.pumpAndSettle();
    expect(find.text('Title'), findsNothing);
    expect(dismissed, 1);
  });

  testWidgets('a tap on the toast does not reach the page', (tester) async {
    var taps = 0;
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (value) {
            context = value;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
            );
          },
        ),
      ),
    );
    AnimatedToast.show(
      context: context,
      messageData: MessageData(title: 'Title'),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byType(AnimatedContainer));
    await tester.pumpAndSettle();
    expect(taps, 0);
    expect(find.text('Title'), findsNothing);
  });

  testWidgets('displayDuration closes the toast', (tester) async {
    final context = await pumpApp(tester);
    var dismissed = 0;
    AnimatedToast.show(
      context: context,
      messageData: MessageData(title: 'Title'),
      duration: const AnimatedToastDuration(
        begin: Duration(milliseconds: 300),
        displayDuration: Duration(seconds: 1),
      ),
      onDismiss: () => dismissed++,
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('Title'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(find.text('Title'), findsNothing);
    expect(dismissed, 1);
  });

  testWidgets('expandAnimation: false enters already expanded', (tester) async {
    final context = await pumpApp(tester);
    AnimatedToast.show(
      context: context,
      expandAnimation: false,
      messageData: MessageData(title: 'Title'),
    );
    await tester.pump();
    expect(tester.getSize(toastBox()), const Size(560, 44 + 60));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Title'));
    await tester.pumpAndSettle();
  });

  testWidgets('style, size and position are applied', (tester) async {
    final context = await pumpApp(tester);
    AnimatedToast.show(
      context: context,
      messageData: MessageData(title: 'Title'),
      size: const AnimatedToastSize(height: 50, minWidth: 50, maxWidth: 200),
      position: const AnimatedToastPosition(top: false, spacing: 10),
      animationAlignment: AnimatedToastStartOf.bottom,
      style: const AnimatedToastStyle(
        boxDecoration: AnimatedToastBoxDecoration(
          initialBackgroundColor: Colors.red,
          finalBackgroundColor: Colors.green,
        ),
        leadingData: AnimatedToastLeadingData(withoutIcon: true),
      ),
    );
    await tester.pump();
    expect(decorationOf(tester).color, Colors.red);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(decorationOf(tester).color, Colors.green);
    expect(tester.getRect(toastBox()), const Rect.fromLTRB(250, 530, 450, 600));
    expect(find.byIcon(Icons.check), findsNothing);
  });

  group('text keeps the body style of the theme', () {
    final themes = {
      'default': ThemeData(),
      'Material 2': ThemeData(useMaterial3: false),
      'custom': ThemeData(
        fontFamily: 'Custom',
        textTheme: const TextTheme(bodyMedium: TextStyle(fontSize: 18)),
      ),
      'dark': ThemeData.dark(),
    };
    for (final MapEntry(key: name, value: theme) in themes.entries) {
      for (final place in ['in body', 'above scaffold', 'in app bar']) {
        testWidgets('$name theme, context $place', (tester) async {
          final context = await pumpApp(
            tester,
            theme: theme,
            aboveScaffold: place == 'above scaffold',
            inAppBar: place == 'in app bar',
          );
          final expected = Theme.of(context).textTheme.bodyMedium!;
          AnimatedToast.show(
            context: context,
            messageData: MessageData(title: 'Title'),
            style: const AnimatedToastStyle(
              boxDecoration: AnimatedToastBoxDecoration(color: Colors.teal),
            ),
          );
          await tester.pumpAndSettle();
          await tester.pump(const Duration(milliseconds: 100));
          await tester.pumpAndSettle();
          final actual = styleOf(tester, 'Title');
          expect(actual.color, expected.color);
          expect(actual.fontSize, expected.fontSize);
          expect(actual.fontFamily, expected.fontFamily);
          expect(actual.fontWeight, expected.fontWeight);
          expect(actual.height, expected.height);
          expect(actual.letterSpacing, expected.letterSpacing);
        });
      }
    }
  });
}
