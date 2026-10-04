import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:study_app/data/photo_storage.dart';

/// 기기 안 앱 전용 폴더(`문서/photos`)에 사진을 보관한다.
/// 앱 전용 폴더라 갤러리에 보이지 않고, 앱을 지우면 함께 지워진다.
class LocalPhotoStorage implements PhotoStorage {
  LocalPhotoStorage(this._directory);

  final Directory _directory;

  /// 보관 폴더를 준비하고 저장소를 만든다. 앱 시작 시 한 번 호출한다.
  static Future<LocalPhotoStorage> open() async {
    final documents = await getApplicationDocumentsDirectory();
    final directory = Directory('${documents.path}/photos');
    await directory.create(recursive: true);
    return LocalPhotoStorage(directory);
  }

  @override
  Future<String> add(String sourcePath) async {
    // 같은 순간에 여러 장을 넣어도 겹치지 않도록 마이크로초 + 순번을 붙인다.
    // 확장자는 파일 이름 부분에서만 찾는다. (폴더 이름의 '.'은 무시)
    final dot = sourcePath.lastIndexOf('.');
    final slash = sourcePath.lastIndexOf(RegExp(r'[/\\]'));
    final extension = dot > slash ? sourcePath.substring(dot) : '.jpg';
    final name =
        '${DateTime.now().microsecondsSinceEpoch}_${_counter++}$extension';
    await File(sourcePath).copy(fileOf(name).path);
    return name;
  }

  @override
  File fileOf(String name) => File('${_directory.path}/$name');

  @override
  Future<void> delete(String name) async {
    final file = fileOf(name);
    if (await file.exists()) await file.delete();
  }

  static var _counter = 0;
}
