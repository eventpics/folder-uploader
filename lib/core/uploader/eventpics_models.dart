class EventpicsAlbum {
  EventpicsAlbum({required this.id, required this.title});

  final String id;
  final String title;

  factory EventpicsAlbum.fromJson(Map<String, dynamic> json) {
    final id = (_readFirstString(json, const ['id', 'albumId', '_id'])).trim();
    final titleRaw = (_readFirstString(
      json,
      const ['title', 'name', 'albumTitle'],
    )).trim();
    final title = titleRaw.isEmpty ? id : titleRaw;
    return EventpicsAlbum(
      id: id,
      title: title,
    );
  }
}

class EventpicsEvent {
  EventpicsEvent({
    required this.title,
    required this.linkId,
    required this.albums,
  });

  final String title;
  final String linkId;
  final List<EventpicsAlbum> albums;

  factory EventpicsEvent.fromJson(Map<String, dynamic> json) {
    final albumsJson =
        (json['albums'] as List<dynamic>?) ??
        (json['subAlbums'] as List<dynamic>?) ??
        (json['subalbums'] as List<dynamic>?) ??
        const [];
    final linkId = (json['linkId'] ?? '').toString().trim();
    final titleRaw = (json['title'] ?? '').toString().trim();
    final title = titleRaw.isEmpty ? linkId : titleRaw;
    return EventpicsEvent(
      title: title,
      linkId: linkId,
      albums: albumsJson
          .whereType<Map<String, dynamic>>()
          .map(EventpicsAlbum.fromJson)
          .where((album) => album.id.isNotEmpty)
          .toList(),
    );
  }
}

String _readFirstString(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value == null) {
      continue;
    }
    final normalized = value.toString();
    if (normalized.isNotEmpty) {
      return normalized;
    }
  }
  return '';
}

class UploadUrlResponse {
  UploadUrlResponse({required this.uploadUrl});

  final Uri uploadUrl;

  factory UploadUrlResponse.fromJson(Map<String, dynamic> json) {
    return UploadUrlResponse(
      uploadUrl: Uri.parse(json['uploadUrl'] as String),
    );
  }
}
