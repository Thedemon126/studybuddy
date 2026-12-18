import 'package:material_ui/material_ui.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';

/// List tile displaying a note's title, 2-line preview, and last-edited date.
class NoteTile extends StatelessWidget {
  const NoteTile({required this.note, required this.onTap, super.key});

  final Note note;
  final VoidCallback onTap;

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    final preview = note.content.trim();
    final date = note.updatedAt;
    return ListTile(
      title: Text(note.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (preview.isNotEmpty)
            Text(preview, maxLines: 2, overflow: TextOverflow.ellipsis),
          if (date != null) ...[
            const SizedBox(height: 4),
            Text(
              _formatDate(date),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
      isThreeLine: preview.isNotEmpty && date != null,
      onTap: onTap,
    );
  }
}
