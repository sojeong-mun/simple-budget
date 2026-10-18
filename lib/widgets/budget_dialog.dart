import 'package:flutter/material.dart';
import 'package:study_app/utils/formatters.dart';
import 'package:study_app/utils/thousands_input_formatter.dart';

/// 예산 입력 창에서 저장(또는 해제)을 눌렀을 때 돌려주는 값.
class BudgetDialogResult {
  const BudgetDialogResult({
    required this.amount,
    required this.includeRecurring,
  });

  /// 입력한 예산(1원 이상). 예산 해제를 눌렀으면 null.
  final int? amount;

  /// 예산 사용액에 정기 지출을 포함할지.
  final bool includeRecurring;
}

/// 한 달 예산 입력 창을 띄운다.
///
/// 돌려주는 값: [BudgetDialogResult](저장·해제) / null(취소).
Future<BudgetDialogResult?> showBudgetDialog(
  BuildContext context, {
  int? current,
  bool includeRecurring = true,
}) {
  return showDialog<BudgetDialogResult>(
    context: context,
    builder: (context) =>
        _BudgetDialog(current: current, includeRecurring: includeRecurring),
  );
}

class _BudgetDialog extends StatefulWidget {
  const _BudgetDialog({this.current, required this.includeRecurring});

  final int? current;
  final bool includeRecurring;

  @override
  State<_BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<_BudgetDialog> {
  late final _controller = TextEditingController(
    text: widget.current == null ? null : formatNumber(widget.current!),
  );
  late bool _includeRecurring = widget.includeRecurring;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close(int? amount) {
    Navigator.pop(
      context,
      BudgetDialogResult(amount: amount, includeRecurring: _includeRecurring),
    );
  }

  void _save() {
    final amount = parseAmount(_controller.text);
    if (amount == null || amount <= 0) {
      setState(() => _error = '예산을 1원 이상 입력해 주세요');
      return;
    }
    _close(amount);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('한 달 예산'),
      content: Column(
        // 내용만큼만 높이를 차지하게 한다. (기본값은 창 전체 높이)
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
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
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('정기 지출 포함'),
            subtitle: const Text('끄면 정기 지출은 예산 사용액에서 빠져요'),
            value: _includeRecurring,
            onChanged: (value) => setState(() => _includeRecurring = value),
          ),
        ],
      ),
      actions: [
        if (widget.current != null)
          TextButton(onPressed: () => _close(null), child: const Text('예산 해제')),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        FilledButton(onPressed: _save, child: const Text('저장')),
      ],
    );
  }
}
