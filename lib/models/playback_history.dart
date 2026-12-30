class PlaybackHistory {
  const PlaybackHistory({
    this.id,
    required this.trackId,
    this.playlistId,
    required this.startedAt,
    required this.listenedMs,
    this.durationMs,
    required this.outcome,
  });

  static const Object _unset = Object();

  final int? id;
  final int trackId;
  final int? playlistId;
  final DateTime startedAt;
  final int listenedMs;
  final int? durationMs;
  final String outcome;

  factory PlaybackHistory.fromMap(Map<String, Object?> map) {
    return PlaybackHistory(
      id: map['id'] as int?,
      trackId: map['track_id'] as int,
      playlistId: map['playlist_id'] as int?,
      startedAt: DateTime.parse(map['started_at'] as String).toUtc(),
      listenedMs: map['listened_ms'] as int,
      durationMs: map['duration_ms'] as int?,
      outcome: map['outcome'] as String,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'track_id': trackId,
      'playlist_id': playlistId,
      'started_at': startedAt.toUtc().toIso8601String(),
      'listened_ms': listenedMs,
      'duration_ms': durationMs,
      'outcome': outcome,
    };
  }

  PlaybackHistory copyWith({
    Object? id = _unset,
    int? trackId,
    Object? playlistId = _unset,
    DateTime? startedAt,
    int? listenedMs,
    Object? durationMs = _unset,
    String? outcome,
  }) {
    return PlaybackHistory(
      id: identical(id, _unset) ? this.id : id as int?,
      trackId: trackId ?? this.trackId,
      playlistId: identical(playlistId, _unset)
          ? this.playlistId
          : playlistId as int?,
      startedAt: startedAt ?? this.startedAt,
      listenedMs: listenedMs ?? this.listenedMs,
      durationMs: identical(durationMs, _unset)
          ? this.durationMs
          : durationMs as int?,
      outcome: outcome ?? this.outcome,
    );
  }
}