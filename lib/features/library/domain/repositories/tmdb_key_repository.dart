abstract class TmdbKeyRepository {
  Future<String?> read();
  Future<void> save(String key);
  Future<void> remove();
}
