import 'package:flutter/material.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/models/expense_category.dart';
import 'package:study_app/utils/formatters.dart';
import 'package:study_app/utils/thousands_input_formatter.dart';
import 'package:study_app/utils/validators.dart';
import 'package:study_app/widgets/category_selector.dart';

/// 지출 추가·수정 화면.
///
/// 저장하면 입력한 지출을 이전 화면으로 돌려준다(`Navigator.pop`).
class ExpenseFormScreen extends StatefulWidget {
  const ExpenseFormScreen({super.key, this.expense, this.initialDate});

  /// 수정할 지출. null이면 새 지출을 추가한다.
  final Expense? expense;

  /// 새 지출의 날짜 기본값. null이면 오늘. (수정할 때는 무시)
  final DateTime? initialDate;

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _memoController;
  late DateTime _date;
  late ExpenseCategory _category;

  bool get _isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    _titleController = TextEditingController(text: expense?.title);
    _amountController = TextEditingController(
      text: expense == null ? null : formatNumber(expense.amount),
    );
    _memoController = TextEditingController(text: expense?.memo);
    _date =
        expense?.date ??
        DateUtils.dateOnly(widget.initialDate ?? DateTime.now());
    // 새 지출은 가장 자주 쓰는 식비를 미리 선택해 둔다.
    _category = expense?.category ?? ExpenseCategory.food;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final memo = _memoController.text.trim();
    final expense = Expense(
      id:
          widget.expense?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      amount: parseAmount(_amountController.text)!,
      date: _date,
      createdAt: widget.expense?.createdAt ?? DateTime.now(),
      category: _category,
      memo: memo.isEmpty ? null : memo,
      // 정기 지출로 기록된 지출을 수정해도 그 표시는 유지한다.
      recurringId: widget.expense?.recurringId,
    );
    Navigator.pop(context, expense);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? '지출 수정' : '지출 추가')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          // 스크롤하면 키보드를 닫는다. 안 그러면 입력 중인 칸 쪽으로 화면이 되돌아간다.
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            if (widget.expense?.recurringId != null) ...[
              Text(
                '정기 지출로 기록된 지출이에요. 내용·금액·카테고리·메모를 바꾸면 '
                '같은 정기 지출의 다른 날짜와 정기 지출 설정도 함께 바뀌어요.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: Theme.of(context).hintColor),
              ),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: '내용',
                hintText: '예: 점심',
              ),
              textInputAction: TextInputAction.next,
              validator: validateTitle,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: '금액',
                suffixText: '원',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsInputFormatter()],
              textInputAction: TextInputAction.next,
              validator: validateAmount,
            ),
            const SizedBox(height: 16),
            CategorySelector(
              selected: _category,
              onChanged: (category) => setState(() => _category = category),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: const Text('날짜'),
              trailing: Text(formatFullDate(_date)),
              onTap: _pickDate,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _memoController,
              decoration: const InputDecoration(labelText: '메모 (선택)'),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 32),
            FilledButton(onPressed: _save, child: const Text('저장')),
          ],
        ),
      ),
    );
  }
}
