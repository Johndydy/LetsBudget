// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:grocery_to_go_flutter/main.dart';
import 'package:provider/provider.dart';
import 'package:grocery_to_go_flutter/providers/grocery_store.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => GroceryStore(),
        child: const GroceryApp(),
      ),
    );
    await tester.pumpAndSettle();
  });
}
