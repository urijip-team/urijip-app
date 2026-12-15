import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/app.dart';
import 'package:urijip_app/features/calendar/data/schedule_repository.dart';
import 'package:urijip_app/features/calendar/data/todo_repository.dart';
import 'package:urijip_app/features/family/data/family_repository.dart';

import '../../helpers/fake_family_repository.dart';
import '../../helpers/fake_schedule_repository.dart';

void main() {
  late _FakeTodoRepository repository;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'accessToken': 'access',
      'refreshToken': 'refresh',
    });
    repository = _FakeTodoRepository([
      Todo(
        id: 1,
        title: '설거지',
        assigneeId: null,
        dueDate: null,
        done: true,
        createdBy: 1,
      ),
      Todo(
        id: 2,
        title: '분리수거',
        assigneeId: 2,
        dueDate: DateTime(2026, 12, 20),
        done: false,
        createdBy: 1,
      ),
    ]);
  });

  Future<void> openTodos(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          familyRepositoryProvider.overrideWithValue(FakeFamilyRepository()),
          scheduleRepositoryProvider.overrideWithValue(
            FakeScheduleRepository(),
          ),
          todoRepositoryProvider.overrideWithValue(repository),
        ],
        child: const UrijipApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('캘린더').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('할 일'));
    await tester.pumpAndSettle();
  }

  List<String> titles(WidgetTester tester) => tester
      .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
      .map((tile) => (tile.title! as Text).data!)
      .toList();

  testWidgets('안 한 일을 먼저, 담당자와 마감일을 함께 보여 준다', (tester) async {
    await openTodos(tester);

    expect(titles(tester), ['분리수거', '설거지']);
    expect(find.text('김아이 · 2026.12.20까지'), findsOneWidget);
  });

  testWidgets('체크하면 끝낸 일이 된다', (tester) async {
    await openTodos(tester);

    await tester.tap(find.text('분리수거'));
    await tester.pumpAndSettle();

    expect(repository.calls, ['done 2 true']);
    final tile = tester.widget<CheckboxListTile>(
      find.widgetWithText(CheckboxListTile, '분리수거'),
    );
    expect(tile.value, isTrue);
    // 둘 다 끝냈으면 마감일이 있는 일이 먼저다.
    expect(titles(tester), ['분리수거', '설거지']);
  });

  testWidgets('밀어서 지운다', (tester) async {
    await openTodos(tester);

    await tester.drag(find.text('설거지'), const Offset(-600, 0));
    await tester.pumpAndSettle();

    expect(repository.calls, ['delete 1']);
    expect(find.text('설거지'), findsNothing);
  });

  testWidgets('담당자를 정해 할 일을 추가한다', (tester) async {
    await openTodos(tester);

    await tester.tap(find.byTooltip('할 일 추가'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, '할 일'), '빨래');
    await tester.tap(find.text('누구나'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('엄마').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('추가'));
    await tester.pumpAndSettle();

    expect(repository.calls, ['create 빨래 1']);
    expect(titles(tester).first, '분리수거');
    expect(titles(tester), contains('빨래'));
  });
}

class _FakeTodoRepository implements TodoRepository {
  _FakeTodoRepository(this.todos);

  final List<Todo> todos;
  final calls = <String>[];

  @override
  Future<List<Todo>> getTodos(int familyId) async => [...todos];

  @override
  Future<Todo> create(
    int familyId, {
    required String title,
    int? assigneeId,
    DateTime? dueDate,
  }) async {
    calls.add('create $title $assigneeId');
    return Todo(
      id: 3,
      title: title,
      assigneeId: assigneeId,
      dueDate: dueDate,
      done: false,
      createdBy: 1,
    );
  }

  @override
  Future<Todo> setDone(int todoId, bool done) async {
    calls.add('done $todoId $done');
    final todo = todos.firstWhere((t) => t.id == todoId);
    return Todo(
      id: todo.id,
      title: todo.title,
      assigneeId: todo.assigneeId,
      dueDate: todo.dueDate,
      done: done,
      createdBy: todo.createdBy,
    );
  }

  @override
  Future<void> delete(int todoId) async => calls.add('delete $todoId');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
