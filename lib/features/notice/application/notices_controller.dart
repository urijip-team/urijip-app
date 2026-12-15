import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/features/notice/data/notice_repository.dart';

/// 지금까지 불러온 공지와 다음 페이지가 있는지.
class NoticeList {
  const NoticeList({
    required this.notices,
    required this.nextPage,
    this.loadingMore = false,
  });

  final List<Notice> notices;

  /// 다음에 불러올 페이지. 없으면 `null`.
  final int? nextPage;
  final bool loadingMore;
}

final noticesControllerProvider =
    AsyncNotifierProvider.autoDispose<NoticesController, NoticeList>(
      NoticesController.new,
    );

/// 공지 목록. 첫 페이지를 불러오고, [loadMore]로 다음 페이지를 붙인다.
class NoticesController extends AsyncNotifier<NoticeList> {
  @override
  Future<NoticeList> build() => _load(0, const []);

  Future<void> loadMore() async {
    final current = state.value;
    final nextPage = current?.nextPage;
    if (current == null || nextPage == null || current.loadingMore) {
      return;
    }
    state = AsyncData(
      NoticeList(
        notices: current.notices,
        nextPage: nextPage,
        loadingMore: true,
      ),
    );
    state = await AsyncValue.guard(() => _load(nextPage, current.notices));
  }

  Future<NoticeList> _load(int page, List<Notice> before) async {
    final result = await ref
        .read(noticeRepositoryProvider)
        .getNotices(page: page);
    return NoticeList(
      notices: [...before, ...result.content],
      nextPage: result.hasNext ? page + 1 : null,
    );
  }
}
