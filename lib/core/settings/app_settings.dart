class AppSettings {
  const AppSettings({
    this.watchFolder,
    this.includeSubfolders = true,
    this.includePhotos = true,
    this.includeVideos = true,
    this.apiKey,
    this.linkId,
    this.eventTitle,
    this.albumId,
    this.albumTitle,
    this.languageCode,
  });

  final String? watchFolder;
  final bool includeSubfolders;
  final bool includePhotos;
  final bool includeVideos;
  final String? apiKey;
  final String? linkId;

  /// The titles are only for display and may be out of date. The IDs decide where files go.
  final String? eventTitle;
  final String? albumId;
  final String? albumTitle;
  final String? languageCode;

  AppSettings copyWith({
    String? watchFolder,
    bool? includeSubfolders,
    bool? includePhotos,
    bool? includeVideos,
    String? apiKey,
    String? linkId,
    String? eventTitle,
    String? albumId,
    String? albumTitle,
    String? languageCode,
  }) {
    return AppSettings(
      watchFolder: watchFolder ?? this.watchFolder,
      includeSubfolders: includeSubfolders ?? this.includeSubfolders,
      includePhotos: includePhotos ?? this.includePhotos,
      includeVideos: includeVideos ?? this.includeVideos,
      apiKey: apiKey ?? this.apiKey,
      linkId: linkId ?? this.linkId,
      eventTitle: eventTitle ?? this.eventTitle,
      albumId: albumId ?? this.albumId,
      albumTitle: albumTitle ?? this.albumTitle,
      languageCode: languageCode ?? this.languageCode,
    );
  }
}
