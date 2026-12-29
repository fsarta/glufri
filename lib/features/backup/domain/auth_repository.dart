// lib/features/backup/domain/auth_repository.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Repository per autenticazione Firebase + Google (gestione web & mobile).
class AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  AuthRepository(this._firebaseAuth, this._googleSignIn);

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();
  User? get currentUser => _firebaseAuth.currentUser;

  /// Login con Google — restituisce [User] se successo, `null` se l'utente annulla.
  Future<User?> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        final GoogleAuthProvider webProvider = GoogleAuthProvider();
        final UserCredential userCredential = await _firebaseAuth
            .signInWithPopup(webProvider);
        return userCredential.user;
      }

      debugPrint('[GoogleSignIn] start authenticate()');
      GoogleSignInAccount? googleUser;

      try {
        googleUser = await _googleSignIn.authenticate();
        debugPrint('[GoogleSignIn] authenticate() completed: $googleUser');
      } on GoogleSignInException catch (gse) {
        debugPrint('[GoogleSignIn] GoogleSignInException: ${gse.code}');
        if (gse.code == GoogleSignInExceptionCode.canceled) {
          debugPrint(
            '[GoogleSignIn] authenticate() was cancelled by user/system.',
          );
          try {
            final fallbackAccount = await _googleSignIn
                .attemptLightweightAuthentication();
            googleUser = fallbackAccount;
          } on Exception catch (fallbackErr, fallbackSt) {
            debugPrint(
              '[GoogleSignIn] fallback attemptLightweightAuthentication error: $fallbackErr\n$fallbackSt',
            );
            return null;
          }
        } else {
          rethrow;
        }
      }

      if (googleUser == null) {
        debugPrint(
          '[GoogleSignIn] No account returned (user cancelled or no account).',
        );
        return null;
      }

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      if (googleAuth.idToken == null) {
        debugPrint('[GoogleSignIn] idToken is null -> abort sign in');
        return null;
      }

      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _firebaseAuth
          .signInWithCredential(credential);

      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      debugPrint(
        'FirebaseAuthException during Google Sign-In: ${e.code} - ${e.message}',
      );
      rethrow;
    } catch (e, st) {
      debugPrint('Generic Error in Google Sign-In: $e\n$st');
      rethrow;
    }
  }

  Future<User?> signUpWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      debugPrint("Errore registrazione: ${e.code} - ${e.message}");
      rethrow;
    }
  }

  Future<User?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      debugPrint("Errore login: ${e.code} - ${e.message}");
      rethrow;
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      debugPrint("Errore reset password: ${e.code} - ${e.message}");
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      try {
        await _googleSignIn.signOut();
      } catch (e) {
        debugPrint("Warning: signOut() su GoogleSignIn ha fallito: $e");
      }
      await _firebaseAuth.signOut();
    } catch (e) {
      debugPrint("Errore durante signOut: $e");
      rethrow;
    }
  }

  /// Elimina l'account Firebase corrente ed effettua il logout.
  Future<void> deleteAccount() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw Exception('No authenticated user to delete.');
    }
    await user.delete();
    await signOut();
  }
}

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final googleSignInProvider = Provider<GoogleSignIn>((ref) {
  return GoogleSignIn.instance;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final firebaseAuth = ref.watch(firebaseAuthProvider);
  final googleSignIn = ref.watch(googleSignInProvider);
  return AuthRepository(firebaseAuth, googleSignIn);
});

final authStateChangesProvider = StreamProvider<User?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo.authStateChanges;
});
