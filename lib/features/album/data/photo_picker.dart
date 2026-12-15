import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:urijip_app/features/album/data/album_models.dart';

final photoPickerProvider = Provider<PhotoPicker>((ref) => PhotoPicker());

/// 기기의 사진 보관함에서 사진을 고른다. 테스트에서는 가짜로 바꾼다.
class PhotoPicker {
  PhotoPicker([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// 여러 장을 고른다. 고르지 않으면 빈 목록.
  ///
  /// 긴 변을 2048px로 줄이고 JPEG 품질 85로 다시 저장해 올리는 양을 줄인다
  /// (서버의 파일 한 장 한도는 10MB다).
  Future<List<PhotoFile>> pickMany({required int limit}) async {
    final picked = await _picker.pickMultiImage(
      limit: limit,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 85,
    );
    return [
      for (final file in picked.take(limit))
        PhotoFile(name: file.name, bytes: await file.readAsBytes()),
    ];
  }

  /// 한 장을 고른다. 고르지 않으면 `null`.
  Future<PhotoFile?> pickOne() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 85,
    );
    if (picked == null) {
      return null;
    }
    return PhotoFile(name: picked.name, bytes: await picked.readAsBytes());
  }
}
