import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../utils/app_colors.dart';
import '../utils/global_keys.dart';

enum ToastStates { success, error, warning }

Color? toastColor(ToastStates state) {
  Color color;
  switch (state) {
    case ToastStates.success:
      color = Theme.of(navigatorKey.currentState!.context).primaryColor
          .withValues(alpha: 0.8);
      break;
    case ToastStates.error:
      color = AppColors.redClr;
      break;
    case ToastStates.warning:
      color = Colors.orange;
      break;
  }
  return color;
}

Future<bool?> showToast({required String text, required ToastStates state}) =>
    Fluttertoast.showToast(
      msg: text,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 2,
      backgroundColor: toastColor(state),
      textColor: Colors.white,
      fontSize: 16.sp,
    );
