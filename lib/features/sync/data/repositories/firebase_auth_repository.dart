import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../domain/entities/sync_user.dart';
import '../../domain/repositories/auth_repository.dart';

SyncUser _toSyncUser(User user) {
  return SyncUser(
    uid: user.uid,
    email: user.email ?? '',
    displayName: user.displayName,
    photoUrl: user.photoURL,
  );
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._googleSignIn);

  final GoogleSignIn _googleSignIn;
  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (!_initialized) {
      await _googleSignIn.initialize();
      _initialized = true;
    }
  }

  @override
  Stream<SyncUser?> get authStateChanges =>
      FirebaseAuth.instance.authStateChanges().map(
            (User? user) => user == null ? null : _toSyncUser(user),
          );

  @override
  Future<SyncUser?> currentUser() async {
    final User? user = FirebaseAuth.instance.currentUser;
    return user == null ? null : _toSyncUser(user);
  }

  @override
  Future<SyncUser> signInWithGoogle() async {
    await _ensureInitialized();
    final GoogleSignInAccount account =
        await _googleSignIn.authenticate();
    final String? idToken = account.authentication.idToken;
    if (idToken == null) {
      throw StateError('Google sign-in returned no ID token');
    }
    final AuthCredential credential =
        GoogleAuthProvider.credential(idToken: idToken);
    final UserCredential result = await FirebaseAuth.instance
        .signInWithCredential(credential);
    final User? user = result.user;
    if (user == null) {
      throw StateError('Firebase sign-in returned no user');
    }
    return _toSyncUser(user);
  }

  @override
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await FirebaseAuth.instance.signOut();
  }
}
