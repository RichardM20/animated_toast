// The tests use the Material library of the oldest supported Flutter version.
// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:animated_toast/animated_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Checks what happens when something fails, ends early or arrives late.
void main() {
  tearDown(() => AnimatedToast.configure(const AnimatedToastConfig()));

  Future<BuildContext> pumpApp(WidgetTester tester) async {
    late BuildContext result;
    await tester.pumpWidget(
      MaterialApp(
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
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  const message = MessageData(title: 'Title');

  group('task', () {
    for (final fails in [false, true]) {
      testWidgets('a ${fails ? 'error' : 'success'} message that throws closes '
          'the toast and reports the error', (tester) async {
        final context = await pumpApp(tester);
        final errors = <Object>[];
        late Completer<int> task;
        late AnimatedToastHandle toast;
        runZonedGuarded(() {
          task = Completer<int>();
          toast = AnimatedToast.task<int>(
            task.future,
            context: context,
            success: (_) => throw StateError('no message'),
            error: (_) => throw StateError('no message'),
          );
        }, (error, _) => errors.add(error));
        await settle(tester);
        fails ? task.completeError('failed') : task.complete(1);
        await settle(tester);
        expect(errors.single, isStateError);
        expect(toast.phase, AnimatedToastPhase.closed);
      });
    }

    testWidgets('a task that throws at once shows its error', (tester) async {
      final context = await pumpApp(tester);
      AnimatedToast.task<void>(
        Future.error('failed'),
        context: context,
        success: (_) => message,
        error: (error) => MessageData(title: '$error'),
        resultDuration: null,
      );
      await settle(tester);
      expect(find.text('failed'), findsOneWidget);
    });

    testWidgets('its caller can still handle the error', (tester) async {
      final context = await pumpApp(tester);
      final task = Completer<void>();
      final handled = expectLater(task.future, throwsA('failed'));
      AnimatedToast.task(
        task.future,
        context: context,
        success: (_) => message,
        error: (_) => message,
      );
      task.completeError('failed');
      await handled;
      await tester.pump(const Duration(seconds: 5));
      await settle(tester);
    });

    testWidgets('can end after its page is gone', (tester) async {
      final context = await pumpApp(tester);
      final task = Completer<void>();
      final navigator = Navigator.of(context);
      late BuildContext page;
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(
            builder:
                (_) => Scaffold(
                  body: Builder(
                    builder: (context) {
                      page = context;
                      return const SizedBox.expand();
                    },
                  ),
                ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      AnimatedToast.task(
        task.future,
        context: page,
        success: (_) => message,
        error: (_) => message,
      );
      navigator.pop();
      await settle(tester);
      expect(page.mounted, isFalse);
      task.complete();
      await settle(tester);
      expect(find.text('Title'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await settle(tester);
    });

    testWidgets('can end after the app is gone', (tester) async {
      final context = await pumpApp(tester);
      final task = Completer<void>();
      final toast = AnimatedToast.task(
        task.future,
        context: context,
        success: (_) => message,
        error: (_) => message,
      );
      await settle(tester);
      await tester.pumpWidget(const SizedBox());
      task.complete();
      await tester.pump(const Duration(seconds: 5));
      expect(toast.phase, AnimatedToastPhase.closed);
    });

    testWidgets('can end after its toast was dismissed', (tester) async {
      final context = await pumpApp(tester);
      final task = Completer<void>();
      final toast = AnimatedToast.task(
        task.future,
        context: context,
        success: (_) => message,
        error: (_) => message,
      );
      await settle(tester);
      toast.dismiss();
      await settle(tester);
      task.complete();
      await settle(tester);
      expect(find.text('Title'), findsNothing);
    });

    testWidgets('can end while its toast enters', (tester) async {
      final context = await pumpApp(tester);
      final toast = AnimatedToast.task(
        Future<void>.delayed(const Duration(milliseconds: 100)),
        context: context,
        success: (_) => message,
        error: (_) => message,
      );
      await settle(tester);
      expect(toast.phase, AnimatedToastPhase.expanded);
      await tester.pump(const Duration(seconds: 3));
      await settle(tester);
      expect(toast.phase, AnimatedToastPhase.closed);
    });
  });

  group('update', () {
    testWidgets('only changes what it receives', (tester) async {
      final context = await pumpApp(tester);
      final toast = AnimatedToast.show(
        context: context,
        messageData: message,
        type: AnimatedToastType.error,
      );
      await settle(tester);
      toast.update(type: AnimatedToastType.success);
      await tester.pump();
      expect(find.text('Title'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
      toast.update(messageData: const MessageData(title: 'Other'));
      await tester.pump();
      expect(find.text('Other'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('does nothing before or after the toast is gone', (
      tester,
    ) async {
      final context = await pumpApp(tester);
      final toast = AnimatedToast.show(context: context, messageData: message);
      await settle(tester);
      toast
        ..dismiss()
        ..update(messageData: const MessageData(title: 'Late'));
      await tester.pump();
      expect(find.text('Late'), findsNothing);
      await settle(tester);
      toast.update(messageData: const MessageData(title: 'Late'));
      await settle(tester);
      expect(find.text('Late'), findsNothing);
    });

    testWidgets('changes a toast that waits', (tester) async {
      AnimatedToast.configure(const AnimatedToastConfig(maxVisible: 1));
      final context = await pumpApp(tester);
      final first = AnimatedToast.show(context: context, messageData: message);
      final second = AnimatedToast.show(context: context, messageData: message)
        ..update(messageData: const MessageData(title: 'Changed'));
      await settle(tester);
      first.dismiss();
      await settle(tester);
      expect(second.phase, AnimatedToastPhase.expanded);
      expect(find.text('Changed'), findsOneWidget);
    });
  });

  testWidgets('a toast can request another one when it closes', (tester) async {
    AnimatedToast.configure(const AnimatedToastConfig(maxVisible: 1));
    final context = await pumpApp(tester);
    final toast = AnimatedToast.show(
      context: context,
      messageData: message,
      onDismiss:
          () => AnimatedToast.show(
            context: context,
            messageData: const MessageData(title: 'Next'),
          ),
    );
    await settle(tester);
    toast.dismiss();
    await settle(tester);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('an onDismiss that throws does not block the queue', (
    tester,
  ) async {
    AnimatedToast.configure(const AnimatedToastConfig(maxVisible: 1));
    final context = await pumpApp(tester);
    final errors = <Object>[];
    late AnimatedToastHandle first;
    runZonedGuarded(() {
      first = AnimatedToast.show(
        context: context,
        messageData: message,
        onDismiss: () => throw StateError('broken'),
      );
      first.dismiss();
    }, (error, _) => errors.add(error));
    AnimatedToast.show(
      context: context,
      messageData: const MessageData(title: 'Next'),
    );
    await settle(tester);
    expect(errors.single, isStateError);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('an action that opens a page works', (tester) async {
    final context = await pumpApp(tester);
    AnimatedToast.show(
      context: context,
      messageData: message,
      action: AnimatedToastAction(
        label: 'Open',
        onPressed:
            () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const Text('page'))),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('page'), findsOneWidget);
    expect(find.text('Title'), findsNothing);
  });

  testWidgets('a cancelled touch lets the countdown go on', (tester) async {
    final context = await pumpApp(tester);
    final toast = AnimatedToast.show(
      context: context,
      messageData: message,
      behavior: const AnimatedToastBehavior(pauseOnInteraction: true),
      duration: const AnimatedToastDuration(
        begin: Duration(milliseconds: 300),
        displayDuration: Duration(seconds: 2),
      ),
    );
    await settle(tester);
    final touch = await tester.startGesture(
      tester.getCenter(find.text('Title')),
    );
    await tester.pump(const Duration(seconds: 5));
    expect(toast.phase, AnimatedToastPhase.expanded);
    await touch.cancel();
    await tester.pump(const Duration(seconds: 2));
    await settle(tester);
    expect(toast.phase, AnimatedToastPhase.closed);
  });

  testWidgets('invalid sizes and settings are rejected', (tester) async {
    for (final (height, minWidth, maxWidth) in [
      (0.0, 10.0, 20.0),
      (10.0, 0.0, 20.0),
      (10.0, 20.0, 20.0),
    ]) {
      expect(
        () => AnimatedToastSize(
          height: height,
          minWidth: minWidth,
          maxWidth: maxWidth,
        ),
        throwsAssertionError,
      );
    }
    expect(() => AnimatedToastConfig(maxVisible: 0), throwsAssertionError);
  });

  test('equal decorations have the same hash code', () {
    const red = Color(0xFFFF0000);
    // Not constant, so that they are two objects.
    AnimatedToastBoxDecoration create() => const AnimatedToastBoxDecoration()
        .copyWith(initialBackgroundColor: red);
    expect(create(), create());
    expect(create().hashCode, create().hashCode);
    expect(create().copyWith().initialBackgroundColor, red);
  });
}
