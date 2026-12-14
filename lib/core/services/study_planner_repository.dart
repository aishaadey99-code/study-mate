import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/assignment.dart';
import '../../models/subject.dart';

abstract interface class StudyPlannerRepository {
  Stream<List<Subject>> watchSubjects();

  Stream<List<Assignment>> watchAssignments();

  Future<void> saveSubject(Subject subject);

  Future<void> deleteSubject(String subjectId);

  Future<void> saveAssignment(Assignment assignment);

  Future<void> deleteAssignment(String assignmentId);
}

class FirestoreStudyPlannerRepository implements StudyPlannerRepository {
  FirestoreStudyPlannerRepository(this._firestore, this._userId);

  final FirebaseFirestore _firestore;
  final String _userId;

  CollectionReference<Map<String, dynamic>> get _subjects =>
      _firestore.collection('users').doc(_userId).collection('subjects');

  CollectionReference<Map<String, dynamic>> get _assignments =>
      _firestore.collection('users').doc(_userId).collection('assignments');

  @override
  Stream<List<Subject>> watchSubjects() {
    return _subjects
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Subject.fromDocument).toList());
  }

  @override
  Stream<List<Assignment>> watchAssignments() {
    return _assignments
        .orderBy('dueAt')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Assignment.fromDocument).toList());
  }

  @override
  Future<void> saveSubject(Subject subject) async {
    _requireOwnRecord(subject.uid);
    final collection = _subjects;
    final data = subject.toFirestore();
    if (subject.id.isEmpty) {
      final document = collection.doc();
      await document.set({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return;
    }

    await collection.doc(subject.id).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteSubject(String subjectId) async {
    final assignments = await _assignments
        .where('subjectId', isEqualTo: subjectId)
        .limit(1)
        .get();
    if (assignments.docs.isNotEmpty) {
      throw const SubjectHasAssignmentsException();
    }
    await _subjects.doc(subjectId).delete();
  }

  @override
  Future<void> saveAssignment(Assignment assignment) async {
    _requireOwnRecord(assignment.uid);
    final data = assignment.toFirestore();
    if (assignment.id.isEmpty) {
      final document = _assignments.doc();
      await document.set({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return;
    }

    await _assignments.doc(assignment.id).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteAssignment(String assignmentId) {
    return _assignments.doc(assignmentId).delete();
  }

  void _requireOwnRecord(String uid) {
    if (uid != _userId) {
      throw ArgumentError('The record does not belong to the signed-in user.');
    }
  }
}

class SubjectHasAssignmentsException implements Exception {
  const SubjectHasAssignmentsException();
}
