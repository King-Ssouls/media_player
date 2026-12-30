class AppConstants {
  AppConstants._();

  static const String appName = 'media_player';
  static const String databaseName = 'media_player.db';
  static const int databaseVersion = 2;
  static const int maxAudioFileSize = 30 * 1024 * 1024;
  static const List<String> allowedAudioExtensions = <String>[
    'mp3',
    'wav',
    'm4a',
  ];
  static const String musicDirectory = 'music';
  static const String coversDirectory = 'covers';
}