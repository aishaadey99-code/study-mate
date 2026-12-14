import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_mate/core/services/study_planner_repository.dart';
import 'package:study_mate/core/services/study_streak_service.dart';
import 'package:study_mate/features/assignments/screens/assignments_screen.dart';
import 'package:study_mate/features/dashboard/screens/dashboard_screen.dart';
import 'package:study_mate/features/dashboard/widgets/study_streak_card.dart';
import 'package:study_mate/features/subjects/screens/subjects_screen.dart';
import 'package:study_mate/models/assignment.dart';
import 'package:study_mate/models/study_streak.dart';
import 'package:study_mate/models/subject.dart';

void main() {
  testWidgets('subjects can be created, edited, and deleted', (tester) async {
    final repository = _MemoryPlannerRepository();
    addTearDown(repository.close);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SubjectsScreen(repository: repository, userId: 'user-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add a subject'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Biology');
    await tester.tap(find.text('Add subject').last);
    await tester.pumpAndSettle();
    expect(find.text('Biology'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit Biology'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Cell Biology');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Cell Biology'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete Cell Biology'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('No subjects yet'), findsOneWidget);
  });

  testWidgets('assignments can be created, edited, filtered, and deleted', (
    tester,
  ) async {
    final subject = _subject(id: 'subject-1', name: 'History');
    final repository = _MemoryPlannerRepository(subjects: [subject]);
    addTearDown(repository.close);

    await tester.pumpWidget(
      MaterialApp(
        home: AssignmentsScreen(
          repository: repository,
          userId: 'user-1',
          onGoToSubjects: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add assignment').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Read chapter 1');
    await tester.tap(find.text('Add assignment').last);
    await tester.pumpAndSettle();
    expect(find.text('Read chapter 1'), findsOneWidget);
    expect(repository.assignments, hasLength(1));

    await tester.tap(find.widgetWithText(ChoiceChip, 'Completed'));
    await tester.pumpAndSettle();
    expect(find.text('No completed assignments'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Pending'));
    await tester.pumpAndSettle();
    expect(find.text('Read chapter 1'), findsOneWidget);

    await tester.tap(find.byTooltip('Assignment actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Read chapter 2');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Read chapter 2'), findsOneWidget);

    await tester.tap(find.byTooltip('Assignment actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(repository.assignments, isEmpty);
    expect(find.text('No pending assignments'), findsOneWidget);
  });

  testWidgets('a subject with assignments cannot be deleted', (tester) async {
    final subject = _subject(id: 'subject-1', name: 'History');
    final repository = _MemoryPlannerRepository(
      subjects: [subject],
      assignments: [
        _assignment(
          id: 'assignment-1',
          subjectId: subject.id,
          title: 'Essay',
          status: AssignmentStatus.pending,
        ),
      ],
    );
    addTearDown(repository.close);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SubjectsScreen(repository: repository, userId: 'user-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete History'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('History'), findsOneWidget);
    expect(
      find.text(
        'This subject still has assignments. Reassign or delete them first.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('dashboard counts and progress reflect repository data', (
    tester,
  ) async {
    final subjects = [
      _subject(id: 'subject-1', name: 'History'),
      _subject(id: 'subject-2', name: 'Chemistry'),
    ];
    final assignments = [
      _assignment(
        id: 'assignment-1',
        subjectId: 'subject-1',
        title: 'Essay',
        status: AssignmentStatus.completed,
      ),
      _assignment(
        id: 'assignment-2',
        subjectId: 'subject-1',
        title: 'Reading',
        status: AssignmentStatus.completed,
      ),
      _assignment(
        id: 'assignment-3',
        subjectId: 'subject-2',
        title: 'Lab report',
        status: AssignmentStatus.pending,
      ),
      _assignment(
        id: 'assignment-4',
        subjectId: 'subject-2',
        title: 'Quiz',
        status: AssignmentStatus.inProgress,
      ),
    ];
    final repository = _MemoryPlannerRepository(
      subjects: subjects,
      assignments: assignments,
    );
    final streakService = _MemoryStreakService();
    addTearDown(repository.close);
    addTearDown(streakService.close);

    await tester.pumpWidget(
      MaterialApp(
        home: DashboardScreen(
          user: _TestUser(),
          streakService: streakService,
          subjectsStream: repository.watchSubjects(),
          assignmentsStream: repository.watchAssignments(),
          onAddSubject: () {},
          onAddAssignment: () {},
          onOpenSubjects: () {},
          onOpenAssignments: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Good day, Aisha'), findsOneWidget);
    expect(find.text('2'), findsNWidgets(2));
    expect(find.text('4'), findsOneWidget);
    expect(find.text('2 of 4 assignments completed'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('Progress by subject'), findsOneWidget);
    expect(find.text('2 of 2'), findsOneWidget);
    expect(find.text('0 of 2'), findsOneWidget);

    await repository.saveAssignment(
      _assignment(
        id: '',
        subjectId: 'subject-2',
        title: 'Review notes',
        status: AssignmentStatus.completed,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('3 of 5 assignments completed'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);
    expect(find.text('1 of 3'), findsOneWidget);
  });

  testWidgets('study streak check-in counts once and disables the action', (
    tester,
  ) async {
    final service = _MemoryStreakService();
    addTearDown(service.close);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: StudyStreakCard(service: service)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('0 days'), findsNWidgets(2));
    expect(find.text('Mark today as studied'), findsOneWidget);

    await tester.tap(find.text('Mark today as studied'));
    await tester.pumpAndSettle();
    expect(find.text('1 day'), findsNWidgets(2));
    expect(find.text('Studied today'), findsOneWidget);
    expect(service.streak.currentStreak, 1);
    expect(await service.checkInToday(), StudyCheckInResult.alreadyCheckedIn);
    expect(service.streak.currentStreak, 1);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Studied today'),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('assignment list fits a narrow mobile viewport', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 780);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final subject = _subject(id: 'subject-1', name: 'History');
    final repository = _MemoryPlannerRepository(
      subjects: [subject],
      assignments: [
        _assignment(
          id: 'assignment-1',
          subjectId: subject.id,
          title: 'A very long assignment title that should wrap on mobile',
          status: AssignmentStatus.pending,
        ),
      ],
    );
    addTearDown(repository.close);

    await tester.pumpWidget(
      MaterialApp(
        home: AssignmentsScreen(
          repository: repository,
          userId: 'user-1',
          onGoToSubjects: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      find.text('A very long assignment title that should wrap on mobile'),
      findsOneWidget,
    );
  });

  test(
    'Firestore repository rejects records owned by a different user',
    () async {
      final repository = FirestoreStudyPlannerRepository(
        _UnexpectedFirestore(),
        'signed-in-user',
      );

      await expectLater(
        repository.saveSubject(
          _subject(id: '', name: 'Other user subject', uid: 'another-user'),
        ),
        throwsArgumentError,
      );
    },
  );

  test('study streak handles consecutive days and missed days', () {
    final firstDay = DateTime(2026, 1, 31);
    final firstCheckIn = StudyStreak.empty('user-1').afterCheckIn(firstDay);
    final sameDay = firstCheckIn.afterCheckIn(firstDay);
    final nextDay = firstCheckIn.afterCheckIn(DateTime(2026, 2, 1));
    final missedDay = DateTime(2026, 2, 3);
    final restarted = nextDay.afterCheckIn(missedDay);

    expect(sameDay.currentStreak, 1);
    expect(nextDay.currentStreak, 2);
    expect(nextDay.longestStreak, 2);
    expect(nextDay.currentStreakOn(missedDay), 0);
    expect(restarted.currentStreak, 1);
    expect(restarted.longestStreak, 2);
  });
}

Subject _subject({
  required String id,
  required String name,
  String uid = 'user-1',
}) {
  return Subject(
    id: id,
    uid: uid,
    name: name,
    colorValue: const Color(0xFFA4B494).toARGB32(),
  );
}

Assignment _assignment({
  required String id,
  required String subjectId,
  required String title,
  required AssignmentStatus status,
}) {
  return Assignment(
    id: id,
    uid: 'user-1',
    title: title,
    subjectId: subjectId,
    dueAt: DateTime.now().add(const Duration(days: 3)),
    priority: AssignmentPriority.medium,
    status: status,
  );
}

class _MemoryPlannerRepository implements StudyPlannerRepository {
  _MemoryPlannerRepository({
    List<Subject> subjects = const [],
    List<Assignment> assignments = const [],
  }) : subjects = [...subjects],
       assignments = [...assignments];

  final List<Subject> subjects;
  final List<Assignment> assignments;
  final _subjectsController = StreamController<List<Subject>>.broadcast(
    sync: true,
  );
  final _assignmentsController = StreamController<List<Assignment>>.broadcast(
    sync: true,
  );
  var _nextSubjectId = 1;
  var _nextAssignmentId = 1;

  @override
  Stream<List<Subject>> watchSubjects() async* {
    yield List.unmodifiable(subjects);
    yield* _subjectsController.stream;
  }

  @override
  Stream<List<Assignment>> watchAssignments() async* {
    yield List.unmodifiable(assignments);
    yield* _assignmentsController.stream;
  }

  @override
  Future<void> saveSubject(Subject subject) async {
    final saved = Subject(
      id: subject.id.isEmpty ? 'subject-${_nextSubjectId++}' : subject.id,
      uid: subject.uid,
      name: subject.name,
      code: subject.code,
      description: subject.description,
      colorValue: subject.colorValue,
    );
    final index = subjects.indexWhere((item) => item.id == subject.id);
    if (index == -1) {
      subjects.add(saved);
    } else {
      subjects[index] = saved;
    }
    _subjectsController.add(List.unmodifiable(subjects));
  }

  @override
  Future<void> deleteSubject(String subjectId) async {
    if (assignments.any((assignment) => assignment.subjectId == subjectId)) {
      throw const SubjectHasAssignmentsException();
    }
    subjects.removeWhere((subject) => subject.id == subjectId);
    _subjectsController.add(List.unmodifiable(subjects));
  }

  @override
  Future<void> saveAssignment(Assignment assignment) async {
    final saved = Assignment(
      id: assignment.id.isEmpty
          ? 'assignment-${_nextAssignmentId++}'
          : assignment.id,
      uid: assignment.uid,
      title: assignment.title,
      description: assignment.description,
      subjectId: assignment.subjectId,
      dueAt: assignment.dueAt,
      priority: assignment.priority,
      status: assignment.status,
    );
    final index = assignments.indexWhere((item) => item.id == assignment.id);
    if (index == -1) {
      assignments.add(saved);
    } else {
      assignments[index] = saved;
    }
    _assignmentsController.add(List.unmodifiable(assignments));
  }

  @override
  Future<void> deleteAssignment(String assignmentId) async {
    assignments.removeWhere((assignment) => assignment.id == assignmentId);
    _assignmentsController.add(List.unmodifiable(assignments));
  }

  Future<void> close() async {
    await _subjectsController.close();
    await _assignmentsController.close();
  }
}

class _TestUser implements User {
  @override
  String get uid => 'user-1';

  @override
  String? get displayName => 'Aisha Student';

  @override
  String? get email => 'aisha@example.edu';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UnexpectedFirestore implements FirebaseFirestore {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MemoryStreakService implements StudyStreakService {
  StudyStreak streak = StudyStreak.empty('user-1');
  final _controller = StreamController<StudyStreak>.broadcast(sync: true);

  @override
  Stream<StudyStreak> watchStreak() async* {
    yield streak;
    yield* _controller.stream;
  }

  @override
  Future<StudyCheckInResult> checkInToday() async {
    final today = DateTime.now();
    if (streak.hasCheckedInOn(today)) {
      return StudyCheckInResult.alreadyCheckedIn;
    }
    streak = streak.afterCheckIn(today);
    _controller.add(streak);
    return StudyCheckInResult.checkedIn;
  }

  Future<void> close() => _controller.close();
}
