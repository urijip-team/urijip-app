import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/album/application/album_photos_controller.dart';
import 'package:urijip_app/features/album/data/album_repository.dart';
import 'package:urijip_app/features/album/data/photo_picker.dart';

/// 앨범 안의 사진. 세 줄 격자이고, 위쪽 버튼으로 사진을 올린다.
class AlbumScreen extends ConsumerWidget {
  const AlbumScreen({super.key, required this.albumId, required this.title});

  final int albumId;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = albumPhotosControllerProvider(albumId);
    final photos = ref.watch(provider);
    final busy = photos.value?.busy ?? false;

    Future<void> upload() async {
      final messenger = ScaffoldMessenger.of(context);
      final files = await ref
          .read(photoPickerProvider)
          .pickMany(limit: AlbumRepository.maxUpload);
      if (files.isEmpty) {
        return;
      }
      try {
        await ref.read(provider.notifier).upload(files);
        messenger.showSnackBar(
          SnackBar(content: Text('사진 ${files.length}장을 올렸어요.')),
        );
      } on ApiException catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(e.message)));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: '사진 올리기',
            icon: const Icon(Icons.add_photo_alternate_outlined),
            onPressed: busy ? null : upload,
          ),
        ],
        bottom: busy
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: photos.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(provider),
            child: const Text('불러오지 못했습니다. 다시 시도'),
          ),
        ),
        data: (list) => list.photos.isEmpty
            ? const Center(child: Text('아직 사진이 없습니다.'))
            : NotificationListener<ScrollEndNotification>(
                // 끝까지 내리면 다음 페이지를 불러온다.
                onNotification: (notification) {
                  if (notification.metrics.extentAfter < 300) {
                    ref.read(provider.notifier).loadMore();
                  }
                  return false;
                },
                child: GridView.builder(
                  padding: const EdgeInsets.all(2),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 2,
                    crossAxisSpacing: 2,
                  ),
                  itemCount: list.photos.length,
                  itemBuilder: (context, index) {
                    final photo = list.photos[index];
                    return GestureDetector(
                      key: ValueKey('photo-${photo.id}'),
                      onTap: () => context.go(
                        '/album/$albumId/photos/${photo.id}',
                        extra: photo,
                      ),
                      child: Image.network(
                        photo.thumbnailUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => ColoredBox(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          child: const Icon(Icons.broken_image_outlined),
                        ),
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
