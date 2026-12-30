class Genre {
  const Genre({this.id, required this.name});

  static const Object _unset = Object();

  final int? id;
  final String name;

  factory Genre.fromMap(Map<String, Object?> map) {
    return Genre(
      id: map['id'] as int?,
      name: map['name'] as String,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
    };
  }

  Genre copyWith({Object? id = _unset, String? name}) {
    return Genre(
      id: identical(id, _unset) ? this.id : id as int?,
      name: name ?? this.name,
    );
  }
}