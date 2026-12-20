import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/flashcards_tab.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/quiz_tab.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/summary_tab.dart';

class StudyHubPage extends StatelessWidget {
  const StudyHubPage({
    required this.subjectId,
    required this.noteId,
    super.key,
  });

  final String subjectId;
  final String noteId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              sl<SummaryCubit>()..load(subjectId: subjectId, noteId: noteId),
        ),
        BlocProvider(create: (_) => sl<QuizCubit>()),
        BlocProvider(create: (_) => sl<FlashcardsCubit>()),
      ],
      child: const _StudyHubView(),
    );
  }
}

class _StudyHubView extends StatelessWidget {
  const _StudyHubView();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: BlocBuilder<SummaryCubit, SummaryState>(
        builder: (context, state) {
          final note = state.note;
          final title = note?.title ?? 'Study';
          return Scaffold(
            appBar: AppBar(
              title: Text(title),
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'Summary'),
                  Tab(text: 'Quiz'),
                  Tab(text: 'Flashcards'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                const SummaryTab(),
                QuizTab(note: note),
                FlashcardsTab(note: note),
              ],
            ),
          );
        },
      ),
    );
  }
}
