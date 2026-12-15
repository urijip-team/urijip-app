import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/features/album/data/album_models.dart';
import 'package:urijip_app/features/album/data/album_repository.dart';

final photoCommentsControllerProvider = AsyncNotifierProvider.autoDispose
    .family<PhotoCommentsController, List<PhotoComment>, int>(
      PhotoCommentsController.new,
    );

/// 사진의 댓글. 오래된 순이다.
class PhotoCommentsController extends AsyncNotifier<List<PhotoComment>> {
  PhotoCommentsController(this.photoId);

  final int photoId;

  @override
  Future<List<PhotoComment>> build() =>
      ref.read(albumRepositoryProvider).getComments(photoId);

  Future<void> add(String content) async {
    final comment = await ref
        .read(albumRepositoryProvider)
        .addComment(photoId, content);
    state = AsyncData([...?state.value, comment]);
  }

  Future<void> delete(PhotoComment comment) async {
    await ref.read(albumRepositoryProvider).deleteComment(comment.id);
    state = AsyncData([
      for (final c in state.value ?? const <PhotoComment>[])
        if (c.id != comment.id) c,
    ]);
  }
}
