import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/core/format.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/album/application/album_photos_controller.dart';
import 'package:urijip_app/features/album/application/photo_comments_controller.dart';
import 'package:urijip_app/features/album/data/album_models.dart';
import 'package:urijip_app/features/profile/application/my_profile_controller.dart';

/// 사진 한 장: 크게 보기, 올린 사람, 댓글. 내가 올린 사진과 내 댓글은 지울 수 있다.
class PhotoScreen extends ConsumerStatefulWidget {
  const PhotoScreen({super.key, required this.albumId, required this.photo});

  final int albumId;
  final Photo photo;

  @override
  ConsumerState<PhotoScreen> createState() => _PhotoScreenState();
}

class _PhotoScreenState extends ConsumerState<PhotoScreen> {
  final _comment = TextEditingController();
  bool _sending = false;

  Photo get _photo => widget.photo;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _send() async {
    final content = _comment.text.trim();
    if (content.isEmpty) {
      return;
    }
    setState(() => _sending = true);
    await _run(() async {
      await ref
          .read(photoCommentsControllerProvider(_photo.id).notifier)
          .add(content);
      _comment.clear();
    });
    if (mounted) {
      setState(() => _sending = false);
    }
  }

  Future<void> _deletePhoto() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('사진 삭제'),
        content: const Text('이 사진을 앨범에서 지울까요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (ok != true) {
      return;
    }
    await _run(() async {
      await ref
          .read(albumPhotosControllerProvider(widget.albumId).notifier)
          .delete(_photo);
      if (mounted) {
        context.go('/album/${widget.albumId}');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final myId = ref.watch(myUserIdProvider).value;
    final comments = ref.watch(photoCommentsControllerProvider(_photo.id));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_photo.uploaderName),
        actions: [
          if (myId == _photo.uploaderId)
            IconButton(
              tooltip: '사진 삭제',
              icon: const Icon(Icons.delete_outline),
              onPressed: _deletePhoto,
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                InteractiveViewer(
                  child: Image.network(
                    _photo.imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const SizedBox(
                      height: 240,
                      child: Center(child: Text('사진을 불러오지 못했습니다.')),
                    ),
                  ),
                ),
                ListTile(
                  title: Text('${_photo.uploaderName}님이 올림'),
                  subtitle: Text(formatDate(_photo.createdAt)),
                ),
                const Divider(height: 1),
                ...comments.when(
                  loading: () => const [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ],
                  error: (_, _) => [
                    ListTile(
                      title: const Text('댓글을 불러오지 못했습니다.'),
                      trailing: TextButton(
                        onPressed: () => ref.invalidate(
                          photoCommentsControllerProvider(_photo.id),
                        ),
                        child: const Text('다시 시도'),
                      ),
                    ),
                  ],
                  data: (list) => [
                    if (list.isEmpty)
                      const ListTile(title: Text('첫 댓글을 남겨 보세요.')),
                    for (final comment in list)
                      ListTile(
                        title: Text(comment.content),
                        subtitle: Text(
                          '${comment.authorName} · ${formatDate(comment.createdAt)}',
                          style: theme.textTheme.bodySmall,
                        ),
                        trailing: myId == comment.authorId
                            ? IconButton(
                                tooltip: '댓글 삭제',
                                icon: const Icon(Icons.close),
                                onPressed: () => _run(
                                  () => ref
                                      .read(
                                        photoCommentsControllerProvider(
                                          _photo.id,
                                        ).notifier,
                                      )
                                      .delete(comment),
                                ),
                              )
                            : null,
                      ),
                  ],
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _comment,
                      maxLength: 300,
                      decoration: const InputDecoration(
                        hintText: '댓글 달기',
                        counterText: '',
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  IconButton(
                    tooltip: '보내기',
                    icon: const Icon(Icons.send),
                    onPressed: _sending ? null : _send,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
