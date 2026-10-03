/// 반복 단위.
enum RepeatUnit {
  day('일'),
  week('주'),
  month('개월'),
  year('년');

  const RepeatUnit(this.label);

  final String label;

  /// 저장된 이름으로 찾는다. 모르는 값이면 [month].
  static RepeatUnit fromName(String? name) {
    return values.firstWhere((u) => u.name == name, orElse: () => month);
  }
}

/// 반복 규칙: [interval] [unit]마다. (예: 2주마다 = RepeatRule(week, 2))
class RepeatRule {
  const RepeatRule(this.unit, [this.interval = 1])
    : assert(interval >= 1, '간격은 1 이상이어야 한다');

  static const daily = RepeatRule(RepeatUnit.day);
  static const weekly = RepeatRule(RepeatUnit.week);
  static const monthly = RepeatRule(RepeatUnit.month);
  static const yearly = RepeatRule(RepeatUnit.year);

  final RepeatUnit unit;
  final int interval;

  /// '매일' / '매주' / '매달' / '매년' / '2주마다' / '3개월마다'
  String get label {
    if (interval == 1) {
      return switch (unit) {
        RepeatUnit.day => '매일',
        RepeatUnit.week => '매주',
        RepeatUnit.month => '매달',
        RepeatUnit.year => '매년',
      };
    }
    return '$interval${unit.label}마다';
  }

  /// [start]부터 [n]번째(0부터 셈) 반복 날짜.
  ///
  /// 매번 [start] 기준으로 계산한다. 그래서 1월 31일 매달 → 2월 28일 → 3월 31일처럼
  /// 짧은 달에서 말일로 당겨져도 다음 달엔 원래 날짜로 돌아온다.
  DateTime occurrence(DateTime start, int n) {
    final steps = n * interval;
    return switch (unit) {
      RepeatUnit.day => DateTime(start.year, start.month, start.day + steps),
      RepeatUnit.week => DateTime(
        start.year,
        start.month,
        start.day + steps * 7,
      ),
      RepeatUnit.month => _addMonths(start, steps),
      RepeatUnit.year => _addMonths(start, steps * 12),
    };
  }

  @override
  bool operator ==(Object other) =>
      other is RepeatRule && other.unit == unit && other.interval == interval;

  @override
  int get hashCode => Object.hash(unit, interval);
}

/// [date]에서 [months]개월 뒤. 그 달에 같은 날짜가 없으면 말일로. (1/31 + 1개월 → 2/28)
DateTime _addMonths(DateTime date, int months) {
  final target = DateTime(date.year, date.month + months);
  // 다음 달 0일 = 이번 달 말일
  final lastDay = DateTime(target.year, target.month + 1, 0).day;
  return DateTime(
    target.year,
    target.month,
    date.day < lastDay ? date.day : lastDay,
  );
}
