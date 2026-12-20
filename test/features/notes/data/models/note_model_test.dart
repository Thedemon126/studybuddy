import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/notes/data/models/note_model.dart';

void main() {
  group('NoteModel', () {
    test('fromMap and toEntity convert Firestore data including summary', () {
      final updatedAt = DateTime.utc(2026, 3, 2, 14, 0);
      final summaryUpdatedAt = DateTime.utc(2026, 3, 2, 13, 0);
      final model = NoteModel.fromMap('n-1', 'sub-1', {
        'title': 'TCP',
        'content': 'Reliable transport',
        'summary': 'Short summary',
        'summaryUpdatedAt': Timestamp.fromDate(summaryUpdatedAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      });

      final entity = model.toEntity();

      expect(entity.id, 'n-1');
      expect(entity.subjectId, 'sub-1');
      expect(entity.title, 'TCP');
      expect(entity.content, 'Reliable transport');
      expect(entity.summary, 'Short summary');
      expect(entity.summaryUpdatedAt?.toUtc(), summaryUpdatedAt);
      expect(entity.updatedAt?.toUtc(), updatedAt);
    });

    test('fromMap handles null summary and missing updatedAt', () {
      final model = NoteModel.fromMap('n-2', 'sub-1', {
        'title': 'UDP',
        'content': 'Unreliable transport',
      });

      expect(model.summary, isNull);
      expect(model.updatedAt, isNull);
    });

    test('toCreateMap sets title, content, createdAt, and updatedAt', () {
      final map = NoteModel.toCreateMap(title: 'DNS', content: 'Name system');

      expect(map['title'], 'DNS');
      expect(map['content'], 'Name system');
      expect(map['createdAt'], isA<FieldValue>());
      expect(map['updatedAt'], isA<FieldValue>());
    });

    test('toUpdateMap preserves summary and createdAt fields', () {
      final map = NoteModel.toUpdateMap(title: 'DNS v2', content: 'Updated');

      expect(map.keys, containsAll(['title', 'content', 'updatedAt']));
      expect(map.containsKey('createdAt'), isFalse);
      expect(map.containsKey('summary'), isFalse);
      expect(map.containsKey('summaryUpdatedAt'), isFalse);
      expect(map['updatedAt'], isA<FieldValue>());
    });

    test('toSummaryUpdateMap writes summary and summaryUpdatedAt', () {
      final map = NoteModel.toSummaryUpdateMap(summary: '- Short summary');

      expect(map['summary'], '- Short summary');
      expect(map['summaryUpdatedAt'], isA<FieldValue>());
      expect(map.containsKey('title'), isFalse);
      expect(map.containsKey('content'), isFalse);
      expect(map.containsKey('createdAt'), isFalse);
      expect(map.containsKey('updatedAt'), isFalse);
    });
  });
}
