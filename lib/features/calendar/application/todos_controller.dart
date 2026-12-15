import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/features/calendar/data/todo_repository.dart';
import 'package:urijip_app/features/family/application/family_controller.dart';

final todosControllerProvider =
    AsyncNotifierProvider.autoDispose<TodosController, List<Todo>>(
      TodosController.new,
    );

/// 가족의 할 일. 안 한 일이 먼저, 그 안에서는 마감일이 이른 순(없으면 뒤)이다.
class TodosController extends AsyncNotifier<List<Todo>> {
  @override
  Future<List<Todo>> build() async {
    final family = await ref.watch(familyControllerProvider.future);
    if (family == null) {
      return const [];
    }
    return _sorted(await ref.read(todoRepositoryProvider).getTodos(family.id));
  }

  static List<Todo> _sorted(Iterable<Todo> todos) {
    int byDue(Todo a, Todo b) {
      final (x, y) = (a.dueDate, b.dueDate);
      if (x == null || y == null) {
        return (x == null ? 1 : 0) - (y == null ? 1 : 0);
      }
      return x.compareTo(y);
    }

    return todos.toList()
      ..sort((a, b) => a.done != b.done ? (a.done ? 1 : -1) : byDue(a, b));
  }

  void _replace(Todo todo) => state = AsyncData(
    _sorted([
      for (final t in state.value ?? const <Todo>[]) t.id == todo.id ? todo : t,
    ]),
  );

  Future<void> add({
    required String title,
    int? assigneeId,
    DateTime? dueDate,
  }) async {
    final family = await ref.read(familyControllerProvider.future);
    final todo = await ref
        .read(todoRepositoryProvider)
        .create(
          family!.id,
          title: title,
          assigneeId: assigneeId,
          dueDate: dueDate,
        );
    state = AsyncData(_sorted([...?state.value, todo]));
  }

  Future<void> toggle(Todo todo) async => _replace(
    await ref.read(todoRepositoryProvider).setDone(todo.id, !todo.done),
  );

  Future<void> remove(Todo todo) async {
    await ref.read(todoRepositoryProvider).delete(todo.id);
    state = AsyncData([
      for (final t in state.value ?? const <Todo>[])
        if (t.id != todo.id) t,
    ]);
  }
}
