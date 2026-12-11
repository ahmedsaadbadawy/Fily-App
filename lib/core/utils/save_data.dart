import '../local/app_cached.dart';
import '../local/cache_helper.dart';
import '../shared/enums/user_type.dart';

Future<void> saveUserData({
  required int id,
  required String token,
  required String name,
  String? image,
  required UserType userType,
}) async {
  await CacheHelper.saveData(key: AppCached.id, value: id);
  await CacheHelper.saveData(key: AppCached.token, value: token);
  await CacheHelper.saveData(key: AppCached.name, value: name);
  await CacheHelper.saveData(key: AppCached.image, value: image ?? '');
  await saveUserType(userType);
}

Future<void> clearUserData() async {
  await CacheHelper.deleteData(key: AppCached.id);
  await CacheHelper.deleteData(key: AppCached.token);
  await CacheHelper.deleteData(key: AppCached.name);
  await CacheHelper.deleteData(key: AppCached.image);
  await CacheHelper.deleteData(key: AppCached.userType);
}

Future<void> saveUserType(UserType userType) async {
  await CacheHelper.saveData(key: AppCached.userType, value: userType.name);
}

/// True when a previous login left a session token in local storage.
bool get hasSavedSession {
  final token = CacheHelper.getData(key: AppCached.token);
  return token is String && token.isNotEmpty;
}
