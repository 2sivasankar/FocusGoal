//error_handler.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../widgets/global_banner.dart';

class ErrorHandler {
  static void handle(BuildContext context, dynamic error) {
    String message;

    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          message = 'Email already in use.';
          break;
        case 'invalid-email':
          message = 'Invalid email address.';
          break;
        case 'weak-password':
          message = 'Password is too weak.';
          break;
        case 'user-not-found':
          message = 'No account found for this email.';
          break;
        case 'wrong-password':
          message = 'Incorrect password.';
          break;
        default:
          message = 'Authentication failed. Please try again.';
      }
    } else if (error is Exception) {
      message = 'Something went wrong. Please try again.';
    } else {
      message = error.toString();
    }

    GlobalBanner.show(context, message: message, type: BannerType.error);
  }
}
