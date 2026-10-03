import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:study_app/models/expense_category.dart';
import 'package:study_app/models/recurring_expense.dart';
import 'package:study_app/models/repeat_rule.dart';
import 'package:study_app/utils/formatters.dart';
import 'package:study_app/utils/thousands_input_formatter.dart';
import 'package:study_app/utils/validators.dart';
import 'package:study_app/widgets/category_selector.dart';

/// 반복 주기 선택지. [rule]이 null이면 직접 설정.
enum _RepeatPreset {
  daily('매일', RepeatRule.daily),
  weekly('매주', RepeatRule.weekly),
  monthly('매달', RepeatRule.monthly),
  yearly('매년', RepeatRule.yearly),
  custom('직접 설정', null);

  const _RepeatPreset(this.label, this.rule);

  final String label;
  final RepeatRule? rule;

  static _RepeatPreset of(RepeatRule rule) {
    return values.firstWhere((p) => p.rule == rule, orElse: () => custom);
  }
}

/// 정기 지출 등록·수정 화면. 저장하면 정기 지출을 이전 화면으로 돌려준다.
///
/// 수정할 때는 반복 주기·시작일을 바꿀 수 없다. 이미 기록한 회차 계산이 달라지기 때문이다.
class RecurringFormScreen extends StatefulWidget {
  const RecurringFormScreen({super.key, this.recurring});

  /// 수정할 정기 지출. null이면 새로 등록한다.
  final RecurringExpense? recurring;

  @override
  State<RecurringFormScreen> createState() => _RecurringFormScreenState();
}

class _RecurringFormScreenState extends State<RecurringFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _memoController;
  late final TextEditingController _intervalController;
  late ExpenseCategory _category;
  late _RepeatPreset _preset;
  late RepeatUnit _customUnit;
  late DateTime _startDate;
  DateTime? _endDate;

  bool get _isEditing => widget.recurring != null;

  DateTime get _today => DateUtils.dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    final recurring = widget.recurring;
    final rule = recurring?.rule ?? RepeatRule.monthly;

    _titleController = TextEditingController(text: recurring?.title);
    _amountController = TextEditingController(
      text: recurring == null ? null : formatNumber(recurring.amount),
    );
    _memoController = TextEditingController(text: recurring?.memo);
    _category = recurring?.category ?? ExpenseCategory.living;
    _preset = _RepeatPreset.of(rule);
    _customUnit = rule.unit;
    _intervalController = TextEditingController(
      text: rule.interval.toString(),
    );
    _startDate = recurring?.startDate ?? _today;
    _endDate = recurring?.endDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _memoController.dispose();
    _intervalController.dispose();
    super.dispose();
  }

  RepeatRule get _rule =>
      _preset.rule ??
      RepeatRule(_customUnit, int.parse(_intervalController.text));

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      // 과거 회차를 한꺼번에 기록하므로 너무 먼 과거는 막는다.
      firstDate: DateTime(_today.year - 1, _today.month, _today.day),
      lastDate: DateTime(_today.year + 5, 12, 31),
    );
    if (picked == null) return;

    setState(() {
      _startDate = picked;
      final end = _endDate;
      if (end != null && end.isBefore(picked)) _endDate = null;
    });
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate,
      firstDate: _startDate,
      lastDate: DateTime(_startDate.year + 30, 12, 31),
    );
    if (picked != null) {
      setState(() => _endDate = picked);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final original = widget.recurring;
    final memo = _memoController.text.trim();
    final recurring = RecurringExpense(
      id: original?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      amount: parseAmount(_amountController.text)!,
      category: _category,
      memo: memo.isEmpty ? null : memo,
      startDate: _startDate,
      rule: _rule,
      endDate: _endDate,
      generatedCount: original?.generatedCount ?? 0,
    );
    Navigator.pop(context, recurring);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? '정기 지출 수정' : '정기 지출 등록')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          // 스크롤하면 키보드를 닫는다. 안 그러면 입력 중인 칸 쪽으로 화면이 되돌아간다.
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: '내용',
                hintText: '예: 월세, 넷플릭스',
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
              validator: validateAmount,
            ),
            const SizedBox(height: 16),
            CategorySelector(
              selected: _category,
              onChanged: (category) => setState(() => _category = category),
            ),
            const SizedBox(height: 24),
            Text('반복', style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in _RepeatPreset.values)
                  ChoiceChip(
                    label: Text(preset.label),
                    selected: _preset == preset,
                    // 수정 중에는 바꿀 수 없다 (null → 비활성).
                    onSelected: _isEditing
                        ? null
                        : (_) => setState(() => _preset = preset),
                  ),
              ],
            ),
            if (_preset == _RepeatPreset.custom) ...[
              const SizedBox(height: 12),
              _CustomRepeatInput(
                controller: _intervalController,
                unit: _customUnit,
                enabled: !_isEditing,
                onUnitChanged: (unit) => setState(() => _customUnit = unit),
              ),
            ],
            const SizedBox(height: 8),
            // 날짜는 subtitle에 둔다. trailing에 날짜 + 버튼을 함께 넣으면
            // 좁은 화면에서 폭이 모자라 버튼이 밀려나 눌리지 않는다.
            ListTile(
              contentPadding: EdgeInsets.zero,
              enabled: !_isEditing,
              leading: const Icon(Icons.event),
              title: const Text('시작일'),
              subtitle: Text(formatFullDate(_startDate)),
              onTap: _pickStartDate,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_busy),
              title: const Text('종료일'),
              subtitle: Text(
                _endDate == null ? '없음 (계속 반복)' : formatFullDate(_endDate!),
              ),
              trailing: _endDate == null
                  ? null
                  : IconButton(
                      onPressed: () => setState(() => _endDate = null),
                      tooltip: '종료일 지우기',
                      icon: const Icon(Icons.close),
                    ),
              onTap: _pickEndDate,
            ),
            if (_isEditing)
              Text(
                '반복 주기와 시작일은 바꿀 수 없어요. 바꾸려면 삭제 후 새로 등록해 주세요.\n'
                '저장하면 이미 기록된 지출의 내용·금액·카테고리·메모도 함께 바뀌어요.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.hintColor,
                ),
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

/// 직접 설정: [ 2 ] [주 ▼] 마다
class _CustomRepeatInput extends StatelessWidget {
  const _CustomRepeatInput({
    required this.controller,
    required this.unit,
    required this.enabled,
    required this.onUnitChanged,
  });

  final TextEditingController controller;
  final RepeatUnit unit;
  final bool enabled;
  final ValueChanged<RepeatUnit> onUnitChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 88,
          child: TextFormField(
            controller: controller,
            enabled: enabled,
            decoration: const InputDecoration(labelText: '간격'),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            validator: _validateInterval,
          ),
        ),
        const SizedBox(width: 12),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: DropdownButton<RepeatUnit>(
            value: unit,
            onChanged: enabled
                ? (value) {
                    if (value != null) onUnitChanged(value);
                  }
                : null,
            items: [
              for (final unit in RepeatUnit.values)
                DropdownMenuItem(value: unit, child: Text(unit.label)),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 24, left: 8),
          child: Text('마다'),
        ),
      ],
    );
  }
}

String? _validateInterval(String? value) {
  final interval = int.tryParse(value ?? '');
  if (interval == null || interval < 1) return '1 이상';
  return null;
}
