import 'package:flutter/material.dart';
import 'package:study_app/data/expense_repository.dart';
import 'package:study_app/data/recurring_expense_repository.dart';
import 'package:study_app/logic/recurring.dart';
import 'package:study_app/models/recurring_expense.dart';
import 'package:study_app/screens/recurring_form_screen.dart';
import 'package:study_app/utils/category_style.dart';
import 'package:study_app/utils/formatters.dart';

/// 정기 지출 관리 화면: 목록·등록·수정·삭제.
///
/// 실제 지출 기록은 이 화면을 닫고 목록 화면으로 돌아갈 때 이루어진다.
class RecurringListScreen extends StatefulWidget {
  const RecurringListScreen({
    super.key,
    required this.repository,
    required this.expenseRepository,
  });

  final RecurringExpenseRepository repository;

  /// 설정을 수정하면 이미 기록된 지출에도 반영하기 위해 쓴다.
  final ExpenseRepository expenseRepository;

  @override
  State<RecurringListScreen> createState() => _RecurringListScreenState();
}

class _RecurringListScreenState extends State<RecurringListScreen> {
  late final List<RecurringExpense> _items = widget.repository.getAll()
    ..sort(_upcomingFirst);

  Future<void> _add() async {
    final added = await Navigator.push<RecurringExpense>(
      context,
      MaterialPageRoute(builder: (context) => const RecurringFormScreen()),
    );
    if (added == null) return;

    await widget.repository.save(added);
    if (!mounted) return;
    setState(() {
      _items
        ..add(added)
        ..sort(_upcomingFirst);
    });
  }

  Future<void> _edit(RecurringExpense recurring) async {
    final edited = await Navigator.push<RecurringExpense>(
      context,
      MaterialPageRoute(
        builder: (context) => RecurringFormScreen(recurring: recurring),
      ),
    );
    if (edited == null) return;

    // 이미 기록된 지출도 같은 내용으로 바뀐다 (날짜는 그대로).
    await saveRecurringAndRecorded(
      recurring: edited,
      recurringRepository: widget.repository,
      expenseRepository: widget.expenseRepository,
    );
    if (!mounted) return;
    setState(() {
      final index = _items.indexWhere((r) => r.id == edited.id);
      _items[index] = edited;
      _items.sort(_upcomingFirst);
    });
  }

  Future<bool> _confirmDelete(RecurringExpense recurring) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('정기 지출 삭제'),
        content: Text('「${recurring.title}」을(를) 삭제할까요?\n이미 기록된 지출은 그대로 남아요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _delete(RecurringExpense recurring) async {
    setState(() => _items.remove(recurring));
    await widget.repository.delete(recurring.id);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('정기 지출')),
      body: _items.isEmpty
          ? const Center(
              child: Text(
                '등록된 정기 지출이 없어요\n월세·구독료처럼 반복되는 지출을 등록해 보세요',
                textAlign: TextAlign.center,
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: _items.length,
              separatorBuilder: (context, index) =>
                  const Divider(height: 1, indent: 16, endIndent: 16),
              itemBuilder: (context, index) {
                final recurring = _items[index];
                return Dismissible(
                  key: ValueKey(recurring.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: colors.error,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Icon(Icons.delete, color: colors.onError),
                  ),
                  confirmDismiss: (_) => _confirmDelete(recurring),
                  onDismissed: (_) => _delete(recurring),
                  child: _RecurringTile(
                    recurring: recurring,
                    onTap: () => _edit(recurring),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _add,
        tooltip: '정기 지출 등록',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _RecurringTile extends StatelessWidget {
  const _RecurringTile({required this.recurring, required this.onTap});

  final RecurringExpense recurring;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final next = recurring.nextDate;
    final schedule = next == null
        ? '${recurring.rule.label} · 종료됨'
        : '${recurring.rule.label} · 다음 ${formatDayHeader(next)}';

    return ListTile(
      leading: CircleAvatar(child: Icon(categoryIcon(recurring.category))),
      title: Text(recurring.title),
      subtitle: Text(schedule),
      trailing: Text(
        formatWon(recurring.amount),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      onTap: onTap,
    );
  }
}

/// 다음 회차가 가까운 순. 종료된 정기 지출은 맨 아래.
int _upcomingFirst(RecurringExpense a, RecurringExpense b) {
  final aNext = a.nextDate;
  final bNext = b.nextDate;
  if (aNext == null && bNext == null) return a.title.compareTo(b.title);
  if (aNext == null) return 1;
  if (bNext == null) return -1;
  return aNext.compareTo(bNext);
}
