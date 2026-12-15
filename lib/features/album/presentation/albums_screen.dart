import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/album/application/albums_controller.dart';
import 'package:urijip_app/features/album/data/album_models.dart';

/// 앨범 탭: 가족의 앨범을 표지와 함께 보여 준다.
class AlbumsScreen extends ConsumerWidget {
  const AlbumsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsControllerProvider);

    Future<void> create() async {
      final messenger = ScaffoldMessenger.of(context);
      final title = await showDialog<String>(
        context: context,
        builder: (context) => const _AlbumTitleDialog(),
      );
      if (title == null || title.isEmpty) {
        return;
      }
      try {
        await ref.read(albumsControllerProvider.notifier).create(title);
      } on ApiException catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(e.message)));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('앨범')),
      floatingActionButton: FloatingActionButton(
        tooltip: '앨범 만들기',
        onPressed: create,
        child: const Icon(Icons.add),
      ),
      body: albums.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(albumsControllerProvider),
            child: const Text('불러오지 못했습니다. 다시 시도'),
          ),
        ),
        data: (list) => list.isEmpty
            ? const Center(child: Text('앨범을 만들어 가족 사진을 모아 보세요.'))
            : RefreshIndicator(
                onRefresh: () => ref.refresh(albumsControllerProvider.future),
                child: GridView.count(
                  crossAxisCount: 2,
                  padding: const EdgeInsets.all(12),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.85,
                  children: [
                    for (final album in list)
                      _AlbumCard(
                        album: album,
                        onTap: () =>
                            context.go('/album/${album.id}', extra: album),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _AlbumCard extends StatelessWidget {
  const _AlbumCard({required this.album, required this.onTap});

  final Album album;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.photo_library_outlined)),
    );
    final cover = album.coverUrl;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox.expand(
                child: cover == null
                    ? placeholder
                    : Image.network(
                        cover,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => placeholder,
                      ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(album.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(
            '사진 ${album.photoCount}장',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// 앨범 이름을 받는 창. 컨트롤러는 창이 닫히는 동안에도 쓰이므로 창이 갖는다.
class _AlbumTitleDialog extends StatefulWidget {
  const _AlbumTitleDialog();

  @override
  State<_AlbumTitleDialog> createState() => _AlbumTitleDialogState();
}

class _AlbumTitleDialogState extends State<_AlbumTitleDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('앨범 만들기'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 50,
        decoration: const InputDecoration(labelText: '앨범 이름'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('만들기'),
        ),
      ],
    );
  }
}
