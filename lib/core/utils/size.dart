import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'global_keys.dart';

double width = MediaQuery.of(navigatorKey.currentState!.context).size.width;
double height = MediaQuery.of(navigatorKey.currentState!.context).size.height;

class AppFonts {
  // SAMPLE: font family from section 1 (must match pubspec)
  static const primary = 'Roboto';

  static double t10 = 10.sp;
  static double t12 = 12.sp;
  static double t13 = 13.sp;
  static double t14 = 14.sp;
  static double t15 = 15.sp;
  static double t16 = 16.sp;
  static double t17 = 17.sp;
  static double t18 = 18.sp;
  static double t20 = 20.sp;
  static double t22 = 22.sp;
  static double t24 = 24.sp;
}

class AppRadius {
  static double r10 = 10.r;
  static double r12 = 12.r;
  static double r14 = 14.r;
  static double r20 = 20.r;
  static double r54 = 54.r;
}
