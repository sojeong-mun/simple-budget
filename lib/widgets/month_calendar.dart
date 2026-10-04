import 'package:flutter/material.dart';
import 'package:study_app/utils/app_theme.dart';
import 'package:study_app/utils/formatters.dart';

/// 월간 달력 (일요일 시작). 날짜 칸마다 그날 지출 합계를 보여주고,
/// 칸을 누르면 그 날짜를 선택한다. 오늘 이후 날짜는 누를 수 없다.
class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    super.key,
    required this.month,
    required this.dailyTotals,
    required this.selectedDay,
    required this.onDaySelected,
  });

  /// 보여줄 달 (1일).
  final DateTime month;

  /// 일(1~31) → 그날 지출 합계. 지출 없는 날은 빠져 있어도 된다.
  final Map<int, int> dailyTotals;

  final DateTime selectedDay;
  final ValueChanged<DateTime> onDaySelected;

  static const _weekdays = ['일', '월', '화', '수', '목', '금', '토'];

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    // DateTime.weekday는 월=1 … 일=7. 7로 나눈 나머지 = 1일 앞의 빈칸 수 (일=0, 월=1 …)
    final leadingBlanks = DateTime(month.year, month.month).weekday % 7;
    final weekCount = ((leadingBlanks + daysInMonth) / 7).ceil();
    final today = DateUtils.dateOnly(DateTime.now());

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Center(
                    child: Text(
                      _weekdays[i],
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: _weekdayColor(i)),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          for (var week = 0; week < weekCount; week++)
            Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: _buildCell(
                      context,
                      day: week * 7 + col - leadingBlanks + 1,
                      column: col,
                      today: today,
                      daysInMonth: daysInMonth,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildCell(
    BuildContext context, {
    required int day,
    required int column,
    required DateTime today,
    required int daysInMonth,
  }) {
    // 1일 앞·말일 뒤의 빈칸
    if (day < 1 || day > daysInMonth) {
      return const SizedBox(height: _cellHeight);
    }

    final theme = Theme.of(context);
    final date = DateTime(month.year, month.month, day);
    final isSelected = DateUtils.isSameDay(date, selectedDay);
    final isToday = DateUtils.isSameDay(date, today);
    final isFuture = date.isAfter(today);
    final total = dailyTotals[day];
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    );

    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: isSelected ? AppColors.coralLight : Colors.transparent,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: isFuture ? null : () => onDaySelected(date),
          child: SizedBox(
            height: _cellHeight - 4,
            child: _buildDayContent(
              theme,
              day,
              column,
              isToday,
              isFuture,
              total,
            ),
          ),
        ),
      ),
    );
  }

  /// 칸 가운데: 날짜 숫자 + 그날 합계.
  Widget _buildDayContent(
    ThemeData theme,
    int day,
    int column,
    bool isToday,
    bool isFuture,
    int? total,
  ) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          const SizedBox(height: 9),
          Text(
            '$day',
            style: theme.textTheme.labelLarge?.copyWith(
              color: isFuture ? theme.disabledColor : _weekdayColor(column),
              fontWeight: isToday ? FontWeight.bold : null,
              // 줄 높이를 글자 크기에 딱 맞춰 숫자 위아래 빈 공간을 없앤다. → 밑줄이 숫자에 붙는다.
              height: 1,
            ),
          ),
          // 오늘은 숫자 밑에 짧은 밑줄. 다른 날도 같은 높이를 비워 둬서 금액 줄 위치를 맞춘다.
          Container(
            key: isToday ? todayUnderlineKey : null,
            width: 12,
            height: 2,
            margin: const EdgeInsets.only(top: 1, bottom: 4),
            decoration: BoxDecoration(
              color: isToday ? AppColors.coral : null,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          if (total != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              // 큰 금액도 칸 안에 들어가도록 글자를 줄인다.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  formatNumber(total),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.coralDeep,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static const _cellHeight = 56.0;

  /// 테스트에서 오늘 밑줄을 찾을 때 쓰는 key.
  static const todayUnderlineKey = ValueKey('today-underline');

  /// 일요일은 빨강, 토요일은 파랑 계열, 평일은 기본 글자색.
  static Color? _weekdayColor(int column) => switch (column) {
    0 => AppColors.danger,
    6 => AppColors.saturday,
    _ => null,
  };
}
