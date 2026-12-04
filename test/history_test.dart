import 'package:flutter_test/flutter_test.dart';
import 'package:netflux/core/utils/date_format.dart';
import 'package:netflux/features/library/domain/entities/media_file.dart';
import 'package:netflux/features/library/domain/entities/media_title.dart';
import 'package:netflux/features/library/domain/repositories/library_repository.dart';
import 'package:netflux/features/playback/domain/entities/history_item.dart';
import 'package:netflux/features/playback/domain/entities/playback_progress.dart';
import 'package:netflux/features/playback/domain/repositories/playback_repository.dart';
import 'package:netflux/features/playback/domain/usecases/get_playback_history.dart';

class _FakePlaybackRepository implements PlaybackRepository {
  _FakePlaybackRepository(this.rows);

  final List<PlaybackProgress> rows;

  @override
  Future<List<PlaybackProgress>> allProgress() async => rows;

  @override
  Future<void> clearProgress(int mediaFileId) async {}

  @override
  Future<List<PlaybackProgress>> inProgress() async => rows
      .where((PlaybackProgress r) => !r.completed && r.positionMs > 0)
      .toList();

  @override
  Future<PlaybackProgress?> progressFor(int mediaFileId) async =>
      rows.where((PlaybackProgress r) => r.mediaFileId == mediaFileId).firstOrNull;

  @override
  Future<void> saveProgress(PlaybackProgress progress) async {}
}

class _FakeLibraryRepository implements LibraryRepository {
  _FakeLibraryRepository(this.files, this.titles);

  final List<MediaFile> files;
  final List<MediaTitle> titles;

  @override
  Future<MediaTitle?> findTitleByTmdb(int tmdbId, MediaType mediaType) async =>
      null;

  @override
  Future<List<MediaTitle>> getLibraryTitles() async => titles;

  @override
  Future<List<MediaFile>> getMediaFiles() async => files;

  @override
  Future<List<MediaFile>> getUnmatchedFiles() async => <MediaFile>[];

  @override
  Future<void> linkFileToTitle(int fileId, int titleId) async {}

  @override
  Future<MediaFile> saveMediaFile(MediaFile file) async => file;

  @override
  Future<MediaTitle> saveTitle(MediaTitle title) async => title;
}

MediaFile _file(int id, int? titleId) {
  return MediaFile(
    id: id,
    titleId: titleId,
    filePath: '/videos/file$id.mp4',
    fileName: 'file$id.mp4',
    createdAt: DateTime(2026, 12, 4),
  );
}

MediaTitle _title(int dbId) {
  return MediaTitle(
    id: 'db:$dbId',
    dbId: dbId,
    tmdbId: dbId,
    mediaType: MediaType.movie,
    title: 'Title $dbId',
  );
}

PlaybackProgress _progress(int fileId, DateTime updatedAt) {
  return PlaybackProgress(
    mediaFileId: fileId,
    positionMs: 60000,
    durationMs: 600000,
    completed: false,
    updatedAt: updatedAt,
  );
}

void main() {
  group('GetPlaybackHistory', () {
    test('keeps most-recent-first order from the repository', () async {
      final GetPlaybackHistory getHistory = GetPlaybackHistory(
        _FakePlaybackRepository(<PlaybackProgress>[
          _progress(1, DateTime(2026, 12, 4, 15, 0)),
          _progress(2, DateTime(2026, 12, 4, 14, 0)),
          _progress(3, DateTime(2026, 12, 4, 13, 0)),
        ]),
        _FakeLibraryRepository(
          <MediaFile>[_file(1, 1), _file(2, 2), _file(3, 3)],
          <MediaTitle>[_title(1), _title(2), _title(3)],
        ),
      );
      final List<HistoryItem> items = await getHistory();
      expect(
        items.map((HistoryItem i) => i.file.id),
        <int?>[1, 2, 3],
      );
      expect(items.first.displayTitle, 'Title 1');
    });

    test('skips progress rows whose file no longer exists', () async {
      final GetPlaybackHistory getHistory = GetPlaybackHistory(
        _FakePlaybackRepository(<PlaybackProgress>[
          _progress(1, DateTime(2026, 12, 4, 15, 0)),
          _progress(99, DateTime(2026, 12, 4, 14, 30)),
          _progress(2, DateTime(2026, 12, 4, 14, 0)),
        ]),
        _FakeLibraryRepository(
          <MediaFile>[_file(1, 1), _file(2, 2)],
          <MediaTitle>[_title(1), _title(2)],
        ),
      );
      final List<HistoryItem> items = await getHistory();
      expect(
        items.map((HistoryItem i) => i.file.id),
        <int?>[1, 2],
      );
    });

    test('falls back to the file name when the title is unknown', () async {
      final GetPlaybackHistory getHistory = GetPlaybackHistory(
        _FakePlaybackRepository(<PlaybackProgress>[
          _progress(7, DateTime(2026, 12, 4, 15, 0)),
        ]),
        _FakeLibraryRepository(
          <MediaFile>[_file(7, null)],
          <MediaTitle>[],
        ),
      );
      final List<HistoryItem> items = await getHistory();
      expect(items.length, 1);
      expect(items.first.displayTitle, 'file7.mp4');
    });

    test('returns an empty list when there is no progress', () async {
      final GetPlaybackHistory getHistory = GetPlaybackHistory(
        _FakePlaybackRepository(<PlaybackProgress>[]),
        _FakeLibraryRepository(<MediaFile>[], <MediaTitle>[]),
      );
      expect(await getHistory(), isEmpty);
    });
  });

  group('GetAllProgress', () {
    test('maps rows by media file id', () async {
      final Map<int, PlaybackProgress> map = await GetAllProgress(
        _FakePlaybackRepository(<PlaybackProgress>[
          _progress(1, DateTime(2026, 12, 4, 15, 0)),
          _progress(2, DateTime(2026, 12, 4, 14, 0)),
        ]),
      )();
      expect(map.keys, <int>{1, 2});
      expect(map[1]?.positionMs, 60000);
    });
  });

  group('relativeDate', () {
    test('labels today and yesterday', () {
      final DateTime now = DateTime.now();
      expect(relativeDate(now), 'Today');
      expect(
        relativeDate(now.subtract(const Duration(days: 1))),
        'Yesterday',
      );
    });

    test('formats older dates', () {
      expect(relativeDate(DateTime(2026, 11, 28, 10, 0)), 'Nov 28, 2026');
    });
  });
}
