import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../library/domain/entities/media_title.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';

const String _activeProfileKey = 'netflux_active_profile_id';

final Provider<ProfileRepository> profileRepositoryProvider =
    Provider<ProfileRepository>(
      (Ref ref) => ProfileRepositoryImpl(ref.watch(libraryDatabaseProvider)),
    );

class ActiveProfileIdNotifier extends Notifier<int> {
  @override
  int build() {
    _restore();
    return 1;
  }

  Future<void> _restore() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final int? saved = prefs.getInt(_activeProfileKey);
      if (saved != null && saved > 0 && ref.mounted) {
        final List<UserProfile> profiles = await ref
            .read(profileRepositoryProvider)
            .getProfiles();
        if (profiles.any((UserProfile p) => p.id == saved) && ref.mounted) {
          state = saved;
        }
      }
    } catch (_) {
      // Keep default profile 1 when preferences are unavailable.
    }
  }

  Future<void> select(int profileId) async {
    if (state == profileId) return;
    state = profileId;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_activeProfileKey, profileId);
    } catch (_) {}
  }
}

final NotifierProvider<ActiveProfileIdNotifier, int> activeProfileIdProvider =
    NotifierProvider<ActiveProfileIdNotifier, int>(ActiveProfileIdNotifier.new);

final FutureProvider<List<UserProfile>> profilesProvider =
    FutureProvider<List<UserProfile>>((Ref ref) async {
      return ref.watch(profileRepositoryProvider).getProfiles();
    });

final FutureProvider<UserProfile> activeProfileProvider =
    FutureProvider<UserProfile>((Ref ref) async {
      final int activeId = ref.watch(activeProfileIdProvider);
      final List<UserProfile> profiles = await ref.watch(
        profilesProvider.future,
      );
      return profiles.where((UserProfile p) => p.id == activeId).firstOrNull ??
          (profiles.isNotEmpty
              ? profiles.first
              : UserProfile(
                  id: 1,
                  name: 'Default',
                  isDefault: true,
                  createdAt: DateTime.now(),
                ));
    });

final titlePersonalRatingProvider =
    FutureProvider.family<
      PersonalRating?,
      ({int? titleId, int? tmdbId, MediaType mediaType})
    >((Ref ref, key) async {
      final int profileId = ref.watch(activeProfileIdProvider);
      return ref
          .watch(profileRepositoryProvider)
          .getRating(
            profileId: profileId,
            titleId: key.titleId,
            tmdbId: key.tmdbId,
            mediaType: key.mediaType,
          );
    });

final FutureProvider<List<PersonalRating>> activeProfileRatingsProvider =
    FutureProvider<List<PersonalRating>>((Ref ref) async {
      final int profileId = ref.watch(activeProfileIdProvider);
      return ref.watch(profileRepositoryProvider).getAllRatings(profileId);
    });
