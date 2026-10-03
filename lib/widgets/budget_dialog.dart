import 'package:flutter/material.dart';
import 'package:study_app/utils/formatters.dart';
import 'package:study_app/utils/thousands_input_formatter.dart';

/// 예산 해제를 선택했을 때 [showBudgetDialog]가 돌려주는 값.
const budgetCleared = 0;

/// 한 달 예산 입력 창을 띄운다.
///
/// 돌려주는 값: 입력한 예산(1원 이상) / [budgetCleared](해제) / null(취소).
Future<int?> showBudgetDialog(BuildContext context, {int? current}) {
  return showDialog<int>(
    context: context,
    builder: (context) => _BudgetDialog(current: current),
  );
}

class _BudgetDialog extends StatefulWidget {
  const _BudgetDialog({this.current});

  final int? current;

  @override
  State<_BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<_BudgetDialog> {
  late final _controller = TextEditingController(
    text: widget.current == null ? null : formatNumber(widget.current!),
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final amount = parseAmount(_controller.text);
    if (amount == null || amount <= 0) {
      setState(() => _error = '예산을 1원 이상 입력해 주세요');
      return;
    }
    Navigator.pop(context, amount);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('한 달 예산'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(
          labelText: '금액',
          suffixText: '원',
          errorText: _error,
        ),
        keyboardType: TextInputType.number,
        inputFormatters: [ThousandsInputFormatter()],
        onSubmitted: (_) => _save(),
      ),
      actions: [
        if (widget.current != null)
          TextButton(
            onPressed: () => Navigator.pop(context, budgetCleared),
            child: const Text('예산 해제'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        FilledButton(onPressed: _save, child: const Text('저장')),
      ],
    );
  }
}
