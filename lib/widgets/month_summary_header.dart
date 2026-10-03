import 'package:flutter/material.dart';
import 'package:study_app/utils/formatters.dart';

/// 목록 상단: 월 이동 버튼 + 해당 월 지출 합계.
class MonthSummaryHeader extends StatelessWidget {
  const MonthSummaryHeader({
    super.key,
    required this.month,
    required this.total,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime month;
  final int total;
  final VoidCallback onPrevious;

  /// null이면 다음 달 버튼을 비활성화한다.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: onPrevious,
                tooltip: '이전 달',
                icon: const Icon(Icons.chevron_left),
              ),
              Text(formatMonth(month), style: theme.textTheme.titleMedium),
              IconButton(
                onPressed: onNext,
                tooltip: '다음 달',
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Text('이번 달 지출', style: theme.textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(
            formatWon(total),
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
