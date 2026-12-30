class Mood {
  const Mood({this.id, required this.name});

  static const Object _unset = Object();

  final int? id;
  final String name;

  factory Mood.fromMap(Map<String, Object?> map) {
    return Mood(id: map['id'] as int?, name: map['name'] as String);
  }

  Map<String, Object?> toMap() {
    return {'id': id, 'name': name};
  }

  Mood copyWith({Object? id = _unset, String? name}) {
    return Mood(
      id: identical(id, _unset) ? this.id : id as int?,
      name: name ?? this.name,
    );
  }
}