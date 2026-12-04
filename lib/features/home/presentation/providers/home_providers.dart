import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../library/domain/entities/media_title.dart';
import '../../../library/domain/usecases/get_recommendations.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../playback/domain/entities/history_item.dart';
import '../../../playback/presentation/providers/player_providers.dart';

final FutureProvider<List<MediaTitle>> recommendationsProvider =
    FutureProvider<List<MediaTitle>>((Ref ref) async {
  final List<HistoryItem> history =
      await ref.watch(playbackHistoryProvider.future);
  final List<MediaTitle> watchedTitles = <MediaTitle>[
    for (final HistoryItem item in history)
      if (item.title != null) item.title!,
  ];
  final List<MediaTitle> trending =
      await ref.watch(trendingProvider.future);
  final GetRecommendations getRecommendations =
      GetRecommendations(ref.watch(tmdbDataSourceProvider));
  return getRecommendations(
    watchedTitles: watchedTitles,
    fallback: trending,
  );
});
