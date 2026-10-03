import 'package:flutter/material.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/utils/category_style.dart';
import 'package:study_app/utils/formatters.dart';

/// 지출 목록의 한 줄. 날짜는 위의 [DayHeader]에 표시하므로 여기선 생략한다.
class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense, this.onTap});

  final Expense expense;

  /// 줄을 눌렀을 때 실행할 동작.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final memo = expense.memo;
    // 예: '생활 · 정기 · 관리비 포함'
    final subtitle = [
      expense.category.label,
      if (expense.recurringId != null) '정기',
      ?memo, // memo가 null이면 리스트에 넣지 않는다.
    ].join(' · ');

    return ListTile(
      leading: CircleAvatar(child: Icon(categoryIcon(expense.category))),
      title: Text(expense.title),
      subtitle: Text(subtitle),
      trailing: Text(
        formatWon(expense.amount),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      onTap: onTap,
    );
  }
}
