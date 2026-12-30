class Settings {
  Settings({
    String themeMode = 'system',
    double volume = 1.0,
    this.shuffleEnabled = false,
    String repeatMode = 'off',
    this.animationsEnabled = true,
    this.favoritePriorityEnabled = true,
    this.playlistReviewEnabled = true,
    String playlistReviewPeriod = 'month',
    this.playlistReviewLastPromptPeriod,
  }) : themeMode = _themeModes.contains(themeMode) ? themeMode : 'system',
       volume = volume >= 0.0 && volume <= 1.0 ? volume : 1.0,
       repeatMode = _repeatModes.contains(repeatMode) ? repeatMode : 'off',
       playlistReviewPeriod = _reviewPeriods.contains(playlistReviewPeriod)
           ? playlistReviewPeriod
           : 'month';

  static const Set<String> _themeModes = {'light', 'dark', 'system'};
  static const Set<String> _repeatModes = {'off', 'one', 'all'};
  static const Set<String> _reviewPeriods = {'week', 'month'};
  static const Object _unset = Object();

  final String themeMode;
  final double volume;
  final bool shuffleEnabled;
  final String repeatMode;
  final bool animationsEnabled;
  final bool favoritePriorityEnabled;
  final bool playlistReviewEnabled;
  final String playlistReviewPeriod;
  final String? playlistReviewLastPromptPeriod;

  factory Settings.fromMap(Map<String, Object?> map) {
    final savedVolume = map['volume'];

    return Settings(
      themeMode: map['theme_mode'] is String
          ? map['theme_mode'] as String
          : 'system',
      volume: savedVolume is num ? savedVolume.toDouble() : 1.0,
      shuffleEnabled: _readBool(map['shuffle_enabled'], false),
      repeatMode: map['repeat_mode'] is String
          ? map['repeat_mode'] as String
          : 'off',
      animationsEnabled: _readBool(map['animations_enabled'], true),
      favoritePriorityEnabled: _readBool(
        map['favorite_priority_enabled'],
        true,
      ),
      playlistReviewEnabled: _readBool(map['playlist_review_enabled'], true),
      playlistReviewPeriod: map['playlist_review_period'] is String
          ? map['playlist_review_period'] as String
          : 'month',
      playlistReviewLastPromptPeriod:
          map['playlist_review_last_prompt_period'] is String
          ? map['playlist_review_last_prompt_period'] as String
          : null,
    );
  }

  static bool _readBool(Object? value, bool fallback) {
    if (value is int && (value == 0 || value == 1)) {
      return value == 1;
    }
    return fallback;
  }

  Map<String, Object?> toMap() {
    return {
      'theme_mode': themeMode,
      'volume': volume,
      'shuffle_enabled': shuffleEnabled ? 1 : 0,
      'repeat_mode': repeatMode,
      'animations_enabled': animationsEnabled ? 1 : 0,
      'favorite_priority_enabled': favoritePriorityEnabled ? 1 : 0,
      'playlist_review_enabled': playlistReviewEnabled ? 1 : 0,
      'playlist_review_period': playlistReviewPeriod,
      'playlist_review_last_prompt_period': playlistReviewLastPromptPeriod,
    };
  }

  Settings copyWith({
    String? themeMode,
    double? volume,
    bool? shuffleEnabled,
    String? repeatMode,
    bool? animationsEnabled,
    bool? favoritePriorityEnabled,
    bool? playlistReviewEnabled,
    String? playlistReviewPeriod,
    Object? playlistReviewLastPromptPeriod = _unset,
  }) {
    return Settings(
      themeMode: themeMode ?? this.themeMode,
      volume: volume ?? this.volume,
      shuffleEnabled: shuffleEnabled ?? this.shuffleEnabled,
      repeatMode: repeatMode ?? this.repeatMode,
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
      favoritePriorityEnabled:
          favoritePriorityEnabled ?? this.favoritePriorityEnabled,
      playlistReviewEnabled:
          playlistReviewEnabled ?? this.playlistReviewEnabled,
      playlistReviewPeriod: playlistReviewPeriod ?? this.playlistReviewPeriod,
      playlistReviewLastPromptPeriod:
          identical(playlistReviewLastPromptPeriod, _unset)
          ? this.playlistReviewLastPromptPeriod
          : playlistReviewLastPromptPeriod as String?,
    );
  }
}