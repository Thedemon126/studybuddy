import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/notes/domain/validators/note_validators.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_state.dart';

/// Creates a new note or edits an existing one.
class NoteEditorPage extends StatelessWidget {
  const NoteEditorPage({required this.subjectId, this.noteId, super.key});

  final String subjectId;
  final String? noteId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<NoteEditorCubit>()..start(subjectId: subjectId, noteId: noteId),
      child: _NoteEditorView(subjectId: subjectId, noteId: noteId),
    );
  }
}

class _NoteEditorView extends StatefulWidget {
  const _NoteEditorView({required this.subjectId, this.noteId});

  final String subjectId;
  final String? noteId;

  @override
  State<_NoteEditorView> createState() => _NoteEditorViewState();
}

class _NoteEditorViewState extends State<_NoteEditorView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  bool _seeded = false;

  bool get _isEditing => widget.noteId != null;

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_handleTextChanged);
    _contentController.addListener(_handleTextChanged);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    context.read<NoteEditorCubit>().onChanged(
      title: _titleController.text,
      content: _contentController.text,
    );
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<NoteEditorCubit>().save(
      subjectId: widget.subjectId,
      noteId: widget.noteId,
      title: _titleController.text,
      content: _contentController.text,
    );
  }

  Future<void> _confirmDelete() async {
    final noteId = widget.noteId;
    if (noteId == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete note'),
        content: const Text('Delete this note?'),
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
    if (confirmed != true || !mounted) return;
    await context.read<NoteEditorCubit>().delete(
      subjectId: widget.subjectId,
      noteId: noteId,
    );
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('You have unsaved changes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NoteEditorCubit, NoteEditorState>(
      listener: (context, state) {
        if (state.status == NoteEditorStatus.ready &&
            state.note != null &&
            !_seeded) {
          _seeded = true;
          _titleController.text = state.note!.title;
          _contentController.text = state.note!.content;
        }
        if (state.status == NoteEditorStatus.saved ||
            state.status == NoteEditorStatus.deleted) {
          context.pop();
        } else if (state.status == NoteEditorStatus.failure &&
            state.errorMessage != null &&
            (!_isEditing || _seeded)) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        final isSaving = state.status == NoteEditorStatus.saving;
        return PopScope(
          canPop:
              !state.isDirty ||
              state.status == NoteEditorStatus.saved ||
              state.status == NoteEditorStatus.deleted ||
              state.status == NoteEditorStatus.notFound,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _confirmDiscard();
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(_isEditing ? 'Edit note' : 'New note'),
              actions: [
                if (_isEditing &&
                    state.status != NoteEditorStatus.notFound &&
                    state.status != NoteEditorStatus.loading) ...[
                  IconButton(
                    tooltip: 'Study',
                    icon: const Icon(Icons.auto_awesome_outlined),
                    onPressed: isSaving
                        ? null
                        : () => context.push(
                            '/subjects/${widget.subjectId}/notes/${widget.noteId}/study',
                          ),
                  ),
                  IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: isSaving ? null : _confirmDelete,
                  ),
                ],
                TextButton(
                  onPressed:
                      isSaving ||
                          state.status == NoteEditorStatus.loading ||
                          state.status == NoteEditorStatus.notFound
                      ? null
                      : _save,
                  child: isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save'),
                ),
              ],
            ),
            body: _buildBody(context, state),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, NoteEditorState state) {
    if (state.status == NoteEditorStatus.initial ||
        state.status == NoteEditorStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == NoteEditorStatus.notFound) {
      return _EditorMessage(
        message: state.errorMessage ?? 'This note was deleted',
        actionLabel: 'Back to notes',
        onAction: () => context.pop(),
      );
    }
    if (state.status == NoteEditorStatus.failure && _isEditing && !_seeded) {
      return _EditorMessage(
        message: state.errorMessage ?? 'Unable to load note.',
        actionLabel: 'Retry',
        onAction: () => context.read<NoteEditorCubit>().start(
          subjectId: widget.subjectId,
          noteId: widget.noteId,
        ),
      );
    }

    return _NoteEditorForm(
      formKey: _formKey,
      titleController: _titleController,
      contentController: _contentController,
      enabled: state.status != NoteEditorStatus.saving,
    );
  }
}

class _NoteEditorForm extends StatelessWidget {
  const _NoteEditorForm({
    required this.formKey,
    required this.titleController,
    required this.contentController,
    required this.enabled,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController titleController;
  final TextEditingController contentController;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                controller: titleController,
                enabled: enabled,
                maxLength: NoteValidators.maxTitleLength,
                textInputAction: TextInputAction.next,
                validator: (value) => NoteValidators.validateTitle(value ?? ''),
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TextFormField(
                  controller: contentController,
                  enabled: enabled,
                  expands: true,
                  maxLines: null,
                  minLines: null,
                  maxLength: NoteValidators.maxContentLength,
                  textAlignVertical: TextAlignVertical.top,
                  validator: (value) =>
                      NoteValidators.validateContent(value ?? ''),
                  decoration: const InputDecoration(
                    labelText: 'Content',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditorMessage extends StatelessWidget {
  const _EditorMessage({
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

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
            FilledButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}
