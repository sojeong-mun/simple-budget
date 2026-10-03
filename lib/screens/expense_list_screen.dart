import 'package:flutter/material.dart';
import 'package:study_app/data/budget_repository.dart';
import 'package:study_app/data/expense_repository.dart';
import 'package:study_app/data/recurring_expense_repository.dart';
import 'package:study_app/logic/expense_summary.dart';
import 'package:study_app/logic/recurring.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/screens/expense_form_screen.dart';
import 'package:study_app/screens/recurring_list_screen.dart';
import 'package:study_app/screens/stats_screen.dart';
import 'package:study_app/widgets/budget_dialog.dart';
import 'package:study_app/widgets/budget_progress.dart';
import 'package:study_app/widgets/day_header.dart';
import 'package:study_app/widgets/expense_tile.dart';
import 'package:study_app/widgets/month_summary_header.dart';

/// 지출 목록 화면. 선택한 달의 지출을 날짜별로 묶어 보여주고,
/// 추가·수정·삭제를 저장소에 반영한다.
class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({
    super.key,
    required this.repository,
    required this.budgetRepository,
    required this.recurringRepository,
    this.initialMonth,
  });

  final ExpenseRepository repository;
  final BudgetRepository budgetRepository;
  final RecurringExpenseRepository recurringRepository;

  /// 처음 보여줄 달. null이면 이번 달. (테스트에서 날짜를 고정할 때 사용)
  final DateTime? initialMonth;

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  late final List<Expense> _expenses = widget.repository.getAll()
    ..sort(_newestFirst);

  late DateTime _month = monthOf(widget.initialMonth ?? DateTime.now());

  late int? _budget = widget.budgetRepository.getMonthlyBudget();

  /// 앱이 백그라운드에서 돌아올 때 알려준다. (자정이 지나 새 회차가 생겼을 수 있다)
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(onResume: _recordRecurring);
    _recordRecurring();
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  /// 저장소에서 지출 목록을 다시 읽는다. 여러 건이 한꺼번에 바뀌었을 때 쓴다.
  void _reloadExpenses() {
    setState(() {
      _expenses
        ..clear()
        ..addAll(widget.repository.getAll())
        ..sort(_newestFirst);
    });
  }

  /// 기한이 된 정기 지출을 기록하고, 기록한 게 있으면 목록을 다시 읽고 알린다.
  Future<void> _recordRecurring() async {
    final recorded = await recordDueRecurringExpenses(
      recurringRepository: widget.recurringRepository,
      expenseRepository: widget.repository,
      now: DateTime.now(),
    );
    if (recorded == 0 || !mounted) return;

    _reloadExpenses();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('정기 지출 $recorded건을 기록했어요')));
  }

  Future<void> _openRecurring() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecurringListScreen(
          repository: widget.recurringRepository,
          expenseRepository: widget.repository,
        ),
      ),
    );
    if (!mounted) return;
    // 관리 화면에서 수정한 내용이 기록된 지출에도 반영됐으니 다시 읽는다.
    _reloadExpenses();
    // 새로 등록한 정기 지출의 기한 된 회차를 바로 기록한다.
    await _recordRecurring();
  }

  Future<void> _editBudget() async {
    final result = await showBudgetDialog(context, current: _budget);
    if (result == null) return; // 취소

    final budget = result == budgetCleared ? null : result;
    await widget.budgetRepository.setMonthlyBudget(budget);
    if (!mounted) return;
    setState(() => _budget = budget);
  }

  void _moveMonth(int delta) {
    // DateTime은 13월 → 다음 해 1월, 0월 → 전년 12월로 알아서 넘겨준다.
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  void _openStats() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StatsScreen(
          // 통계 화면은 보기 전용 → 수정할 수 없는 복사본을 넘긴다.
          expenses: List.unmodifiable(_expenses),
          initialMonth: _month,
        ),
      ),
    );
  }

  Future<void> _addExpense() async {
    final added = await Navigator.push<Expense>(
      context,
      MaterialPageRoute(builder: (context) => const ExpenseFormScreen()),
    );
    if (added == null) return;

    await widget.repository.save(added);
    if (!mounted) return;
    setState(() {
      _expenses
        ..add(added)
        ..sort(_newestFirst);
      _month = monthOf(added.date);
    });
  }

  Future<void> _editExpense(Expense expense) async {
    final edited = await Navigator.push<Expense>(
      context,
      MaterialPageRoute(
        builder: (context) => ExpenseFormScreen(expense: expense),
      ),
    );
    if (edited == null) return;

    // 정기 지출로 기록된 지출이면 같은 정기 지출의 다른 지출·설정도 함께 바뀐다.
    await saveExpenseAndRecurring(
      edited: edited,
      recurringRepository: widget.recurringRepository,
      expenseRepository: widget.repository,
    );
    if (!mounted) return;
    _reloadExpenses();
    setState(() => _month = monthOf(edited.date));
  }

  Future<void> _deleteExpense(Expense expense) async {
    // Dismissible로 밀어낸 줄은 바로 목록에서 빼야 하므로 화면부터 갱신한다.
    setState(() => _expenses.remove(expense));

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${expense.title} 삭제됨'),
          // 버튼(action)이 있는 SnackBar는 기본값이 '안 사라짐'이라 직접 꺼준다.
          persist: false,
          duration: const Duration(milliseconds: 1500),
          action: SnackBarAction(
            label: '되돌리기',
            onPressed: () => _restoreExpense(expense),
          ),
        ),
      );

    await widget.repository.delete(expense.id);
  }

  Future<void> _restoreExpense(Expense expense) async {
    await widget.repository.save(expense);
    if (!mounted) return;
    setState(() {
      _expenses
        ..add(expense)
        ..sort(_newestFirst);
    });
  }

  @override
  Widget build(BuildContext context) {
    final monthExpenses = expensesInMonth(_expenses, _month);
    final monthTotal = totalAmount(monthExpenses);
    final isLatestMonth = !_month.isBefore(monthOf(DateTime.now()));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Simple Budget'),
        actions: [
          IconButton(
            onPressed: _openRecurring,
            tooltip: '정기 지출',
            icon: const Icon(Icons.event_repeat),
          ),
          IconButton(
            onPressed: _openStats,
            tooltip: '통계',
            icon: const Icon(Icons.bar_chart),
          ),
        ],
      ),
      body: Column(
        children: [
          MonthSummaryHeader(
            month: _month,
            total: monthTotal,
            onPrevious: () => _moveMonth(-1),
            onNext: isLatestMonth ? null : () => _moveMonth(1),
          ),
          BudgetProgress(
            budget: _budget,
            spent: monthTotal,
            onEdit: _editBudget,
          ),
          const Divider(height: 1),
          Expanded(
            child: monthExpenses.isEmpty
                ? const Center(child: Text('이 달에 기록된 지출이 없어요'))
                : ListView(
                    // 마지막 줄이 + 버튼에 가려지지 않도록 아래 여백을 둔다.
                    padding: const EdgeInsets.only(bottom: 88),
                    children: [
                      for (final group in groupByDay(monthExpenses)) ...[
                        DayHeader(date: group.date, total: group.total),
                        for (final expense in group.expenses)
                          _buildTile(expense),
                      ],
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addExpense,
        tooltip: '지출 추가',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTile(Expense expense) {
    final colors = Theme.of(context).colorScheme;

    return Dismissible(
      key: ValueKey(expense.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: colors.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Icon(Icons.delete, color: colors.onError),
      ),
      onDismissed: (_) => _deleteExpense(expense),
      child: ExpenseTile(expense: expense, onTap: () => _editExpense(expense)),
    );
  }
}

/// 날짜 최신순. 날짜가 같으면 나중에 기록한 지출이 위로.
int _newestFirst(Expense a, Expense b) {
  final byDate = b.date.compareTo(a.date);
  return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
}
