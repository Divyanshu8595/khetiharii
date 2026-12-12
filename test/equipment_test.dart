import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khetiharii/models/equipment_listing.dart';
import 'package:khetiharii/screens/equipment_screen.dart';

import '../tool/check_rentals.dart' as checks;

void main() {
  test('equipment validation and inclusive rental estimates', checks.main);

  testWidgets('cancel leaves no quote and a same-day selection shows the rate',
      (tester) async {
    final item = EquipmentListing.fromMap({
      'name': 'Rotavator',
      'dailyRupees': 500,
      'village': 'Rampur',
      'status': 'active',
      'contact': '+919000000000',
    })!;
    await tester.pumpWidget(MaterialApp(
      home: EquipmentScreen(listings: Stream.value([item])),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('₹500/day'), findsOneWidget);
    await tester.tap(find.text('Rotavator'));
    await tester.pumpAndSettle();
    expect(find.byType(DateRangePickerDialog), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Rotavator'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.tap(find.text('Rotavator'));
    await tester.pumpAndSettle();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    Navigator.pop(tester.element(find.byType(DateRangePickerDialog)),
        DateTimeRange(start: tomorrow, end: tomorrow));
    await tester.pumpAndSettle();
    expect(find.text('₹500 × 1 day = ₹500'), findsOneWidget);
    expect(find.byType(SelectableText), findsOneWidget);
  });
}
