import '../../domain/entities/media_file.dart';
import '../../domain/entities/media_title.dart';
import '../../domain/utils/filename_parser.dart';
import '../datasources/library_local_datasource.dart';

class LocalLibraryOrganizer {
  const LocalLibraryOrganizer._();

  static Future<MediaFile> groupLocally(
    LibraryDatabase db,
    MediaFile file,
    ParsedFilename parsed,
  ) async {
    if (file.titleId != null ||
        parsed.classification == MediaClassification.unknown ||
        parsed.title.trim().isEmpty) {
      return file;
    }

    final MediaType mediaType = parsed.isTv ? MediaType.tv : MediaType.movie;
    MediaTitle? existing = await db.findTitleByNormalizedName(
      parsed.title,
      mediaType,
    );
    existing ??= await db.upsertTitle(
      MediaTitle(
        id: 'local:${mediaType.name}:${parsed.title.toLowerCase()}',
        title: parsed.title,
        mediaType: mediaType,
        year: parsed.year,
        seasonCount: mediaType == MediaType.tv ? (parsed.season ?? 1) : null,
      ),
    );

    if (existing.dbId == null) return file;

    final MediaFile updated = file.copyWith(titleId: existing.dbId);
    if (file.id != null) {
      await db.updateMediaFile(updated);
    }

    if (mediaType == MediaType.tv && existing.tmdbId == null) {
      await _refreshLocalSeasonCount(db, existing.dbId!);
    }
    return updated;
  }

  static Future<void> _refreshLocalSeasonCount(
    LibraryDatabase db,
    int titleId,
  ) async {
    final List<MediaFile> allFiles = await db.allMediaFiles();
    final Set<int> seasons = allFiles
        .where((MediaFile f) => f.titleId == titleId)
        .map((MediaFile f) => f.season ?? 1)
        .toSet();
    if (seasons.isNotEmpty) {
      await db.updateTitleSeasonCount(titleId, seasons.length);
    }
  }

  static Future<int> organizeUnlinkedFiles(LibraryDatabase db) async {
    final List<MediaFile> unlinked = await db.unmatchedMediaFiles();
    int organized = 0;
    for (final MediaFile file in unlinked) {
      if (file.id == null) continue;
      final ParsedFilename parsed = parseMediaPath(
        file.relativePath ?? file.fileName,
      );
      final MediaFile updated = file.copyWith(
        season: file.season ?? parsed.season,
        episode: file.episode ?? parsed.episode,
        quality: file.quality ?? parsed.quality,
        resolution: file.resolution ?? parsed.resolution,
        normalizedTitle: parsed.normalizedTitle,
        parsedYear: parsed.year,
      );
      final MediaFile result = await groupLocally(db, updated, parsed);
      if (result.titleId != null) {
        organized++;
      }
    }
    return organized;
  }
}
