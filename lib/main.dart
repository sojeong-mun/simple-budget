import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:study_app/data/budget_repository.dart';
import 'package:study_app/data/expense_repository.dart';
import 'package:study_app/data/hive_budget_repository.dart';
import 'package:study_app/data/hive_expense_repository.dart';
import 'package:study_app/data/hive_recurring_expense_repository.dart';
import 'package:study_app/data/recurring_expense_repository.dart';
import 'package:study_app/screens/expense_list_screen.dart';

Future<void> main() async {
  // runApp 전에 플러그인(Hive)을 쓰려면 Flutter 엔진을 먼저 준비해야 한다.
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ko');
  await Hive.initFlutter();
  final repository = await HiveExpenseRepository.open();
  final budgetRepository = await HiveBudgetRepository.open();
  final recurringRepository = await HiveRecurringExpenseRepository.open();

  runApp(
    LedgerApp(
      repository: repository,
      budgetRepository: budgetRepository,
      recurringRepository: recurringRepository,
    ),
  );
}

class LedgerApp extends StatelessWidget {
  const LedgerApp({
    super.key,
    required this.repository,
    required this.budgetRepository,
    required this.recurringRepository,
  });

  final ExpenseRepository repository;
  final BudgetRepository budgetRepository;
  final RecurringExpenseRepository recurringRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '가계부',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      // 달력·버튼 등 Flutter 기본 위젯을 한국어로 표시한다.
      locale: const Locale('ko'),
      supportedLocales: const [Locale('ko')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: ExpenseListScreen(
        repository: repository,
        budgetRepository: budgetRepository,
        recurringRepository: recurringRepository,
      ),
    );
  }
}
