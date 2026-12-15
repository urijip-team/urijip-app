/// 날짜를 기기 시간대로 "2026.12.15" 형식으로 보여 준다.
String formatDate(DateTime value) {
  final local = value.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${local.year}.${two(local.month)}.${two(local.day)}';
}
