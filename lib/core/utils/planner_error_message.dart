import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/study_planner_repository.dart';

abstract final class PlannerErrorMessage {
  static String from(Object error) {
    if (error is SubjectHasAssignmentsException) {
      return 'This subject still has assignments. Reassign or delete them first.';
    }
    if (error is FirebaseException) {
      return switch (error.code) {
        'permission-denied' => 'You do not have permission to change this data. Check Firestore rules.',
        'unavailable' || 'network-request-failed' =>
          'Could not connect. Check your internet connection and try again.',
        'not-found' =>
          'This item no longer exists. Refresh the list and try again.',
        _ => 'Could not save your changes. Please try again.',
      };
    }
    return 'Something went wrong. Please try again.';
  }
}
