
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:field_test_evidence/main.dart';

void main() {
  testWidgets('FIELDTRACE app launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const FieldTestEvidenceApp());

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
