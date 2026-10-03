import 'package:study_app/models/expense.dart';

/// 화면 확인용 임시 데이터. 4단계에서 실제 저장소로 교체한다.
final sampleExpenses = <Expense>[
  Expense(
    id: 'e1',
    title: '점심',
    amount: 9000,
    date: DateTime(2026, 10, 3),
    memo: '회사 근처 김치찌개',
  ),
  Expense(id: 'e2', title: '커피', amount: 4500, date: DateTime(2026, 10, 3)),
  Expense(id: 'e3', title: '지하철', amount: 1550, date: DateTime(2026, 10, 2)),
  Expense(
    id: 'e4',
    title: '편의점',
    amount: 6800,
    date: DateTime(2026, 10, 2),
    memo: '간식',
  ),
  Expense(id: 'e5', title: '영화', amount: 15000, date: DateTime(2026, 10, 1)),
];
