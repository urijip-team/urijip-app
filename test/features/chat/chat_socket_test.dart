import 'package:flutter_test/flutter_test.dart';
import 'package:urijip_app/features/chat/data/chat_socket.dart';

void main() {
  test('서버 주소를 WebSocket 주소로 바꾼다', () {
    expect(webSocketUrl('http://localhost:8080'), 'ws://localhost:8080/ws');
    expect(webSocketUrl('https://api.urijip.com/'), 'wss://api.urijip.com/ws');
  });
}
