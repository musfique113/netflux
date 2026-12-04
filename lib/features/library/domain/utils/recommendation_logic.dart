import '../entities/media_title.dart';

List<String> topGenres(List<MediaTitle> watched, {int count = 3}) {
  final Map<String, int> counts = <String, int>{};
  for (final MediaTitle title in watched) {
    final List<String> genres = title.genres.isNotEmpty
        ? title.genres
        : <String>[title.genre];
    for (final String genre in genres) {
      final String name = genre.trim();
      if (name.isEmpty) {
        continue;
      }
      counts[name] = (counts[name] ?? 0) + 1;
    }
  }
  final List<MapEntry<String, int>> sorted = counts.entries.toList()
    ..sort((MapEntry<String, int> a, MapEntry<String, int> b) {
      final int byCount = b.value.compareTo(a.value);
      if (byCount != 0) {
        return byCount;
      }
      return a.key.compareTo(b.key);
    });
  return sorted.take(count).map((MapEntry<String, int> e) => e.key).toList();
}

List<MediaTitle> excludeWatched(
  List<MediaTitle> candidates,
  Set<int> watchedTmdbIds,
) {
  return candidates
      .where(
        (MediaTitle title) =>
            title.tmdbId == null || !watchedTmdbIds.contains(title.tmdbId),
      )
      .toList();
}

List<MediaTitle> mergeDeduped(List<List<MediaTitle>> lists, {int limit = 12}) {
  final List<MediaTitle> merged = <MediaTitle>[];
  final Set<String> seen = <String>{};
  final List<List<MediaTitle>> queues = lists
      .map((List<MediaTitle> l) => List<MediaTitle>.of(l))
      .toList();
  bool added = true;
  while (added && merged.length < limit) {
    added = false;
    for (final List<MediaTitle> queue in queues) {
      if (merged.length >= limit) {
        break;
      }
      if (queue.isEmpty) {
        continue;
      }
      final MediaTitle next = queue.removeAt(0);
      if (seen.add(next.id)) {
        merged.add(next);
        added = true;
      }
    }
  }
  return merged;
}
