import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/core/network/jwt.dart';

String _token(Map<String, Object> payload) {
  String encode(Map<String, Object> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  return '${encode({'alg': 'HS256'})}.${encode(payload)}.signature';
}

void main() {
  test('subject를 회원 id로 읽는다', () {
    expect(userIdFromJwt(_token({'sub': '42', 'role': 'USER'})), 42);
  });

  test('JWT가 아니면 null이다', () {
    expect(userIdFromJwt('access'), isNull);
    expect(userIdFromJwt('a.%%%.c'), isNull);
    expect(userIdFromJwt(_token({'role': 'USER'})), isNull);
  });
}
