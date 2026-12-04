import 'media_title.dart';

enum UpcomingKind { movieRelease, tvEpisode }

class UpcomingItem {
  const UpcomingItem({
    required this.kind,
    required this.title,
    required this.tmdbId,
    required this.mediaType,
    this.posterUrl,
    this.backdropUrl,
    this.airDate,
    this.seasonNumber,
    this.episodeNumber,
    this.episodeName,
    this.overview = '',
    this.inLocalLibrary = false,
  });

  final UpcomingKind kind;
  final String title;
  final int tmdbId;
  final MediaType mediaType;
  final String? posterUrl;
  final String? backdropUrl;
  final String? airDate;
  final int? seasonNumber;
  final int? episodeNumber;
  final String? episodeName;
  final String overview;
  final bool inLocalLibrary;

  String get episodeCode {
    if (seasonNumber == null || episodeNumber == null) return '';
    final String s = seasonNumber!.toString().padLeft(2, '0');
    final String e = episodeNumber!.toString().padLeft(2, '0');
    return 'S${s}E$e';
  }
}
