import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/study_streak.dart';

enum StudyCheckInResult { checkedIn, alreadyCheckedIn }

abstract interface class StudyStreakService {
  Stream<StudyStreak> watchStreak();

  Future<StudyCheckInResult> checkInToday();
}

class FirestoreStudyStreakService implements StudyStreakService {
  FirestoreStudyStreakService(this._firestore, this._userId);

  final FirebaseFirestore _firestore;
  final String _userId;

  DocumentReference<Map<String, dynamic>> get _streakDocument => _firestore
      .collection('users')
      .doc(_userId)
      .collection('studyStreak')
      .doc('summary');

  CollectionReference<Map<String, dynamic>> get _studyDays =>
      _firestore.collection('users').doc(_userId).collection('studyDays');

  @override
  Stream<StudyStreak> watchStreak() {
    return _streakDocument.snapshots().map((document) {
      if (!document.exists) {
        return StudyStreak.empty(_userId);
      }
      final streak = StudyStreak.fromDocument(document);
      if (streak.uid != _userId) {
        throw const FormatException('Study streak belongs to another user.');
      }
      return streak;
    });
  }

  @override
  Future<StudyCheckInResult> checkInToday() async {
    final today = DateTime.now();
    final todayKey = dateKey(today);
    final dayDocument = _studyDays.doc(todayKey);

    return _firestore.runTransaction((transaction) async {
      final daySnapshot = await transaction.get(dayDocument);
      final streakSnapshot = await transaction.get(_streakDocument);
      if (daySnapshot.exists) {
        return StudyCheckInResult.alreadyCheckedIn;
      }

      final previous = streakSnapshot.exists
          ? StudyStreak.fromDocument(streakSnapshot)
          : StudyStreak.empty(_userId);
      if (previous.uid != _userId) {
        throw const FormatException('Study streak belongs to another user.');
      }
      final next = previous.afterCheckIn(today);

      transaction.set(dayDocument, {
        'uid': _userId,
        'dateKey': todayKey,
        'checkedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(_streakDocument, {
        'uid': _userId,
        'currentStreak': next.currentStreak,
        'longestStreak': next.longestStreak,
        'lastStudyDate': todayKey,
        'updatedAt': FieldValue.serverTimestamp(),
        if (!streakSnapshot.exists) 'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return StudyCheckInResult.checkedIn;
    });
  }
}
