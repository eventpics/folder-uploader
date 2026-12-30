import 'dart:io';

import 'package:dio/dio.dart';
import 'package:eventpics_folder_uploader/core/uploader/eventpics_models.dart';
import 'package:path/path.dart' as p;

class EventpicsApiClient {
  EventpicsApiClient({Dio? dio})
    : _dio = dio ?? Dio(BaseOptions(baseUrl: 'https://api.event.pics'));

  final Dio _dio;

  Future<List<EventpicsEvent>> fetchEventsAndAlbums({
    required String apiKey,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/geteventsandalbums',
        options: Options(headers: {'Authorization': 'Bearer $apiKey'}),
      );
      return _mapEvents(response.data);
    } on DioException catch (error) {
      // Fallback to explicit API key header when bearer auth is not accepted.
      if (error.response?.statusCode == 401) {
        final fallbackResponse = await _dio.get<Map<String, dynamic>>(
          '/geteventsandalbums',
          options: Options(headers: {'X-API-Key': apiKey}),
        );
        return _mapEvents(fallbackResponse.data);
      }
      rethrow;
    }
  }

  Future<UploadUrlResponse> getUploadUrl({
    required String apiKey,
    required String linkId,
    required String fileName,
    required int fileSize,
    required int takenAtMs,
    String? albumId,
  }) async {
    final payload = <String, dynamic>{
      'apiKey': apiKey,
      'linkId': linkId,
      'fileName': fileName,
      'fileSize': fileSize,
      'mimeType': contentTypeFor(fileName),
      'takenAt': takenAtMs,
      if (albumId != null && albumId.isNotEmpty) 'albumId': albumId,
    };

    final response = await _dio.post<Map<String, dynamic>>(
      '/getuploadurl',
      data: payload,
      options: Options(headers: {'Authorization': 'Bearer $apiKey'}),
    );

    return UploadUrlResponse.fromJson(response.data!);
  }

  Future<void> uploadFileToPresignedUrl({
    required File file,
    required Uri uploadUrl,
  }) async {
    await Dio().putUri<void>(
      uploadUrl,
      data: file.openRead(),
      options: Options(
        headers: {
          HttpHeaders.contentTypeHeader:
              uploadUrl.queryParameters['Content-Type'] ?? contentTypeFor(file.path),
          HttpHeaders.contentLengthHeader: await file.length(),
        },
      ),
    );
  }

  /// The upload URL is signed for the type sent to getuploadurl, so both calls must use the same.
  static String contentTypeFor(String path) {
    switch (p.extension(path).toLowerCase()) {
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.png':
        return 'image/png';
      case '.svg':
        return 'image/svg+xml';
      case '.heic':
        return 'image/heic';
      case '.heif':
        return 'image/heif';
      case '.webp':
        return 'image/webp';
      case '.mp4':
        return 'video/mp4';
      case '.mov':
        return 'video/quicktime';
      default:
        return 'application/octet-stream';
    }
  }

  List<EventpicsEvent> _mapEvents(Map<String, dynamic>? data) {
    final events = data?['events'] as List<dynamic>? ?? const [];
    return events
        .whereType<Map<String, dynamic>>()
        .map(EventpicsEvent.fromJson)
        .where((event) => event.linkId.isNotEmpty)
        .toList();
  }
}
