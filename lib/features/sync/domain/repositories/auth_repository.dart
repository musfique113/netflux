import '../entities/sync_user.dart';

abstract class AuthRepository {
  Stream<SyncUser?> get authStateChanges;

  Future<SyncUser?> currentUser();

  Future<SyncUser> signInWithGoogle();

  Future<void> signOut();
}
