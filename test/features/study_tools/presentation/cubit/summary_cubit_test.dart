import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/usecases/get_note.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';

class MockGetNote extends Mock implements GetNote {}

class MockSummarizeNote extends Mock implements SummarizeNote {}

void main() {
  late MockGetNote getNote;
  late MockSummarizeNote summarizeNote;

  const note = Note(
    id: 'n-1',
    subjectId: 'sub-1',
    title: 'TCP',
    content: 'Reliable transport',
  );
  final summarizedNote = Note(
    id: 'n-1',
    subjectId: 'sub-1',
    title: 'TCP',
    content: 'Reliable transport',
    summary: '- Reliable transport',
    summaryUpdatedAt: DateTime.utc(2026, 12, 20, 12),
    updatedAt: DateTime.utc(2026, 12, 20, 11),
  );

  setUp(() {
    getNote = MockGetNote();
    summarizeNote = MockSummarizeNote();
  });

  SummaryCubit buildCubit() => SummaryCubit(getNote, summarizeNote);

  blocTest<SummaryCubit, SummaryState>(
    'load emits [loading, success] with saved summary',
    build: () {
      when(() => getNote(subjectId: 'sub-1', noteId: 'n-1'))
          .thenAnswer((_) async => summarizedNote);
      return buildCubit();
    },
    act: (cubit) => cubit.load(subjectId: 'sub-1', noteId: 'n-1'),
    expect: () => [
      const SummaryState(status: SummaryStatus.loading),
      SummaryState(status: SummaryStatus.success, note: summarizedNote),
    ],
  );

  blocTest<SummaryCubit, SummaryState>(
    'generate emits [loading, success] and shows saved summary',
    build: () {
      when(() => summarizeNote(note))
          .thenAnswer((_) async => '- Reliable transport');
      when(() => getNote(subjectId: 'sub-1', noteId: 'n-1'))
          .thenAnswer((_) async => summarizedNote);
      return buildCubit();
    },
    seed: () => const SummaryState(status: SummaryStatus.success, note: note),
    act: (cubit) => cubit.generate(),
    expect: () => [
      const SummaryState(status: SummaryStatus.loading, note: note),
      SummaryState(status: SummaryStatus.success, note: summarizedNote),
    ],
  );

  blocTest<SummaryCubit, SummaryState>(
    'generate emits [loading, failure] when AiFailure is thrown',
    build: () {
      when(() => summarizeNote(note))
          .thenThrow(const AiFailure("AI couldn't generate this. Try again."));
      return buildCubit();
    },
    seed: () => const SummaryState(status: SummaryStatus.success, note: note),
    act: (cubit) => cubit.generate(),
    expect: () => const [
      SummaryState(status: SummaryStatus.loading, note: note),
      SummaryState(
        status: SummaryStatus.failure,
        note: note,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    ],
  );
}
