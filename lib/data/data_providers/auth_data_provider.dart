//auth_data_provider.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthDataProvider {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId:
        '29374889414-np3e0vnsqbg3hr97v9kg0vlrus6gqq0o.apps.googleusercontent.com',
    scopes: ['email', 'profile'],
  );

  //SignUp
  Future<UserModel> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);
      User? firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        throw Exception('User creation failed');
      }
      // Build a user model
      final userModel = UserModel(
        uid: firebaseUser.uid,
        email: firebaseUser.email ?? email,
        displayName: fullName,
      );

      // Save user data to Firestore (in a "users" collection)
      await _firestore
          .collection('users')
          .doc(userModel.uid)
          .set(userModel.toJson());
      // Send email verification
      await firebaseUser.sendEmailVerification();
      return userModel;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        throw Exception(
          'This email is already registered. Please login instead.',
        );
      } else if (e.code == 'invalid-email') {
        throw Exception('The email address is not valid.');
      } else if (e.code == 'weak-password') {
        throw Exception(
          'The password is too weak. Try using a stronger password.',
        );
      } else {
        throw Exception(e.message ?? 'Signup failed');
      }
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  //SignIn
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        throw Exception('Sign-in failed. Please try again.');
      }

      // Optional: Check email verification
      if (!firebaseUser.emailVerified) {
        throw Exception('Please verify your email before signing in.');
      }

      // Fetch user data from Firestore
      DocumentSnapshot<Map<String, dynamic>> userDoc = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      if (!userDoc.exists) {
        throw Exception('User data not found in Firestore.');
      }

      final userModel = UserModel.fromJson(userDoc.data()!);
      return userModel;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw Exception('No account found for this email.');
      } else if (e.code == 'wrong-password') {
        throw Exception('Incorrect password. Please try again.');
      } else if (e.code == 'invalid-email') {
        throw Exception('Invalid email address.');
      } else {
        throw Exception(e.message ?? 'Sign-in failed.');
      }
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  //Google Sign in
  Future<UserModel> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) throw Exception('Google Sign-In was cancelled.');

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      User? firebaseUser = userCredential.user;

      if (firebaseUser == null) {
        throw Exception('Google Sign-In failed.');
      }
      // 🔍 Check if user exists in Firestore
      DocumentSnapshot<Map<String, dynamic>> userDoc = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      // 🔹 If new user, save their data in Firestore
      if (!userDoc.exists) {
        final newUser = UserModel(
          uid: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          displayName: firebaseUser.displayName ?? 'Unnamed User',
        );

        await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .set(newUser.toJson());

        return newUser;
      } else {
        // 🔹 Return existing user data
        return UserModel.fromJson(userDoc.data()!);
      }
    } catch (e) {
      throw Exception('Google Sign-In error: $e');
    }
  }
}
