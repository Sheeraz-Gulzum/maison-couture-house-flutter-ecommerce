import 'package:flutter_test/flutter_test.dart';

import 'package:maison_couture/main.dart';

void main() {
  testWidgets('Maison Couture app loads the splash screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaisonCoutureApp());

    expect(find.text('MAISON'), findsOneWidget);
    expect(find.text('HAUTE COUTURE'), findsOneWidget);
  });
}
