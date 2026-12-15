import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/features/album/application/albums_controller.dart';
import 'package:urijip_app/features/album/data/album_models.dart';
import 'package:urijip_app/features/album/data/album_repository.dart';

/// 지금까지 불러온 사진과 다음 페이지.
class PhotoList {
  const PhotoList({
    required this.photos,
    required this.nextPage,
    this.busy = false,
  });

  final List<Photo> photos;

  /// 다음에 불러올 페이지. 없으면 `null`.
  final int? nextPage;

  /// 더 불러오거나 올리는 중.
  final bool busy;

  PhotoList copyWith({List<Photo>? photos, bool? busy}) => PhotoList(
    photos: photos ?? this.photos,
    nextPage: nextPage,
    busy: busy ?? this.busy,
  );
}

final albumPhotosControllerProvider = AsyncNotifierProvider.autoDispose
    .family<AlbumPhotosController, PhotoList, int>(AlbumPhotosController.new);

/// 앨범의 사진. 최신순이고, 올리거나 지우면 앨범 목록(표지, 장 수)도 다시 불러온다.
class AlbumPhotosController extends AsyncNotifier<PhotoList> {
  AlbumPhotosController(this.albumId);

  final int albumId;

  @override
  Future<PhotoList> build() => _load(0, const []);

  Future<PhotoList> _load(int page, List<Photo> before) async {
    final result = await ref
        .read(albumRepositoryProvider)
        .getPhotos(albumId, page: page);
    return PhotoList(
      photos: [...before, ...result.content],
      nextPage: result.hasNext ? page + 1 : null,
    );
  }

  Future<void> loadMore() async {
    final current = state.value;
    final nextPage = current?.nextPage;
    if (current == null || nextPage == null || current.busy) {
      return;
    }
    state = AsyncData(current.copyWith(busy: true));
    state = await AsyncValue.guard(() => _load(nextPage, current.photos));
  }

  /// 올린 사진을 맨 앞에 붙인다.
  Future<void> upload(List<PhotoFile> files) async {
    final current = state.value;
    if (current == null || files.isEmpty) {
      return;
    }
    state = AsyncData(current.copyWith(busy: true));
    try {
      final uploaded = await ref
          .read(albumRepositoryProvider)
          .upload(albumId, files);
      state = AsyncData(
        current.copyWith(photos: [...uploaded, ...current.photos]),
      );
      ref.invalidate(albumsControllerProvider);
    } catch (_) {
      state = AsyncData(current);
      rethrow;
    }
  }

  Future<void> delete(Photo photo) async {
    await ref.read(albumRepositoryProvider).deletePhoto(photo.id);
    final current = state.value;
    if (current != null) {
      state = AsyncData(
        current.copyWith(
          photos: [
            for (final p in current.photos)
              if (p.id != photo.id) p,
          ],
        ),
      );
    }
    ref.invalidate(albumsControllerProvider);
  }
}
