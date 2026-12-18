import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/subjects/data/models/subject_model.dart';

void main() {
  group('SubjectModel', () {
    test('fromMap and toEntity convert Firestore data including Timestamp', () {
      final createdAt = DateTime.utc(2026, 3, 1, 10, 30);
      final model = SubjectModel.fromMap('sub-1', {
        'name': 'Networks',
        'colorValue': 0xFF2196F3,
        'createdAt': Timestamp.fromDate(createdAt),
      });

      final entity = model.toEntity();

      expect(entity.id, 'sub-1');
      expect(entity.name, 'Networks');
      expect(entity.colorValue, 0xFF2196F3);
      expect(entity.createdAt?.toUtc(), createdAt);
    });

    test('fromMap handles missing createdAt (pending server timestamp)', () {
      final model = SubjectModel.fromMap('sub-2', {
        'name': 'Algebra',
        'colorValue': 0xFF009688,
      });

      expect(model.createdAt, isNull);
    });

    test('toCreateMap writes name, colorValue, and server timestamp', () {
      final map = SubjectModel.toCreateMap(
        name: 'Physics',
        colorValue: 0xFF4CAF50,
      );

      expect(map['name'], 'Physics');
      expect(map['colorValue'], 0xFF4CAF50);
      expect(map['createdAt'], isA<FieldValue>());
    });

    test('toRenameMap writes only name', () {
      final map = SubjectModel.toRenameMap(name: 'Quantum Physics');

      expect(map, {'name': 'Quantum Physics'});
    });
  });
}
