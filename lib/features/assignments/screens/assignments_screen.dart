import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/services/study_planner_repository.dart';
import '../../../core/utils/planner_error_message.dart';
import '../../../models/assignment.dart';
import '../../../models/subject.dart';
import '../../../shared/widgets/feature_page_header.dart';
import '../../../shared/widgets/planner_state_view.dart';
import '../widgets/assignment_card.dart';
import '../widgets/assignment_form_dialog.dart';

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({
    required this.repository,
    required this.userId,
    required this.onGoToSubjects,
    super.key,
  });

  final StudyPlannerRepository repository;
  final String userId;
  final VoidCallback onGoToSubjects;

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  late final Stream<List<Subject>> _subjectsStream;
  late final Stream<List<Assignment>> _assignmentsStream;
  _AssignmentFilter _filter = _AssignmentFilter.all;
  _AssignmentSort _sort = _AssignmentSort.dueDate;

  @override
  void initState() {
    super.initState();
    _subjectsStream = widget.repository.watchSubjects();
    _assignmentsStream = widget.repository.watchAssignments();
  }

  Future<void> _showAssignmentForm(
    List<Subject> subjects, [
    Assignment? assignment,
  ]) async {
    if (subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add a subject before creating assignments.'),
        ),
      );
      widget.onGoToSubjects();
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (_) => AssignmentFormDialog(
        repository: widget.repository,
        userId: widget.userId,
        subjects: subjects,
        assignment: assignment,
      ),
    );
  }

  Future<void> _deleteAssignment(Assignment assignment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete assignment?'),
        content: Text('Delete "${assignment.title}"? This cannot be undone.'),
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
      await widget.repository.deleteAssignment(assignment.id);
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
      builder: (context, subjectSnapshot) {
        if (subjectSnapshot.hasError) {
          return _AssignmentsError(
            message: PlannerErrorMessage.from(subjectSnapshot.error!),
          );
        }
        if (subjectSnapshot.connectionState == ConnectionState.waiting &&
            !subjectSnapshot.hasData) {
          return const PlannerLoadingView();
        }

        final subjects = subjectSnapshot.data ?? const <Subject>[];
        final subjectNames = {
          for (final subject in subjects) subject.id: subject.name,
        };
        return StreamBuilder<List<Assignment>>(
          stream: _assignmentsStream,
          builder: (context, assignmentSnapshot) {
            if (assignmentSnapshot.hasError) {
              return _AssignmentsError(
                message: PlannerErrorMessage.from(assignmentSnapshot.error!),
              );
            }
            if (assignmentSnapshot.connectionState == ConnectionState.waiting &&
                !assignmentSnapshot.hasData) {
              return const PlannerLoadingView();
            }

            final assignments = _sortedAssignments(
              assignmentSnapshot.data ?? const <Assignment>[],
            );
            final filteredAssignments = _filterAssignments(assignments);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.large),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FeaturePageHeader(
                    title: 'Assignments',
                    description: 'Keep deadlines clear and progress moving.',
                    action: FilledButton.icon(
                      onPressed: () => _showAssignmentForm(subjects),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add assignment'),
                    ),
                  ),
                  if (subjects.isEmpty)
                    PlannerMessageView(
                      icon: Icons.menu_book_outlined,
                      title: 'Add a subject first',
                      message:
                          'Assignments belong to a subject. Add a subject to '
                          'start organizing your work.',
                      action: OutlinedButton(
                        onPressed: widget.onGoToSubjects,
                        child: const Text('Go to subjects'),
                      ),
                    )
                  else ...[
                    _FilterAndSortBar(
                      filter: _filter,
                      sort: _sort,
                      onFilterChanged: (filter) =>
                          setState(() => _filter = filter),
                      onSortChanged: (sort) {
                        if (sort != null) {
                          setState(() => _sort = sort);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.medium),
                    if (filteredAssignments.isEmpty)
                      PlannerMessageView(
                        icon: Icons.assignment_outlined,
                        title: _filter == _AssignmentFilter.all
                            ? 'No assignments yet'
                            : 'No ${_filter.label.toLowerCase()} assignments',
                        message: _filter == _AssignmentFilter.all
                            ? 'Add an assignment to keep its due date in view.'
                            : 'Try another filter or update an assignment status.',
                        action: _filter == _AssignmentFilter.all
                            ? FilledButton.icon(
                                onPressed: () => _showAssignmentForm(subjects),
                                icon: const Icon(Icons.add_rounded),
                                label: const Text('Add an assignment'),
                              )
                            : null,
                      )
                    else
                      ...filteredAssignments.map((assignment) {
                        final isOverdue = _isOverdue(assignment);
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.medium,
                          ),
                          child: AssignmentCard(
                            assignment: assignment,
                            subjectName:
                                subjectNames[assignment.subjectId] ??
                                'Subject unavailable',
                            isOverdue: isOverdue,
                            onEdit: () =>
                                _showAssignmentForm(subjects, assignment),
                            onDelete: () => _deleteAssignment(assignment),
                          ),
                        );
                      }),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  List<Assignment> _filterAssignments(List<Assignment> assignments) {
    return assignments.where((assignment) {
      return switch (_filter) {
        _AssignmentFilter.all => true,
        _AssignmentFilter.pending =>
          assignment.status == AssignmentStatus.pending,
        _AssignmentFilter.inProgress =>
          assignment.status == AssignmentStatus.inProgress,
        _AssignmentFilter.completed =>
          assignment.status == AssignmentStatus.completed,
      };
    }).toList();
  }

  List<Assignment> _sortedAssignments(List<Assignment> assignments) {
    final sorted = [...assignments];
    sorted.sort((a, b) {
      if (_sort == _AssignmentSort.priority) {
        final priorityOrder = b.priority.sortOrder.compareTo(
          a.priority.sortOrder,
        );
        if (priorityOrder != 0) {
          return priorityOrder;
        }
      }
      return a.dueAt.compareTo(b.dueAt);
    });
    return sorted;
  }

  bool _isOverdue(Assignment assignment) {
    if (assignment.status == AssignmentStatus.completed) {
      return false;
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDate = DateTime(
      assignment.dueAt.year,
      assignment.dueAt.month,
      assignment.dueAt.day,
    );
    return dueDate.isBefore(today);
  }
}

class _FilterAndSortBar extends StatelessWidget {
  const _FilterAndSortBar({
    required this.filter,
    required this.sort,
    required this.onFilterChanged,
    required this.onSortChanged,
  });

  final _AssignmentFilter filter;
  final _AssignmentSort sort;
  final ValueChanged<_AssignmentFilter> onFilterChanged;
  final ValueChanged<_AssignmentSort?> onSortChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.medium,
        runSpacing: AppSpacing.small,
        children: [
          Wrap(
            spacing: AppSpacing.small / 2,
            children: [
              for (final option in _AssignmentFilter.values)
                Material(
                  color: Colors.transparent,
                  child: ChoiceChip(
                    label: Text(option.label),
                    selected: filter == option,
                    onSelected: (_) => onFilterChanged(option),
                  ),
                ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.sort_rounded, size: 20),
              const SizedBox(width: AppSpacing.small / 2),
              DropdownButton<_AssignmentSort>(
                value: sort,
                underline: const SizedBox.shrink(),
                onChanged: onSortChanged,
                items: [
                  for (final option in _AssignmentSort.values)
                    DropdownMenuItem(value: option, child: Text(option.label)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AssignmentsError extends StatelessWidget {
  const _AssignmentsError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.large),
      child: PlannerMessageView(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load assignments',
        message: message,
      ),
    );
  }
}

enum _AssignmentFilter {
  all('All'),
  pending('Pending'),
  inProgress('In Progress'),
  completed('Completed');

  const _AssignmentFilter(this.label);

  final String label;
}

enum _AssignmentSort {
  dueDate('Due date'),
  priority('Priority');

  const _AssignmentSort(this.label);

  final String label;
}
