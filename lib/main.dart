import 'package:flutter/material.dart';
import 'package:study_app/data/sample_expenses.dart';
import 'package:study_app/screens/expense_list_screen.dart';

void main() {
  runApp(const LedgerApp());
}

class LedgerApp extends StatelessWidget {
  const LedgerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '가계부',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      home: ExpenseListScreen(initialExpenses: sampleExpenses),
    );
  }
}
