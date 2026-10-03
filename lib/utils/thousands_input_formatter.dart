import 'package:flutter/services.dart';
import 'package:study_app/utils/formatters.dart';

/// 금액 입력 칸용: 숫자만 받고 3자리마다 콤마를 자동으로 넣는다. (12000 → 12,000)
///
/// 입력값을 숫자로 바꿀 때는 [parseAmount]를 쓴다.
class ThousandsInputFormatter extends TextInputFormatter {
  ThousandsInputFormatter({this.maxDigits = 10});

  /// 입력할 수 있는 최대 자릿수 (콤마 제외).
  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = _digitsOnly(newValue.text);
    var digitsBeforeCursor = _digitsOnly(
      newValue.text.substring(
        0,
        newValue.selection.end.clamp(0, newValue.text.length),
      ),
    ).length;

    // 콤마만 지운 경우(숫자는 그대로, 글자 수만 줄어듦) → 콤마 바로 앞 숫자를 지운다.
    // 그냥 두면 콤마가 다시 생겨서 지워지지 않는 것처럼 보인다.
    final commaDeleted =
        digits == _digitsOnly(oldValue.text) &&
        newValue.text.length < oldValue.text.length;
    if (commaDeleted && digitsBeforeCursor > 0) {
      digits =
          digits.substring(0, digitsBeforeCursor - 1) +
          digits.substring(digitsBeforeCursor);
      digitsBeforeCursor--;
    }

    if (digits.length > maxDigits) return oldValue;

    // 앞자리 0 제거 (007 → 7). 단, '0' 하나는 남긴다.
    final withoutLeadingZeros = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    digitsBeforeCursor -= digits.length - withoutLeadingZeros.length;
    digits = withoutLeadingZeros;

    if (digits.isEmpty) return const TextEditingValue();

    final formatted = formatNumber(int.parse(digits));
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: _offsetAfterDigits(formatted, digitsBeforeCursor),
      ),
    );
  }

  static String _digitsOnly(String text) =>
      text.replaceAll(RegExp(r'[^0-9]'), '');

  /// 콤마가 들어간 [text]에서 숫자 [count]개를 지난 위치.
  /// 커서를 콤마 넣기 전과 같은 숫자 뒤에 두기 위해 쓴다.
  static int _offsetAfterDigits(String text, int count) {
    if (count <= 0) return 0;
    var seen = 0;
    for (var i = 0; i < text.length; i++) {
      if (text[i] != ',') seen++;
      if (seen == count) return i + 1;
    }
    return text.length;
  }
}
