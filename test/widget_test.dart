import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:labmate/app.dart';

void main() {
  testWidgets('shows the splash screen on launch', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: LabMateApp()));

    expect(find.text('LabMate'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('replaces splash with welcome screen after startup delay', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: LabMateApp()));

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to LabMate'), findsOneWidget);
    expect(find.text('LabMate'), findsNothing);
  });

  testWidgets('continues into patient dashboard as guest without reopening splash', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: LabMateApp()));

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(find.text('Patient Dashboard'), findsOneWidget);
    expect(find.text('LabMate'), findsNothing);
  });
}
