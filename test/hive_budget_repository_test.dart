import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:study_app/data/hive_budget_repository.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_budget_test_');
    Hive.init(tempDir.path);
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('처음에는 예산이 없다', () async {
    final repository = await HiveBudgetRepository.open();

    expect(repository.getMonthlyBudget(), isNull);
  });

  test('저장한 예산은 다시 열어도 남아 있다', () async {
    final repository = await HiveBudgetRepository.open();
    await repository.setMonthlyBudget(300000);

    await Hive.close();
    final reopened = await HiveBudgetRepository.open();

    expect(reopened.getMonthlyBudget(), 300000);
  });

  test('null로 저장하면 예산이 해제된다', () async {
    final repository = await HiveBudgetRepository.open();
    await repository.setMonthlyBudget(300000);
    await repository.setMonthlyBudget(null);

    expect(repository.getMonthlyBudget(), isNull);
  });

  test('예전 버전(int 전용 box)에 저장한 예산도 그대로 읽힌다', () async {
    final oldBox = await Hive.openBox<int>(HiveBudgetRepository.boxName);
    await oldBox.put('monthlyBudget', 300000);
    await Hive.close();

    final repository = await HiveBudgetRepository.open();

    expect(repository.getMonthlyBudget(), 300000);
    expect(repository.getIncludeRecurring(), isFalse);
  });

  test('정기 지출 포함 여부: 처음에는 미포함, 저장하면 다시 열어도 남아 있다', () async {
    final repository = await HiveBudgetRepository.open();
    expect(repository.getIncludeRecurring(), isFalse);

    await repository.setIncludeRecurring(true);
    await Hive.close();
    final reopened = await HiveBudgetRepository.open();

    expect(reopened.getIncludeRecurring(), isTrue);
  });
}
