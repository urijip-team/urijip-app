import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/features/family/application/family_controller.dart';
import 'package:urijip_app/features/family/data/family_repository.dart';

import '../../helpers/fake_family_repository.dart';

void main() {
  Future<ProviderContainer> containerWith(
    FakeFamilyRepository repository, {
    bool loggedIn = true,
  }) async {
    FlutterSecureStorage.setMockInitialValues(
      loggedIn ? {'accessToken': 'access', 'refreshToken': 'refresh'} : {},
    );
    final container = ProviderContainer(
      overrides: [familyRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    // 저장된 토큰을 확인해 로그인 상태가 정해질 때까지 기다린다.
    container.listen(familyControllerProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);
    return container;
  }

  test('로그인했으면 내 가족을 불러온다', () async {
    final container = await containerWith(FakeFamilyRepository());

    expect(await container.read(familyControllerProvider.future), isNotNull);
  });

  test('가족이 없으면(FAMILY_NOT_FOUND) null이다', () async {
    final container = await containerWith(FakeFamilyRepository(null));

    expect(await container.read(familyControllerProvider.future), isNull);
  });

  test('로그인하지 않았으면 부르지 않고 null이다', () async {
    final repository = FakeFamilyRepository();
    final container = await containerWith(repository, loggedIn: false);

    expect(await container.read(familyControllerProvider.future), isNull);
    expect(repository.getMyFamilyCount, 0);
  });

  test('초대 코드로 참여하면 그 가족이 된다', () async {
    final container = await containerWith(FakeFamilyRepository(null));
    await container.read(familyControllerProvider.future);

    await container.read(familyControllerProvider.notifier).join('AB12CD');

    expect(container.read(familyControllerProvider).value?.name, '우리 가족');
  });
}
