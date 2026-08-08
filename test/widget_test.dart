import 'package:flutter_test/flutter_test.dart';

import 'package:college_management_system/config/app.dart';

void main() {
  testWidgets('application opens on the branded splash screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CollegeApp());

    expect(find.text('College Management System'), findsOneWidget);
    expect(find.text('Your campus, connected.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
  });
}
