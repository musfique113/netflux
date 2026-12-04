enum MediaType { movie, tv }

class MediaTitle {
  const MediaTitle({
    required this.id,
    required this.title,
    required this.mediaType,
    this.tmdbId,
    this.dbId,
    this.year,
    this.releaseDate,
    this.genre = '',
    this.genres = const <String>[],
    this.durationLabel = '',
    this.rating = 0,
    this.voteCount = 0,
    this.overview = '',
    this.posterUrl,
    this.backdropUrl,
    this.posterColor,
    this.progress,
    this.completed = false,
    this.cast = const <String>[],
    this.runtimeMinutes,
    this.seasonCount,
    this.status,
    this.metadataUpdatedAt,
  });

  final String id;
  final int? tmdbId;
  final int? dbId;
  final MediaType mediaType;
  final String title;
  final int? year;
  final String? releaseDate;
  final String genre;
  final List<String> genres;
  final String durationLabel;
  final double rating;
  final int voteCount;
  final String overview;
  final String? posterUrl;
  final String? backdropUrl;
  final int? posterColor;
  final double? progress;
  final bool completed;
  final List<String> cast;
  final int? runtimeMinutes;
  final int? seasonCount;
  final String? status;
  final DateTime? metadataUpdatedAt;

  String get typeLabel => mediaType == MediaType.movie ? 'Movie' : 'Series';

  bool get hasArtwork => posterUrl != null || backdropUrl != null;

  MediaTitle copyWith({
    int? dbId,
    double? progress,
    bool? completed,
    String? releaseDate,
    int? voteCount,
    List<String>? cast,
    int? runtimeMinutes,
    int? seasonCount,
    String? status,
    DateTime? metadataUpdatedAt,
    String? durationLabel,
  }) {
    return MediaTitle(
      id: id,
      tmdbId: tmdbId,
      dbId: dbId ?? this.dbId,
      mediaType: mediaType,
      title: title,
      year: year,
      releaseDate: releaseDate ?? this.releaseDate,
      genre: genre,
      genres: genres,
      durationLabel: durationLabel ?? this.durationLabel,
      rating: rating,
      voteCount: voteCount ?? this.voteCount,
      overview: overview,
      posterUrl: posterUrl,
      backdropUrl: backdropUrl,
      posterColor: posterColor,
      progress: progress ?? this.progress,
      completed: completed ?? this.completed,
      cast: cast ?? this.cast,
      runtimeMinutes: runtimeMinutes ?? this.runtimeMinutes,
      seasonCount: seasonCount ?? this.seasonCount,
      status: status ?? this.status,
      metadataUpdatedAt: metadataUpdatedAt ?? this.metadataUpdatedAt,
    );
  }
}
