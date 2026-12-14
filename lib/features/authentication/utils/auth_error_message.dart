import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/services/authentication_service.dart';

abstract final class AuthErrorMessage {
  static String from(Object error) {
    if (error is AuthServiceException) {
      return error.message;
    }
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'email-already-in-use' => 'An account already exists for this email.',
        'invalid-email' => 'Enter a valid email address.',
        'weak-password' =>
          'Choose a stronger password with at least 6 characters.',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' => 'The email or password is incorrect.',
        'user-disabled' => 'This account has been disabled. Contact support.',
        'too-many-requests' => 'Too many attempts. Please wait and try again.',
        'network-request-failed' =>
          'Could not connect. Check your internet connection and try again.',
        'operation-not-allowed' => 'Email and password sign-in is not enabled for this Firebase project.',
        'missing-email' => 'Enter your email address to continue.',
        _ => 'Authentication failed. Please try again.',
      };
    }
    if (error is FirebaseException) {
      return switch (error.code) {
        'permission-denied' =>
          'Firebase access was denied. Check the Firestore security rules.',
        'unavailable' || 'network-request-failed' =>
          'Could not connect. Check your internet connection and try again.',
        _ => 'A Firebase service could not complete the request. Please try again.',
      };
    }
    return 'Something went wrong. Please try again.';
  }
}
