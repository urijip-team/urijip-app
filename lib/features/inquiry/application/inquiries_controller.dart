import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/features/inquiry/data/inquiry_repository.dart';

/// 지금까지 불러온 문의와 다음 페이지.
class InquiryList {
  const InquiryList({
    required this.inquiries,
    required this.nextPage,
    this.loadingMore = false,
  });

  final List<Inquiry> inquiries;

  /// 다음에 불러올 페이지. 없으면 `null`.
  final int? nextPage;
  final bool loadingMore;
}

final inquiriesControllerProvider =
    AsyncNotifierProvider.autoDispose<InquiriesController, InquiryList>(
      InquiriesController.new,
    );

/// 내 문의 목록. 새로 쓰면 맨 앞에 붙인다.
class InquiriesController extends AsyncNotifier<InquiryList> {
  @override
  Future<InquiryList> build() => _load(0, const []);

  Future<void> loadMore() async {
    final current = state.value;
    final nextPage = current?.nextPage;
    if (current == null || nextPage == null || current.loadingMore) {
      return;
    }
    state = AsyncData(
      InquiryList(
        inquiries: current.inquiries,
        nextPage: nextPage,
        loadingMore: true,
      ),
    );
    state = await AsyncValue.guard(() => _load(nextPage, current.inquiries));
  }

  Future<void> create({required String title, required String content}) async {
    final created = await ref
        .read(inquiryRepositoryProvider)
        .create(title: title, content: content);
    final current = state.value;
    if (current != null) {
      state = AsyncData(
        InquiryList(
          inquiries: [created, ...current.inquiries],
          nextPage: current.nextPage,
        ),
      );
    }
  }

  Future<InquiryList> _load(int page, List<Inquiry> before) async {
    final result = await ref
        .read(inquiryRepositoryProvider)
        .getMyInquiries(page: page);
    return InquiryList(
      inquiries: [...before, ...result.content],
      nextPage: result.hasNext ? page + 1 : null,
    );
  }
}
