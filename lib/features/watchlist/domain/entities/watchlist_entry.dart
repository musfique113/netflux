import '../../../library/domain/entities/media_title.dart';

class WatchlistEntry {
  const WatchlistEntry({
    required this.tmdbId,
    required this.mediaType,
    required this.title,
    this.posterUrl,
    required this.addedAt,
  });

  final int tmdbId;
  final MediaType mediaType;
  final String title;
  final String? posterUrl;
  final DateTime addedAt;

  MediaTitle toMediaTitle() {
    return MediaTitle(
      id: 'tmdb:$tmdbId',
      tmdbId: tmdbId,
      mediaType: mediaType,
      title: title,
      posterUrl: posterUrl,
    );
  }
}
