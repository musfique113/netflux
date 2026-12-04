enum MediaType { movie, tv }

class MediaTitle {
  const MediaTitle({
    required this.id,
    required this.title,
    required this.mediaType,
    this.tmdbId,
    this.dbId,
    this.year,
    this.genre = '',
    this.genres = const <String>[],
    this.durationLabel = '',
    this.rating = 0,
    this.overview = '',
    this.posterUrl,
    this.backdropUrl,
    this.posterColor,
    this.progress,
    this.completed = false,
    this.cast = const <String>[],
    this.runtimeMinutes,
    this.seasonCount,
  });

  final String id;
  final int? tmdbId;
  final int? dbId;
  final MediaType mediaType;
  final String title;
  final int? year;
  final String genre;
  final List<String> genres;
  final String durationLabel;
  final double rating;
  final String overview;
  final String? posterUrl;
  final String? backdropUrl;
  final int? posterColor;
  final double? progress;
  final bool completed;
  final List<String> cast;
  final int? runtimeMinutes;
  final int? seasonCount;

  String get typeLabel => mediaType == MediaType.movie ? 'Movie' : 'Series';

  bool get hasArtwork => posterUrl != null || backdropUrl != null;

  MediaTitle copyWith({double? progress, bool? completed}) {
    return MediaTitle(
      id: id,
      tmdbId: tmdbId,
      dbId: dbId,
      mediaType: mediaType,
      title: title,
      year: year,
      genre: genre,
      genres: genres,
      durationLabel: durationLabel,
      rating: rating,
      overview: overview,
      posterUrl: posterUrl,
      backdropUrl: backdropUrl,
      posterColor: posterColor,
      progress: progress ?? this.progress,
      completed: completed ?? this.completed,
      cast: cast,
      runtimeMinutes: runtimeMinutes,
      seasonCount: seasonCount,
    );
  }
}
