import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/core/providers.dart';

final todoRepositoryProvider = Provider<TodoRepository>(
  (ref) => TodoRepository(ref.watch(apiClientProvider)),
);

/// 할 일 (`TodoResponse`).
class Todo {
  const Todo({
    required this.id,
    required this.title,
    required this.assigneeId,
    required this.dueDate,
    required this.done,
    required this.createdBy,
  });

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
    id: json['id'] as int,
    title: json['title'] as String,
    assigneeId: json['assigneeId'] as int?,
    dueDate: switch (json['dueDate']) {
      final String value => DateTime.parse(value),
      _ => null,
    },
    done: json['done'] as bool,
    createdBy: json['createdBy'] as int,
  );

  final int id;
  final String title;

  /// 없으면 누구나 할 수 있는 일이다.
  final int? assigneeId;
  final DateTime? dueDate;
  final bool done;
  final int createdBy;
}

String _date(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-'
    '${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';

/// 할 일 API.
class TodoRepository {
  TodoRepository(this._api);

  final ApiClient _api;

  static Todo _todo(Object? data) =>
      Todo.fromJson(data! as Map<String, dynamic>);

  /// `GET /api/families/{familyId}/todos`
  Future<List<Todo>> getTodos(int familyId) => _api.get(
    '/api/families/$familyId/todos',
    parse: (data) => (data! as List)
        .map((item) => Todo.fromJson(item as Map<String, dynamic>))
        .toList(),
  );

  /// `POST /api/families/{familyId}/todos`
  Future<Todo> create(
    int familyId, {
    required String title,
    int? assigneeId,
    DateTime? dueDate,
  }) => _api.post(
    '/api/families/$familyId/todos',
    body: {
      'title': title,
      'assigneeId': ?assigneeId,
      if (dueDate != null) 'dueDate': _date(dueDate),
    },
    parse: _todo,
  );

  /// `PATCH /api/todos/{todoId}`로 완료 여부만 바꾼다.
  Future<Todo> setDone(int todoId, bool done) =>
      _api.patch('/api/todos/$todoId', body: {'done': done}, parse: _todo);

  /// `PATCH /api/todos/{todoId}`로 제목·담당자·마감일을 바꾼다.
  /// 담당자와 마감일은 `null`을 보내 지운다.
  Future<Todo> edit(
    int todoId, {
    required String title,
    required int? assigneeId,
    required DateTime? dueDate,
  }) => _api.patch(
    '/api/todos/$todoId',
    body: {
      'title': title,
      'assigneeId': assigneeId,
      'dueDate': dueDate == null ? null : _date(dueDate),
    },
    parse: _todo,
  );

  /// `DELETE /api/todos/{todoId}`
  Future<void> delete(int todoId) =>
      _api.delete('/api/todos/$todoId', parse: (_) {});
}
