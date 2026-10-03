import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_app/utils/formatters.dart';
import 'package:study_app/utils/thousands_input_formatter.dart';

/// [oldText]에서 [newText](커서 위치 [cursor])로 바뀌었을 때의 결과.
TextEditingValue _format(String oldText, String newText, {int? cursor}) {
  return ThousandsInputFormatter().formatEditUpdate(
    TextEditingValue(
      text: oldText,
      selection: TextSelection.collapsed(offset: oldText.length),
    ),
    TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: cursor ?? newText.length),
    ),
  );
}

void main() {
  test('3자리마다 콤마가 들어간다', () {
    expect(_format('', '1').text, '1');
    expect(_format('100', '1000').text, '1,000');
    expect(_format('1,234,56', '1,234,567').text, '1,234,567');
  });

  test('숫자 외 글자는 지워진다', () {
    expect(_format('', '1a2,000원').text, '12,000');
  });

  test('앞자리 0은 지워진다', () {
    expect(_format('', '007').text, '7');
    expect(_format('', '0').text, '0');
  });

  test('모두 지우면 빈 칸', () {
    expect(_format('1', '').text, '');
  });

  test('최대 자릿수를 넘으면 입력되지 않는다', () {
    final result = _format('1,234,567,890', '1,234,567,8901');
    expect(result.text, '1,234,567,890');
  });

  test('커서는 끝에 입력하면 끝에 있다', () {
    final result = _format('100', '1000');
    expect(result.selection.baseOffset, '1,000'.length);
  });

  test('중간에 입력해도 커서가 입력한 숫자 바로 뒤에 있다', () {
    // '1,000'의 맨 앞(1 뒤)에 '2' 입력 → '12,000', 커서는 '12' 뒤
    final result = _format('1,000', '12,000', cursor: 2);
    expect(result.text, '12,000');
    expect(result.selection.baseOffset, 2);
  });

  test('콤마 뒤에서 지우면 콤마 앞 숫자가 지워진다', () {
    // '1,000'에서 커서가 콤마 뒤 → backspace로 콤마만 지워진 상태 '1000'
    final result = _format('1,000', '1000', cursor: 1);
    expect(result.text, '0');
  });

  test('parseAmount: 콤마를 빼고 숫자로 바꾼다', () {
    expect(parseAmount('12,000'), 12000);
    expect(parseAmount(''), isNull);
    expect(parseAmount('abc'), isNull);
  });
}
