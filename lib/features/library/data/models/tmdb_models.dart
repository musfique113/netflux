import '../../domain/entities/media_title.dart';

String? tmdbPosterUrl(String? path) =>
    path == null ? null : 'https://image.tmdb.org/t/p/w500$path';

String? tmdbBackdropUrl(String? path) =>
    path == null ? null : 'https://image.tmdb.org/t/p/w780$path';

int? _yearFromDate(String? date) {
  if (date == null || date.length < 4) {
    return null;
  }
  return int.tryParse(date.substring(0, 4));
}

String _durationLabel(Map<String, dynamic> json, MediaType type) {
  if (type == MediaType.movie) {
    final int? runtime = json['runtime'] as int?;
    if (runtime == null || runtime <= 0) {
      return '';
    }
    final int hours = runtime ~/ 60;
    final int minutes = runtime % 60;
    return hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m';
  }
  final List<dynamic>? seasons = json['seasons'] as List<dynamic>?;
  final int count = seasons == null
      ? 0
      : seasons
            .where(
              (dynamic s) => (s as Map<String, dynamic>)['season_number'] != 0,
            )
            .length;
  if (count <= 0) {
    return '';
  }
  return count == 1 ? '1 Season' : '$count Seasons';
}

MediaTitle tmdbSummaryToTitle(
  Map<String, dynamic> json,
  MediaType type,
  Map<int, String> genreNames,
) {
  final String title =
      (json['title'] as String?) ??
      (json['name'] as String?) ??
      'Unknown title';
  final String date =
      (json['release_date'] as String?) ??
      (json['first_air_date'] as String?) ??
      '';
  final List<dynamic> genreIds =
      json['genre_ids'] as List<dynamic>? ?? <dynamic>[];
  final List<String> genres = genreIds
      .map((dynamic id) => genreNames[id as int])
      .whereType<String>()
      .toList();
  return MediaTitle(
    id: 'tmdb:${json['id']}',
    tmdbId: json['id'] as int?,
    mediaType: type,
    title: title,
    year: _yearFromDate(date),
    releaseDate: date.isEmpty ? null : date,
    genre: genres.isEmpty ? '' : genres.first,
    genres: genres,
    rating: (json['vote_average'] as num?)?.toDouble() ?? 0,
    voteCount: (json['vote_count'] as num?)?.toInt() ?? 0,
    overview: (json['overview'] as String?) ?? '',
    posterUrl: tmdbPosterUrl(json['poster_path'] as String?),
    backdropUrl: tmdbBackdropUrl(json['backdrop_path'] as String?),
  );
}

MediaTitle tmdbDetailsToTitle(
  Map<String, dynamic> json,
  MediaType type, {
  List<String> cast = const <String>[],
}) {
  final String title =
      (json['title'] as String?) ??
      (json['name'] as String?) ??
      'Unknown title';
  final String date =
      (json['release_date'] as String?) ??
      (json['first_air_date'] as String?) ??
      '';
  final List<dynamic> genreJson =
      json['genres'] as List<dynamic>? ?? <dynamic>[];
  final List<String> genres = genreJson
      .map((dynamic g) => (g as Map<String, dynamic>)['name'] as String?)
      .whereType<String>()
      .toList();
  final List<dynamic>? seasons = json['seasons'] as List<dynamic>?;
  final int? seasonCount = seasons
      ?.where((dynamic s) => (s as Map<String, dynamic>)['season_number'] != 0)
      .length;
  return MediaTitle(
    id: 'tmdb:${json['id']}',
    tmdbId: json['id'] as int?,
    mediaType: type,
    title: title,
    year: _yearFromDate(date),
    releaseDate: date.isEmpty ? null : date,
    genre: genres.isEmpty ? '' : genres.first,
    genres: genres,
    durationLabel: _durationLabel(json, type),
    rating: (json['vote_average'] as num?)?.toDouble() ?? 0,
    voteCount: (json['vote_count'] as num?)?.toInt() ?? 0,
    overview: (json['overview'] as String?) ?? '',
    posterUrl: tmdbPosterUrl(json['poster_path'] as String?),
    backdropUrl: tmdbBackdropUrl(json['backdrop_path'] as String?),
    cast: cast,
    runtimeMinutes: json['runtime'] as int?,
    seasonCount: seasonCount,
    status: json['status'] as String?,
    metadataUpdatedAt: DateTime.now(),
  );
}

class TmdbSeason {
  const TmdbSeason({
    required this.seasonNumber,
    required this.name,
    required this.episodeCount,
    this.overview = '',
    this.posterUrl,
    this.airDate,
  });

  final int seasonNumber;
  final String name;
  final int episodeCount;
  final String overview;
  final String? posterUrl;
  final String? airDate;

  factory TmdbSeason.fromJson(Map<String, dynamic> json) {
    final String? rawAirDate = json['air_date'] as String?;
    return TmdbSeason(
      seasonNumber: (json['season_number'] as int?) ?? 0,
      name: (json['name'] as String?) ?? '',
      episodeCount: (json['episode_count'] as int?) ?? 0,
      overview: (json['overview'] as String?) ?? '',
      posterUrl: tmdbPosterUrl(json['poster_path'] as String?),
      airDate: rawAirDate != null && rawAirDate.isNotEmpty ? rawAirDate : null,
    );
  }
}

class TmdbEpisode {
  const TmdbEpisode({
    required this.episodeNumber,
    required this.name,
    this.overview = '',
    this.runtimeMinutes,
    this.stillUrl,
    this.airDate,
    this.voteAverage = 0,
  });

  final int episodeNumber;
  final String name;
  final String overview;
  final int? runtimeMinutes;
  final String? stillUrl;
  final String? airDate;
  final double voteAverage;

  factory TmdbEpisode.fromJson(Map<String, dynamic> json) {
    final String? rawAirDate = json['air_date'] as String?;
    return TmdbEpisode(
      episodeNumber: (json['episode_number'] as int?) ?? 0,
      name: (json['name'] as String?) ?? '',
      overview: (json['overview'] as String?) ?? '',
      runtimeMinutes: json['runtime'] as int?,
      stillUrl: tmdbBackdropUrl(json['still_path'] as String?),
      airDate: rawAirDate != null && rawAirDate.isNotEmpty ? rawAirDate : null,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
    );
  }
}
