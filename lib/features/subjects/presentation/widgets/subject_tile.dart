import 'package:material_ui/material_ui.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';

/// List tile displaying a subject's color, name, and overflow actions.
class SubjectTile extends StatelessWidget {
  const SubjectTile({
    required this.subject,
    required this.onTap,
    required this.onRename,
    required this.onDelete,
    super.key,
  });

  final Subject subject;
  final VoidCallback onTap;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Color(subject.colorValue),
        radius: 14,
      ),
      title: Text(subject.name),
      onTap: onTap,
      trailing: PopupMenuButton<_SubjectAction>(
        tooltip: 'Subject options',
        onSelected: (action) {
          switch (action) {
            case _SubjectAction.rename:
              onRename();
            case _SubjectAction.delete:
              onDelete();
          }
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: _SubjectAction.rename, child: Text('Rename')),
          PopupMenuItem(value: _SubjectAction.delete, child: Text('Delete')),
        ],
      ),
    );
  }
}

enum _SubjectAction { rename, delete }
