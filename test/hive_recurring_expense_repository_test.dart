import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:study_app/data/hive_recurring_expense_repository.dart';
import 'package:study_app/models/recurring_expense.dart';
import 'package:study_app/models/repeat_rule.dart';

final _netflix = RecurringExpense(
  id: 'n1',
  title: '넷플릭스',
  amount: 17000,
  startDate: DateTime(2026, 10, 5),
  rule: RepeatRule.monthly,
  generatedCount: 1,
);

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_recurring_test_');
    Hive.init(tempDir.path);
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('저장한 정기 지출은 다시 열어도 남아 있다', () async {
    final repository = await HiveRecurringExpenseRepository.open();
    await repository.save(_netflix);

    await Hive.close();
    final reopened = await HiveRecurringExpenseRepository.open();

    final saved = reopened.getAll().single;
    expect(saved.title, '넷플릭스');
    expect(saved.rule, RepeatRule.monthly);
    expect(saved.generatedCount, 1);
  });

  test('삭제하면 사라진다', () async {
    final repository = await HiveRecurringExpenseRepository.open();
    await repository.save(_netflix);
    await repository.delete('n1');

    expect(repository.getAll(), isEmpty);
  });
}
