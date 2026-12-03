import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:protokol_toba/main.dart';

void main() {
  testWidgets('PROKIMPA TOBA Smoke Test', (WidgetTester tester) async {
    // Build our app and trigger a frame menggunakan const
    await tester.pumpWidget(const MyApp());

    // Verify that the login screen title is displayed.
    expect(find.text('PROKIMPA TOBA'), findsOneWidget);
  });
}