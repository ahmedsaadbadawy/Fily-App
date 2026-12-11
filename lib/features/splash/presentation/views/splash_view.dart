import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../generated/locale_keys.g.dart';
import '../cubit/splash_cubit.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<SplashCubit>()..start(),
      child: const _SplashViewBody(),
    );
  }
}

class _SplashViewBody extends StatelessWidget {
  const _SplashViewBody();

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listener: (context, state) {
        if (state is SplashGoToHome) {
          // TODO: navigate to home
        } else if (state is SplashGoToLogin) {
          // TODO: navigate to login
        }
      },
      child: Scaffold(
        body: Center(
          child: Text(LocaleKeys.app_name.tr()),
        ),
      ),
    );
  }
}
