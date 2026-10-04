import 'package:image_picker/image_picker.dart';

/// 사진을 골라 그 파일 경로들을 돌려주는 함수. 취소하면 빈 목록.
/// 테스트에서는 실제 카메라·앨범 대신 가짜 함수를 넣는다.
typedef PhotoPicker = Future<List<String>> Function(ImageSource source);

/// 원본 사진은 수 MB라 그대로 저장하면 폰 용량을 많이 차지한다.
/// → 긴 변 1600px, 화질 85%로 줄여서 받는다. (영수증 글씨는 충분히 읽힘)
const _maxSize = 1600.0;
const _quality = 85;

/// image_picker 패키지로 카메라 촬영(1장) 또는 앨범 선택(여러 장)을 한다.
Future<List<String>> pickPhotosFromDevice(ImageSource source) async {
  final picker = ImagePicker();
  if (source == ImageSource.camera) {
    final photo = await picker.pickImage(
      source: source,
      maxWidth: _maxSize,
      maxHeight: _maxSize,
      imageQuality: _quality,
    );
    return [?photo?.path];
  }
  final photos = await picker.pickMultiImage(
    maxWidth: _maxSize,
    maxHeight: _maxSize,
    imageQuality: _quality,
  );
  return [for (final photo in photos) photo.path];
}
