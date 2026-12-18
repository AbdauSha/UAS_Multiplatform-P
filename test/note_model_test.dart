import 'package:flutter_test/flutter_test.dart';
import 'package:uas/models/note_model.dart';

void main() {
  group('Note persistence mapping', () {
    test('serializes category, favorite state, and image path for SQLite', () {
      final note = Note(
        id: 7,
        title: 'Catatan kuliah',
        content: 'Belajar Flutter',
        createdAt: '2026-12-17T10:30:00.000',
        imagePath: '/app/journal_photos/photo.jpg',
        category: 'Kuliah',
        isFavorite: true,
      );

      final map = note.toMap();

      expect(map['id'], 7);
      expect(map['category'], 'Kuliah');
      expect(map['isFavorite'], 1);
      expect(map['imagePath'], '/app/journal_photos/photo.jpg');
    });

    test(
      'reads notes created before category and favorite columns existed',
      () {
        final note = Note.fromMap({
          'id': 3,
          'title': 'Catatan lama',
          'content': 'Tetap terbaca setelah migrasi',
          'createdAt': '2025-01-01T08:00:00.000',
          'imagePath': null,
        });

        expect(note.category, 'Pribadi');
        expect(note.isFavorite, isFalse);
        expect(note.imagePath, isNull);
      },
    );
  });
}
