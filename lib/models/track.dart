class Track {
  const Track({
    this.id,
    required this.title,
    required this.artist,
    this.album,
    this.genreId,
    this.releaseYear,
    required this.duration,
    required this.filePath,
    this.coverPath,
    required this.fileSize,
    this.isFavorite = false,
    required this.createdAt,
  });

  static const Object _unset = Object();

  final int? id;
  final String title;
  final String artist;
  final String? album;
  final int? genreId;
  final int? releaseYear;
  final int duration;
  final String filePath;
  final String? coverPath;
  final int fileSize;
  final bool isFavorite;
  final DateTime createdAt;

  factory Track.fromMap(Map<String, Object?> map) {
    return Track(
      id: map['id'] as int?,
      title: map['title'] as String,
      artist: map['artist'] as String,
      album: map['album'] as String?,
      genreId: map['genre_id'] as int?,
      releaseYear: map['release_year'] as int?,
      duration: map['duration'] as int,
      filePath: map['file_path'] as String,
      coverPath: map['cover_path'] as String?,
      fileSize: map['file_size'] as int,
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'genre_id': genreId,
      'release_year': releaseYear,
      'duration': duration,
      'file_path': filePath,
      'cover_path': coverPath,
      'file_size': fileSize,
      'is_favorite': isFavorite ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Track copyWith({
    Object? id = _unset,
    String? title,
    String? artist,
    Object? album = _unset,
    Object? genreId = _unset,
    Object? releaseYear = _unset,
    int? duration,
    String? filePath,
    Object? coverPath = _unset,
    int? fileSize,
    bool? isFavorite,
    DateTime? createdAt,
  }) {
    return Track(
      id: identical(id, _unset) ? this.id : id as int?,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: identical(album, _unset) ? this.album : album as String?,
      genreId: identical(genreId, _unset) ? this.genreId : genreId as int?,
      releaseYear: identical(releaseYear, _unset)
          ? this.releaseYear
          : releaseYear as int?,
      duration: duration ?? this.duration,
      filePath: filePath ?? this.filePath,
      coverPath: identical(coverPath, _unset)
          ? this.coverPath
          : coverPath as String?,
      fileSize: fileSize ?? this.fileSize,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}