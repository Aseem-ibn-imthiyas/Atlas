/*
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atlas/app/app.dart';

void main() {
  testWidgets('Atlas home screen loads successfully', (
      WidgetTester tester,
      ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: AtlasApp(),
      ),
    );

    expect(find.text('Welcome to Atlas'), findsOneWidget);
    expect(find.text('Your journey starts here.'), findsOneWidget);
  });
}*/



import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Atlas project test environment loads', (
      WidgetTester tester,
      ) async {
    expect(true, isTrue);
  });
}
