import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_yoga_mat/main.dart';

void main() {
  testWidgets('App starts and shows home page', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SmartYogaMatApp());

    // Verify that our app starts
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(MainAppScreen), findsOneWidget);
  });

  testWidgets('Bottom navigation has two items', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartYogaMatApp());

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Control'), findsOneWidget);
  });
}
