import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_state.dart';
import 'package:studybuddy/features/notes/presentation/widgets/note_tile.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/presentation/widgets/subject_form_sheet.dart';

/// Displays all notes inside one subject (`/subjects/:subjectId`).
class SubjectNotesPage extends StatelessWidget {
  const SubjectNotesPage({
    required this.subjectId,
    this.initialSubject,
    super.key,
  });

  final String subjectId;
  final Subject? initialSubject;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<NotesCubit>()..start(subjectId, initialSubject: initialSubject),
      child: _SubjectNotesView(subjectId: subjectId),
    );
  }
}

class _SubjectNotesView extends StatelessWidget {
  const _SubjectNotesView({required this.subjectId});

  final String subjectId;

  Future<void> _renameSubject(BuildContext context, Subject? subject) async {
    final result = await SubjectFormSheet.show(
      context,
      title: 'Rename subject',
      submitLabel: 'Save',
      initialName: subject?.name ?? '',
      initialColorValue: subject?.colorValue,
      showColorPicker: false,
    );
    if (result == null || !context.mounted) return;
    await context.read<NotesCubit>().renameSubject(
      subjectId: subjectId,
      name: result.name,
    );
  }

  Future<void> _deleteSubject(
    BuildContext context, {
    required String subjectName,
    required int noteCount,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete subject'),
        content: Text('Delete $subjectName and its $noteCount notes?'),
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
    await context.read<NotesCubit>().deleteSubject(subjectId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NotesCubit, NotesState>(
      listener: (context, state) {
        if (state.status == NotesStatus.subjectDeleted) {
          context.pop();
        } else if (state.status == NotesStatus.failure &&
            state.hasLoaded &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        final subjectName = state.subject?.name ?? 'Notes';
        return Scaffold(
          appBar: AppBar(
            title: Text(subjectName),
            actions: [
              PopupMenuButton<_SubjectMenuAction>(
                tooltip: 'Subject options',
                onSelected: (action) {
                  switch (action) {
                    case _SubjectMenuAction.rename:
                      _renameSubject(context, state.subject);
                    case _SubjectMenuAction.delete:
                      _deleteSubject(
                        context,
                        subjectName: subjectName,
                        noteCount: state.notes.length,
                      );
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: _SubjectMenuAction.rename,
                    child: Text('Rename'),
                  ),
                  PopupMenuItem(
                    value: _SubjectMenuAction.delete,
                    child: Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => context.push('/subjects/$subjectId/notes/new'),
            icon: const Icon(Icons.add),
            label: const Text('New note'),
          ),
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, NotesState state) {
    if (state.status == NotesStatus.initial ||
        (state.status == NotesStatus.loading && !state.hasLoaded)) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == NotesStatus.failure && !state.hasLoaded) {
      return _NotesError(
        message: state.errorMessage ?? 'Unable to load notes.',
        onRetry: () => context.read<NotesCubit>().start(
          subjectId,
          initialSubject: state.subject,
        ),
      );
    }
    if (state.notes.isEmpty) {
      return _NotesEmpty(
        onCreate: () => context.push('/subjects/$subjectId/notes/new'),
      );
    }
    return ListView.separated(
      itemCount: state.notes.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final note = state.notes[index];
        return NoteTile(
          note: note,
          onTap: () => context.push('/subjects/$subjectId/notes/${note.id}'),
        );
      },
    );
  }
}

enum _SubjectMenuAction { rename, delete }

class _NotesEmpty extends StatelessWidget {
  const _NotesEmpty({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.note_outlined, size: 56),
            const SizedBox(height: 16),
            Text(
              'No notes yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onCreate, child: const Text('New note')),
          ],
        ),
      ),
    );
  }
}

class _NotesError extends StatelessWidget {
  const _NotesError({required this.message, required this.onRetry});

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
