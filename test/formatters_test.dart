import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:study_app/utils/formatters.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ko'));

  test('금액은 천 단위 쉼표 + 원', () {
    expect(formatWon(0), '0원');
    expect(formatWon(9000), '9,000원');
    expect(formatWon(1234567), '1,234,567원');
  });

  test('비율은 반올림한 정수 %, 전체가 0이면 0%', () {
    expect(formatPercent(3000, 9000), '33%');
    expect(formatPercent(6000, 9000), '67%');
    expect(formatPercent(9000, 9000), '100%');
    expect(formatPercent(0, 0), '0%');
  });

  test('월 표시', () {
    expect(formatMonth(DateTime(2026, 10)), '2026년 10월');
  });

  test('날짜 묶음 제목은 요일을 포함한다', () {
    expect(formatDayHeader(DateTime(2026, 10, 3)), '10월 3일 (토)');
  });

  test('입력 화면 날짜는 연도와 요일을 포함한다', () {
    expect(formatFullDate(DateTime(2026, 10, 3)), '2026년 10월 3일 (토)');
  });
}
