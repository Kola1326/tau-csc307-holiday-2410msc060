import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app3_expense_tracker/main.dart';
import 'package:app3_expense_tracker/utils/formatters.dart';

void main() {
  test('amount parsing and formatting', () {
    expect(parseAmount('1,500.5'), 150050);
    for (final bad in ['', '0', '-5', 'NaN', 'Infinity', '1,50', '1.234']) {
      expect(parseAmount(bad), isNull, reason: bad);
    }
    expect(formatMoney(150000000), '₦1,500,000.00');
    expect(formatMoney(-5), '-₦0.05');
  });

  testWidgets('add, delete and undo at 360px', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'Lunch',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount'),
      '1,500',
    );
    await tester.ensureVisible(find.text('Save Transaction'));
    await tester.tap(find.text('Save Transaction'));
    await tester.pumpAndSettle();
    expect(find.text('-₦1,500.00'), findsOneWidget);

    final delete = find.byTooltip('Delete transaction');
    await tester.ensureVisible(delete);
    await tester.tap(delete);
    await tester.pumpAndSettle();
    expect(find.text('Lunch'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Lunch'), findsOneWidget);
  });
}
