/// 앨범 (`AlbumResponse`). 사진이 없으면 [coverUrl]이 `null`이다.
class Album {
  const Album({
    required this.id,
    required this.title,
    required this.coverUrl,
    required this.photoCount,
    required this.createdBy,
  });

  factory Album.fromJson(Map<String, dynamic> json) => Album(
    id: json['id'] as int,
    title: json['title'] as String,
    coverUrl: json['coverUrl'] as String?,
    photoCount: json['photoCount'] as int,
    createdBy: json['createdBy'] as int,
  );

  final int id;
  final String title;
  final String? coverUrl;
  final int photoCount;
  final int createdBy;
}

/// 사진 (`PhotoResponse`). URL은 서명 URL이라 1시간 뒤 만료된다.
class Photo {
  const Photo({
    required this.id,
    required this.thumbnailUrl,
    required this.imageUrl,
    required this.uploaderId,
    required this.uploaderName,
    required this.createdAt,
  });

  factory Photo.fromJson(Map<String, dynamic> json) {
    final uploader = json['uploader'] as Map<String, dynamic>;
    return Photo(
      id: json['id'] as int,
      thumbnailUrl: json['thumbnailUrl'] as String,
      imageUrl: json['imageUrl'] as String,
      uploaderId: uploader['id'] as int,
      uploaderName: uploader['name'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final int id;
  final String thumbnailUrl;
  final String imageUrl;
  final int uploaderId;
  final String uploaderName;
  final DateTime createdAt;
}

/// 사진 댓글 (`PhotoCommentResponse`).
class PhotoComment {
  const PhotoComment({
    required this.id,
    required this.content,
    required this.authorId,
    required this.authorName,
    required this.createdAt,
  });

  factory PhotoComment.fromJson(Map<String, dynamic> json) {
    final author = json['author'] as Map<String, dynamic>;
    return PhotoComment(
      id: json['id'] as int,
      content: json['content'] as String,
      authorId: author['id'] as int,
      authorName: author['name'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final int id;
  final String content;
  final int authorId;
  final String authorName;
  final DateTime createdAt;
}

/// 올릴 사진 파일.
class PhotoFile {
  const PhotoFile({required this.name, required this.bytes});

  final String name;
  final List<int> bytes;

  /// 서버는 JPEG와 PNG만 받는다.
  String get mimeSubtype =>
      name.toLowerCase().endsWith('.png') ? 'png' : 'jpeg';
}
