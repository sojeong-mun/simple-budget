import 'package:flutter/material.dart';

/// 앱 색상표 (코랄 & 웜 베이지).
/// 색을 바꿀 땐 여기만 고치면 앱 전체에 반영된다.
abstract final class AppColors {
  /// 대표 코랄. 큰 면(+ 버튼, 앱 아이콘)에 쓴다.
  static const coral = Color(0xFFE07A5F);

  /// 진한 코랄. 글자·버튼에 쓴다 (흰 글자와 대비 4.5:1 이상 → 읽기 쉬움).
  static const coralDeep = Color(0xFFB4553C);

  static const coralLight = Color(0xFFF9DDD3);
  static const background = Color(0xFFFBF6F1);
  static const card = Color(0xFFFFFFFF);

  /// 날짜 묶음 제목줄 같은 구분 띠.
  static const band = Color(0xFFF3E9DF);

  /// 예산 80~100%. 막대는 밝은 옐로, 글자는 읽히도록 진한 색.
  static const warning = Color(0xFFE9B44C);
  static const warningText = Color(0xFF8C6A1C);

  /// 예산 초과·삭제.
  static const danger = Color(0xFFB5473A);

  /// 달력의 토요일 글자.
  static const saturday = Color(0xFF3F6E9A);
}

ThemeData buildAppTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.coral,
    primary: AppColors.coralDeep,
    onPrimary: Colors.white,
    primaryContainer: AppColors.coralLight,
    error: AppColors.danger,
    onError: Colors.white,
    surface: AppColors.background,
    surfaceContainerHighest: AppColors.band,
  );

  return ThemeData(
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      // 스크롤 시 제목줄에 색이 덧씌워지지 않게 한다.
      surfaceTintColor: Colors.transparent,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.coral,
      foregroundColor: Colors.white,
      // 기본은 모서리 둥근 사각형 → 앱 아이콘의 동전처럼 원형으로.
      shape: CircleBorder(),
    ),
    dialogTheme: const DialogThemeData(backgroundColor: AppColors.card),
  );
}
