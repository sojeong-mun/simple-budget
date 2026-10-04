import 'dart:io';

import 'package:study_app/data/photo_storage.dart';

/// 위젯 테스트용 사진 보관소. 파일을 복사하지 않고 이름만 기록한다.
class FakePhotoStorage implements PhotoStorage {
  /// add로 받은 원본 경로 → 저장 이름. 테스트에서 확인할 수 있도록 공개한다.
  final added = <String, String>{};

  /// delete로 지운 저장 이름.
  final deleted = <String>[];

  @override
  Future<String> add(String sourcePath) async {
    final name = 'photo_${added.length}.jpg';
    added[sourcePath] = name;
    return name;
  }

  @override
  File fileOf(String name) => File('fake/$name');

  @override
  Future<void> delete(String name) async => deleted.add(name);
}
