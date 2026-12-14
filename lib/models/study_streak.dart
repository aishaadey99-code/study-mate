import 'package:cloud_firestore/cloud_firestore.dart';

class StudyStreak {
  const StudyStreak({
    required this.uid,
    required this.currentStreak,
    required this.longestStreak,
    required this.lastStudyDate,
  });

  factory StudyStreak.empty(String uid) {
    return StudyStreak(
      uid: uid,
      currentStreak: 0,
      longestStreak: 0,
      lastStudyDate: null,
    );
  }

  final String uid;
  final int currentStreak;
  final int longestStreak;
  final String? lastStudyDate;

  factory StudyStreak.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    if (data == null) {
      throw FormatException('Study streak ${document.id} has no data.');
    }

    final uid = data['uid'];
    final currentStreak = data['currentStreak'];
    final longestStreak = data['longestStreak'];
    final lastStudyDate = data['lastStudyDate'];
    if (uid is! String ||
        currentStreak is! int ||
        longestStreak is! int ||
        (lastStudyDate != null && lastStudyDate is! String)) {
      throw FormatException('Study streak ${document.id} has invalid data.');
    }

    return StudyStreak(
      uid: uid,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      lastStudyDate: lastStudyDate as String?,
    );
  }

  int currentStreakOn(DateTime day) {
    final today = dateKey(day);
    final yesterday = dateKey(DateTime(day.year, day.month, day.day - 1));
    if (lastStudyDate == today || lastStudyDate == yesterday) {
      return currentStreak;
    }
    return 0;
  }

  bool hasCheckedInOn(DateTime day) => lastStudyDate == dateKey(day);

  StudyStreak afterCheckIn(DateTime day) {
    final today = dateKey(day);
    if (lastStudyDate == today) {
      return this;
    }

    final yesterday = dateKey(DateTime(day.year, day.month, day.day - 1));
    final nextCurrentStreak = lastStudyDate == yesterday
        ? currentStreak + 1
        : 1;
    return StudyStreak(
      uid: uid,
      currentStreak: nextCurrentStreak,
      longestStreak: nextCurrentStreak > longestStreak
          ? nextCurrentStreak
          : longestStreak,
      lastStudyDate: today,
    );
  }
}

String dateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
