import 'dart:io';

/// 지출에 첨부한 사진 파일을 보관하는 곳의 약속(인터페이스).
///
/// 지출에는 사진 파일 전체 경로가 아니라 "저장 이름"만 기록한다.
/// → 실제 폴더 위치가 바뀌어도 지출 데이터는 고칠 필요가 없다.
abstract interface class PhotoStorage {
  /// [sourcePath]의 사진을 보관 폴더로 복사하고, 저장 이름을 돌려준다.
  Future<String> add(String sourcePath);

  /// 저장 이름 → 화면에 띄울 파일.
  File fileOf(String name);

  /// 저장 이름의 사진을 지운다. 이미 없으면 아무 일도 하지 않는다.
  Future<void> delete(String name);
}
