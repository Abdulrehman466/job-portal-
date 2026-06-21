import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_portal_app/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('rejects invalid email', () {
      expect(Validators.email('not-an-email'), isNotNull);
    });

    test('accepts valid email', () {
      expect(Validators.email('jane@example.com'), isNull);
    });

    test('rejects short password', () {
      expect(Validators.password('123'), isNotNull);
    });

    test('accepts password >= 6 chars', () {
      expect(Validators.password('secret1'), isNull);
    });
  });

  testWidgets('Smoke test: MaterialApp builds without crashing', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: Scaffold(body: Text('JobPortal'))),
      ),
    );
    expect(find.text('JobPortal'), findsOneWidget);
  });
}
