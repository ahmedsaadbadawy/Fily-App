// DO NOT EDIT. This is code generated via package:easy_localization/generate.dart

// ignore_for_file: prefer_single_quotes, avoid_renaming_method_parameters, constant_identifier_names

import 'dart:ui';

import 'package:easy_localization/easy_localization.dart' show AssetLoader;

class CodegenLoader extends AssetLoader{
  const CodegenLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) {
    return Future.value(mapLocales[locale.toString()]);
  }

  static const Map<String,dynamic> _ar = {
  "app": {
    "name": "فايلي"
  },
  "auth": {
    "checkInternet": "يرجى التحقق من اتصال الإنترنت والمحاولة مرة أخرى"
  }
};
static const Map<String,dynamic> _en = {
  "app": {
    "name": "Fily"
  },
  "auth": {
    "checkInternet": "Please check your internet connection and try again"
  }
};
static const Map<String, Map<String,dynamic>> mapLocales = {"ar": _ar, "en": _en};
}
