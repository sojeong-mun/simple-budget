import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:study_app/data/expense_repository.dart';
import 'package:study_app/data/hive_expense_repository.dart';
import 'package:study_app/screens/expense_list_screen.dart';

Future<void> main() async {
  // runApp 전에 플러그인(Hive)을 쓰려면 Flutter 엔진을 먼저 준비해야 한다.
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final repository = await HiveExpenseRepository.open();

  runApp(LedgerApp(repository: repository));
}

class LedgerApp extends StatelessWidget {
  const LedgerApp({super.key, required this.repository});

  final ExpenseRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '가계부',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      home: ExpenseListScreen(repository: repository),
    );
  }
}
