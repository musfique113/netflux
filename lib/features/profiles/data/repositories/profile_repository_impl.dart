import '../../../library/data/datasources/library_local_datasource.dart';
import '../../../library/domain/entities/media_title.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._database);

  final LibraryDatabase _database;

  @override
  Future<List<UserProfile>> getProfiles() => _database.allProfiles();

  @override
  Future<UserProfile> createProfile(String name, {int colorHex = 0xFFE50914}) =>
      _database.createProfile(name, colorHex: colorHex);

  @override
  Future<void> renameProfile(int id, String name) =>
      _database.renameProfile(id, name);

  @override
  Future<void> deleteProfile(int id) => _database.deleteProfile(id);

  @override
  Future<PersonalRating?> getRating({
    required int profileId,
    int? titleId,
    int? tmdbId,
    required MediaType mediaType,
  }) => _database.ratingForTitle(
    profileId: profileId,
    titleId: titleId,
    tmdbId: tmdbId,
    mediaType: mediaType,
  );

  @override
  Future<void> setRating({
    required int profileId,
    int? titleId,
    int? tmdbId,
    required MediaType mediaType,
    required double rating,
  }) => _database.upsertRating(
    profileId: profileId,
    titleId: titleId,
    tmdbId: tmdbId,
    mediaType: mediaType,
    rating: rating,
  );

  @override
  Future<void> clearRating({
    required int profileId,
    int? titleId,
    int? tmdbId,
    required MediaType mediaType,
  }) => _database.deleteRating(
    profileId: profileId,
    titleId: titleId,
    tmdbId: tmdbId,
    mediaType: mediaType,
  );

  @override
  Future<List<PersonalRating>> getAllRatings(int profileId) =>
      _database.allRatingsForProfile(profileId);
}
