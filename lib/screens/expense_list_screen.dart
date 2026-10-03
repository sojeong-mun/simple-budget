import 'package:flutter/material.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/widgets/expense_tile.dart';

/// 지출 목록 화면.
class ExpenseListScreen extends StatelessWidget {
  const ExpenseListScreen({super.key, required this.expenses});

  final List<Expense> expenses;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('가계부')),
      body: expenses.isEmpty
          ? const Center(child: Text('아직 기록된 지출이 없어요'))
          : ListView.separated(
              itemCount: expenses.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) =>
                  ExpenseTile(expense: expenses[index]),
            ),
    );
  }
}
