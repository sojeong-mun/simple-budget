import 'package:study_app/utils/formatters.dart';

// 입력 칸 검증 함수. 문제가 있으면 안내 문구, 없으면 null을 돌려준다.
// 지출 입력·정기 지출 입력 화면에서 함께 쓴다.

String? validateTitle(String? value) {
  if (value == null || value.trim().isEmpty) return '내용을 입력해 주세요';
  return null;
}

/// 콤마가 들어간 금액('9,000')도 검사한다.
String? validateAmount(String? value) {
  final amount = parseAmount(value ?? '');
  if (amount == null || amount <= 0) return '금액을 1원 이상 입력해 주세요';
  return null;
}
