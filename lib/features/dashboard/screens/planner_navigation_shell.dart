import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_breakpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/services/authentication_service.dart';
import '../../../core/services/study_planner_repository.dart';
import '../../../core/services/study_streak_service.dart';
import '../../../core/utils/planner_error_message.dart';
import '../../../models/assignment.dart';
import '../../../models/subject.dart';
import '../../assignments/screens/assignments_screen.dart';
import '../../assignments/widgets/assignment_form_dialog.dart';
import '../../subjects/screens/subjects_screen.dart';
import '../../subjects/widgets/subject_form_dialog.dart';
import 'dashboard_screen.dart';

class PlannerNavigationShell extends StatefulWidget {
  const PlannerNavigationShell({
    required this.user,
    required this.authenticationService,
    super.key,
  });

  final User user;
  final AuthenticationService authenticationService;

  @override
  State<PlannerNavigationShell> createState() => _PlannerNavigationShellState();
}

class _PlannerNavigationShellState extends State<PlannerNavigationShell> {
  late final StudyPlannerRepository _repository;
  late final StudyStreakService _streakService;
  late final Stream<List<Subject>> _subjectsStream;
  late final Stream<List<Assignment>> _assignmentsStream;
  int _selectedIndex = 0;
  bool _isSigningOut = false;

  static const _destinations = <_PlannerDestination>[
    _PlannerDestination('Dashboard', Icons.dashboard_outlined),
    _PlannerDestination('Subjects', Icons.menu_book_outlined),
    _PlannerDestination('Assignments', Icons.assignment_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _repository = FirestoreStudyPlannerRepository(
      FirebaseFirestore.instance,
      widget.user.uid,
    );
    _streakService = FirestoreStudyStreakService(
      FirebaseFirestore.instance,
      widget.user.uid,
    );
    _subjectsStream = _repository.watchSubjects();
    _assignmentsStream = _repository.watchAssignments();
  }

  Future<void> _signOut() async {
    setState(() => _isSigningOut = true);
    try {
      await widget.authenticationService.signOut();
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(PlannerErrorMessage.from(error))),
        );
        setState(() => _isSigningOut = false);
      }
    }
  }

  Future<void> _addSubject() async {
    await showDialog<void>(
      context: context,
      builder: (_) =>
          SubjectFormDialog(repository: _repository, userId: widget.user.uid),
    );
  }

  Future<void> _addAssignment() async {
    try {
      final subjects = await _subjectsStream.first;
      if (!mounted) {
        return;
      }
      if (subjects.isEmpty) {
        setState(() => _selectedIndex = 1);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Add a subject before creating assignments.'),
          ),
        );
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (_) => AssignmentFormDialog(
          repository: _repository,
          userId: widget.user.uid,
          subjects: subjects,
        ),
      );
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= AppBreakpoints.wide;
        final pages = [
          DashboardScreen(
            user: widget.user,
            streakService: _streakService,
            subjectsStream: _subjectsStream,
            assignmentsStream: _assignmentsStream,
            onAddSubject: _addSubject,
            onAddAssignment: _addAssignment,
            onOpenSubjects: () => setState(() => _selectedIndex = 1),
            onOpenAssignments: () => setState(() => _selectedIndex = 2),
          ),
          SubjectsScreen(repository: _repository, userId: widget.user.uid),
          AssignmentsScreen(
            repository: _repository,
            userId: widget.user.uid,
            onGoToSubjects: () => setState(() => _selectedIndex = 1),
          ),
        ];

        return Scaffold(
          appBar: AppBar(
            title: Text(_destinations[_selectedIndex].label),
            actions: [
              IconButton(
                tooltip: 'Sign out',
                onPressed: _isSigningOut ? null : _signOut,
                icon: _isSigningOut
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.logout_rounded),
              ),
              const SizedBox(width: AppSpacing.small),
            ],
          ),
          body: Row(
            children: [
              if (isWide)
                Container(
                  decoration: const BoxDecoration(
                    border: Border(right: BorderSide(color: AppColors.borders)),
                  ),
                  child: NavigationRail(
                    selectedIndex: _selectedIndex,
                    extended: constraints.maxWidth >= 1200,
                    backgroundColor: AppColors.background,
                    onDestinationSelected: (index) {
                      setState(() => _selectedIndex = index);
                    },
                    destinations: [
                      for (final destination in _destinations)
                        NavigationRailDestination(
                          icon: Icon(destination.icon),
                          selectedIcon: Icon(destination.icon),
                          label: Text(destination.label),
                        ),
                    ],
                  ),
                ),
              Expanded(
                child: IndexedStack(index: _selectedIndex, children: pages),
              ),
            ],
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) {
                    setState(() => _selectedIndex = index);
                  },
                  destinations: [
                    for (final destination in _destinations)
                      NavigationDestination(
                        icon: Icon(destination.icon),
                        selectedIcon: Icon(destination.icon),
                        label: destination.label,
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class _PlannerDestination {
  const _PlannerDestination(this.label, this.icon);

  final String label;
  final IconData icon;
}
