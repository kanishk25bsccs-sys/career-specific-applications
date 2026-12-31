import 'package:carrear_specific_applications/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App shows its green Material 3 theme and brand logo', (
    tester,
  ) async {
    await tester.pumpWidget(const CareerApplicationsApp());

    expect(find.text('Make your next move a confident one.'), findsOneWidget);
    expect(find.bySemanticsLabel('Career growth logo'), findsWidgets);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.useMaterial3, isTrue);
  });
}
