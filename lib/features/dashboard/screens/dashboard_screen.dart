import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/services/study_streak_service.dart';
import '../../../core/utils/planner_error_message.dart';
import '../../../models/assignment.dart';
import '../../../models/subject.dart';
import '../../../shared/widgets/feature_page_header.dart';
import '../../../shared/widgets/planner_state_view.dart';
import '../widgets/dashboard_metric_card.dart';
import '../widgets/study_streak_card.dart';
import '../widgets/subject_progress_card.dart';
import '../widgets/upcoming_deadline_tile.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.user,
    required this.streakService,
    required this.subjectsStream,
    required this.assignmentsStream,
    required this.onAddSubject,
    required this.onAddAssignment,
    required this.onOpenSubjects,
    required this.onOpenAssignments,
    super.key,
  });

  final User user;
  final StudyStreakService streakService;
  final Stream<List<Subject>> subjectsStream;
  final Stream<List<Assignment>> assignmentsStream;
  final VoidCallback onAddSubject;
  final VoidCallback onAddAssignment;
  final VoidCallback onOpenSubjects;
  final VoidCallback onOpenAssignments;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Subject>>(
      stream: subjectsStream,
      builder: (context, subjectSnapshot) {
        if (subjectSnapshot.hasError) {
          return _DashboardError(
            message: PlannerErrorMessage.from(subjectSnapshot.error!),
          );
        }
        if (subjectSnapshot.connectionState == ConnectionState.waiting &&
            !subjectSnapshot.hasData) {
          return const PlannerLoadingView();
        }

        final subjects = subjectSnapshot.data ?? const <Subject>[];
        return StreamBuilder<List<Assignment>>(
          stream: assignmentsStream,
          builder: (context, assignmentSnapshot) {
            if (assignmentSnapshot.hasError) {
              return _DashboardError(
                message: PlannerErrorMessage.from(assignmentSnapshot.error!),
              );
            }
            if (assignmentSnapshot.connectionState == ConnectionState.waiting &&
                !assignmentSnapshot.hasData) {
              return const PlannerLoadingView();
            }

            return _DashboardContent(
              user: user,
              streakService: streakService,
              subjects: subjects,
              assignments: assignmentSnapshot.data ?? const <Assignment>[],
              onAddSubject: onAddSubject,
              onAddAssignment: onAddAssignment,
              onOpenSubjects: onOpenSubjects,
              onOpenAssignments: onOpenAssignments,
            );
          },
        );
      },
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.user,
    required this.streakService,
    required this.subjects,
    required this.assignments,
    required this.onAddSubject,
    required this.onAddAssignment,
    required this.onOpenSubjects,
    required this.onOpenAssignments,
  });

  final User user;
  final StudyStreakService streakService;
  final List<Subject> subjects;
  final List<Assignment> assignments;
  final VoidCallback onAddSubject;
  final VoidCallback onAddAssignment;
  final VoidCallback onOpenSubjects;
  final VoidCallback onOpenAssignments;

  @override
  Widget build(BuildContext context) {
    final name = user.displayName?.trim();
    final greetingName = (name == null || name.isEmpty)
        ? (user.email?.split('@').first ?? 'there')
        : name.split(RegExp(r'\s+')).first;
    final completedCount = assignments
        .where((assignment) => assignment.status == AssignmentStatus.completed)
        .length;
    final pendingCount = assignments
        .where((assignment) => assignment.status == AssignmentStatus.pending)
        .length;
    final subjectNames = {
      for (final subject in subjects) subject.id: subject.name,
    };
    final activeAssignments =
        assignments
            .where(
              (assignment) => assignment.status != AssignmentStatus.completed,
            )
            .toList()
          ..sort((a, b) => a.dueAt.compareTo(b.dueAt));
    final deadlines = activeAssignments.take(5).toList();
    final progress = assignments.isEmpty
        ? 0.0
        : completedCount / assignments.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = constraints.maxWidth < 500
            ? AppSpacing.medium
            : AppSpacing.large;
        return SingleChildScrollView(
          padding: EdgeInsets.all(horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FeaturePageHeader(
                title: 'Good day, $greetingName',
                description:
                    'A little progress adds up. Here’s your study plan.',
              ),
              LayoutBuilder(
                builder: (context, metricConstraints) {
                  final columns = metricConstraints.maxWidth >= 900
                      ? 4
                      : metricConstraints.maxWidth >= 520
                      ? 2
                      : 1;
                  return GridView.count(
                    crossAxisCount: columns,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: AppSpacing.medium,
                    mainAxisSpacing: AppSpacing.medium,
                    childAspectRatio: columns == 1 ? 3.2 : 1.65,
                    children: [
                      DashboardMetricCard(
                        label: 'Subjects',
                        value: subjects.length,
                        icon: Icons.menu_book_outlined,
                        accent: AppColors.lightSage,
                      ),
                      DashboardMetricCard(
                        label: 'Assignments',
                        value: assignments.length,
                        icon: Icons.assignment_outlined,
                        accent: AppColors.butterYellow,
                      ),
                      DashboardMetricCard(
                        label: 'Completed',
                        value: completedCount,
                        icon: Icons.check_circle_outline_rounded,
                        accent: AppColors.lightSage,
                      ),
                      DashboardMetricCard(
                        label: 'Pending',
                        value: pendingCount,
                        icon: Icons.pending_actions_rounded,
                        accent: AppColors.butterYellow,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.large),
              _ProgressCard(
                completedCount: completedCount,
                totalCount: assignments.length,
                progress: progress,
              ),
              const SizedBox(height: AppSpacing.large),
              StudyStreakCard(service: streakService),
              const SizedBox(height: AppSpacing.large),
              SubjectProgressCard(subjects: subjects, assignments: assignments),
              const SizedBox(height: AppSpacing.large),
              LayoutBuilder(
                builder: (context, contentConstraints) {
                  final deadlinesCard = _UpcomingDeadlinesCard(
                    assignments: deadlines,
                    subjectNames: subjectNames,
                    onViewAll: onOpenAssignments,
                  );
                  final quickActions = _QuickActionsCard(
                    onAddSubject: onAddSubject,
                    onAddAssignment: onAddAssignment,
                    onOpenSubjects: onOpenSubjects,
                    onOpenAssignments: onOpenAssignments,
                  );
                  if (contentConstraints.maxWidth >= 760) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: deadlinesCard),
                        const SizedBox(width: AppSpacing.medium),
                        Expanded(flex: 2, child: quickActions),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      deadlinesCard,
                      const SizedBox(height: AppSpacing.medium),
                      quickActions,
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.completedCount,
    required this.totalCount,
    required this.progress,
  });

  final int completedCount;
  final int totalCount;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Progress overview',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.medium),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$completedCount of $totalCount assignments completed',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text('${(progress * 100).round()}%'),
              ],
            ),
            const SizedBox(height: AppSpacing.small),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: AppColors.lightSage,
                color: AppColors.primarySage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingDeadlinesCard extends StatelessWidget {
  const _UpcomingDeadlinesCard({
    required this.assignments,
    required this.subjectNames,
    required this.onViewAll,
  });

  final List<Assignment> assignments;
  final Map<String, String> subjectNames;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Upcoming deadlines',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                TextButton(onPressed: onViewAll, child: const Text('View all')),
              ],
            ),
            if (assignments.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.medium),
                child: Text('No upcoming deadlines. Enjoy the breathing room.'),
              )
            else
              ...assignments.map((assignment) {
                final dueDate = DateTime(
                  assignment.dueAt.year,
                  assignment.dueAt.month,
                  assignment.dueAt.day,
                );
                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);
                return UpcomingDeadlineTile(
                  assignment: assignment,
                  subjectName:
                      subjectNames[assignment.subjectId] ??
                      'Subject unavailable',
                  isOverdue: dueDate.isBefore(today),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _QuickActionsCard extends StatelessWidget {
  const _QuickActionsCard({
    required this.onAddSubject,
    required this.onAddAssignment,
    required this.onOpenSubjects,
    required this.onOpenAssignments,
  });

  final VoidCallback onAddSubject;
  final VoidCallback onAddAssignment;
  final VoidCallback onOpenSubjects;
  final VoidCallback onOpenAssignments;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Quick actions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.medium),
            OutlinedButton.icon(
              onPressed: onAddAssignment,
              icon: const Icon(Icons.add_task_rounded),
              label: const Text('Add an assignment'),
            ),
            const SizedBox(height: AppSpacing.small),
            OutlinedButton.icon(
              onPressed: onAddSubject,
              icon: const Icon(Icons.library_add_outlined),
              label: const Text('Add a subject'),
            ),
            const SizedBox(height: AppSpacing.small),
            TextButton(
              onPressed: onOpenSubjects,
              child: const Text('View all subjects'),
            ),
            TextButton(
              onPressed: onOpenAssignments,
              child: const Text('View all assignments'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardError extends StatelessWidget {
  const _DashboardError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.large),
      child: PlannerMessageView(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load your study plan',
        message: message,
      ),
    );
  }
}
