import 'package:carrear_specific_applications/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App shows its green Material 3 theme and five destinations', (
    tester,
  ) async {
    await tester.pumpWidget(const CareerApplicationsApp());

    expect(find.text('Make your next move a confident one.'), findsOneWidget);
    expect(find.bySemanticsLabel('Career growth logo'), findsWidgets);

    for (final label in [
      'Home',
      'Certificates',
      'Explore',
      'Profile',
      'Settings',
    ]) {
      expect(find.text(label), findsOneWidget);
    }

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.useMaterial3, isTrue);
  });

  testWidgets('Bottom navigation changes the visible section', (tester) async {
    await tester.pumpWidget(const CareerApplicationsApp());

    await tester.tap(find.text('Certificates'));
    await tester.pumpAndSettle();
    expect(
      find.text('Certificates you earn or add will appear here.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(
      find.text('Discover career paths, skills, and opportunities.'),
      findsOneWidget,
    );
  });
}
