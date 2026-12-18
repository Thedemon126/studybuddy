import 'package:equatable/equatable.dart';

/// A course or topic that owns notes.
class Subject extends Equatable {
  const Subject({
    required this.id,
    required this.name,
    required this.colorValue,
    this.createdAt,
  });

  final String id;
  final String name;
  final int colorValue;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, name, colorValue, createdAt];
}
