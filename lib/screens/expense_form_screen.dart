import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:study_app/data/photo_storage.dart';
import 'package:study_app/models/expense.dart';
import 'package:study_app/models/expense_category.dart';
import 'package:study_app/screens/photo_viewer_screen.dart';
import 'package:study_app/utils/formatters.dart';
import 'package:study_app/utils/photo_picker.dart';
import 'package:study_app/utils/thousands_input_formatter.dart';
import 'package:study_app/utils/validators.dart';
import 'package:study_app/widgets/category_selector.dart';
import 'package:study_app/widgets/photo_field.dart';

/// 지출 한 건에 첨부할 수 있는 사진 수.
const maxPhotosPerExpense = 10;

/// 지출 추가·수정 화면.
///
/// 저장하면 입력한 지출을 이전 화면으로 돌려준다(`Navigator.pop`).
/// 새로 고른 사진은 저장 버튼을 누를 때 보관소로 복사한다.
/// → 사진을 골랐다가 취소하고 나가면 보관소에 아무것도 남지 않는다.
class ExpenseFormScreen extends StatefulWidget {
  const ExpenseFormScreen({
    super.key,
    required this.photoStorage,
    this.expense,
    this.initialDate,
    this.pickPhotos = pickPhotosFromDevice,
  });

  final PhotoStorage photoStorage;

  /// 수정할 지출. null이면 새 지출을 추가한다.
  final Expense? expense;

  /// 새 지출의 날짜 기본값. null이면 오늘. (수정할 때는 무시)
  final DateTime? initialDate;

  /// 카메라·앨범에서 사진을 고르는 함수. (테스트에서 가짜로 바꿔 넣는다)
  final PhotoPicker pickPhotos;

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

/// 입력 화면의 사진 한 장. 이미 저장된 사진이면 [name], 방금 고른 사진이면 [pickedPath].
class _PhotoEntry {
  const _PhotoEntry.saved(String this.name) : pickedPath = null;
  const _PhotoEntry.picked(String this.pickedPath) : name = null;

  final String? name;
  final String? pickedPath;
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _memoController;
  late DateTime _date;
  late ExpenseCategory _category;
  late final List<_PhotoEntry> _photos;

  /// 저장 중(사진 복사 중)에 저장 버튼을 또 누르지 못하게 한다.
  bool _saving = false;

  bool get _isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    _titleController = TextEditingController(text: expense?.title);
    _amountController = TextEditingController(
      text: expense == null ? null : formatNumber(expense.amount),
    );
    _memoController = TextEditingController(text: expense?.memo);
    _date =
        expense?.date ??
        DateUtils.dateOnly(widget.initialDate ?? DateTime.now());
    // 새 지출은 가장 자주 쓰는 식비를 미리 선택해 둔다.
    _category = expense?.category ?? ExpenseCategory.food;
    _photos = [
      for (final name in expense?.photos ?? const <String>[])
        _PhotoEntry.saved(name),
    ];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  File _fileOf(_PhotoEntry entry) => entry.name != null
      ? widget.photoStorage.fileOf(entry.name!)
      : File(entry.pickedPath!);

  Future<void> _addPhotos() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('카메라로 찍기'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('앨범에서 고르기'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final List<String> paths;
    try {
      paths = await widget.pickPhotos(source);
    } on Exception {
      // 카메라 권한 거부 등
      _showMessage('사진을 불러오지 못했어요');
      return;
    }
    if (!mounted || paths.isEmpty) return;

    final room = maxPhotosPerExpense - _photos.length;
    setState(() {
      _photos.addAll(paths.take(room).map(_PhotoEntry.picked));
    });
    if (paths.length > room) {
      _showMessage('사진은 최대 $maxPhotosPerExpense장까지 첨부할 수 있어요');
    }
  }

  void _openPhoto(int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PhotoViewerScreen(
          files: _photos.map(_fileOf).toList(),
          initialIndex: index,
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    // 방금 고른 사진만 보관소로 복사하고, 이미 저장된 사진은 이름 그대로 쓴다.
    final photoNames = <String>[];
    for (final entry in _photos) {
      photoNames.add(
        entry.name ?? await widget.photoStorage.add(entry.pickedPath!),
      );
    }
    if (!mounted) return;

    final memo = _memoController.text.trim();
    final expense = Expense(
      id:
          widget.expense?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      amount: parseAmount(_amountController.text)!,
      date: _date,
      createdAt: widget.expense?.createdAt ?? DateTime.now(),
      category: _category,
      memo: memo.isEmpty ? null : memo,
      // 정기 지출로 기록된 지출을 수정해도 그 표시는 유지한다.
      recurringId: widget.expense?.recurringId,
      photos: photoNames,
    );
    Navigator.pop(context, expense);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? '지출 수정' : '지출 추가')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          // 스크롤하면 키보드를 닫는다. 안 그러면 입력 중인 칸 쪽으로 화면이 되돌아간다.
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            if (widget.expense?.recurringId != null) ...[
              Text(
                '정기 지출로 기록된 지출이에요. 내용·금액·카테고리·메모를 바꾸면 '
                '같은 정기 지출의 다른 날짜와 정기 지출 설정도 함께 바뀌어요.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: Theme.of(context).hintColor),
              ),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: '내용',
                hintText: '예: 점심',
              ),
              textInputAction: TextInputAction.next,
              validator: validateTitle,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: '금액',
                suffixText: '원',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [ThousandsInputFormatter()],
              textInputAction: TextInputAction.next,
              validator: validateAmount,
            ),
            const SizedBox(height: 16),
            CategorySelector(
              selected: _category,
              onChanged: (category) => setState(() => _category = category),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: const Text('날짜'),
              trailing: Text(formatFullDate(_date)),
              onTap: _pickDate,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _memoController,
              decoration: const InputDecoration(labelText: '메모 (선택)'),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 16),
            PhotoField(
              files: _photos.map(_fileOf).toList(),
              maxCount: maxPhotosPerExpense,
              onAdd: _addPhotos,
              onRemove: (index) => setState(() => _photos.removeAt(index)),
              onOpen: _openPhoto,
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: const Text('저장'),
            ),
          ],
        ),
      ),
    );
  }
}
