import '../../domain/entities/sync_user.dart';
import '../../domain/repositories/auth_repository.dart';

class DisabledAuthRepository implements AuthRepository {
  @override
  Stream<SyncUser?> get authStateChanges => Stream<SyncUser?>.value(null);

  @override
  Future<SyncUser?> currentUser() async => null;

  @override
  Future<SyncUser> signInWithGoogle() {
    throw StateError(
      'Sync is not enabled. See README to enable Firebase sync.',
    );
  }

  @override
  Future<void> signOut() async {}
}
