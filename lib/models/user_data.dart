// ALL personal data of ONE user (their favorite books).
// It is saved under that user's id.
class UserData {
  final Set<String> favoriteIds;

  const UserData({this.favoriteIds = const {}});

  static const empty = UserData();

  factory UserData.fromJson(Map<String, dynamic> json) {
    final favorites = (json['favorites'] as List? ?? [])
        .map((id) => id.toString())
        .toSet();

    return UserData(favoriteIds: favorites);
  }

  Map<String, dynamic> toJson() => {'favorites': favoriteIds.toList()};

  UserData copyWith({Set<String>? favoriteIds}) {
    return UserData(favoriteIds: favoriteIds ?? this.favoriteIds);
  }
}
