import 'package:flutter/material.dart';
import 'package:study_app/models/expense.dart';

/// 지출 목록의 한 줄.
class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final date = '${expense.date.month}월 ${expense.date.day}일';
    final memo = expense.memo;

    return ListTile(
      title: Text(expense.title),
      subtitle: Text(memo == null ? date : '$date · $memo'),
      trailing: Text(
        '${expense.amount}원',
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}
