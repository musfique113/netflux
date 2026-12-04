import '../../../library/domain/entities/media_title.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    this.colorHex = 0xFFE50914,
    this.isDefault = false,
    required this.createdAt,
  });

  final int id;
  final String name;
  final int colorHex;
  final bool isDefault;
  final DateTime createdAt;

  UserProfile copyWith({String? name, int? colorHex, bool? isDefault}) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt,
    );
  }
}

class PersonalRating {
  const PersonalRating({
    this.id,
    required this.profileId,
    this.titleId,
    this.tmdbId,
    required this.mediaType,
    required this.rating,
    required this.updatedAt,
  });

  final int? id;
  final int profileId;
  final int? titleId;
  final int? tmdbId;
  final MediaType mediaType;
  final double rating;
  final DateTime updatedAt;
}
