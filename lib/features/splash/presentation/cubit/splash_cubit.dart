import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/save_data.dart';

abstract class SplashState extends Equatable {
  const SplashState();

  @override
  List<Object> get props => [];
}

class SplashInitial extends SplashState {
  const SplashInitial();
}

class SplashGoToHome extends SplashState {
  const SplashGoToHome();
}

class SplashGoToLogin extends SplashState {
  const SplashGoToLogin();
}

class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(const SplashInitial());

  Future<void> start() async {
    await Future.delayed(const Duration(seconds: 2));
    if (hasSavedSession) {
      emit(const SplashGoToHome());
    } else {
      emit(const SplashGoToLogin());
    }
  }
}
