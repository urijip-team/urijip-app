import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/core/format.dart';
import 'package:urijip_app/features/notice/application/notices_controller.dart';

/// 공지사항. 제목을 누르면 내용을 펼친다.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices = ref.watch(noticesControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('공지사항')),
      body: notices.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('공지를 불러오지 못했습니다.'),
              TextButton(
                onPressed: () => ref.invalidate(noticesControllerProvider),
                child: const Text('다시 시도'),
              ),
            ],
          ),
        ),
        data: (list) => list.notices.isEmpty
            ? const Center(child: Text('공지가 없습니다.'))
            : RefreshIndicator(
                onRefresh: () => ref.refresh(noticesControllerProvider.future),
                child: ListView(
                  children: [
                    for (final notice in list.notices)
                      ExpansionTile(
                        title: Text(notice.title),
                        subtitle: Text(formatDate(notice.createdAt)),
                        expandedAlignment: Alignment.centerLeft,
                        childrenPadding: const EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          16,
                        ),
                        children: [Text(notice.content)],
                      ),
                    if (list.nextPage != null)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: OutlinedButton(
                          onPressed: list.loadingMore
                              ? null
                              : () => ref
                                    .read(noticesControllerProvider.notifier)
                                    .loadMore(),
                          child: const Text('더 보기'),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
