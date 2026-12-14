import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/services/study_planner_repository.dart';
import '../../../core/utils/planner_error_message.dart';
import '../../../models/subject.dart';
import 'subject_color_palette.dart';

class SubjectFormDialog extends StatefulWidget {
  const SubjectFormDialog({
    required this.repository,
    required this.userId,
    this.subject,
    super.key,
  });

  final StudyPlannerRepository repository;
  final String userId;
  final Subject? subject;

  @override
  State<SubjectFormDialog> createState() => _SubjectFormDialogState();
}

class _SubjectFormDialogState extends State<SubjectFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _codeController;
  late final TextEditingController _descriptionController;
  late int _selectedColorValue;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final subject = widget.subject;
    _nameController = TextEditingController(text: subject?.name ?? '');
    _codeController = TextEditingController(text: subject?.code ?? '');
    _descriptionController = TextEditingController(
      text: subject?.description ?? '',
    );
    _selectedColorValue =
        subject?.colorValue ?? subjectColorPalette.first.toARGB32();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await widget.repository.saveSubject(
        Subject(
          id: widget.subject?.id ?? '',
          uid: widget.userId,
          name: _nameController.text.trim(),
          code: _codeController.text.trim(),
          description: _descriptionController.text.trim(),
          colorValue: _selectedColorValue,
          createdAt: widget.subject?.createdAt,
        ),
      );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() => _errorMessage = PlannerErrorMessage.from(error));
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.subject != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit subject' : 'Add subject'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 100,
                  decoration: const InputDecoration(
                    labelText: 'Subject name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Enter a subject name.'
                      : null,
                ),
                const SizedBox(height: AppSpacing.medium),
                TextFormField(
                  controller: _codeController,
                  textCapitalization: TextCapitalization.characters,
                  maxLength: 32,
                  decoration: const InputDecoration(
                    labelText: 'Subject code (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.medium),
                TextFormField(
                  controller: _descriptionController,
                  maxLength: 1000,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.medium),
                Text(
                  'Choose a color',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.small),
                Wrap(
                  spacing: AppSpacing.small,
                  children: [
                    for (
                      var index = 0;
                      index < subjectColorPalette.length;
                      index++
                    )
                      _ColorOption(
                        color: subjectColorPalette[index],
                        label: _subjectColorName(index),
                        isSelected:
                            _selectedColorValue ==
                            subjectColorPalette[index].toARGB32(),
                        onSelected: () => setState(
                          () => _selectedColorValue = subjectColorPalette[index]
                              .toARGB32(),
                        ),
                      ),
                  ],
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.medium),
                  Text(
                    _errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(isEditing ? 'Save changes' : 'Add subject'),
        ),
      ],
    );
  }
}

class _ColorOption extends StatelessWidget {
  const _ColorOption({
    required this.color,
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  final Color color;
  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: isSelected,
        label: '$label subject color',
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onSelected,
          child: Container(
            width: 38,
            height: 38,
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outline,
                width: isSelected ? 3 : 1,
              ),
            ),
            child: isSelected
                ? const Icon(Icons.check_rounded, size: 18)
                : null,
          ),
        ),
      ),
    );
  }
}

String _subjectColorName(int index) => switch (index) {
  0 => 'Sage',
  1 => 'Soft sage',
  2 => 'Butter cream',
  3 => 'Warm yellow',
  4 => 'Eucalyptus',
  _ => 'Sand',
};
