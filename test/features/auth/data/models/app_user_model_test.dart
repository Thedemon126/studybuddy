import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/auth/data/models/app_user_model.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';

void main() {
  group('AppUserModel', () {
    test('fromMap and toEntity map fields accurately', () {
      final model = AppUserModel.fromMap('uid-1', {
        'email': 'alice@univ.edu',
        'displayName': 'Alice',
      });

      expect(
        model.toEntity(),
        const AppUser(
          id: 'uid-1',
          email: 'alice@univ.edu',
          displayName: 'Alice',
        ),
      );
    });

    test('fromMap defaults missing fields to empty strings', () {
      final model = AppUserModel.fromMap('uid-2', const {});

      expect(model.email, '');
      expect(model.displayName, '');
    });

    test('toCreateMap includes displayName, email, and serverTimestamp', () {
      const model = AppUserModel(
        id: 'uid-1',
        email: 'alice@univ.edu',
        displayName: 'Alice',
      );

      final map = model.toCreateMap();

      expect(map['displayName'], 'Alice');
      expect(map['email'], 'alice@univ.edu');
      expect(map['createdAt'], isA<FieldValue>());
    });

    test('toUpdateMap includes displayName only', () {
      const model = AppUserModel(
        id: 'uid-1',
        email: 'alice@univ.edu',
        displayName: 'Alice B.',
      );

      expect(model.toUpdateMap(), {'displayName': 'Alice B.'});
    });
  });
}
