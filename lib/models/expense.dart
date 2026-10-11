import 'package:study_app/models/expense_category.dart';

/// 지출 한 건을 나타내는 데이터 모델.
class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.createdAt,
    this.category = ExpenseCategory.etc,
    this.memo,
    this.recurringId,
    this.photos = const [],
  });

  /// [toMap]으로 저장한 Map을 다시 Expense로 만든다.
  factory Expense.fromMap(Map<dynamic, dynamic> map) {
    return Expense(
      id: map['id'] as String,
      title: map['title'] as String,
      amount: map['amount'] as int,
      date: DateTime.parse(map['date'] as String),
      createdAt: DateTime.parse(map['createdAt'] as String),
      // 6단계 이전에 저장한 데이터에는 category가 없다 → 기타로 읽는다.
      category: ExpenseCategory.fromName(map['category'] as String?),
      memo: map['memo'] as String?,
      // 정기 지출 기능 이전 데이터에는 없다 → null.
      recurringId: map['recurringId'] as String?,
      // 사진 기능 이전 데이터에는 없다 → 빈 목록.
      photos: List<String>.from(map['photos'] as List? ?? const []),
    );
  }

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

  /// 카테고리. 지정하지 않으면 기타.
  final ExpenseCategory category;

  /// 메모. 입력하지 않아도 되므로 null을 허용한다.
  final String? memo;

  /// 정기 지출로 자동 기록된 경우 그 정기 지출의 id. 직접 입력한 지출은 null.
  final String? recurringId;

  /// 정기 지출로 기록된 고정 지출인지. 예산 사용액 계산에서 빠진다.
  bool get isFixed => recurringId != null;

  /// 첨부한 사진들의 저장 이름 (PhotoStorage 기준). 없으면 빈 목록.
  final List<String> photos;

  /// 저장소에 넣을 수 있는 Map으로 바꾼다. 날짜는 읽기 쉬운 문자열로 저장한다.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'category': category.name,
      'memo': memo,
      'recurringId': recurringId,
      'photos': photos,
    };
  }

  @override
  String toString() =>
      'Expense(id: $id, title: $title, amount: $amount, date: $date, '
      'createdAt: $createdAt, category: ${category.name}, memo: $memo, '
      'recurringId: $recurringId, photos: $photos)';
}
