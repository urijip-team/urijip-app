import 'package:urijip_app/features/album/data/album_models.dart';
import 'package:urijip_app/features/album/data/photo_picker.dart';

/// 정해 둔 [files]를 고른 것으로 하는 가짜 사진 선택기.
class FakePhotoPicker implements PhotoPicker {
  List<PhotoFile> files = const [];
  final limits = <int>[];

  @override
  Future<List<PhotoFile>> pickMany({required int limit}) async {
    limits.add(limit);
    return files;
  }

  @override
  Future<PhotoFile?> pickOne() async => files.firstOrNull;
}
