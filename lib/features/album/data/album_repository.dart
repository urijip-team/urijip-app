import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/core/network/page_result.dart';
import 'package:urijip_app/core/providers.dart';
import 'package:urijip_app/features/album/data/album_models.dart';

final albumRepositoryProvider = Provider<AlbumRepository>(
  (ref) => AlbumRepository(ref.watch(apiClientProvider)),
);

/// 앨범·사진·댓글 API.
class AlbumRepository {
  AlbumRepository(this._api);

  final ApiClient _api;

  /// 한 번에 올릴 수 있는 사진 수.
  static const maxUpload = 10;

  /// `GET /api/families/{familyId}/albums`
  Future<List<Album>> getAlbums(int familyId) => _api.get(
    '/api/families/$familyId/albums',
    parse: (data) => (data! as List)
        .map((item) => Album.fromJson(item as Map<String, dynamic>))
        .toList(),
  );

  /// `POST /api/families/{familyId}/albums`
  Future<Album> createAlbum(int familyId, String title) => _api.post(
    '/api/families/$familyId/albums',
    body: {'title': title},
    parse: (data) => Album.fromJson(data! as Map<String, dynamic>),
  );

  /// `GET /api/albums/{albumId}/photos`. 최신순, 30장씩
  Future<PageResult<Photo>> getPhotos(int albumId, {int page = 0}) => _api.get(
    '/api/albums/$albumId/photos',
    query: {'page': page, 'size': 30},
    parse: (data) =>
        PageResult.fromJson(data! as Map<String, dynamic>, Photo.fromJson),
  );

  /// `POST /api/albums/{albumId}/photos` (multipart `files`). 한 번에 [maxUpload]장까지
  Future<List<Photo>> upload(int albumId, List<PhotoFile> files) => _api.post(
    '/api/albums/$albumId/photos',
    body: FormData.fromMap({
      'files': [
        for (final file in files)
          MultipartFile.fromBytes(
            file.bytes,
            filename: file.name,
            contentType: DioMediaType('image', file.mimeSubtype),
          ),
      ],
    }),
    parse: (data) => (data! as List)
        .map((item) => Photo.fromJson(item as Map<String, dynamic>))
        .toList(),
  );

  /// `DELETE /api/photos/{photoId}`. 올린 사람만 지울 수 있다.
  Future<void> deletePhoto(int photoId) =>
      _api.delete('/api/photos/$photoId', parse: (_) {});

  /// `GET /api/photos/{photoId}/comments`
  Future<List<PhotoComment>> getComments(int photoId) => _api.get(
    '/api/photos/$photoId/comments',
    parse: (data) => (data! as List)
        .map((item) => PhotoComment.fromJson(item as Map<String, dynamic>))
        .toList(),
  );

  /// `POST /api/photos/{photoId}/comments`
  Future<PhotoComment> addComment(int photoId, String content) => _api.post(
    '/api/photos/$photoId/comments',
    body: {'content': content},
    parse: (data) => PhotoComment.fromJson(data! as Map<String, dynamic>),
  );

  /// `DELETE /api/comments/{commentId}`
  Future<void> deleteComment(int commentId) =>
      _api.delete('/api/comments/$commentId', parse: (_) {});
}
