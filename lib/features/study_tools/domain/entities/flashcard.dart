import 'package:equatable/equatable.dart';

/// One question/term and answer pair in a generated flashcard deck.
class Flashcard extends Equatable {
  const Flashcard({required this.front, required this.back});

  final String front;
  final String back;

  @override
  List<Object?> get props => [front, back];
}
