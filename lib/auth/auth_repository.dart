// Authors: Christos Georgakopoulos, Britney Ferguson
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Global authentication state for the whole app.
///
/// Provided once at the root via `ChangeNotifierProvider`, so any widget can
/// read the signed-in user with `context.watch<AuthRepository>().user` or call
/// actions with `context.read<AuthRepository>().signOut()`.
class AuthRepository extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // Specific instance for Google auth
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  late final StreamSubscription<User?> _authSub;
  Future<void>? _googleInit;

  User? _user;
  User? get user => _user;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  AuthRepository() {
    _user = _auth.currentUser;
    // Firebase emits on sign-in and sign-out; every listening widget rebuilds.
    _authSub = _auth.authStateChanges().listen((User? user) {
      _user = user;
      notifyListeners();
    });
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Runs [action] with the loading flag set, and rethrows any failure as an
  /// [AuthFailure] carrying a message that can be shown to the user.
  Future<void> _run(Future<void> Function() action) async {
    _setLoading(true);
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_firebaseMessage(e));
    } on GoogleSignInException catch (e) {
      throw AuthFailure(_googleMessage(e));
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signIn(String email, String password) => _run(() async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  });

  Future<void> signUp(String email, String password) => _run(() async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  });

  /// Signs in with a Google account. The first sign-in with a given Google
  /// account also registers it in Firebase, so this serves both the login and
  /// the registration screens.
  Future<void> signInWithGoogle() => _run(() async {
    await _ensureGoogleInit();
    final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();
    final String? idToken = googleUser.authentication.idToken;
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    await _auth.signInWithCredential(credential);
  });

  /// `GoogleSignIn.initialize` must run exactly once before other calls.
  Future<void> _ensureGoogleInit() async {
    try {
      await (_googleInit ??= _googleSignIn.initialize());
    } catch (_) {
      _googleInit = null; // let the next attempt retry
      rethrow;
    }
  }

  Future<void> sendPasswordReset(String email) => _run(() async {
    await _auth.sendPasswordResetEmail(email: email);
  });

  Future<void> signOut() => _run(() async {
    // Also clear the Google session so the account picker shows next time.
    final usedGoogle =
        _user?.providerData.any((p) => p.providerId == 'google.com') ?? false;
    if (usedGoogle) {
      await _ensureGoogleInit();
      await _googleSignIn.signOut();
    }
    await _auth.signOut();
  });

  /// Which providers the current user signed in with, e.g. "Email" or "Google".
  String get providerLabel {
    final ids = _user?.providerData.map((p) => p.providerId) ?? const [];
    final labels = ids.map(
      (id) => switch (id) {
        'password' => 'Email',
        'google.com' => 'Google',
        _ => id,
      },
    );
    return labels.isEmpty ? 'Unknown' : labels.join(', ');
  }

  // Converter between Firebase authentication exceptions to human-readable messages to display to the user
  String _firebaseMessage(FirebaseAuthException e) => switch (e.code) {
    'invalid-email' => 'That email address is not valid.',
    'user-disabled' => 'This account has been disabled.',
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => 'Incorrect email or password.',
    'email-already-in-use' => 'An account already exists for that email.',
    'weak-password' => 'Password is too weak (use at least 6 characters).',
    'too-many-requests' => 'Too many attempts. Try again later.',
    'network-request-failed' => 'Network error. Check your connection.',
    'account-exists-with-different-credential' =>
      'This email is registered with a different sign-in method.',
    _ => e.message ?? 'Authentication failed (${e.code}).',
  };

  // Same thing but for Google Authentication
  String _googleMessage(GoogleSignInException e) => switch (e.code) {
    GoogleSignInExceptionCode.canceled => 'Google sign-in was canceled.',
    GoogleSignInExceptionCode.clientConfigurationError =>
      'Google sign-in is not configured. Check the SHA-1 fingerprint and '
          'google-services.json.',
    _ => e.description ?? 'Google sign-in failed (${e.code.name}).',
  };

  @override
  void dispose() {
    _authSub.cancel();
    super.dispose();
  }
}

/// An authentication error with a user-facing message.
class AuthFailure implements Exception {
  final String message;
  const AuthFailure(this.message);

  @override
  String toString() => message;
}
