// The tests use the Material library of the oldest supported Flutter version.
// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:animated_toast/animated_toast.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => AnimatedToast.configure(const AnimatedToastConfig()));

  Future<BuildContext> pumpApp(
    WidgetTester tester, {
    GlobalKey<NavigatorState>? navigatorKey,
    ThemeData? theme,
  }) async {
    late BuildContext result;
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        theme: theme,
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

  /// Lets toasts enter and expand. A spinner never settles, so this only waits.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  AnimatedToastDuration lasting(Duration duration) => AnimatedToastDuration(
    begin: const Duration(milliseconds: 300),
    displayDuration: duration,
  );

  Finder boxOf(String text) => find.ancestor(
    of: find.text(text),
    matching: find.byType(AnimatedContainer),
  );

  Color? colorOf(WidgetTester tester, String text) =>
      (tester.widget<AnimatedContainer>(boxOf(text)).decoration!
              as BoxDecoration)
          .color;

  group('queue', () {
    testWidgets('places toasts one after the other', (tester) async {
      AnimatedToast.configure(
        const AnimatedToastConfig(maxVisible: 2, gap: 10),
      );
      final context = await pumpApp(tester);
      final toasts = [
        for (final title in ['one', 'two', 'three'])
          AnimatedToast.show(
            context: context,
            messageData: MessageData(title: title),
          ),
      ];
      await settle(tester);

      // Each box is 44 high, and has a margin of 30.
      expect(tester.getTopLeft(boxOf('one')).dy, 0);
      expect(tester.getTopLeft(boxOf('two')).dy, 54);
      expect(find.text('three'), findsNothing);
      expect(toasts.last.phase, AnimatedToastPhase.waiting);
      expect(toasts.last.isVisible, isFalse);

      toasts.first.dismiss();
      await settle(tester);
      expect(find.text('one'), findsNothing);
      expect(tester.getTopLeft(boxOf('two')).dy, 0);
      expect(tester.getTopLeft(boxOf('three')).dy, 54);
      expect(toasts.last.phase, AnimatedToastPhase.expanded);
    });

    testWidgets('stacks upwards from the bottom, apart from the top', (
      tester,
    ) async {
      AnimatedToast.configure(
        const AnimatedToastConfig(maxVisible: 2, gap: 10),
      );
      final context = await pumpApp(tester);
      AnimatedToast.show(
        context: context,
        messageData: const MessageData(title: 'top'),
      );
      for (final title in ['one', 'two']) {
        AnimatedToast.show(
          context: context,
          messageData: MessageData(title: title),
          position: const AnimatedToastPosition(top: false),
        );
      }
      await settle(tester);
      expect(tester.getTopLeft(boxOf('top')).dy, 0);
      expect(tester.getBottomLeft(boxOf('one')).dy, 600);
      expect(tester.getBottomLeft(boxOf('two')).dy, 546);
    });

    testWidgets('a waiting toast can be dismissed', (tester) async {
      AnimatedToast.configure(const AnimatedToastConfig(maxVisible: 1));
      final context = await pumpApp(tester);
      var dismissed = 0;
      final first = AnimatedToast.show(
        context: context,
        messageData: const MessageData(title: 'one'),
      );
      final second = AnimatedToast.show(
        context: context,
        messageData: const MessageData(title: 'two'),
        onDismiss: () => dismissed++,
      );
      second.dismiss();
      expect(second.phase, AnimatedToastPhase.closed);
      expect(dismissed, 1);
      first.dismiss();
      await settle(tester);
      expect(find.text('two'), findsNothing);
    });

    testWidgets('dismissAll empties the screen and the queue', (tester) async {
      AnimatedToast.configure(const AnimatedToastConfig(maxVisible: 1));
      final context = await pumpApp(tester);
      for (final title in ['one', 'two', 'three']) {
        AnimatedToast.show(
          context: context,
          messageData: MessageData(title: title),
        );
      }
      await settle(tester);
      AnimatedToast.dismissAll();
      await settle(tester);
      expect(find.byType(AnimatedContainer), findsNothing);
    });

    testWidgets('waiting toasts end when the app goes away', (tester) async {
      AnimatedToast.configure(const AnimatedToastConfig(maxVisible: 1));
      final context = await pumpApp(tester);
      final toasts = [
        for (final title in ['one', 'two'])
          AnimatedToast.show(
            context: context,
            messageData: MessageData(title: title),
          ),
      ];
      await settle(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(
        toasts.map((toast) => toast.phase),
        everyElement(AnimatedToastPhase.closed),
      );
    });
  });

  group('gestures', () {
    Future<AnimatedToastHandle> show(
      WidgetTester tester, {
      AnimatedToastBehavior? behavior,
      Duration? displayDuration,
      VoidCallback? onDismiss,
    }) async {
      final context = await pumpApp(tester);
      final toast = AnimatedToast.show(
        context: context,
        messageData: const MessageData(title: 'Title'),
        behavior: behavior,
        onDismiss: onDismiss,
        duration: AnimatedToastDuration(
          begin: const Duration(milliseconds: 300),
          displayDuration: displayDuration,
        ),
      );
      // Enough to expand, and too little for a countdown of one second to end.
      for (var i = 0; i < 9; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      return toast;
    }

    for (final (name, offset) in [
      ('to the left', const Offset(-200, 0)),
      ('to the right', const Offset(200, 0)),
      ('to its edge', const Offset(0, -60)),
    ]) {
      testWidgets('a swipe $name dismisses once', (tester) async {
        var dismissed = 0;
        final toast = await show(tester, onDismiss: () => dismissed++);
        await tester.drag(find.text('Title'), offset);
        await tester.pump();
        expect(toast.phase, AnimatedToastPhase.closing);
        toast.dismiss();
        await settle(tester);
        expect(find.text('Title'), findsNothing);
        expect(dismissed, 1);
      });
    }

    testWidgets('a short or opposite swipe returns the toast', (tester) async {
      final toast = await show(tester);
      final rest = tester.getTopLeft(boxOf('Title'));
      for (final offset in [const Offset(50, 0), const Offset(0, 200)]) {
        await tester.drag(find.text('Title'), offset);
        await settle(tester);
        expect(toast.phase, AnimatedToastPhase.expanded);
        expect(tester.getTopLeft(boxOf('Title')), rest);
      }
    });

    testWidgets('taps and swipes can be turned off', (tester) async {
      final toast = await show(
        tester,
        behavior: const AnimatedToastBehavior(
          tapToDismiss: false,
          swipeToDismiss: false,
        ),
      );
      await tester.tap(find.text('Title'));
      await tester.drag(find.text('Title'), const Offset(300, 0));
      await settle(tester);
      expect(toast.phase, AnimatedToastPhase.expanded);
    });

    testWidgets('holding pauses, and letting go is not a tap', (tester) async {
      final toast = await show(
        tester,
        behavior: const AnimatedToastBehavior(pauseOnInteraction: true),
        displayDuration: const Duration(seconds: 1),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Title')),
      );
      await tester.pump(const Duration(seconds: 5));
      expect(toast.phase, AnimatedToastPhase.expanded);

      await gesture.up();
      await tester.pump(const Duration(milliseconds: 900));
      expect(toast.phase, AnimatedToastPhase.expanded);
      await tester.pump(const Duration(milliseconds: 200));
      expect(toast.phase, AnimatedToastPhase.closing);
      await settle(tester);
    });

    testWidgets('pointing at the toast pauses it', (tester) async {
      final toast = await show(
        tester,
        behavior: const AnimatedToastBehavior(pauseOnInteraction: true),
        displayDuration: const Duration(seconds: 1),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Title')));
      await tester.pump(const Duration(seconds: 5));
      expect(toast.phase, AnimatedToastPhase.expanded);
      await mouse.moveTo(const Offset(0, 599));
      await tester.pump(const Duration(milliseconds: 1100));
      expect(toast.phase, AnimatedToastPhase.closing);
      await settle(tester);
    });
  });

  group('size', () {
    testWidgets('maxWidth limits the toast', (tester) async {
      final context = await pumpApp(tester);
      AnimatedToast.show(
        context: context,
        messageData: const MessageData(title: 'Title'),
        style: const AnimatedToastStyle(maxWidth: 400),
      );
      await settle(tester);
      expect(tester.getSize(boxOf('Title')).width, 400);
    });

    testWidgets('grows to fit the allowed lines and the border', (
      tester,
    ) async {
      final context = await pumpApp(tester);
      final text = 'word ' * 60;
      AnimatedToast.show(
        context: context,
        messageData: MessageData(title: 'Title', subtitle: text),
        style: AnimatedToastStyle(
          maxWidth: 300,
          subtitleMaxLines: 6,
          boxDecoration: AnimatedToastBoxDecoration(
            border: Border.all(width: 5),
          ),
        ),
      );
      await settle(tester);
      final style = DefaultTextStyle.of(tester.element(find.text(text))).style;
      final line = style.fontSize! * style.height!;
      final subtitle = tester.getSize(find.text(text));
      expect(subtitle.height, moreOrLessEquals(6 * line, epsilon: 6));
      final clip = find.ancestor(
        of: find.text(text),
        matching: find.byType(ClipRect),
      );
      expect(
        tester.getSize(clip.first).height,
        moreOrLessEquals(
          subtitle.height + 2 + tester.getSize(find.text('Title')).height,
          epsilon: 0.01,
        ),
      );
    });

    testWidgets('uses the expansion of the style', (tester) async {
      final context = await pumpApp(tester);
      AnimatedToast.show(
        context: context,
        messageData: const MessageData(title: 'Title'),
        style: const AnimatedToastStyle(
          expansionDuration: Duration(seconds: 1),
          expansionCurve: Curves.easeOutBack,
        ),
      );
      await tester.pump();
      final box = tester.widget<AnimatedContainer>(boxOf('Title'));
      expect(box.duration, const Duration(seconds: 1));
      expect(box.curve, Curves.easeOutBack);
      await settle(tester);
    });
  });

  group('type and theme', () {
    testWidgets('each type has its icon and color', (tester) async {
      final context = await pumpApp(tester);
      for (final (type, icon) in [
        (AnimatedToastType.success, Icons.check),
        (AnimatedToastType.error, Icons.close),
        (AnimatedToastType.warning, Icons.priority_high),
        (AnimatedToastType.info, Icons.info_outline),
      ]) {
        final toast = AnimatedToast.show(
          context: context,
          messageData: const MessageData(title: 'Title'),
          type: type,
        );
        await tester.pump();
        expect(find.byIcon(icon), findsOneWidget);
        expect(colorOf(tester, 'Title'), isNot(const Color(0xFF448AFF)));
        toast.dismiss();
        await settle(tester);
      }
    });

    testWidgets('the most specific style wins', (tester) async {
      AnimatedToast.configure(
        const AnimatedToastConfig(
          theme: AnimatedToastTheme(
            style: AnimatedToastStyle(
              maxWidth: 400,
              boxDecoration: AnimatedToastBoxDecoration(color: Colors.black),
              titleStyle: TextStyle(color: Colors.white, fontSize: 20),
            ),
            types: {
              AnimatedToastType.error: AnimatedToastStyle(
                boxDecoration: AnimatedToastBoxDecoration(color: Colors.red),
              ),
            },
          ),
        ),
      );
      final context = await pumpApp(tester);
      AnimatedToast.show(
        context: context,
        messageData: const MessageData(title: 'plain'),
      );
      AnimatedToast.show(
        context: context,
        messageData: const MessageData(
          title: 'error',
          titleStyle: TextStyle(fontSize: 12),
        ),
        type: AnimatedToastType.error,
        style: const AnimatedToastStyle(maxWidth: 300),
        position: const AnimatedToastPosition(top: false),
      );
      await settle(tester);
      expect(colorOf(tester, 'plain'), Colors.black);
      expect(tester.getSize(boxOf('plain')).width, 400);
      expect(colorOf(tester, 'error'), Colors.red);
      expect(tester.getSize(boxOf('error')).width, 300);
      final style = tester.widget<Text>(find.text('error')).style!;
      expect(style.color, Colors.white);
      expect(style.fontSize, 12);
    });
  });

  group('action', () {
    testWidgets('calls back and closes the toast', (tester) async {
      final context = await pumpApp(tester);
      var pressed = 0;
      final toast = AnimatedToast.show(
        context: context,
        messageData: MessageData(title: 'Deleted ' * 30),
        action: AnimatedToastAction(label: 'Undo', onPressed: () => pressed++),
      );
      await settle(tester);
      expect(
        tester.getRect(find.textContaining('Deleted')).right,
        lessThanOrEqualTo(tester.getRect(find.text('Undo')).left),
      );
      await tester.tap(find.text('Undo'));
      await tester.pump();
      expect(pressed, 1);
      expect(toast.phase, AnimatedToastPhase.closing);
      await settle(tester);
    });

    testWidgets('can keep the toast open, and works with the keyboard', (
      tester,
    ) async {
      final context = await pumpApp(tester);
      var pressed = 0;
      final toast = AnimatedToast.show(
        context: context,
        messageData: const MessageData(title: 'Title'),
        action: AnimatedToastAction(
          label: 'More',
          onPressed: () => pressed++,
          dismissOnPressed: false,
        ),
      );
      await settle(tester);
      Focus.of(tester.element(find.text('More'))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(pressed, 1);
      expect(toast.phase, AnimatedToastPhase.expanded);
    });
  });

  testWidgets('update changes a toast in place', (tester) async {
    final context = await pumpApp(tester);
    final toast = AnimatedToast.show(
      context: context,
      messageData: const MessageData(title: 'Uploading'),
      type: AnimatedToastType.loading,
      action: AnimatedToastAction(label: 'Cancel', onPressed: () {}),
    );
    await settle(tester);
    final place = tester.getTopLeft(boxOf('Uploading'));

    toast.update(
      messageData: const MessageData(title: 'Uploaded'),
      type: AnimatedToastType.success,
      displayDuration: const Duration(seconds: 1),
    );
    await tester.pump();
    expect(find.text('Uploading'), findsNothing);
    expect(find.text('Cancel'), findsNothing);
    expect(tester.getTopLeft(boxOf('Uploaded')), place);
    expect(find.byIcon(Icons.check), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1100));
    expect(toast.phase, AnimatedToastPhase.closing);
    toast.update(messageData: const MessageData(title: 'Late'));
    await settle(tester);
    expect(find.text('Late'), findsNothing);
  });

  group('without a context', () {
    testWidgets('uses the navigator key and the text style of the app', (
      tester,
    ) async {
      final navigatorKey = GlobalKey<NavigatorState>();
      AnimatedToast.configure(AnimatedToastConfig(navigatorKey: navigatorKey));
      final context = await pumpApp(
        tester,
        navigatorKey: navigatorKey,
        theme: ThemeData(fontFamily: 'Custom'),
      );
      AnimatedToast.show(messageData: const MessageData(title: 'Title'));
      await settle(tester);
      expect(
        DefaultTextStyle.of(tester.element(find.text('Title'))).style,
        Theme.of(context).textTheme.bodyMedium,
      );
    });

    testWidgets('explains what is missing', (tester) async {
      await pumpApp(tester);
      expect(
        () => AnimatedToast.show(messageData: const MessageData(title: 'x')),
        throwsA(
          isA<FlutterError>().having(
            (error) => error.message,
            'message',
            contains('navigatorKey'),
          ),
        ),
      );
    });
  });

  testWidgets('custom receives every phase and a control', (tester) async {
    AnimatedToast.configure(const AnimatedToastConfig(maxVisible: 2, gap: 10));
    final context = await pumpApp(tester);
    final phases = <AnimatedToastPhase>[];
    AnimatedToast.custom(
      context: context,
      animationAlignment: AnimatedToastStartOf.left,
      behavior: const AnimatedToastBehavior(tapToDismiss: false),
      builder: (context, phase, toast) {
        if (phases.isEmpty || phases.last != phase) phases.add(phase);
        return GestureDetector(
          onTap: toast.dismiss,
          child: const SizedBox(width: 200, height: 100, child: Text('mine')),
        );
      },
    );
    AnimatedToast.show(
      context: context,
      messageData: const MessageData(title: 'next'),
    );
    await tester.pump();
    expect(tester.getRect(find.text('mine')).right, lessThan(0));
    await settle(tester);
    expect(tester.getTopLeft(find.text('mine')), const Offset(300, 30));
    expect(tester.getTopLeft(boxOf('next')).dy, 110);

    await tester.tap(find.text('mine'));
    await settle(tester);
    expect(find.text('mine'), findsNothing);
    expect(phases, [
      AnimatedToastPhase.collapsed,
      AnimatedToastPhase.expanded,
      AnimatedToastPhase.closing,
    ]);
  });

  group('task', () {
    testWidgets('waits as a circle and expands with the result', (
      tester,
    ) async {
      final context = await pumpApp(tester);
      final task = Completer<int>();
      final toast = AnimatedToast.task(
        task.future,
        context: context,
        success: (value) => MessageData(title: '$value files'),
        error: (error) => const MessageData(title: 'failed'),
      );
      await settle(tester);
      expect(toast.phase, AnimatedToastPhase.collapsed);
      expect(tester.getSize(find.byType(AnimatedContainer)).width, 44);

      // The user cannot close it while it runs.
      await tester.tap(find.byType(AnimatedContainer));
      await settle(tester);
      expect(toast.phase, AnimatedToastPhase.collapsed);

      task.complete(3);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(
        tester.getSize(find.byType(AnimatedContainer)).width,
        inExclusiveRange(44, 640),
      );
      await settle(tester);
      expect(find.text('3 files'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await settle(tester);
      expect(find.text('3 files'), findsNothing);
    });

    testWidgets('shows an error with its action', (tester) async {
      final context = await pumpApp(tester);
      final task = Completer<void>();
      var retries = 0;
      AnimatedToast.task(
        task.future,
        context: context,
        loading: const MessageData(title: 'Paying'),
        success: (_) => const MessageData(title: 'paid'),
        error: (error) => MessageData(title: 'failed: $error'),
        errorAction:
            (_) =>
                AnimatedToastAction(label: 'Retry', onPressed: () => retries++),
        resultDuration: null,
      );
      await settle(tester);
      expect(find.text('Paying'), findsOneWidget);

      task.completeError('no funds');
      await tester.pump();
      await tester.pump(const Duration(minutes: 1));
      expect(find.text('failed: no funds'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await settle(tester);
      expect(retries, 1);
      expect(find.text('failed: no funds'), findsNothing);
    });

    testWidgets('works if it ends while it waits in the queue', (tester) async {
      AnimatedToast.configure(const AnimatedToastConfig(maxVisible: 1));
      final context = await pumpApp(tester);
      final first = AnimatedToast.show(
        context: context,
        messageData: const MessageData(title: 'one'),
      );
      AnimatedToast.task(
        Future.value(null),
        context: context,
        success: (_) => const MessageData(title: 'done'),
        error: (_) => const MessageData(title: 'failed'),
      );
      await settle(tester);
      first.dismiss();
      await settle(tester);
      expect(find.text('done'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await settle(tester);
      expect(find.text('done'), findsNothing);
    });
  });

  testWidgets('displayDuration still counts with the queue', (tester) async {
    AnimatedToast.configure(const AnimatedToastConfig(maxVisible: 1));
    final context = await pumpApp(tester);
    for (final title in ['one', 'two']) {
      AnimatedToast.show(
        context: context,
        messageData: MessageData(title: title),
        duration: lasting(const Duration(seconds: 2)),
      );
    }
    await settle(tester);
    expect(find.text('one'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await settle(tester);
    expect(find.text('one'), findsNothing);
    expect(find.text('two'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await settle(tester);
    expect(find.text('two'), findsNothing);
  });
}
