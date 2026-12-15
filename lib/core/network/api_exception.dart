/// 서버가 실패로 응답했을 때 던지는 예외. [code]로 원인을 구분한다.
///
/// 서버의 공통 응답 형식:
/// `{ "success": false, "data": null, "error": { "code": "...", "message": "..." } }`
class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    this.statusCode,
  });

  final String code;
  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException($code, $statusCode): $message';
}
