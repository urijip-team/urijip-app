import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/core/network/api_client.dart';
import 'package:urijip_app/features/calendar/data/todo_repository.dart';

import '../../helpers/fake_adapter.dart';

const _todoJson = {
  'id': 5,
  'title': '분리수거',
  'assigneeId': null,
  'dueDate': null,
  'done': false,
  'createdBy': 1,
};

void main() {
  late FakeAdapter adapter;
  late TodoRepository repository;

  setUp(() {
    adapter = FakeAdapter((_) => (200, success(_todoJson)));
    repository = TodoRepository(ApiClient(Dio()..httpClientAdapter = adapter));
  });

  test('만들 때 담당자와 마감일이 없으면 보내지 않는다', () async {
    await repository.create(3, title: '분리수거');

    expect(adapter.requests.single.data, {'title': '분리수거'});
  });

  test('고칠 때는 담당자와 마감일을 지우려고 null을 보낸다', () async {
    await repository.edit(5, title: '분리수거', assigneeId: null, dueDate: null);

    expect(adapter.requests.single.data, {
      'title': '분리수거',
      'assigneeId': null,
      'dueDate': null,
    });
  });

  test('완료는 done만 보낸다', () async {
    await repository.setDone(5, true);

    expect(adapter.requests.single.path, '/api/todos/5');
    expect(adapter.requests.single.data, {'done': true});
  });
}
