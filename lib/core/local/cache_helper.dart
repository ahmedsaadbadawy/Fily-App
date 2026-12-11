import 'package:hive/hive.dart';

class CacheHelper {
  static var hive = Hive.box('AppData');

  static Future<void> initCache() async {
    await Hive.openBox('AppData');
  }

  static Future<void> saveData({required String key, required dynamic value}) async {
    if (!Hive.isBoxOpen('AppData')) return;
    await hive.put(key, value);
  }

  static dynamic getData({required String key}) {
    if (!Hive.isBoxOpen('AppData')) return null;
    return hive.get(key);
  }

  static dynamic deleteData({required String key}) {
    if (!Hive.isBoxOpen('AppData')) return null;
    return hive.delete(key);
  }
}
