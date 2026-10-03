import 'package:flutter/material.dart';
import 'package:study_app/utils/formatters.dart';

/// 날짜별 묶음의 제목줄: 날짜 + 그날 합계.
class DayHeader extends StatelessWidget {
  const DayHeader({super.key, required this.date, required this.total});

  final DateTime date;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Container(
      color: theme.colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Text(formatDayHeader(date), style: style),
          const Spacer(),
          Text(formatWon(total), style: style),
        ],
      ),
    );
  }
}
