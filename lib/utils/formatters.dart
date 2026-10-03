import 'package:intl/intl.dart';

// 날짜 형식(DateFormat)을 'ko'로 쓰려면 앱 시작 시
// initializeDateFormatting('ko')를 먼저 호출해야 한다. (main.dart 참고)

final _numberFormat = NumberFormat.decimalPattern('ko');

/// 9000 → '9,000'
String formatNumber(int value) => _numberFormat.format(value);

/// 9000 → '9,000원'
String formatWon(int amount) => '${formatNumber(amount)}원';

/// '9,000' → 9000. 숫자가 아니면 null.
int? parseAmount(String text) => int.tryParse(text.replaceAll(',', ''));

/// (3000, 9000) → '33%'. 전체가 0이면 '0%'.
String formatPercent(int part, int total) =>
    total == 0 ? '0%' : '${(part * 100 / total).round()}%';

/// 2026-10 → '2026년 10월'
String formatMonth(DateTime month) => DateFormat('y년 M월', 'ko').format(month);

/// 2026-10-03 → '10월 3일 (토)'
String formatDayHeader(DateTime date) =>
    DateFormat('M월 d일 (E)', 'ko').format(date);

/// 2026-10-03 → '2026년 10월 3일 (토)'
String formatFullDate(DateTime date) =>
    DateFormat('y년 M월 d일 (E)', 'ko').format(date);
