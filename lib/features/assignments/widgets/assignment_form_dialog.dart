import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/services/study_planner_repository.dart';
import '../../../core/utils/planner_error_message.dart';
import '../../../models/assignment.dart';
import '../../../models/subject.dart';

class AssignmentFormDialog extends StatefulWidget {
  const AssignmentFormDialog({
    required this.repository,
    required this.userId,
    required this.subjects,
    this.assignment,
    super.key,
  });

  final StudyPlannerRepository repository;
  final String userId;
  final List<Subject> subjects;
  final Assignment? assignment;

  @override
  State<AssignmentFormDialog> createState() => _AssignmentFormDialogState();
}

class _AssignmentFormDialogState extends State<AssignmentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late String _subjectId;
  late DateTime _dueDate;
  late AssignmentPriority _priority;
  late AssignmentStatus _status;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final assignment = widget.assignment;
    _titleController = TextEditingController(text: assignment?.title ?? '');
    _descriptionController = TextEditingController(
      text: assignment?.description ?? '',
    );
    _subjectId = assignment?.subjectId ?? widget.subjects.firstOrNull?.id ?? '';
    _dueDate = _dateOnly(
      assignment?.dueAt ?? DateTime.now().add(const Duration(days: 1)),
    );
    _priority = assignment?.priority ?? AssignmentPriority.medium;
    _status = assignment?.status ?? AssignmentStatus.pending;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      currentDate: DateTime(now.year, now.month, now.day),
    );
    if (date != null) {
      setState(() => _dueDate = _dateOnly(date));
    }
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
      await widget.repository.saveAssignment(
        Assignment(
          id: widget.assignment?.id ?? '',
          uid: widget.userId,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          subjectId: _subjectId,
          dueAt: _dateOnly(_dueDate),
          priority: _priority,
          status: _status,
          createdAt: widget.assignment?.createdAt,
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
    final isEditing = widget.assignment != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit assignment' : 'Add assignment'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  autofocus: true,
                  maxLength: 160,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Assignment title',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Enter an assignment title.'
                      : null,
                ),
                const SizedBox(height: AppSpacing.medium),
                TextFormField(
                  controller: _descriptionController,
                  maxLength: 2000,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.medium),
                DropdownButtonFormField<String>(
                  initialValue: _subjectId,
                  decoration: const InputDecoration(
                    labelText: 'Subject',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final subject in widget.subjects)
                      DropdownMenuItem(
                        value: subject.id,
                        child: Text(
                          subject.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: _isSaving
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => _subjectId = value);
                          }
                        },
                  validator: (value) => value == null || value.isEmpty
                      ? 'Choose a subject.'
                      : null,
                ),
                const SizedBox(height: AppSpacing.medium),
                TextFormField(
                  key: ValueKey(_dueDate),
                  readOnly: true,
                  initialValue: MaterialLocalizations.of(context)
                      .formatMediumDate(_dueDate),
                  onTap: _isSaving ? null : _pickDueDate,
                  decoration: const InputDecoration(
                    labelText: 'Due date',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (_) => _dueDate.isBefore(DateTime(2000))
                      ? 'Choose a valid due date.'
                      : null,
                ),
                const SizedBox(height: AppSpacing.medium),
                DropdownButtonFormField<AssignmentPriority>(
                  initialValue: _priority,
                  decoration: const InputDecoration(
                    labelText: 'Priority',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final priority in AssignmentPriority.values)
                      DropdownMenuItem(
                        value: priority,
                        child: Text(priority.label),
                      ),
                  ],
                  onChanged: _isSaving
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => _priority = value);
                          }
                        },
                ),
                const SizedBox(height: AppSpacing.medium),
                DropdownButtonFormField<AssignmentStatus>(
                  initialValue: _status,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final status in AssignmentStatus.values)
                      DropdownMenuItem(
                        value: status,
                        child: Text(status.label),
                      ),
                  ],
                  onChanged: _isSaving
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => _status = value);
                          }
                        },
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
              : Text(isEditing ? 'Save changes' : 'Add assignment'),
        ),
      ],
    );
  }
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
