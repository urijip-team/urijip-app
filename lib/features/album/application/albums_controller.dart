import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/features/album/data/album_models.dart';
import 'package:urijip_app/features/album/data/album_repository.dart';
import 'package:urijip_app/features/family/application/family_controller.dart';

final albumsControllerProvider =
    AsyncNotifierProvider.autoDispose<AlbumsController, List<Album>>(
      AlbumsController.new,
    );

/// 가족의 앨범 목록.
class AlbumsController extends AsyncNotifier<List<Album>> {
  @override
  Future<List<Album>> build() async {
    final family = await ref.watch(familyControllerProvider.future);
    if (family == null) {
      return const [];
    }
    return ref.read(albumRepositoryProvider).getAlbums(family.id);
  }

  Future<Album> create(String title) async {
    final family = await ref.read(familyControllerProvider.future);
    final album = await ref
        .read(albumRepositoryProvider)
        .createAlbum(family!.id, title);
    state = AsyncData([...?state.value, album]);
    return album;
  }
}
