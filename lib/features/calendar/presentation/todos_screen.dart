import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/core/format.dart';
import 'package:urijip_app/core/network/api_exception.dart';
import 'package:urijip_app/features/calendar/application/todos_controller.dart';
import 'package:urijip_app/features/calendar/data/todo_repository.dart';
import 'package:urijip_app/features/calendar/presentation/todo_form_sheet.dart';
import 'package:urijip_app/features/family/application/family_members_provider.dart';

/// 가족의 할 일. 체크해서 끝내고, 밀어서 지운다.
class TodosScreen extends ConsumerWidget {
  const TodosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(todosControllerProvider);
    final members = {
      for (final m in ref.watch(familyMembersProvider).value ?? const [])
        m.userId: m.displayName,
    };

    Future<void> run(Future<void> Function() action) async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await action();
      } on ApiException catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(e.message)));
      }
    }

    String? subtitle(Todo todo) {
      final parts = [
        if (todo.assigneeId case final id?) members[id] ?? '알 수 없음',
        if (todo.dueDate case final due?) '${formatDate(due)}까지',
      ];
      return parts.isEmpty ? null : parts.join(' · ');
    }

    return Scaffold(
      appBar: AppBar(title: const Text('할 일')),
      floatingActionButton: FloatingActionButton(
        tooltip: '할 일 추가',
        onPressed: () => showTodoFormSheet(context),
        child: const Icon(Icons.add),
      ),
      body: todos.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(todosControllerProvider),
            child: const Text('불러오지 못했습니다. 다시 시도'),
          ),
        ),
        data: (list) => list.isEmpty
            ? const Center(child: Text('할 일이 없습니다.'))
            : ListView(
                padding: const EdgeInsets.only(bottom: 88),
                children: [
                  for (final todo in list)
                    Dismissible(
                      key: ValueKey(todo.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Theme.of(context).colorScheme.errorContainer,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child: const Icon(Icons.delete_outline),
                      ),
                      onDismissed: (_) => run(
                        () => ref
                            .read(todosControllerProvider.notifier)
                            .remove(todo),
                      ),
                      child: CheckboxListTile(
                        controlAffinity: ListTileControlAffinity.leading,
                        value: todo.done,
                        title: Text(
                          todo.title,
                          style: todo.done
                              ? const TextStyle(
                                  decoration: TextDecoration.lineThrough,
                                )
                              : null,
                        ),
                        subtitle: switch (subtitle(todo)) {
                          final text? => Text(text),
                          null => null,
                        },
                        onChanged: (_) => run(
                          () => ref
                              .read(todosControllerProvider.notifier)
                              .toggle(todo),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
