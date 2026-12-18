import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/router/app_router.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';
import 'package:studybuddy/features/subjects/presentation/widgets/subject_form_sheet.dart';
import 'package:studybuddy/features/subjects/presentation/widgets/subject_tile.dart';

/// Home screen displaying the current user's subjects (`/subjects`).
class SubjectsPage extends StatelessWidget {
  const SubjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SubjectsCubit>()..start(),
      child: const _SubjectsView(),
    );
  }
}

class _SubjectsView extends StatelessWidget {
  const _SubjectsView();

  Future<void> _createSubject(BuildContext context) async {
    final result = await SubjectFormSheet.show(
      context,
      title: 'New subject',
      submitLabel: 'Create',
    );
    if (result == null || !context.mounted) return;
    await context.read<SubjectsCubit>().createSubject(
      name: result.name,
      colorValue: result.colorValue,
    );
  }

  Future<void> _renameSubject(BuildContext context, Subject subject) async {
    final result = await SubjectFormSheet.show(
      context,
      title: 'Rename subject',
      submitLabel: 'Save',
      initialName: subject.name,
      initialColorValue: subject.colorValue,
      showColorPicker: false,
    );
    if (result == null || !context.mounted) return;
    await context.read<SubjectsCubit>().renameSubject(
      subjectId: subject.id,
      name: result.name,
    );
  }

  Future<void> _deleteSubject(BuildContext context, Subject subject) async {
    final cubit = context.read<SubjectsCubit>();
    final noteCount = await cubit.countNotes(subject.id);
    if (!context.mounted) return;

    final message = noteCount == null
        ? 'Delete ${subject.name} and its notes?'
        : 'Delete ${subject.name} and its $noteCount notes?';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete subject'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await cubit.deleteSubject(subject.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subjects'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.push(AppRoutes.profile),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createSubject(context),
        icon: const Icon(Icons.add),
        label: const Text('New subject'),
      ),
      body: BlocConsumer<SubjectsCubit, SubjectsState>(
        listener: (context, state) {
          if (state.status == SubjectsStatus.failure &&
              state.hasLoaded &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          if (state.status == SubjectsStatus.initial ||
              (state.status == SubjectsStatus.loading && !state.hasLoaded)) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == SubjectsStatus.failure && !state.hasLoaded) {
            return _SubjectsError(
              message: state.errorMessage ?? 'Unable to load subjects.',
              onRetry: () => context.read<SubjectsCubit>().start(),
            );
          }
          if (state.subjects.isEmpty) {
            return _SubjectsEmpty(onCreate: () => _createSubject(context));
          }
          return ListView.separated(
            itemCount: state.subjects.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final subject = state.subjects[index];
              return SubjectTile(
                subject: subject,
                onTap: () =>
                    context.push('/subjects/${subject.id}', extra: subject),
                onRename: () => _renameSubject(context, subject),
                onDelete: () => _deleteSubject(context, subject),
              );
            },
          );
        },
      ),
    );
  }
}

class _SubjectsEmpty extends StatelessWidget {
  const _SubjectsEmpty({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.menu_book_outlined, size: 56),
            const SizedBox(height: 16),
            Text(
              'No subjects yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onCreate,
              child: const Text('Create your first subject'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectsError extends StatelessWidget {
  const _SubjectsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
