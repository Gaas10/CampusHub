import 'package:firebase_auth/firebase_auth.dart';

/// Everything about signing in and out.
///
/// Screens call this class instead of FirebaseAuth, so the Firebase code
/// lives in one place and the screens stay simple.
class AuthRepository {
  AuthRepository({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  /// Emits the signed-in user, or null after log out. Used by the AuthGate.
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// Signs in with email and password.
  /// Throws an [AuthFailure] with a message a student can understand.
  Future<User> signIn({required String email, required String password}) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return result.user!;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e.code));
    }
  }

  Future<void> signOut() => _auth.signOut();

  /// Turns Firebase error codes into clear sentences.
  String _messageFor(String code) {
    switch (code) {
      // Newer Firebase projects return 'invalid-credential' for both a wrong
      // password and an unknown email, so nobody can test which emails exist.
      case 'invalid-credential':
      case 'wrong-password':
        return 'Email or password is incorrect.';
      case 'user-not-found':
        return 'No account found for this email.';
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled. Contact the registrar.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a minute and try again.';
      case 'network-request-failed':
        return 'No internet connection. Check your network and try again.';
      default:
        return 'Could not log in ($code). Please try again.';
    }
  }
}

/// A sign-in error with a message that is safe to show on screen.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
