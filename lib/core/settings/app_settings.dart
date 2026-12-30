class AppSettings {
  const AppSettings({
    this.watchFolder,
    this.includeSubfolders = true,
    this.includePhotos = true,
    this.includeVideos = true,
    this.apiKey,
    this.linkId,
    this.albumId,
    this.languageCode,
  });

  final String? watchFolder;
  final bool includeSubfolders;
  final bool includePhotos;
  final bool includeVideos;
  final String? apiKey;
  final String? linkId;
  final String? albumId;
  final String? languageCode;

  AppSettings copyWith({
    String? watchFolder,
    bool? includeSubfolders,
    bool? includePhotos,
    bool? includeVideos,
    String? apiKey,
    String? linkId,
    String? albumId,
    String? languageCode,
  }) {
    return AppSettings(
      watchFolder: watchFolder ?? this.watchFolder,
      includeSubfolders: includeSubfolders ?? this.includeSubfolders,
      includePhotos: includePhotos ?? this.includePhotos,
      includeVideos: includeVideos ?? this.includeVideos,
      apiKey: apiKey ?? this.apiKey,
      linkId: linkId ?? this.linkId,
      albumId: albumId ?? this.albumId,
      languageCode: languageCode ?? this.languageCode,
    );
  }
}
