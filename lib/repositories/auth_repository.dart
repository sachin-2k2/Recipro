import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';

//abstract Interface
abstract class AuthRepository {
  Stream<UserModel?> get authStateChanges;
  Future<void> signInWithEmail(String email, String password);
  Future<void> signUpWithEmail(String email, String password);
  Future<void> signInWithGoogle();
  Future<void> signOut();
   Future<void> sendPasswordResetEmail(String email);  // ← NEW
  Future<void> sendEmailVerification();               // ← NEW
  bool get isEmailVerified;
  UserModel? get currentUser;
}

//Firebase Implementation
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._googleSignIn);
  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  //auth state stream
  @override
  Stream<UserModel?> get authStateChanges {
    return _auth.authStateChanges().map(
      (user) => user == null ? null : UserModel.fromFirebase(user),
    );
  }

  @override
  UserModel? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : UserModel.fromFirebase(user);
  }

  @override
  Future<void> signInWithEmail(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  @override
  Future<void> signUpWithEmail(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  @override
  Future<void> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

    if (googleUser != null) {
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await _auth.signInWithCredential(credential);
    }
  }

  @override
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

   // ── Forgot password ─────────────────────────────────────────
  @override
  Future<void> sendPasswordResetEmail(String email) async {
    final trimEmail = email.trim();
    
    // Workaround for Firebase Email Enumeration Protection:
    // Try to create the user to check if they already exist.
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: trimEmail, 
        password: 'DummyPassword!@#1234',
      );
      // If it succeeds, the user did NOT exist. Delete the dummy user.
      await cred.user?.delete();
      throw FirebaseAuthException(code: 'user-not-found', message: 'No account found with this email');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        // The user EXISTS! We can now safely send the password reset email.
        await _auth.sendPasswordResetEmail(email: trimEmail);
      } else {
        // Propagate other errors (like invalid-email)
        throw Exception(e.code);
      }
    }
  }

  // ── Send email verification ──────────────────────────────────
  @override
  Future<void> sendEmailVerification() async {
    await _auth.currentUser?.sendEmailVerification();
  }

  // ── Check if email is verified ───────────────────────────────
  @override
  bool get isEmailVerified =>
      _auth.currentUser?.emailVerified ?? false;
}

//Riverpod Providers
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final auth = FirebaseAuth.instance;
  auth.setSettings(appVerificationDisabledForTesting: true); // ← disables reCAPTCHA
  return FirebaseAuthRepository(auth, GoogleSignIn());
});

final authStateProvider = StreamProvider<UserModel?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});
