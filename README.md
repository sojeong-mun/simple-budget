# Simple Budget

직접 입력하는 개인용 가계부 Android 앱 (Flutter).
모든 데이터는 기기 안에만 저장되고, 서버·로그인·카드/은행 연동은 없습니다.

## 주요 기능

| 기능 | 설명 |
|---|---|
| 월간 달력 메인 화면 | 날짜 칸마다 그날 지출 합계 표시, 날짜를 누르면 아래에 그날 지출 목록 |
| 지출 기록 | 내용·금액(콤마 자동 입력)·카테고리·날짜·메모 입력, 수정, 밀어서 삭제(되돌리기 가능) |
| 사진 첨부 | 지출당 최대 10장 (카메라 촬영·앨범 선택), 목록에 썸네일 표시, 눌러서 크게 보기 |
| 카테고리 | 식비, 카페·간식, 교통, 패션·미용, 잡화, 생활, 문화·여가, 취미, 의료·건강, 예적금, 보험, 경조사, 기타 (13종) |
| 한 달 예산 | 사용 비율 막대 (80% 이상 경고, 초과 표시), 남은 기간 동안 하루 사용 가능 금액 |
| 정기 지출 | 매일·매주·매달·매년 또는 N일/주/개월/년마다 자동 기록, 종료일 설정, 수정 시 기록된 지출에도 반영 |
| 통계 | 월별 카테고리 비율 도넛 차트, 최근 6개월 지출 추이 선 그래프 (예산선 표시) |

## 기술 스택

- Flutter 3.47 / Dart 3.13
- 로컬 저장: [`hive_ce`](https://pub.dev/packages/hive_ce)
- 차트: [`fl_chart`](https://pub.dev/packages/fl_chart)
- 사진: [`image_picker`](https://pub.dev/packages/image_picker), [`path_provider`](https://pub.dev/packages/path_provider)
- 날짜·숫자 표시: [`intl`](https://pub.dev/packages/intl) (한국어)

## 프로젝트 구조

```
lib/
├── main.dart        앱 시작점 (저장소 열기, 테마, 한국어 설정)
├── models/          데이터 모델 (지출, 카테고리, 정기 지출, 반복 규칙)
├── data/            저장소 인터페이스와 구현 (Hive, 사진 파일 보관)
├── logic/           화면과 분리된 계산 (합계, 통계, 예산, 정기 지출 자동 기록)
├── screens/         화면 (메인, 입력, 통계, 정기 지출, 사진 보기)
├── widgets/         화면 조각 (달력, 지출 줄, 예산 막대, 차트, 사진 칸 등)
└── utils/           테마·색상, 표시 형식, 입력 검증, 사진 고르기
test/
├── fakes/           테스트용 가짜 저장소
└── *_test.dart      단위·위젯 테스트
```

- 화면은 저장소 **인터페이스**(`ExpenseRepository` 등)만 알고, 실제 저장 방식(Hive)은 `main.dart`에서 넣어 줍니다. → 테스트에서는 메모리 기반 가짜 저장소로 바꿔 끼웁니다.
- 사진은 앱 전용 폴더(`문서/photos`)에 복사하고, 지출 데이터에는 파일 이름만 저장합니다.

## 실행

```bash
flutter pub get
```

```bash
flutter run
```

- Android 에뮬레이터 또는 USB 디버깅을 켠 Android 기기가 필요합니다.
- Windows에서 플러그인 빌드가 symlink 오류로 실패하면 `설정 → 개발자용 → 개발자 모드`를 켜세요.

## 테스트

```bash
flutter test
```

```bash
flutter analyze
```

## 릴리스 APK 빌드

```bash
flutter build apk --release --split-per-abi
```

- 결과: `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (대부분의 최신 폰)
- 업데이트 설치 시 `pubspec.yaml`의 `version` 빌드 번호(`+N`)를 반드시 올려야 합니다.
- `--split-per-abi`로 빌드해야 버전 코드가 이전 APK와 맞습니다. (통합 APK는 버전 코드가 낮아 설치가 거부될 수 있음)
- 현재 release 빌드는 debug 키로 서명됩니다. 같은 PC에서 빌드한 APK끼리만 덮어쓰기 설치가 됩니다.

> 앱을 삭제하면 기기에 저장된 지출·사진도 함께 삭제됩니다. 업데이트는 삭제하지 말고 덮어쓰기로 설치하세요.
