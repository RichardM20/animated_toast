import 'package:example/main.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows readable text on a custom background', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Show with two colors'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    final subtitle = find.text('With two colors');
    expect(tester.widget<Text>(subtitle).style?.color, Colors.white);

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
