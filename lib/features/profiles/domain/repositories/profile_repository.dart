import '../../../library/domain/entities/media_title.dart';
import '../entities/user_profile.dart';

abstract class ProfileRepository {
  Future<List<UserProfile>> getProfiles();

  Future<UserProfile> createProfile(String name, {int colorHex = 0xFFE50914});

  Future<void> renameProfile(int id, String name);

  Future<void> deleteProfile(int id);

  Future<PersonalRating?> getRating({
    required int profileId,
    int? titleId,
    int? tmdbId,
    required MediaType mediaType,
  });

  Future<void> setRating({
    required int profileId,
    int? titleId,
    int? tmdbId,
    required MediaType mediaType,
    required double rating,
  });

  Future<void> clearRating({
    required int profileId,
    int? titleId,
    int? tmdbId,
    required MediaType mediaType,
  });

  Future<List<PersonalRating>> getAllRatings(int profileId);
}
