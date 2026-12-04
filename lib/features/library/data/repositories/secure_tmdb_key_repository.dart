import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/repositories/tmdb_key_repository.dart';

class SecureTmdbKeyRepository implements TmdbKeyRepository {
  SecureTmdbKeyRepository({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.unlocked_this_device,
            ),
            mOptions: MacOsOptions(usesDataProtectionKeychain: false),
          );

  static const String _key = 'netflux.tmdb_api_key';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() async {
    final String? value = await _storage.read(key: _key);
    final String? trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  @override
  Future<void> save(String key) => _storage.write(key: _key, value: key);

  @override
  Future<void> remove() => _storage.delete(key: _key);
}
