import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:study_app/logic/expense_stats.dart';
import 'package:study_app/utils/category_style.dart';

/// 카테고리별 비율 도넛 차트. 금액·비율 글자는 아래 범례 목록에서 보여준다.
class CategoryPieChart extends StatelessWidget {
  const CategoryPieChart({super.key, required this.totals});

  final List<CategoryTotal> totals;

  @override
  Widget build(BuildContext context) {
    return PieChart(
      PieChartData(
        centerSpaceRadius: 48,
        sectionsSpace: 2,
        startDegreeOffset: -90, // 12시 방향부터 시계 방향으로 그린다.
        sections: [
          for (final total in totals)
            PieChartSectionData(
              value: total.amount.toDouble(),
              color: categoryColor(total.category),
              radius: 48,
              showTitle: false,
            ),
        ],
      ),
    );
  }
}
