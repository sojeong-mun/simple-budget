import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:study_app/logic/expense_stats.dart';
import 'package:study_app/utils/formatters.dart';

/// 월별 지출 막대 차트. [selectedMonth] 막대만 진하게 강조한다.
/// 막대를 누르면 금액 말풍선이 뜬다.
class MonthlyBarChart extends StatelessWidget {
  const MonthlyBarChart({
    super.key,
    required this.totals,
    required this.selectedMonth,
  });

  final List<MonthTotal> totals;
  final DateTime selectedMonth;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasData = totals.any((t) => t.amount > 0);
    const hidden = AxisTitles(sideTitles: SideTitles(showTitles: false));

    return BarChart(
      BarChartData(
        // 모든 달이 0원이면 높이 기준이 없어서 최대값을 1로 둔다.
        maxY: hasData ? null : 1,
        alignment: BarChartAlignment.spaceAround,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: hidden,
          rightTitles: hidden,
          topTitles: hidden,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) => SideTitleWidget(
                meta: meta,
                child: Text('${totals[value.toInt()].month.month}월'),
              ),
            ),
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => colors.inverseSurface,
            getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                BarTooltipItem(
                  formatWon(rod.toY.toInt()),
                  TextStyle(color: colors.onInverseSurface),
                ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < totals.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: totals[i].amount.toDouble(),
                  width: 20,
                  color: totals[i].month == selectedMonth
                      ? colors.primary
                      : colors.primary.withValues(alpha: 0.3),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
