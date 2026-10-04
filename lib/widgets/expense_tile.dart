import 'dart:io';

import 'package:flutter/material.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/utils/category_style.dart';
import 'package:study_app/utils/formatters.dart';

/// 지출 목록의 한 줄. 날짜는 위의 [DayHeader]에 표시하므로 여기선 생략한다.
/// 사진이 있으면 줄 아래에 작은 사진들을 가로로 보여준다.
class ExpenseTile extends StatelessWidget {
  const ExpenseTile({
    super.key,
    required this.expense,
    this.onTap,
    this.photoFiles = const [],
    this.onOpenPhoto,
  });

  final Expense expense;

  /// 줄을 눌렀을 때 실행할 동작.
  final VoidCallback? onTap;

  /// [Expense.photos]에 해당하는 실제 파일들. (저장 이름 → 파일 변환은 화면이 한다)
  final List<File> photoFiles;

  /// 몇 번째 사진을 눌렀는지 (크게 보기).
  final ValueChanged<int>? onOpenPhoto;

  static const _photoSize = 56.0;

  /// 사진 있는 줄의 위·아래 여백, 글자와 사진 사이 간격.
  static const _textTop = 15.0;
  static const _textBottom = 13.0;
  static const _photoGap = 8.0;

  @override
  Widget build(BuildContext context) {
    final memo = expense.memo;
    // 예: '생활 · 정기 · 관리비 포함'
    final subtitle = [
      expense.category.label,
      if (expense.recurringId != null) '정기',
      ?memo, // memo가 null이면 리스트에 넣지 않는다.
    ].join(' · ');

    final leading = CircleAvatar(child: Icon(categoryIcon(expense.category)));
    final amount = Text(
      formatWon(expense.amount),
      style: Theme.of(context).textTheme.titleMedium,
    );

    if (photoFiles.isEmpty) {
      return ListTile(
        leading: leading,
        title: Text(expense.title),
        subtitle: Text(subtitle),
        trailing: amount,
        onTap: onTap,
      );
    }

    // 사진 있는 줄: 글자 위·사진 아래 여백을 사진 없는 줄의 글자 위·아래 여백과 같게 맞추고,
    // 글자와 사진 사이는 [_photoGap]으로 붙인다.
    // (ListTile 기본 높이 72에 글자를 가운데 두면 글자 아래에 빈 공간이 남아 사진이 떨어져 보인다)
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(top: _textTop, bottom: _textBottom),
        child: Column(
          children: [
            ListTile(
              leading: leading,
              title: Text(expense.title),
              subtitle: Text(subtitle),
              trailing: amount,
              minTileHeight: 0,
              minVerticalPadding: 0,
            ),
            const SizedBox(height: _photoGap),
            SizedBox(
              height: _photoSize,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                // 왼쪽은 제목 글자 시작 위치(아이콘 오른쪽)에 맞춘다.
                padding: const EdgeInsets.only(left: 72, right: 16),
                itemCount: photoFiles.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, index) => GestureDetector(
                  onTap: onOpenPhoto == null ? null : () => onOpenPhoto!(index),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.file(
                      photoFiles[index],
                      key: ValueKey('tile-photo-$index'),
                      width: _photoSize,
                      height: _photoSize,
                      fit: BoxFit.cover,
                      // 작은 칸에 큰 사진을 통째로 올리면 메모리 낭비 → 작게 읽는다.
                      cacheWidth: 168,
                      errorBuilder: (_, _, _) => const SizedBox.square(
                        dimension: _photoSize,
                        child: Icon(Icons.broken_image_outlined),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
