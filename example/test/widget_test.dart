import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows a toast with the text style of a material_ui theme', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Show with two colors'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    final subtitle = find.text('With two colors');
    final context = tester.element(find.byType(ToastExampleScreen));
    final style = DefaultTextStyle.of(tester.element(subtitle)).style;
    expect(style, Theme.of(context).textTheme.bodyMedium);

    await tester.tap(subtitle);
    await tester.pumpAndSettle();
    expect(subtitle, findsNothing);
  });

  testWidgets('closes a toast from code', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Show until a task is done'));
    await tester.pumpAndSettle();
    expect(find.text('Uploading...'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Uploading...'), findsNothing);
  });
}
