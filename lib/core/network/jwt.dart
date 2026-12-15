import 'dart:convert';

/// JWT의 subject(회원 id)를 읽는다. 서명은 확인하지 않는다(서버가 확인한다).
/// 형식이 맞지 않으면 `null`.
int? userIdFromJwt(String token) {
  final parts = token.split('.');
  if (parts.length != 3) {
    return null;
  }
  try {
    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    final subject = (jsonDecode(payload) as Map<String, dynamic>)['sub'];
    return subject is String ? int.tryParse(subject) : null;
  } on FormatException {
    return null;
  }
}
