import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app4_notes_app/main.dart';
import 'package:app4_notes_app/services/note_storage.dart';

Future<void> addTitle(WidgetTester tester, String title) async {
  await tester.tap(find.text('New Note'));
  await tester.pumpAndSettle();
  await tester.enterText(find.widgetWithText(TextFormField, 'Title'), title);
  await tester.pumpAndSettle();
}

void main() {
  test('a damaged entry is skipped and backed up', () async {
    const raw = '[{"id":"1","title":"Keep","isPinned":true},{"id":5},"bad"]';
    SharedPreferences.setMockInitialValues({NoteStorage.key: raw});

    final notes = await NoteStorage.load();
    expect(notes.single.title, 'Keep');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(NoteStorage.backupKey), raw);

    expect(await NoteStorage.save(notes), isTrue);
    expect((await NoteStorage.load()).single.isPinned, isTrue);
  });

  testWidgets('add, delete, undo and search at 360px', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await addTitle(tester, 'Buy data');
    await tester.ensureVisible(find.text('Save Note'));
    await tester.tap(find.text('Save Note'));
    await tester.pumpAndSettle();
    expect(find.text('Buy data'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete note'));
    await tester.pumpAndSettle();
    expect(find.text('Buy data'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Buy data'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'ZZZ');
    await tester.pumpAndSettle();
    expect(find.text('No notes match "ZZZ".'), findsOneWidget);
  });

  testWidgets('back asks before discarding', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await addTitle(tester, 'Draft');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);

    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Draft'), findsNothing);
    expect(find.text('New Note'), findsOneWidget);
  });
}
