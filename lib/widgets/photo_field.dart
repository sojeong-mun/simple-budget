import 'dart:io';

import 'package:flutter/material.dart';
import 'package:study_app/utils/app_theme.dart';

/// 입력 화면의 사진 칸: [사진 추가] 버튼 + 첨부한 사진 썸네일 줄.
/// 사진 목록은 화면(부모)이 들고 있고, 이 위젯은 보여주기·버튼 전달만 한다.
class PhotoField extends StatelessWidget {
  const PhotoField({
    super.key,
    required this.files,
    required this.maxCount,
    required this.onAdd,
    required this.onRemove,
    required this.onOpen,
  });

  final List<File> files;
  final int maxCount;
  final VoidCallback onAdd;

  /// 몇 번째 사진의 X를 눌렀는지.
  final ValueChanged<int> onRemove;

  /// 몇 번째 사진을 눌렀는지 (크게 보기).
  final ValueChanged<int> onOpen;

  static const _size = 72.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isFull = files.length >= maxCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '사진 (선택) ${files.length}/$maxCount',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        SizedBox(
          // X 버튼이 사진 밖으로 살짝 나오므로 여유를 둔다.
          height: _size + 8,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _AddButton(onTap: isFull ? null : onAdd),
              for (var i = 0; i < files.length; i++)
                _Thumbnail(
                  file: files[i],
                  onTap: () => onOpen(i),
                  onRemove: () => onRemove(i),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});

  /// null이면 최대 개수라 비활성화.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = onTap == null
        ? Theme.of(context).disabledColor
        : AppColors.coralDeep;

    return Padding(
      padding: const EdgeInsets.only(top: 8, right: 8),
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: color),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: SizedBox.square(
            dimension: PhotoField._size,
            child: Tooltip(
              message: '사진 추가',
              child: Icon(Icons.add_a_photo_outlined, color: color),
            ),
          ),
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    required this.file,
    required this.onTap,
    required this.onRemove,
  });

  final File file;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8, right: 8),
            child: GestureDetector(
              onTap: onTap,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  file,
                  width: PhotoField._size,
                  height: PhotoField._size,
                  fit: BoxFit.cover,
                  // 작은 칸에 큰 사진을 통째로 올리면 메모리 낭비 → 작게 읽는다.
                  cacheWidth: 216,
                  errorBuilder: (_, _, _) => const SizedBox.square(
                    dimension: PhotoField._size,
                    child: Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Tooltip(
              message: '사진 삭제',
              child: GestureDetector(
                onTap: onRemove,
                child: const CircleAvatar(
                  radius: 11,
                  backgroundColor: Colors.black54,
                  child: Icon(Icons.close, size: 14, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
