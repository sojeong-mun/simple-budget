import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/models/expense_category.dart';
import 'package:study_app/utils/category_style.dart';
import 'package:study_app/utils/formatters.dart';

/// 지출 추가·수정 화면.
///
/// 저장하면 입력한 지출을 이전 화면으로 돌려준다(`Navigator.pop`).
class ExpenseFormScreen extends StatefulWidget {
  const ExpenseFormScreen({super.key, this.expense});

  /// 수정할 지출. null이면 새 지출을 추가한다.
  final Expense? expense;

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
      text: expense?.amount.toString(),
    );
    _memoController = TextEditingController(text: expense?.memo);
    _date = expense?.date ?? DateUtils.dateOnly(DateTime.now());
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
      amount: int.parse(_amountController.text),
      date: _date,
      createdAt: widget.expense?.createdAt ?? DateTime.now(),
      category: _category,
      memo: memo.isEmpty ? null : memo,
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
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: '내용',
                hintText: '예: 점심',
              ),
              textInputAction: TextInputAction.next,
              validator: _validateTitle,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: '금액',
                suffixText: '원',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              textInputAction: TextInputAction.next,
              validator: _validateAmount,
            ),
            const SizedBox(height: 16),
            Text('카테고리', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in ExpenseCategory.values)
                  ChoiceChip(
                    avatar: Icon(categoryIcon(category), size: 18),
                    label: Text(category.label),
                    showCheckmark: false,
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
              ],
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

String? _validateTitle(String? value) {
  if (value == null || value.trim().isEmpty) return '내용을 입력해 주세요';
  return null;
}

String? _validateAmount(String? value) {
  final amount = int.tryParse(value ?? '');
  if (amount == null || amount <= 0) return '금액을 1원 이상 입력해 주세요';
  return null;
}
