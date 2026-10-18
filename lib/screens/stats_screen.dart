import 'package:flutter/material.dart';
import 'package:study_app/logic/budget.dart';
import 'package:study_app/logic/expense_stats.dart';
import 'package:study_app/logic/expense_summary.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/utils/category_style.dart';
import 'package:study_app/utils/formatters.dart';
import 'package:study_app/widgets/category_pie_chart.dart';
import 'package:study_app/widgets/month_summary_header.dart';
import 'package:study_app/widgets/monthly_line_chart.dart';

/// 통계 화면: 선택한 달의 카테고리별 비율 + 최근 6개월 추이.
///
/// 보기 전용이라 지출 목록을 받기만 하고 수정하지 않는다.
class StatsScreen extends StatefulWidget {
  const StatsScreen({
    super.key,
    required this.expenses,
    required this.initialMonth,
    this.budget,
    this.includeRecurring = true,
  });

  final List<Expense> expenses;
  final DateTime initialMonth;

  /// 한 달 예산. 6개월 추이에 예산선으로 표시한다. null이면 표시하지 않는다.
  final int? budget;

  /// 예산 사용액에 정기 지출을 포함할지. 예산이 있고 false면 6개월 추이에서 정기 지출을 뺀다.
  final bool includeRecurring;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late DateTime _month = monthOf(widget.initialMonth);

  void _moveMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  @override
  Widget build(BuildContext context) {
    final monthExpenses = expensesInMonth(widget.expenses, _month);
    final total = totalAmount(monthExpenses);
    final categoryTotals = totalsByCategory(monthExpenses);
    final isLatestMonth = !_month.isBefore(monthOf(DateTime.now()));
    // 6개월 추이는 예산선과 비교하는 그래프 → 예산과 같은 기준(정기 지출 포함 여부)으로 합계를 낸다.
    final excludeRecurring = widget.budget != null && !widget.includeRecurring;
    final trendExpenses = expensesForBudget(
      widget.expenses,
      includeRecurring: !excludeRecurring,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('통계')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          MonthSummaryHeader(
            month: _month,
            total: total,
            onPrevious: () => _moveMonth(-1),
            onNext: isLatestMonth ? null : () => _moveMonth(1),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          const _SectionTitle('카테고리별 지출'),
          if (categoryTotals.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: Text('이 달에 기록된 지출이 없어요')),
            )
          else ...[
            SizedBox(
              height: 200,
              child: CategoryPieChart(totals: categoryTotals),
            ),
            const SizedBox(height: 8),
            for (final item in categoryTotals)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: categoryColor(item.category),
                  foregroundColor: Colors.white,
                  child: Icon(categoryIcon(item.category)),
                ),
                title: Text(item.category.label),
                trailing: Text(
                  '${formatWon(item.amount)}  ${formatPercent(item.amount, total)}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
          ],
          const Divider(height: 32, indent: 16, endIndent: 16),
          _SectionTitle(
            excludeRecurring ? '최근 6개월 추이 (정기 지출 제외)' : '최근 6개월 추이',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              height: 200,
              child: MonthlyLineChart(
                totals: monthlyTotals(trendExpenses, _month),
                selectedMonth: _month,
                budget: widget.budget,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
