/// 지출 카테고리.
///
/// 저장할 때는 [name](예: 'food')을 쓴다. 화면 표시용 이름은 [label].
/// 순서를 바꾸면 선택 화면의 순서도 바뀐다. (일반 지출 → 고정 지출 → 기타)
enum ExpenseCategory {
  food('식비'),
  cafe('카페·간식'),
  transport('교통'),
  fashion('패션·미용'),
  goods('잡화'),
  living('생활'),
  culture('문화·여가'),
  hobby('취미'),
  health('의료·건강'),
  // 고정 지출
  savings('예적금'),
  insurance('보험'),
  occasion('경조사'),
  etc('기타');

  const ExpenseCategory(this.label);

  final String label;

  /// 없어진 카테고리 이름 → 대신 쓸 카테고리. 예전에 저장된 지출을 읽을 때 쓴다.
  static const _renamed = {'shopping': goods};

  /// 저장된 이름으로 카테고리를 찾는다. 없거나 모르는 값이면 [etc].
  static ExpenseCategory fromName(String? name) {
    return _renamed[name] ??
        values.firstWhere((c) => c.name == name, orElse: () => etc);
  }
}
