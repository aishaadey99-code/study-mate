import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../models/assignment.dart';

class UpcomingDeadlineTile extends StatelessWidget {
  const UpcomingDeadlineTile({
    required this.assignment,
    required this.subjectName,
    required this.isOverdue,
    super.key,
  });

  final Assignment assignment;
  final String subjectName;
  final bool isOverdue;

  @override
  Widget build(BuildContext context) {
    final dueDate = MaterialLocalizations.of(context)
        .formatMediumDate(assignment.dueAt);
    final dateColor = isOverdue
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isOverdue
                  ? Theme.of(context).colorScheme.error.withValues(alpha: 0.12)
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isOverdue
                  ? Icons.warning_amber_rounded
                  : Icons.event_note_rounded,
              color: dateColor,
            ),
          ),
          const SizedBox(width: AppSpacing.medium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  assignment.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  subjectName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.small),
          Text(
            isOverdue ? 'Overdue' : dueDate,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: dateColor,
              fontWeight: isOverdue ? FontWeight.w600 : null,
            ),
          ),
        ],
      ),
    );
  }
}
