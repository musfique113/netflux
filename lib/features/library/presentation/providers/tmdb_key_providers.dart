import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/tmdb_remote_datasource.dart';
import '../../data/repositories/secure_tmdb_key_repository.dart';
import '../../domain/repositories/tmdb_key_repository.dart';

final Provider<TmdbKeyRepository> tmdbKeyRepositoryProvider =
    Provider<TmdbKeyRepository>((Ref ref) => SecureTmdbKeyRepository());

final Provider<String> buildTimeTmdbKeyProvider = Provider<String>(
  (Ref ref) => const String.fromEnvironment('TMDB_API_KEY'),
);

final Provider<TmdbRemoteDataSource Function(String)>
tmdbClientFactoryProvider = Provider<TmdbRemoteDataSource Function(String)>(
  (Ref ref) =>
      (String key) => TmdbRemoteDataSource(apiKey: key),
);

class TmdbKeyController extends AsyncNotifier<String?> {
  @override
  Future<String?> build() => ref.watch(tmdbKeyRepositoryProvider).read();

  Future<void> save(String value) async {
    final String key = value.trim();
    if (key.isEmpty) {
      throw const TmdbNoKeyException();
    }
    await future;
    await ref.read(tmdbClientFactoryProvider)(key).validateKey();
    await ref.read(tmdbKeyRepositoryProvider).save(key);
    if (ref.mounted) {
      state = AsyncData<String?>(key);
    }
  }

  Future<void> remove() async {
    await future;
    await ref.read(tmdbKeyRepositoryProvider).remove();
    if (ref.mounted) {
      state = const AsyncData<String?>(null);
    }
  }
}

final AsyncNotifierProvider<TmdbKeyController, String?> tmdbKeyProvider =
    AsyncNotifierProvider<TmdbKeyController, String?>(
      TmdbKeyController.new,
      retry: (int _, Object _) => null,
    );
