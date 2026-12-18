import 'package:material_ui/material_ui.dart';
import 'package:studybuddy/features/subjects/domain/validators/subject_validators.dart';

/// Result returned when the user submits [SubjectFormSheet].
class SubjectFormResult {
  const SubjectFormResult({required this.name, required this.colorValue});

  final String name;
  final int colorValue;
}

/// Bottom sheet for creating a new subject or renaming an existing one.
class SubjectFormSheet extends StatefulWidget {
  const SubjectFormSheet({
    required this.title,
    required this.submitLabel,
    this.initialName = '',
    this.initialColorValue,
    this.showColorPicker = true,
    super.key,
  });

  final String title;
  final String submitLabel;
  final String initialName;
  final int? initialColorValue;
  final bool showColorPicker;

  /// Opens the sheet and returns the submitted values, or `null` if cancelled.
  static Future<SubjectFormResult?> show(
    BuildContext context, {
    required String title,
    required String submitLabel,
    String initialName = '',
    int? initialColorValue,
    bool showColorPicker = true,
  }) {
    return showModalBottomSheet<SubjectFormResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SubjectFormSheet(
        title: title,
        submitLabel: submitLabel,
        initialName: initialName,
        initialColorValue: initialColorValue,
        showColorPicker: showColorPicker,
      ),
    );
  }

  @override
  State<SubjectFormSheet> createState() => _SubjectFormSheetState();
}

class _SubjectFormSheetState extends State<SubjectFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late int _selectedColor;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _selectedColor =
        widget.initialColorValue ?? SubjectValidators.palette.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      SubjectFormResult(
        name: _nameController.text.trim(),
        colorValue: _selectedColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              autofocus: true,
              maxLength: SubjectValidators.maxNameLength,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              validator: (value) => SubjectValidators.validateName(value ?? ''),
              decoration: const InputDecoration(
                labelText: 'Subject name',
                border: OutlineInputBorder(),
              ),
            ),
            if (widget.showColorPicker) ...[
              const SizedBox(height: 12),
              _PalettePicker(
                selectedColor: _selectedColor,
                onSelected: (color) => setState(() => _selectedColor = color),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(onPressed: _submit, child: Text(widget.submitLabel)),
          ],
        ),
      ),
    );
  }
}

class _PalettePicker extends StatelessWidget {
  const _PalettePicker({required this.selectedColor, required this.onSelected});

  final int selectedColor;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final colorValue in SubjectValidators.palette)
          Semantics(
            label: 'Color ${colorValue.toRadixString(16)}',
            selected: colorValue == selectedColor,
            button: true,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => onSelected(colorValue),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Color(colorValue),
                  shape: BoxShape.circle,
                  border: colorValue == selectedColor
                      ? Border.all(
                          color: Theme.of(context).colorScheme.onSurface,
                          width: 3,
                        )
                      : null,
                ),
                child: colorValue == selectedColor
                    ? const Icon(Icons.check, color: Colors.white, size: 18)
                    : null,
              ),
            ),
          ),
      ],
    );
  }
}
