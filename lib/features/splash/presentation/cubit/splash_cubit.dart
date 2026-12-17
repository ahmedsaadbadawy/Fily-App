import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Fily splash states (web `App.tsx`: `screen = 'splash'` → `'hub'`).
///
/// Login is retired in this port (guest identity, home path only) — the
/// scaffold's `hasSavedSession` decision is no longer relevant.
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

/// Fires when the 3.7 s Fily progress animation completes (web
/// `window.setTimeout(..., 3800)` — the animation runs 3700 ms).
class SplashDone extends SplashState {
  const SplashDone();
}

class SplashCubit extends Cubit<SplashState> {
  SplashCubit({this._progress = const Duration(milliseconds: 3700)})
      : super(const SplashInitial());

  final Duration _progress;
  var _skipped = false;

  /// Starts the 3.7 s Fily progress animation timer.
  void start() {
    Future.delayed(_progress, () {
      // The view navigates on its own completion timer; never emit after
      // the cubit is closed (route replaced in the meantime).
      if (isClosed) return;
      if (!_skipped && state is SplashInitial) {
        emit(const SplashDone());
      }
    });
  }

  /// "Skip" tap (web: the header Skip button calls `onComplete`).
  void skip() {
    _skipped = true;
    if (state is SplashInitial) {
      emit(const SplashDone());
    }
  }
}
