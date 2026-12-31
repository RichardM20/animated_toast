import 'package:animated_toast/animated_toast.dart';
import 'package:example/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> wait(WidgetTester tester, Duration duration) async {
    final end = tester.binding.clock.now().add(duration);
    while (tester.binding.clock.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  setUp(configureToasts);

  for (final (label, result) in [
    ('Upload a photo', 'Photo uploaded'),
    ('Upload a photo that fails', 'The upload failed'),
    ('Three messages in a row', 'There is a new version'),
    ('Delete with undo', 'Undo'),
    ('Update a message', 'All uploaded'),
    ('A design of your own', 'Ana'),
    ('Custom colors, from the bottom', 'New message'),
  ]) {
    testWidgets(label, (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.tap(find.text(label));
      await wait(tester, const Duration(milliseconds: 3200));
      expect(find.text(result), findsOneWidget);

      AnimatedToast.dismissAll();
      await wait(tester, const Duration(seconds: 1));
      expect(find.text(result), findsNothing);
    });
  }

  // An overflow throws, so it fails these tests.
  for (final size in const [Size(320, 568), Size(568, 320), Size(1920, 1080)]) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('fits ${size.width}x${size.height}, text x$textScale', (
        tester,
      ) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = size;
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await tester.pumpWidget(const MyApp());
        for (final show in [
          () => followUpload(fails: true),
          showQueue,
          showUndo,
          showIncomingCall,
          showCustomColors,
        ]) {
          show();
          await wait(tester, const Duration(seconds: 3));
          AnimatedToast.dismissAll();
          await wait(tester, const Duration(seconds: 1));
        }
      });
    }
  }
}
