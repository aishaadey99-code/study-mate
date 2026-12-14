import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../models/assignment.dart';

class AssignmentCard extends StatelessWidget {
  const AssignmentCard({
    required this.assignment,
    required this.subjectName,
    required this.isOverdue,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Assignment assignment;
  final String subjectName;
  final bool isOverdue;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final dueDate = localizations.formatMediumDate(assignment.dueAt);
    final priorityColor = switch (assignment.priority) {
      AssignmentPriority.low => AppColors.primarySage,
      AssignmentPriority.medium => AppColors.yellowAccent,
      AssignmentPriority.high => Theme.of(context).colorScheme.error,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 5,
              height: 68,
              decoration: BoxDecoration(
                color: isOverdue
                    ? Theme.of(context).colorScheme.error
                    : priorityColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: AppSpacing.medium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    assignment.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.small / 2),
                  Text(
                    subjectName,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.small),
                  Wrap(
                    spacing: AppSpacing.small,
                    runSpacing: AppSpacing.small / 2,
                    children: [
                      _InfoChip(
                        icon: Icons.calendar_today_outlined,
                        label: isOverdue ? 'Overdue · $dueDate' : dueDate,
                        color: isOverdue
                            ? Theme.of(context).colorScheme.error
                            : AppColors.darkText,
                      ),
                      _InfoChip(
                        icon: Icons.flag_outlined,
                        label: assignment.priority.label,
                        color: priorityColor,
                      ),
                      _InfoChip(
                        icon: Icons.check_circle_outline_rounded,
                        label: assignment.status.label,
                        color: AppColors.darkText,
                      ),
                    ],
                  ),
                  if (assignment.description.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.small),
                    Text(
                      assignment.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),
            PopupMenuButton<_AssignmentAction>(
              tooltip: 'Assignment actions',
              onSelected: (action) {
                switch (action) {
                  case _AssignmentAction.edit:
                    onEdit();
                  case _AssignmentAction.delete:
                    onDelete();
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: _AssignmentAction.edit,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.edit_outlined),
                    title: Text('Edit'),
                  ),
                ),
                PopupMenuItem(
                  value: _AssignmentAction.delete,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.delete_outline_rounded),
                    title: Text('Delete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.small,
        vertical: AppSpacing.small / 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: AppSpacing.small / 2),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

enum _AssignmentAction { edit, delete }
