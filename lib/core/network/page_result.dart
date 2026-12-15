/// 서버의 목록 응답 (`PageResponse`). [page]는 0부터 센다.
class PageResult<T> {
  const PageResult({
    required this.content,
    required this.page,
    required this.totalPages,
    required this.totalElements,
  });

  factory PageResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> item) fromItem,
  ) => PageResult(
    content: (json['content'] as List)
        .map((item) => fromItem(item as Map<String, dynamic>))
        .toList(),
    page: json['page'] as int,
    totalPages: json['totalPages'] as int,
    totalElements: json['totalElements'] as int,
  );

  final List<T> content;
  final int page;
  final int totalPages;
  final int totalElements;

  bool get hasNext => page + 1 < totalPages;
}
