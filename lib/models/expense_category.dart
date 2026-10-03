/// 지출 카테고리.
///
/// 저장할 때는 [name](예: 'food')을 쓴다. 화면 표시용 이름은 [label].
/// 순서를 바꾸면 선택 화면의 순서도 바뀐다.
enum ExpenseCategory {
  food('식비'),
  cafe('카페·간식'),
  transport('교통'),
  shopping('쇼핑'),
  living('생활'),
  culture('문화·여가'),
  health('의료·건강'),
  etc('기타');

  const ExpenseCategory(this.label);

  final String label;

  /// 저장된 이름으로 카테고리를 찾는다. 없거나 모르는 값이면 [etc].
  static ExpenseCategory fromName(String? name) {
    return values.firstWhere((c) => c.name == name, orElse: () => etc);
  }
}
