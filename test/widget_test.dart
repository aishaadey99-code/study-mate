// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';

import 'package:study_mate/app.dart';

void main() {
  testWidgets('shows the Study Mate welcome screen', (tester) async {
    await tester.pumpWidget(const StudyMateApp());

    expect(find.text('Study Mate'), findsOneWidget);
    expect(find.text('A calmer way to\nplan your studies.'), findsOneWidget);
    expect(find.text('Plan with intention'), findsOneWidget);
  });

  testWidgets('welcome screen adapts to a narrow viewport', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const StudyMateApp());
    await tester.pumpAndSettle();

    expect(find.text('Study Mate'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
