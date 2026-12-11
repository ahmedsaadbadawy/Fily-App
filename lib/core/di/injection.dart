import 'package:get_it/get_it.dart';

import '../../features/splash/presentation/cubit/splash_cubit.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Splash
  // data sources
  // repositories
  // use cases
  // Cubits
  sl.registerFactory(() => SplashCubit());
}
