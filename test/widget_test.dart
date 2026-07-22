import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:employee_hrms/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: HRMSApp()),
    );
    
    // Wait for initial flutter_animate timers to finish
    await tester.pumpAndSettle();
    
    expect(find.byType(MaterialApp), findsWidgets);
  });
}
