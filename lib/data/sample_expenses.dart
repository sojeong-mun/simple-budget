import 'package:study_app/models/expense.dart';

/// 화면 확인용 임시 데이터. 4단계에서 실제 저장소로 교체한다.
///
/// 기록 시각(createdAt)은 해당 날짜 0시 직후로 둔다.
/// 늦은 시각으로 두면 그보다 이른 시각에 새로 추가한 지출이 아래로 정렬된다.
final sampleExpenses = <Expense>[
  Expense(
    id: 'e1',
    title: '점심',
    amount: 9000,
    date: DateTime(2026, 10, 3),
    createdAt: DateTime(2026, 10, 3, 0, 0),
    memo: '회사 근처 김치찌개',
  ),
  Expense(
    id: 'e2',
    title: '커피',
    amount: 4500,
    date: DateTime(2026, 10, 3),
    createdAt: DateTime(2026, 10, 3, 0, 1),
  ),
  Expense(
    id: 'e3',
    title: '지하철',
    amount: 1550,
    date: DateTime(2026, 10, 2),
    createdAt: DateTime(2026, 10, 2, 0, 0),
  ),
  Expense(
    id: 'e4',
    title: '편의점',
    amount: 6800,
    date: DateTime(2026, 10, 2),
    createdAt: DateTime(2026, 10, 2, 0, 1),
    memo: '간식',
  ),
  Expense(
    id: 'e5',
    title: '영화',
    amount: 15000,
    date: DateTime(2026, 10, 1),
    createdAt: DateTime(2026, 10, 1, 0, 0),
  ),
];
