import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/remote_snapshot.dart';
import '../../domain/repositories/sync_remote_repository.dart';

class FirestoreSyncRemote implements SyncRemoteRepository {
  FirestoreSyncRemote([FirebaseFirestore? firestore])
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _userCollection(String uid) =>
      _firestore.collection('users').doc(uid).collection('sync');

  CollectionReference<Map<String, dynamic>> _progress(
    String uid,
  ) =>
      _userCollection(uid).doc('data').collection('progress');

  CollectionReference<Map<String, dynamic>> _watchlist(
    String uid,
  ) =>
      _userCollection(uid).doc('data').collection('watchlist');

  DocumentReference<Map<String, dynamic>> _preferencesDoc(String uid) =>
      _userCollection(uid).doc('preferences');

  @override
  Future<List<RemoteProgress>> fetchProgress(String uid) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot =
        await _progress(uid).get();
    return snapshot.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
              RemoteProgress.fromJson(doc.data()),
        )
        .toList();
  }

  @override
  Future<void> putProgress(String uid, RemoteProgress progress) async {
    await _progress(uid)
        .doc(progress.mediaFileId.toString())
        .set(progress.toJson());
  }

  @override
  Future<void> deleteProgress(String uid, int mediaFileId) async {
    await _progress(uid).doc(mediaFileId.toString()).delete();
  }

  @override
  Future<List<RemoteWatchlistEntry>> fetchWatchlist(String uid) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot =
        await _watchlist(uid).get();
    return snapshot.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
              RemoteWatchlistEntry.fromJson(doc.data()),
        )
        .toList();
  }

  @override
  Future<void> putWatchlistEntry(
    String uid,
    RemoteWatchlistEntry entry,
  ) async {
    await _watchlist(uid)
        .doc('${entry.tmdbId}_${entry.mediaType}')
        .set(entry.toJson());
  }

  @override
  Future<void> deleteWatchlistEntry(
    String uid,
    int tmdbId,
    String mediaType,
  ) async {
    await _watchlist(uid).doc('${tmdbId}_$mediaType').delete();
  }

  @override
  Future<RemotePreferences?> fetchPreferences(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> doc =
        await _preferencesDoc(uid).get();
    final Map<String, dynamic>? data = doc.data();
    if (data == null) {
      return null;
    }
    return RemotePreferences.fromJson(data);
  }

  @override
  Future<void> putPreferences(
    String uid,
    RemotePreferences prefs,
  ) async {
    await _preferencesDoc(uid).set(prefs.toJson());
  }
}
