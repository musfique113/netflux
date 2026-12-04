import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../library/domain/entities/media_title.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../profiles/presentation/providers/profile_providers.dart';
import '../../../sync/presentation/providers/sync_providers.dart';
import '../../domain/entities/watchlist_entry.dart';
import '../../domain/repositories/watchlist_repository.dart';
import '../../domain/usecases/watchlist_usecases.dart';
import '../../data/repositories/watchlist_repository_impl.dart';

final Provider<WatchlistRepository> watchlistRepositoryProvider =
    Provider<WatchlistRepository>(
      (Ref ref) => WatchlistRepositoryImpl(
        ref.watch(libraryDatabaseProvider),
        profileId: ref.watch(activeProfileIdProvider),
      ),
    );

final Provider<ToggleWatchlist> toggleWatchlistProvider =
    Provider<ToggleWatchlist>(
      (Ref ref) => ToggleWatchlist(ref.watch(watchlistRepositoryProvider)),
    );

final Provider<GetWatchlist> getWatchlistProvider = Provider<GetWatchlist>(
  (Ref ref) => GetWatchlist(ref.watch(watchlistRepositoryProvider)),
);

final Provider<IsWatchlisted> isWatchlistedProvider = Provider<IsWatchlisted>(
  (Ref ref) => IsWatchlisted(ref.watch(watchlistRepositoryProvider)),
);

class WatchlistNotifier extends AsyncNotifier<List<WatchlistEntry>> {
  @override
  Future<List<WatchlistEntry>> build() async {
    ref.watch(syncVersionProvider);
    ref.watch(activeProfileIdProvider);
    return ref.watch(getWatchlistProvider)();
  }

  Future<bool> toggle(MediaTitle title) async {
    final int? tmdbId = title.tmdbId;
    if (tmdbId == null) {
      return false;
    }
    final int profileId = ref.read(activeProfileIdProvider);
    final WatchlistEntry entry = WatchlistEntry(
      profileId: profileId,
      tmdbId: tmdbId,
      mediaType: title.mediaType,
      title: title.title,
      posterUrl: title.posterUrl,
      addedAt: DateTime.now(),
    );
    final bool saved = await ref.read(toggleWatchlistProvider)(entry);
    if (saved) {
      unawaited(ref.read(syncEngineProvider).enqueueWatchlistAdd(entry));
    } else {
      unawaited(
        ref
            .read(syncEngineProvider)
            .enqueueWatchlistRemove(entry.tmdbId, entry.mediaType.name),
      );
    }
    ref.invalidateSelf();
    return saved;
  }

  bool isSaved(MediaTitle title) {
    final List<WatchlistEntry>? entries = state.value;
    if (entries == null || title.tmdbId == null) {
      return false;
    }
    return entries.any(
      (WatchlistEntry entry) =>
          entry.tmdbId == title.tmdbId && entry.mediaType == title.mediaType,
    );
  }
}

final AsyncNotifierProvider<WatchlistNotifier, List<WatchlistEntry>>
watchlistProvider =
    AsyncNotifierProvider<WatchlistNotifier, List<WatchlistEntry>>(
      WatchlistNotifier.new,
    );
