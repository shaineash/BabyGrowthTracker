import 'package:firebase_auth/firebase_auth.dart';

/// Turns Firebase errors into friendly messages for the user.
String friendlyAuthError(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'This email is already registered. Each email can only be used for one account — try logging in instead.';
      case 'invalid-email':
        return 'That email address doesn\'t look right.';
      case 'weak-password':
        return 'Please choose a stronger password (at least 8 characters).';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'no-profile':
        return 'No Baby Growth Tracker account was found for this email. Please sign up first.';
      case 'requires-recent-login':
        return 'For your security, please enter your current password again.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'No internet connection. Please check your connection and try again.';
      case 'operation-not-allowed':
        return 'Email sign-in is not enabled in Firebase yet (Authentication → Sign-in method).';
    }
    return error.message ?? 'Something went wrong. Please try again.';
  }
  if (error is FirebaseException) {
    if (error.code == 'permission-denied') {
      return 'You don\'t have permission to do that. Check the Firestore security rules.';
    }
    if (error.code == 'unavailable') {
      return 'Can\'t reach the server. Please check your internet connection.';
    }
    return error.message ?? 'Something went wrong. Please try again.';
  }
  return 'Something went wrong. Please try again.';
}