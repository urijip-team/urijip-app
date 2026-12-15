import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/core/format.dart';
import 'package:urijip_app/features/inquiry/application/inquiries_controller.dart';
import 'package:urijip_app/features/inquiry/data/inquiry_repository.dart';

/// 내 1:1 문의. 누르면 내용과 답변을 펼친다.
class InquiriesScreen extends ConsumerWidget {
  const InquiriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inquiries = ref.watch(inquiriesControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('1:1 문의')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/more/inquiries/new'),
        icon: const Icon(Icons.edit),
        label: const Text('문의하기'),
      ),
      body: inquiries.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(inquiriesControllerProvider),
            child: const Text('불러오지 못했습니다. 다시 시도'),
          ),
        ),
        data: (list) => list.inquiries.isEmpty
            ? const Center(child: Text('문의한 내역이 없습니다.'))
            : ListView(
                padding: const EdgeInsets.only(bottom: 88),
                children: [
                  for (final inquiry in list.inquiries) _InquiryTile(inquiry),
                  if (list.nextPage != null)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: OutlinedButton(
                        onPressed: list.loadingMore
                            ? null
                            : () => ref
                                  .read(inquiriesControllerProvider.notifier)
                                  .loadMore(),
                        child: const Text('더 보기'),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _InquiryTile extends StatelessWidget {
  const _InquiryTile(this.inquiry);

  final Inquiry inquiry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final answeredAt = inquiry.answeredAt;
    return ExpansionTile(
      title: Text(inquiry.title),
      subtitle: Text(inquiry.answered ? '답변 완료' : '답변 대기'),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        Text(inquiry.content),
        if (inquiry.answer != null) ...[
          const Divider(height: 24),
          Text(
            answeredAt == null ? '답변' : '답변 · ${formatDate(answeredAt)}',
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: 4),
          Text(inquiry.answer!),
        ],
      ],
    );
  }
}
