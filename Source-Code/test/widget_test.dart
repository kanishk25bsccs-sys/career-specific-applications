import 'package:carrear_specific_applications/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App shows the career applications welcome screen', (tester) async {
    await tester.pumpWidget(const CareerApplicationsApp());

    expect(find.text('Carrear Specific Applications'), findsOneWidget);
    expect(find.text('Your career journey starts here'), findsOneWidget);
  });
}
