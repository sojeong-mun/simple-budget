import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:study_app/data/hive_expense_repository.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/models/expense_category.dart';

final _lunch = Expense(
  id: 'a1',
  title: '점심',
  amount: 9000,
  date: DateTime(2026, 10, 3),
  createdAt: DateTime(2026, 10, 3, 12, 30),
  category: ExpenseCategory.food,
  memo: '회사 근처',
);

void main() {
  late Directory tempDir;

  // 테스트마다 빈 임시 폴더에 Hive를 연다 → 실제 앱 데이터와 섞이지 않는다.
  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_test_');
    Hive.init(tempDir.path);
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('저장한 지출은 저장소를 닫았다 다시 열어도 남아 있다', () async {
    final repository = await HiveExpenseRepository.open();
    await repository.save(_lunch);

    await Hive.close(); // 앱 종료
    final reopened = await HiveExpenseRepository.open(); // 앱 재실행

    final saved = reopened.getAll().single;
    expect(saved.id, 'a1');
    expect(saved.title, '점심');
    expect(saved.amount, 9000);
    expect(saved.date, DateTime(2026, 10, 3));
    expect(saved.createdAt, DateTime(2026, 10, 3, 12, 30));
    expect(saved.category, ExpenseCategory.food);
    expect(saved.memo, '회사 근처');
  });

  test('같은 id로 저장하면 덮어쓴다', () async {
    final repository = await HiveExpenseRepository.open();
    await repository.save(_lunch);
    await repository.save(
      Expense(
        id: 'a1',
        title: '점심',
        amount: 11000,
        date: DateTime(2026, 10, 3),
        createdAt: DateTime(2026, 10, 3, 12, 30),
      ),
    );

    final all = repository.getAll();
    expect(all, hasLength(1));
    expect(all.single.amount, 11000);
    expect(all.single.memo, isNull);
  });

  test('삭제하면 저장소에서 사라진다', () async {
    final repository = await HiveExpenseRepository.open();
    await repository.save(_lunch);
    await repository.delete('a1');

    expect(repository.getAll(), isEmpty);
  });
}
