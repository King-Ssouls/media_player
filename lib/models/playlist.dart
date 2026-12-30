class Playlist {
  Playlist({
    this.id,
    required this.name,
    this.description,
    this.coverPath,
    required this.createdAt,
    required this.updatedAt,
    this.favoritePriorityEnabled = false,
    double favoriteWeight = 3.0,
  }) : favoriteWeight = favoriteWeight >= 1.0 && favoriteWeight <= 5.0
           ? favoriteWeight
           : 3.0;

  static const Object _unset = Object();

  final int? id;
  final String name;
  final String? description;
  final String? coverPath;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool favoritePriorityEnabled;
  final double favoriteWeight;

  factory Playlist.fromMap(Map<String, Object?> map) {
    return Playlist(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String?,
      coverPath: map['cover_path'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      favoritePriorityEnabled: map['favorite_priority_enabled'] == 1,
      favoriteWeight: (map['favorite_weight'] as num?)?.toDouble() ?? 3.0,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'cover_path': coverPath,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'favorite_priority_enabled': favoritePriorityEnabled ? 1 : 0,
      'favorite_weight': favoriteWeight,
    };
  }

  Playlist copyWith({
    Object? id = _unset,
    String? name,
    Object? description = _unset,
    Object? coverPath = _unset,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? favoritePriorityEnabled,
    double? favoriteWeight,
  }) {
    return Playlist(
      id: identical(id, _unset) ? this.id : id as int?,
      name: name ?? this.name,
      description: identical(description, _unset)
          ? this.description
          : description as String?,
      coverPath: identical(coverPath, _unset)
          ? this.coverPath
          : coverPath as String?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      favoritePriorityEnabled:
          favoritePriorityEnabled ?? this.favoritePriorityEnabled,
      favoriteWeight: favoriteWeight ?? this.favoriteWeight,
    );
  }
}