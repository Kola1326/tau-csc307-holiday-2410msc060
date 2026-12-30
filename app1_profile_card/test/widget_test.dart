import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app1_profile_card/data/student_data.dart';
import 'package:app1_profile_card/main.dart';

void main() {
  test('initials come from the first and last names', () {
    expect(kProfile.initials, 'IK');
  });

  testWidgets('theme and copy work at 360px with large text', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    // Stand in for the device clipboard.
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await tester.pumpWidget(const MyApp());
    expect(find.text('Ibraheem Kolade'), findsOneWidget);
    expect(find.text('24/10MSC060'), findsOneWidget);

    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Switch to light mode'), findsOneWidget);

    await tester.ensureVisible(find.text('kola1326'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('kola1326'));
    await tester.pumpAndSettle();
    expect(copied, 'kola1326');
    expect(find.text('GitHub copied'), findsOneWidget);
  });
}
