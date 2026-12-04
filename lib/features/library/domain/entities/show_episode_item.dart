import 'media_file.dart';

class ShowEpisodeItem {
  const ShowEpisodeItem({
    required this.seasonNumber,
    required this.episodeNumber,
    required this.title,
    this.overview = '',
    this.runtimeMinutes,
    this.stillUrl,
    this.airDate,
    this.localFile,
  });

  final int seasonNumber;
  final int episodeNumber;
  final String title;
  final String overview;
  final int? runtimeMinutes;
  final String? stillUrl;
  final String? airDate;
  final MediaFile? localFile;

  bool get isOnDevice => localFile != null && localFile!.isAvailable;

  String get code => 'S${seasonNumber}E$episodeNumber';
}

class ShowSeasonSummary {
  const ShowSeasonSummary({
    required this.seasonNumber,
    required this.localCount,
    this.tmdbEpisodeCount = 0,
  });

  final int seasonNumber;
  final int localCount;
  final int tmdbEpisodeCount;

  String get shortLabel => 'S$seasonNumber';

  String get label => 'Season $seasonNumber';
}
