import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/summary_tab.dart';

class MockSummaryCubit extends MockCubit<SummaryState>
    implements SummaryCubit {}

void main() {
  late MockSummaryCubit cubit;

  setUp(() {
    cubit = MockSummaryCubit();
    when(() => cubit.generate()).thenAnswer((_) async {});
  });

  Widget buildSubject() => BlocProvider<SummaryCubit>.value(
    value: cubit,
    child: const MaterialApp(home: Scaffold(body: SummaryTab())),
  );

  testWidgets('shows disabled Generate and hint for a short note', (
    tester,
  ) async {
    const note = Note(
      id: 'n-1',
      subjectId: 'sub-1',
      title: 'Short',
      content: 'Too short',
    );
    whenListen(
      cubit,
      const Stream<SummaryState>.empty(),
      initialState: const SummaryState(
        status: SummaryStatus.success,
        note: note,
      ),
    );

    await tester.pumpWidget(buildSubject());

    expect(find.text(SummaryTab.shortNoteHint), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Generate summary'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('shows saved summary, date and stale note banner', (
    tester,
  ) async {
    final note = Note(
      id: 'n-1',
      subjectId: 'sub-1',
      title: 'Long',
      content: 'x' * 250,
      summary: '- Point one',
      summaryUpdatedAt: DateTime.utc(2026, 12, 19),
      updatedAt: DateTime.utc(2026, 12, 20),
    );
    whenListen(
      cubit,
      const Stream<SummaryState>.empty(),
      initialState: SummaryState(status: SummaryStatus.success, note: note),
    );

    await tester.pumpWidget(buildSubject());

    expect(find.text('- Point one'), findsOneWidget);
    expect(find.textContaining('Summary ·'), findsOneWidget);
    expect(find.text('Your note changed since this summary'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Regenerate'), findsOneWidget);
  });

  testWidgets('shows error and Retry when generation fails', (tester) async {
    final note = Note(
      id: 'n-1',
      subjectId: 'sub-1',
      title: 'Long',
      content: 'x' * 250,
    );
    whenListen(
      cubit,
      const Stream<SummaryState>.empty(),
      initialState: SummaryState(
        status: SummaryStatus.failure,
        note: note,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    );

    await tester.pumpWidget(buildSubject());

    expect(find.text("AI couldn't generate this. Try again."), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);
  });

  testWidgets('shows Retry when regenerating a saved summary fails', (
    tester,
  ) async {
    final note = Note(
      id: 'n-1',
      subjectId: 'sub-1',
      title: 'Long',
      content: 'x' * 250,
      summary: '- Point one',
      summaryUpdatedAt: DateTime.utc(2026, 12, 19),
      updatedAt: DateTime.utc(2026, 12, 18),
    );
    whenListen(
      cubit,
      const Stream<SummaryState>.empty(),
      initialState: SummaryState(
        status: SummaryStatus.failure,
        note: note,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    );

    await tester.pumpWidget(buildSubject());

    expect(find.text("AI couldn't generate this. Try again."), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Regenerate'), findsOneWidget);
  });
}
