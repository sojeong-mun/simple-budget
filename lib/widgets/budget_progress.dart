import 'package:flutter/material.dart';
import 'package:study_app/logic/budget.dart';
import 'package:study_app/utils/app_theme.dart';
import 'package:study_app/utils/formatters.dart';

/// 예산 진행 막대. 예산이 없으면 설정 버튼을 보여준다. 누르면 [onEdit].
class BudgetProgress extends StatelessWidget {
  const BudgetProgress({
    super.key,
    required this.budget,
    required this.spent,
    required this.onEdit,
    this.today,
    this.includeRecurring = true,
  });

  final int? budget;
  final int spent;
  final VoidCallback onEdit;

  /// 오늘. 이번 달을 보고 있을 때만 넘긴다 → 하루 사용 가능 금액을 보여준다.
  /// 지난 달이면 null (남은 날이 없으니 표시하지 않는다).
  final DateTime? today;

  /// 사용액에 정기 지출을 포함했는지. false면 예산 옆에 "정기 지출 제외"를 표시한다.
  final bool includeRecurring;

  @override
  Widget build(BuildContext context) {
    final today = this.today;
    final budget = this.budget;
    if (budget == null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextButton.icon(
          onPressed: onEdit,
          icon: const Icon(Icons.savings_outlined),
          label: const Text('한 달 예산 설정하기'),
        ),
      );
    }

    final status = BudgetStatus(budget: budget, spent: spent);
    final theme = Theme.of(context);
    final color = switch (status.level) {
      BudgetLevel.safe => theme.colorScheme.primary,
      BudgetLevel.warning => AppColors.warning,
      BudgetLevel.over => theme.colorScheme.error,
    };
    // 옐로는 밝아서 글자로 쓰면 안 읽힌다 → 글자만 진한 색.
    final textColor = status.level == BudgetLevel.warning
        ? AppColors.warningText
        : color;
    final remaining = status.remaining;

    return InkWell(
      onTap: onEdit,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '예산 ${formatWon(budget)}',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(width: 4),
                Icon(Icons.edit, size: 14, color: theme.hintColor),
                if (!includeRecurring) ...[
                  const SizedBox(width: 8),
                  Text(
                    '정기 지출 제외',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.hintColor,
                    ),
                  ),
                ],
                const Spacer(),
                Text(
                  formatPercent(spent, budget),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                // 막대는 100%에서 멈춘다. 초과 여부는 색과 문구로 보여준다.
                value: status.ratio.clamp(0, 1),
                minHeight: 8,
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  remaining >= 0
                      ? '${formatWon(remaining)} 남음'
                      : '${formatWon(-remaining)} 초과',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: status.level == BudgetLevel.over ? color : null,
                  ),
                ),
                const Spacer(),
                // 이번 달을 보고 있고 남은 예산이 있을 때만: 남은 날 동안 하루 얼마씩 쓸 수 있는지.
                if (today != null && remaining > 0)
                  Text(
                    '남은 ${daysLeftInMonth(today)}일 · 하루 '
                    '${formatWon(dailyAllowance(remaining: remaining, today: today))}',
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
