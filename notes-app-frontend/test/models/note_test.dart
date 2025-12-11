import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/models/note.dart';

void main() {
  group('Note Model Tests', () {
    test('Note creation with all fields', () {
      final note = Note(
        id: 1,
        title: 'Test Note',
        description: 'This is a test note',
        colorTag: 'Yellow',
        imageBase64: null,
        createdAt: '2025-12-11T10:00:00',
        updatedAt: '2025-12-11T10:00:00',
      );

      expect(note.id, 1);
      expect(note.title, 'Test Note');
      expect(note.description, 'This is a test note');
      expect(note.colorTag, 'Yellow');
    });

    test('Note.fromJson creates note from JSON', () {
      final json = {
        'id': 1,
        'title': 'JSON Note',
        'description': 'From JSON',
        'colorTag': 'Blue',
        'imageBase64': null,
        'createdAt': '2025-12-11T10:00:00',
        'updatedAt': '2025-12-11T10:00:00',
      };

      final note = Note.fromJson(json);

      expect(note.id, 1);
      expect(note.title, 'JSON Note');
      expect(note.colorTag, 'Blue');
    });

    test('Note.toJson converts note to JSON', () {
      final note = Note(
        id: 1,
        title: 'Test',
        description: 'Description',
        colorTag: 'Green',
        imageBase64: null,
        createdAt: '2025-12-11T10:00:00',
        updatedAt: '2025-12-11T10:00:00',
      );

      final json = note.toJson();

      expect(json['id'], 1);
      expect(json['title'], 'Test');
      expect(json['colorTag'], 'Green');
    });
  });
}
