import 'package:flutter/material.dart';

import '../local/app_cached.dart';
import '../local/cache_helper.dart';
import 'app_colors.dart';
import 'size.dart';

abstract class Styles {
  static bool get isDark =>
      CacheHelper.getData(key: AppCached.isDarkTheme) == true;

  static Color get _textColor =>
      isDark ? AppColors.secClr : AppColors.mainColor;

  static TextStyle get titleTextStyle => TextStyle(
    color: _textColor,
    fontSize: AppFonts.t24,
    fontFamily: AppFonts.primary,
    fontWeight: FontWeight.w700,
  );

  static TextStyle get sectionTitleTextStyle => TextStyle(
    color: _textColor,
    fontSize: AppFonts.t20,
    fontFamily: AppFonts.primary,
    fontWeight: FontWeight.w700,
  );
}
