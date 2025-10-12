// Basic Flutter widget test for Sistema de Medias
//
// Tests the main app initialization and basic navigation

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sistema_medias_flutter/main.dart';

void main() {
  testWidgets('App smoke test - should load without crashing', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SistemaMediasApp());

    // Verify that the app loads (this will pass if no exceptions are thrown)
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
