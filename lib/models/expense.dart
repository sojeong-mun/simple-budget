/// 지출 한 건을 나타내는 데이터 모델.
class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.createdAt,
    this.memo,
  });

  /// 지출을 서로 구분하기 위한 고유 값.
  final String id;

  /// 지출 내용 (예: 점심, 커피).
  final String title;

  /// 금액. 원 단위라 소수점이 없으므로 정수(int)로 저장한다.
  final int amount;

  /// 지출한 날짜.
  final DateTime date;

  /// 앱에 처음 기록한 시각. 같은 날짜 안에서 정렬할 때 쓴다.
  final DateTime createdAt;

  /// 메모. 입력하지 않아도 되므로 null을 허용한다.
  final String? memo;

  @override
  String toString() =>
      'Expense(id: $id, title: $title, amount: $amount, date: $date, '
      'createdAt: $createdAt, memo: $memo)';
}
