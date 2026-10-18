import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:study_app/logic/expense_stats.dart';
import 'package:study_app/utils/formatters.dart';

/// 월별 지출 선 그래프. [selectedMonth] 점만 크게 강조한다.
/// 점을 누르면 금액 말풍선이 뜬다. 예산이 있으면 점선(예산선)을 긋는다.
class MonthlyLineChart extends StatelessWidget {
  const MonthlyLineChart({
    super.key,
    required this.totals,
    required this.selectedMonth,
    this.budget,
  });

  final List<MonthTotal> totals;
  final DateTime selectedMonth;

  /// 한 달 예산. null이면 예산선을 긋지 않는다.
  final int? budget;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final budget = this.budget;
    const hidden = AxisTitles(sideTitles: SideTitles(showTitles: false));

    // 위쪽 기준: (지출 최대값, 예산) 중 큰 값 + 여유. 전부 0원이면 1로 둔다.
    final top = totals.fold(
      budget ?? 0,
      (max, t) => t.amount > max ? t.amount : max,
    );
    final maxY = top == 0 ? 1.0 : top * 1.15;

    // 양 끝 점과 월 글자가 잘리지 않게 좌우 여백을 둔다.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: (totals.length - 1).toDouble(),
          minY: 0,
          maxY: maxY,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              if (budget != null)
                HorizontalLine(
                  y: budget.toDouble(),
                  color: colors.outline,
                  strokeWidth: 1,
                  dashArray: [5, 4],
                  label: HorizontalLineLabel(
                    show: true,
                    alignment: Alignment.topRight,
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: colors.outline),
                    labelResolver: (_) => '예산',
                  ),
                ),
            ],
          ),
          titlesData: FlTitlesData(
            leftTitles: hidden,
            rightTitles: hidden,
            topTitles: hidden,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: 1,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text('${totals[value.toInt()].month.month}월'),
                ),
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => colors.inverseSurface,
              getTooltipItems: (spots) => [
                for (final spot in spots)
                  LineTooltipItem(
                    formatWon(spot.y.toInt()),
                    TextStyle(color: colors.onInverseSurface),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (var i = 0; i < totals.length; i++)
                  FlSpot(i.toDouble(), totals[i].amount.toDouble()),
              ],
              // 곡선은 0원 아래로 내려가 보일 수 있어서 직선으로 잇는다.
              isCurved: false,
              color: colors.primary,
              barWidth: 2.5,
              belowBarData: BarAreaData(
                show: true,
                color: colors.primary.withValues(alpha: 0.08),
              ),
              dotData: FlDotData(
                getDotPainter: (spot, percent, bar, index) {
                  final total = totals[index];
                  final isSelected = total.month == selectedMonth;
                  return FlDotCirclePainter(
                    radius: isSelected ? 5 : 3.5,
                    color: colors.primary,
                    strokeWidth: isSelected ? 2 : 0,
                    strokeColor: colors.surface,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
