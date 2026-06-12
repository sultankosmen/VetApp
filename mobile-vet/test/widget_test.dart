import 'package:flutter_test/flutter_test.dart';

import 'package:vet_app/app.dart';

void main() {
  testWidgets('VetAPP loads dashboard shell', (WidgetTester tester) async {
    await tester.pumpWidget(const VetApp());
    await tester.pump();

    expect(find.text('VetAPP'), findsWidgets);
  });
}
