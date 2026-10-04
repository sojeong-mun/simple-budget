import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:study_app/data/budget_repository.dart';
import 'package:study_app/data/expense_repository.dart';
import 'package:study_app/data/hive_budget_repository.dart';
import 'package:study_app/data/hive_expense_repository.dart';
import 'package:study_app/data/hive_recurring_expense_repository.dart';
import 'package:study_app/data/local_photo_storage.dart';
import 'package:study_app/data/photo_storage.dart';
import 'package:study_app/data/recurring_expense_repository.dart';
import 'package:study_app/screens/home_screen.dart';
import 'package:study_app/utils/app_theme.dart';

Future<void> main() async {
  // runApp 전에 플러그인(Hive)을 쓰려면 Flutter 엔진을 먼저 준비해야 한다.
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ko');
  await Hive.initFlutter();
  final repository = await HiveExpenseRepository.open();
  final budgetRepository = await HiveBudgetRepository.open();
  final recurringRepository = await HiveRecurringExpenseRepository.open();
  final photoStorage = await LocalPhotoStorage.open();

  runApp(
    LedgerApp(
      repository: repository,
      budgetRepository: budgetRepository,
      recurringRepository: recurringRepository,
      photoStorage: photoStorage,
    ),
  );
}

class LedgerApp extends StatelessWidget {
  const LedgerApp({
    super.key,
    required this.repository,
    required this.budgetRepository,
    required this.recurringRepository,
    required this.photoStorage,
  });

  final ExpenseRepository repository;
  final BudgetRepository budgetRepository;
  final RecurringExpenseRepository recurringRepository;
  final PhotoStorage photoStorage;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Budget',
      theme: buildAppTheme(),
      // 달력·버튼 등 Flutter 기본 위젯을 한국어로 표시한다.
      locale: const Locale('ko'),
      supportedLocales: const [Locale('ko')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // 모든 화면을 폰 하단 내비게이션 바 위쪽에만 그린다.
      // (Android 15+는 앱이 화면 끝까지 그려져서 버튼이 내비게이션 바에 가려진다.)
      // 위쪽 상태 표시줄은 각 화면의 AppBar가 알아서 피한다.
      builder: (context, child) => ColoredBox(
        color: AppColors.background,
        child: SafeArea(top: false, child: child!),
      ),
      home: HomeScreen(
        repository: repository,
        budgetRepository: budgetRepository,
        recurringRepository: recurringRepository,
        photoStorage: photoStorage,
      ),
    );
  }
}
