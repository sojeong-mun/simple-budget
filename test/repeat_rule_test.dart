import 'package:flutter_test/flutter_test.dart';
import 'package:study_app/models/repeat_rule.dart';

void main() {
  group('label', () {
    test('기본 주기', () {
      expect(RepeatRule.daily.label, '매일');
      expect(RepeatRule.weekly.label, '매주');
      expect(RepeatRule.monthly.label, '매달');
      expect(RepeatRule.yearly.label, '매년');
    });

    test('직접 설정 주기', () {
      expect(const RepeatRule(RepeatUnit.week, 2).label, '2주마다');
      expect(const RepeatRule(RepeatUnit.month, 3).label, '3개월마다');
      expect(const RepeatRule(RepeatUnit.day, 10).label, '10일마다');
      expect(const RepeatRule(RepeatUnit.year, 2).label, '2년마다');
    });
  });

  group('occurrence', () {
    final start = DateTime(2026, 10, 3);

    test('0번째는 시작일', () {
      expect(RepeatRule.monthly.occurrence(start, 0), start);
    });

    test('매일 / 매주 / 2주마다', () {
      expect(RepeatRule.daily.occurrence(start, 30), DateTime(2026, 11, 2));
      expect(RepeatRule.weekly.occurrence(start, 1), DateTime(2026, 10, 10));
      expect(
        const RepeatRule(RepeatUnit.week, 2).occurrence(start, 2),
        DateTime(2026, 10, 31),
      );
    });

    test('매달 / 3개월마다 / 연도 넘김', () {
      expect(RepeatRule.monthly.occurrence(start, 3), DateTime(2027, 1, 3));
      expect(
        const RepeatRule(RepeatUnit.month, 3).occurrence(start, 2),
        DateTime(2027, 4, 3),
      );
    });

    test('31일 매달: 짧은 달은 말일, 다음 달은 다시 31일', () {
      final jan31 = DateTime(2026, 1, 31);
      expect(RepeatRule.monthly.occurrence(jan31, 1), DateTime(2026, 2, 28));
      expect(RepeatRule.monthly.occurrence(jan31, 2), DateTime(2026, 3, 31));
      expect(RepeatRule.monthly.occurrence(jan31, 3), DateTime(2026, 4, 30));
    });

    test('2월 29일 매년: 평년은 2월 28일, 윤년은 2월 29일', () {
      final leapDay = DateTime(2028, 2, 29);
      expect(RepeatRule.yearly.occurrence(leapDay, 1), DateTime(2029, 2, 28));
      expect(RepeatRule.yearly.occurrence(leapDay, 4), DateTime(2032, 2, 29));
    });
  });

  test('같은 단위·간격이면 같은 규칙', () {
    expect(const RepeatRule(RepeatUnit.month), RepeatRule.monthly);
    expect(
      const RepeatRule(RepeatUnit.week, 2) == RepeatRule.weekly,
      isFalse,
    );
  });
}
