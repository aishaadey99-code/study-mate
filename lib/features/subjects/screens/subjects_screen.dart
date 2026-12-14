import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/services/study_planner_repository.dart';
import '../../../core/utils/planner_error_message.dart';
import '../../../models/subject.dart';
import '../../../shared/widgets/feature_page_header.dart';
import '../../../shared/widgets/planner_state_view.dart';
import '../widgets/subject_card.dart';
import '../widgets/subject_form_dialog.dart';

class SubjectsScreen extends StatefulWidget {
  const SubjectsScreen({
    required this.repository,
    required this.userId,
    super.key,
  });

  final StudyPlannerRepository repository;
  final String userId;

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  late final Stream<List<Subject>> _subjectsStream;

  @override
  void initState() {
    super.initState();
    _subjectsStream = widget.repository.watchSubjects();
  }

  Future<void> _showSubjectForm([Subject? subject]) async {
    await showDialog<void>(
      context: context,
      builder: (_) => SubjectFormDialog(
        repository: widget.repository,
        userId: widget.userId,
        subject: subject,
      ),
    );
  }

  Future<void> _deleteSubject(Subject subject) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete subject?'),
        content: Text(
          'Delete "${subject.name}"? Subjects with linked assignments cannot '
          'be deleted until those assignments are removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    try {
      await widget.repository.deleteSubject(subject.id);
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(PlannerErrorMessage.from(error))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Subject>>(
      stream: _subjectsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _SubjectsError(
            message: PlannerErrorMessage.from(snapshot.error!),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const PlannerLoadingView();
        }

        final subjects = snapshot.data ?? const <Subject>[];
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.large),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FeaturePageHeader(
                title: 'Subjects',
                description: 'Keep your courses organized in one place.',
                action: FilledButton.icon(
                  onPressed: () => _showSubjectForm(),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add subject'),
                ),
              ),
              if (subjects.isEmpty)
                PlannerMessageView(
                  icon: Icons.menu_book_outlined,
                  title: 'No subjects yet',
                  message:
                      'Add your first subject to start building your plan.',
                  action: FilledButton.icon(
                    onPressed: _showSubjectForm,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add a subject'),
                  ),
                )
              else
                ...subjects.map(
                  (subject) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.medium),
                    child: SubjectCard(
                      subject: subject,
                      onEdit: () => _showSubjectForm(subject),
                      onDelete: () => _deleteSubject(subject),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _SubjectsError extends StatelessWidget {
  const _SubjectsError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.large),
      child: PlannerMessageView(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load subjects',
        message: message,
      ),
    );
  }
}
