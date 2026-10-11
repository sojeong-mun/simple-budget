import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:study_app/logic/expense_stats.dart';
import 'package:study_app/utils/formatters.dart';

/// 월별 지출 선 그래프. [selectedMonth] 점만 크게 강조한다.
/// 점을 누르면 금액 말풍선이 뜬다.
///
/// 예산이 있으면 점선(예산선)과 함께 고정 지출을 뺀 선([variableTotals])을 긋는다.
/// 예산은 고정 지출을 뺀 금액과 비교하기 때문이다.
class MonthlyLineChart extends StatelessWidget {
  const MonthlyLineChart({
    super.key,
    required this.totals,
    required this.selectedMonth,
    this.budget,
    this.variableTotals,
  }) : assert(
         budget == null || variableTotals != null,
         '예산이 있으면 고정 지출을 뺀 월별 합계도 넘겨야 한다',
       );

  /// 고정 지출을 포함한 전체 월별 합계.
  final List<MonthTotal> totals;
  final DateTime selectedMonth;

  /// 한 달 예산. null이면 예산선과 고정 지출 제외 선을 긋지 않는다.
  final int? budget;

  /// 고정 지출을 뺀 월별 합계. [totals]와 같은 달 순서.
  final List<MonthTotal>? variableTotals;

  static const _totalLabel = '전체 지출';
  static const _variableLabel = '고정 지출 제외';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final budget = this.budget;
    final variableTotals = budget == null ? null : this.variableTotals;
    final chart = _buildChart(context, budget, variableTotals);
    if (variableTotals == null) return chart;

    return Column(
      children: [
        Expanded(child: chart),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          children: [
            _Legend(color: theme.colorScheme.primary, label: _totalLabel),
            _Legend(
              color: theme.colorScheme.tertiary,
              label: '$_variableLabel (예산 비교)',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChart(
    BuildContext context,
    int? budget,
    List<MonthTotal>? variableTotals,
  ) {
    final colors = Theme.of(context).colorScheme;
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
                    variableTotals == null
                        ? formatWon(spot.y.toInt())
                        : '${spot.barIndex == 0 ? _totalLabel : _variableLabel} '
                              '${formatWon(spot.y.toInt())}',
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
            if (variableTotals != null)
              LineChartBarData(
                spots: [
                  for (var i = 0; i < variableTotals.length; i++)
                    FlSpot(i.toDouble(), variableTotals[i].amount.toDouble()),
                ],
                isCurved: false,
                color: colors.tertiary,
                barWidth: 2,
                dotData: FlDotData(
                  getDotPainter: (spot, percent, bar, index) {
                    final isSelected =
                        variableTotals[index].month == selectedMonth;
                    return FlDotCirclePainter(
                      radius: isSelected ? 4.5 : 3,
                      color: colors.tertiary,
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

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 3, color: color),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
