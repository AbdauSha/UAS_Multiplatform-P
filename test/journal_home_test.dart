import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uas/main.dart';
import 'package:uas/models/note_model.dart';

void main() {
  final notes = [
    Note(
      id: 1,
      title: 'Rencana akhir pekan',
      content: 'Jalan pagi dan membaca',
      createdAt: '2026-12-17T08:00:00.000',
      category: 'Pribadi',
    ),
    Note(
      id: 2,
      title: 'Catatan Flutter',
      content: 'Mencoba widget dan state',
      createdAt: '2026-12-17T09:00:00.000',
      category: 'Kuliah',
      isFavorite: true,
    ),
  ];

  Future<void> showJournal(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          isDarkMode: false,
          onThemeChanged: (_) async {},
          notesLoader: () async => notes,
          noteCreator: (_) async => 1,
          noteUpdater: (_) async => 1,
          noteDeleter: (_) async => 1,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('search filters notes by title and content', (tester) async {
    await showJournal(tester);

    expect(find.text('Rencana akhir pekan'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Catatan Flutter'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Catatan Flutter'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'widget');
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Catatan Flutter'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Catatan Flutter'), findsOneWidget);
    expect(find.text('Rencana akhir pekan'), findsNothing);
  });

  testWidgets('category filter shows only matching journal entries', (
    tester,
  ) async {
    await showJournal(tester);

    await tester.tap(find.widgetWithText(FilterChip, 'Kuliah'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Catatan Flutter'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Catatan Flutter'), findsOneWidget);
    expect(find.text('Rencana akhir pekan'), findsNothing);
  });
}
