import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';
import 'package:studybuddy/features/subjects/presentation/pages/subjects_page.dart';

class MockSubjectsCubit extends MockCubit<SubjectsState>
    implements SubjectsCubit {}

void main() {
  late MockSubjectsCubit cubit;

  setUp(() async {
    await sl.reset();
    cubit = MockSubjectsCubit();
    when(() => cubit.start()).thenAnswer((_) async {});
    sl.registerFactory<SubjectsCubit>(() => cubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  Widget buildApp() => const MaterialApp(home: SubjectsPage());

  testWidgets('renders loading indicator when loading', (tester) async {
    whenListen(
      cubit,
      const Stream<SubjectsState>.empty(),
      initialState: const SubjectsState(status: SubjectsStatus.loading),
    );

    await tester.pumpWidget(buildApp());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders empty state with Create your first subject button', (
    tester,
  ) async {
    whenListen(
      cubit,
      const Stream<SubjectsState>.empty(),
      initialState: const SubjectsState(
        status: SubjectsStatus.success,
        subjects: [],
        hasLoaded: true,
      ),
    );

    await tester.pumpWidget(buildApp());

    expect(
      find.widgetWithText(FilledButton, 'Create your first subject'),
      findsOneWidget,
    );
  });

  testWidgets('renders error message and retry button on initial failure', (
    tester,
  ) async {
    whenListen(
      cubit,
      const Stream<SubjectsState>.empty(),
      initialState: const SubjectsState(
        status: SubjectsStatus.failure,
        errorMessage: 'No connection.',
      ),
    );

    await tester.pumpWidget(buildApp());

    expect(find.text('No connection.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);
  });

  testWidgets('renders list of subjects when loaded', (tester) async {
    const subjects = [
      Subject(id: '1', name: 'Networks', colorValue: 0xFF3F51B5),
      Subject(id: '2', name: 'Algebra', colorValue: 0xFF009688),
    ];
    whenListen(
      cubit,
      const Stream<SubjectsState>.empty(),
      initialState: const SubjectsState(
        status: SubjectsStatus.success,
        subjects: subjects,
        hasLoaded: true,
      ),
    );

    await tester.pumpWidget(buildApp());

    expect(find.text('Networks'), findsOneWidget);
    expect(find.text('Algebra'), findsOneWidget);
  });
}
