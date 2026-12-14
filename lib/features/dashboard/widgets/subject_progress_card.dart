import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../models/assignment.dart';
import '../../../models/subject.dart';

class SubjectProgressCard extends StatelessWidget {
  const SubjectProgressCard({
    required this.subjects,
    required this.assignments,
    super.key,
  });

  final List<Subject> subjects;
  final List<Assignment> assignments;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Progress by subject',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.medium),
            if (subjects.isEmpty)
              Text(
                'Add a subject to start tracking assignment progress.',
                style: Theme.of(context).textTheme.bodyMedium,
              )
            else
              ...subjects.map((subject) {
                final subjectAssignments = assignments
                    .where((assignment) => assignment.subjectId == subject.id)
                    .toList();
                final completed = subjectAssignments
                    .where(
                      (assignment) =>
                          assignment.status == AssignmentStatus.completed,
                    )
                    .length;
                final total = subjectAssignments.length;
                final progress = total == 0 ? 0.0 : completed / total;
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.medium),
                  child: _SubjectProgressRow(
                    subject: subject,
                    completed: completed,
                    total: total,
                    progress: progress,
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _SubjectProgressRow extends StatelessWidget {
  const _SubjectProgressRow({
    required this.subject,
    required this.completed,
    required this.total,
    required this.progress,
  });

  final Subject subject;
  final int completed;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final subjectColor = Color(subject.colorValue);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: subjectColor,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borders),
              ),
            ),
            const SizedBox(width: AppSpacing.small),
            Expanded(
              child: Text(
                subject.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            Text('$completed of $total'),
            const SizedBox(width: AppSpacing.small),
            Text('${(progress * 100).round()}%'),
          ],
        ),
        const SizedBox(height: AppSpacing.small),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: AppColors.lightSage,
            color: AppColors.primarySage,
          ),
        ),
      ],
    );
  }
}
