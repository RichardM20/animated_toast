import 'package:animated_toast/animated_toast.dart';
import 'package:example/main.dart';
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
}
