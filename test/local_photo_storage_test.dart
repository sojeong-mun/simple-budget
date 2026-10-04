import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_app/data/local_photo_storage.dart';

void main() {
  late Directory root;
  late LocalPhotoStorage storage;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('photo_storage_test');
    final photos = Directory('${root.path}/photos')..createSync();
    storage = LocalPhotoStorage(photos);
  });

  tearDown(() => root.delete(recursive: true));

  test('add: 사진을 보관 폴더로 복사하고 확장자를 유지한다', () async {
    final source = File('${root.path}/picked.png')..writeAsBytesSync([1, 2, 3]);

    final name = await storage.add(source.path);

    expect(name, endsWith('.png'));
    expect(storage.fileOf(name).readAsBytesSync(), [1, 2, 3]);
    expect(source.existsSync(), isTrue); // 원본은 그대로
  });

  test('add: 여러 장을 넣어도 이름이 겹치지 않는다', () async {
    final source = File('${root.path}/a.jpg')..writeAsBytesSync([1]);

    final names = [
      await storage.add(source.path),
      await storage.add(source.path),
    ];

    expect(names.toSet(), hasLength(2));
  });

  test('delete: 파일을 지우고, 없는 이름이어도 오류가 나지 않는다', () async {
    final source = File('${root.path}/a.jpg')..writeAsBytesSync([1]);
    final name = await storage.add(source.path);

    await storage.delete(name);
    await storage.delete(name);

    expect(storage.fileOf(name).existsSync(), isFalse);
  });
}
