import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/app.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/core/network/page_result.dart';
import 'package:urijip_app/features/album/data/album_models.dart';
import 'package:urijip_app/features/album/data/album_repository.dart';
import 'package:urijip_app/features/album/data/photo_picker.dart';
import 'package:urijip_app/features/family/data/family_repository.dart';

import '../../helpers/fake_family_repository.dart';

/// subject가 1(엄마)인 Access 토큰.
final _token =
    'h.${base64Url.encode(utf8.encode('{"sub":"1"}')).replaceAll('=', '')}.s';

Photo _photo(int id, {int uploaderId = 1}) => Photo(
  id: id,
  thumbnailUrl: 'https://s3/thumb-$id.jpg',
  imageUrl: 'https://s3/image-$id.jpg',
  uploaderId: uploaderId,
  uploaderName: uploaderId == 1 ? '엄마' : '김아이',
  createdAt: DateTime(2026, 12, 15),
);

void main() {
  late _FakeAlbumRepository repository;
  late _FakePhotoPicker picker;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'accessToken': _token,
      'refreshToken': 'refresh',
    });
    repository = _FakeAlbumRepository();
    picker = _FakePhotoPicker();
  });

  Future<void> openAlbumTab(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          familyRepositoryProvider.overrideWithValue(FakeFamilyRepository()),
          albumRepositoryProvider.overrideWithValue(repository),
          photoPickerProvider.overrideWithValue(picker),
        ],
        child: const UrijipApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('앨범').last);
    await tester.pumpAndSettle();
  }

  testWidgets('앨범을 만들면 목록에 보인다', (tester) async {
    await openAlbumTab(tester);
    expect(find.text('앨범을 만들어 가족 사진을 모아 보세요.'), findsOneWidget);

    await tester.tap(find.byTooltip('앨범 만들기'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '제주 여행');
    await tester.tap(find.text('만들기'));
    await tester.pumpAndSettle();

    expect(find.text('제주 여행'), findsOneWidget);
    expect(find.text('사진 0장'), findsOneWidget);
  });

  testWidgets('고른 사진을 올리면 격자 맨 앞에 붙는다', (tester) async {
    repository.albums.add(_album);
    repository.photos.add(_photo(1));
    picker.files = const [
      PhotoFile(name: 'a.jpg', bytes: [1]),
      PhotoFile(name: 'b.png', bytes: [2]),
    ];
    await openAlbumTab(tester);
    await tester.tap(find.text('가족 사진'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('사진 올리기'));
    await tester.pumpAndSettle();

    expect(picker.limits, [10]);
    expect(repository.uploaded, ['a.jpg', 'b.png']);
    expect(find.text('사진 2장을 올렸어요.'), findsOneWidget);
    final keys = tester
        .widgetList<GestureDetector>(find.byType(GestureDetector))
        .map((w) => w.key)
        .whereType<ValueKey<String>>()
        .map((k) => k.value)
        .toList();
    expect(keys, ['photo-100', 'photo-101', 'photo-1']);
  });

  testWidgets('서버가 거절하면 메시지를 보여 준다', (tester) async {
    repository.albums.add(_album);
    repository.uploadError = const ApiException(
      code: 'INVALID_IMAGE',
      message: 'JPEG 또는 PNG 이미지만 올릴 수 있습니다',
      statusCode: 400,
    );
    picker.files = const [
      PhotoFile(name: 'a.heic', bytes: [1]),
    ];
    await openAlbumTab(tester);
    await tester.tap(find.text('가족 사진'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('사진 올리기'));
    await tester.pumpAndSettle();

    expect(find.text('JPEG 또는 PNG 이미지만 올릴 수 있습니다'), findsOneWidget);
    expect(find.text('아직 사진이 없습니다.'), findsOneWidget);
  });

  testWidgets('사진에 댓글을 달고, 내 사진을 지운다', (tester) async {
    repository.albums.add(_album);
    repository.photos.addAll([_photo(1), _photo(2, uploaderId: 2)]);
    await openAlbumTab(tester);
    await tester.tap(find.text('가족 사진'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('photo-1')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '예쁘다');
    await tester.tap(find.byTooltip('보내기'));
    await tester.pumpAndSettle();
    expect(find.text('예쁘다'), findsOneWidget);

    await tester.tap(find.byTooltip('사진 삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();

    expect(repository.calls, ['comment 1 예쁘다', 'delete photo 1']);
    expect(find.byKey(const ValueKey('photo-1')), findsNothing);
    expect(find.byKey(const ValueKey('photo-2')), findsOneWidget);
  });

  testWidgets('남이 올린 사진은 지울 수 없다', (tester) async {
    repository.albums.add(_album);
    repository.photos.add(_photo(2, uploaderId: 2));
    await openAlbumTab(tester);
    await tester.tap(find.text('가족 사진'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('photo-2')));
    await tester.pumpAndSettle();

    expect(find.text('김아이님이 올림'), findsOneWidget);
    expect(find.byTooltip('사진 삭제'), findsNothing);
  });
}

const _album = Album(
  id: 4,
  title: '가족 사진',
  coverUrl: null,
  photoCount: 0,
  createdBy: 1,
);

class _FakePhotoPicker implements PhotoPicker {
  List<PhotoFile> files = const [];
  final limits = <int>[];

  @override
  Future<List<PhotoFile>> pickMany({required int limit}) async {
    limits.add(limit);
    return files;
  }
}

class _FakeAlbumRepository implements AlbumRepository {
  final albums = <Album>[];
  final photos = <Photo>[];
  final comments = <PhotoComment>[];
  final uploaded = <String>[];
  final calls = <String>[];
  ApiException? uploadError;

  @override
  Future<List<Album>> getAlbums(int familyId) async => [...albums];

  @override
  Future<Album> createAlbum(int familyId, String title) async {
    final album = Album(
      id: 10 + albums.length,
      title: title,
      coverUrl: null,
      photoCount: 0,
      createdBy: 1,
    );
    albums.add(album);
    return album;
  }

  @override
  Future<PageResult<Photo>> getPhotos(int albumId, {int page = 0}) async =>
      PageResult(
        content: [...photos],
        page: 0,
        totalPages: 1,
        totalElements: photos.length,
      );

  @override
  Future<List<Photo>> upload(int albumId, List<PhotoFile> files) async {
    if (uploadError != null) {
      throw uploadError!;
    }
    uploaded.addAll(files.map((f) => f.name));
    return [for (var i = 0; i < files.length; i++) _photo(100 + i)];
  }

  @override
  Future<void> deletePhoto(int photoId) async {
    calls.add('delete photo $photoId');
    photos.removeWhere((p) => p.id == photoId);
  }

  @override
  Future<List<PhotoComment>> getComments(int photoId) async => [...comments];

  @override
  Future<PhotoComment> addComment(int photoId, String content) async {
    calls.add('comment $photoId $content');
    return PhotoComment(
      id: 1,
      content: content,
      authorId: 1,
      authorName: '엄마',
      createdAt: DateTime(2026, 12, 15),
    );
  }

  @override
  Future<void> deleteComment(int commentId) async =>
      calls.add('delete comment $commentId');
}
