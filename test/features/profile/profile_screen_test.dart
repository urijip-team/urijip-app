import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urijip_app/features/profile/data/profile_repository.dart';

import '../../helpers/pump_app.dart';

/// subject가 7인 Access 토큰.
final _token =
    'h.${base64Url.encode(utf8.encode('{"sub":"7"}')).replaceAll('=', '')}.s';

void main() {
  late _FakeProfileRepository repository;

  setUp(() => repository = _FakeProfileRepository());

  Future<void> openProfile(WidgetTester tester) => openMoreMenu(
    tester,
    '내 프로필',
    accessToken: _token,
    overrides: [profileRepositoryProvider.overrideWithValue(repository)],
  );

  testWidgets('토큰의 회원 id로 내 프로필을 불러온다', (tester) async {
    await openProfile(tester);

    expect(repository.requestedIds, [7]);
    expect(find.widgetWithText(TextFormField, '엄마'), findsOneWidget);
    expect(find.text('1985.03.09'), findsOneWidget);
  });

  testWidgets('바꾼 항목만 저장한다', (tester) async {
    await openProfile(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, '상태 메시지'),
      '오늘도 화이팅',
    );
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(repository.updates, [
      {'statusMessage': '오늘도 화이팅'},
    ]);
    expect(find.text('저장했어요.'), findsOneWidget);
  });

  testWidgets('탈퇴하면 로그인 화면으로 간다', (tester) async {
    await openProfile(tester);

    await tester.ensureVisible(find.text('회원 탈퇴'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('회원 탈퇴'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('탈퇴'));
    await tester.pumpAndSettle();

    expect(repository.withdrawn, isTrue);
    expect(find.text('로그인'), findsWidgets);
  });
}

class _FakeProfileRepository implements ProfileRepository {
  final requestedIds = <int>[];
  final updates = <Map<String, Object>>[];
  bool withdrawn = false;

  Profile profile = Profile(
    id: 7,
    name: '엄마',
    profileImageUrl: null,
    birthday: DateTime(1985, 3, 9),
    statusMessage: null,
  );

  @override
  Future<Profile> get(int userId) async {
    requestedIds.add(userId);
    return profile;
  }

  @override
  Future<Profile> updateMe({
    String? name,
    DateTime? birthday,
    String? statusMessage,
  }) async {
    updates.add({
      'name': ?name,
      'birthday': ?birthday,
      'statusMessage': ?statusMessage,
    });
    return profile = Profile(
      id: profile.id,
      name: name ?? profile.name,
      profileImageUrl: null,
      birthday: birthday ?? profile.birthday,
      statusMessage: statusMessage ?? profile.statusMessage,
    );
  }

  @override
  Future<void> withdraw() async => withdrawn = true;
}
