import 'package:flutter/material.dart';
import 'package:study_app/data/expense_repository.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/screens/expense_form_screen.dart';
import 'package:study_app/widgets/expense_tile.dart';

/// 지출 목록 화면. 추가·수정·삭제를 처리하고 저장소에 반영한다.
class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key, required this.repository});

  final ExpenseRepository repository;

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  late final List<Expense> _expenses = widget.repository.getAll()
    ..sort(_newestFirst);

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

    await widget.repository.save(edited);
    if (!mounted) return;
    setState(() {
      final index = _expenses.indexWhere((e) => e.id == edited.id);
      _expenses[index] = edited;
      _expenses.sort(_newestFirst);
    });
  }

  Future<void> _deleteExpense(Expense expense) async {
    // Dismissible로 밀어낸 줄은 바로 목록에서 빼야 하므로 화면부터 갱신한다.
    setState(() => _expenses.remove(expense));

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${expense.title} 삭제됨'),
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
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('가계부')),
      body: _expenses.isEmpty
          ? const Center(child: Text('아직 기록된 지출이 없어요'))
          : ListView.separated(
              // 마지막 줄이 + 버튼에 가려지지 않도록 아래 여백을 둔다.
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: _expenses.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final expense = _expenses[index];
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
                  child: ExpenseTile(
                    expense: expense,
                    onTap: () => _editExpense(expense),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addExpense,
        tooltip: '지출 추가',
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// 날짜 최신순. 날짜가 같으면 나중에 기록한 지출이 위로.
int _newestFirst(Expense a, Expense b) {
  final byDate = b.date.compareTo(a.date);
  return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
}
