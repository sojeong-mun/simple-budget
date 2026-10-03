import 'package:study_app/models/expense_category.dart';
import 'package:study_app/models/repeat_rule.dart';

/// 정기 지출 규칙. 기한이 된 회차는 일반 지출([Expense])로 자동 기록된다.
class RecurringExpense {
  const RecurringExpense({
    required this.id,
    required this.title,
    required this.amount,
    required this.startDate,
    required this.rule,
    this.category = ExpenseCategory.etc,
    this.memo,
    this.endDate,
    this.generatedCount = 0,
  });

  factory RecurringExpense.fromMap(Map<dynamic, dynamic> map) {
    final endDate = map['endDate'] as String?;
    return RecurringExpense(
      id: map['id'] as String,
      title: map['title'] as String,
      amount: map['amount'] as int,
      startDate: DateTime.parse(map['startDate'] as String),
      rule: RepeatRule(
        RepeatUnit.fromName(map['repeatUnit'] as String?),
        map['repeatInterval'] as int? ?? 1,
      ),
      category: ExpenseCategory.fromName(map['category'] as String?),
      memo: map['memo'] as String?,
      endDate: endDate == null ? null : DateTime.parse(endDate),
      generatedCount: map['generatedCount'] as int? ?? 0,
    );
  }

  final String id;
  final String title;
  final int amount;
  final ExpenseCategory category;
  final String? memo;

  /// 첫 회차 날짜.
  final DateTime startDate;

  final RepeatRule rule;

  /// 마지막 날짜(포함). null이면 계속 반복.
  final DateTime? endDate;

  /// 지금까지 지출로 기록한 회차 수. 다음에 기록할 회차 번호이기도 하다.
  final int generatedCount;

  /// [n]번째(0부터) 회차 날짜.
  DateTime occurrence(int n) => rule.occurrence(startDate, n);

  /// 아직 기록하지 않은 다음 회차 날짜. 종료일이 지났으면 null.
  DateTime? get nextDate {
    final next = occurrence(generatedCount);
    final end = endDate;
    return end != null && next.isAfter(end) ? null : next;
  }

  /// 기록한 회차 수만 바꾼 복사본.
  RecurringExpense withGeneratedCount(int count) {
    return RecurringExpense(
      id: id,
      title: title,
      amount: amount,
      startDate: startDate,
      rule: rule,
      category: category,
      memo: memo,
      endDate: endDate,
      generatedCount: count,
    );
  }

  /// 내용·금액·카테고리·메모만 바꾼 복사본. 주기·시작일·기록 회차는 그대로 둔다.
  RecurringExpense withDetails({
    required String title,
    required int amount,
    required ExpenseCategory category,
    required String? memo,
  }) {
    return RecurringExpense(
      id: id,
      title: title,
      amount: amount,
      startDate: startDate,
      rule: rule,
      category: category,
      memo: memo,
      endDate: endDate,
      generatedCount: generatedCount,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'startDate': startDate.toIso8601String(),
      'repeatUnit': rule.unit.name,
      'repeatInterval': rule.interval,
      'category': category.name,
      'memo': memo,
      'endDate': endDate?.toIso8601String(),
      'generatedCount': generatedCount,
    };
  }
}
