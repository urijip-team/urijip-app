/// 빌드할 때 `--dart-define`으로 주는 설정.
///
/// 예: `flutter run --dart-define=API_BASE_URL=http://192.168.0.10:8080`
abstract final class Env {
  /// 서버 주소. 안드로이드 에뮬레이터에서 내 컴퓨터는 10.0.2.2다.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );
}
