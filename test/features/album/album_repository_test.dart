import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/features/album/data/album_models.dart';
import 'package:urijip_app/features/album/data/album_repository.dart';

import '../../helpers/fake_adapter.dart';

const _photoJson = {
  'id': 9,
  'thumbnailUrl': 'https://s3/thumb.jpg',
  'imageUrl': 'https://s3/image.jpg',
  'uploader': {'id': 1, 'name': '엄마'},
  'createdAt': '2026-12-15T10:00:00+09:00',
};

void main() {
  test('사진을 files 파트에 JPEG·PNG로 담아 올린다', () async {
    final adapter = FakeAdapter((_) => (200, success([_photoJson])));
    final repository = AlbumRepository(
      ApiClient(Dio()..httpClientAdapter = adapter),
    );

    final photos = await repository.upload(4, const [
      PhotoFile(name: 'a.jpg', bytes: [1, 2]),
      PhotoFile(name: 'b.PNG', bytes: [3]),
    ]);

    final request = adapter.requests.single;
    expect(request.path, '/api/albums/4/photos');
    final form = request.data as FormData;
    expect(form.files.map((f) => f.key), ['files', 'files']);
    expect(form.files.map((f) => f.value.contentType.toString()), [
      'image/jpeg',
      'image/png',
    ]);
    expect(photos.single.uploaderName, '엄마');
  });

  test('사진 목록을 30장씩 불러온다', () async {
    final adapter = FakeAdapter(
      (_) => (
        200,
        success({
          'content': [_photoJson],
          'page': 0,
          'size': 30,
          'totalElements': 1,
          'totalPages': 1,
        }),
      ),
    );
    final repository = AlbumRepository(
      ApiClient(Dio()..httpClientAdapter = adapter),
    );

    final page = await repository.getPhotos(4);

    expect(adapter.requests.single.queryParameters, {'page': 0, 'size': 30});
    expect(page.content.single.createdAt, DateTime.utc(2026, 12, 15, 1));
  });
}
