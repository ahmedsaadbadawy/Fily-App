import 'dart:async';

/// Wipe callback the app supplies — clears all in-memory workspace state
/// (documents, signatures, activity, byte stores, derived keys).
typedef WipeHandler = void Function(WipeReason reason);

enum WipeReason { manual, idle }

/// Idle state of the guard, observed via [IdlePrivacyGuard.state].
final class IdleState {
  const IdleState._({
    required this.isActive,
    required this.warning,
    this.remainingSec,
  });

  /// Inactive mode: nothing running (ephemeral workspace only).
  const IdleState.inactive() : this._(isActive: false, warning: false);

  /// True while the 15-minute idle timer is running.
  final bool isActive;

  /// True during the final 2 minutes (web `isIdleWarningActive`).
  final bool warning;

  /// Seconds until auto-clear (null while inactive).
  final int? remainingSec;

  @override
  String toString() =>
      'IdleState(isActive: $isActive, warning: $warning, remainingSec: $remainingSec)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IdleState &&
          isActive == other.isActive &&
          warning == other.warning &&
          remainingSec == other.remainingSec;

  @override
  int get hashCode => Object.hash(isActive, warning, remainingSec);
}

/// Port of the web `App.tsx` idle logic:
///  - auto-clear after **15 min** of no activity
///  - warning state during the final **2 min** (the 1 Hz banner countdown is
///    a local UI concern; the guard emits [IdleState] on change)
///  - any activity resets the clock and dismisses the warning
///  - [clearNow] wipes immediately (manual reason)
///
/// The web ticks every 5 s (`setInterval(..., 5000)`); the tick period is
/// injectable here so tests can drive time deterministically.
final class IdlePrivacyGuard {
  IdlePrivacyGuard({
    this._idleTimeout = defaultIdleTimeout,
    this._idleWarning = defaultIdleWarning,
    this._tickInterval = const Duration(seconds: 5),
    Clock? clock,
  }) : _clock = clock ?? const SystemClock();

  static const Duration defaultIdleTimeout = Duration(minutes: 15);
  static const Duration defaultIdleWarning = Duration(seconds: 120);

  final Duration _idleTimeout;
  final Duration _idleWarning;
  final Duration _tickInterval;
  final Clock _clock;

  WipeHandler? _onWipe;
  Timer? _timer;
  DateTime _lastActivity = DateTime.utc(1970);
  var _fired = false;
  var _isActive = false;
  var _warning = false;
  var _remainingSec = 0;

  final _listeners = <void Function()>[];

  /// UI subscribes via [addListener]; reflects warn/active state.
  IdleState get state => IdleState._(
        isActive: _isActive,
        warning: _warning,
        remainingSec: _isActive ? _remainingSec : null,
      );

  /// Whether the warning banner should be shown (web `isIdleWarningActive`).
  bool get isWarningActive => _isActive && _warning;

  /// Seconds until auto-clear — the 1 Hz banner derives its countdown from
  /// [elapsedSinceActivity] like the web `IdlePrivacyBanner`.
  int get remainingSec => _remainingSecAt(_clock.now());

  /// Elapsed since the last user activity (banner per-second countdown).
  Duration get elapsedSinceActivity => _clock.now().difference(_lastActivity);

  /// App sets the wipe handler once (wipes in-memory workspace state).
  void onWipe(WipeHandler handler) => _onWipe = handler;

  void addListener(void Function() listener) => _listeners.add(listener);

  void removeListener(void Function() listener) => _listeners.remove(listener);

  void _emit() {
    for (final l in List.of(_listeners)) {
      l();
    }
  }

  /// Starts (or resumes) the idle countdown. Idempotent; activity resets.
  void start() {
    _lastActivity = _clock.now();
    _fired = false;
    _isActive = true;
    _warning = false;
    _remainingSec = _remainingSecAt(_clock.now());
    _emit();
    _timer ??= Timer.periodic(_tickInterval, (_) => _tick());
  }

  /// A user interaction (web: pointerdown/keydown/scroll/touchstart):
  /// resets the clock and dismisses the warning.
  void markActivity() {
    _lastActivity = _clock.now();
    _fired = false;
    if (!_isActive) return;
    if (_warning || _remainingSec != _remainingSecAt(_clock.now())) {
      _warning = false;
      _remainingSec = _remainingSecAt(_clock.now());
      _emit();
    }
  }

  /// Immediate wipe ("Clear now" banner button, or Settings → clear).
  /// Fires the handler exactly once per activation cycle.
  void clearNow() {
    if (_fired) return;
    _fired = true;
    _stop();
    _onWipe?.call(WipeReason.manual);
    _setInactive();
  }

  /// Stops the periodic timer and deactivates the guard **without**
  /// destroying it (e.g. leaving ephemeral mode). [start] re-arms it.
  void stop() {
    _stop();
    _fired = false;
    _setInactive();
  }

  void dispose() {
    _stop();
    // A disposed guard is not running: reflect that in [state]
    // (mirrors [stop]'s deactivation, nothing is re-armed afterwards).
    _isActive = false;
    _listeners.clear();
    _onWipe = null;
  }

  void _setInactive() {
    _isActive = false;
    _warning = false;
    _remainingSec = 0;
    _emit();
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  int _remainingSecAt(DateTime now) {
    final elapsedSec = now.difference(_lastActivity).inSeconds;
    final remaining = _idleTimeout.inSeconds - elapsedSec;
    return remaining < 0 ? 0 : remaining;
  }

  void _tick() {
    if (_timer == null || !_isActive || _fired) return;
    final remaining = _remainingSecAt(_clock.now());
    final shouldWarn =
        remaining <= _idleWarning.inSeconds && remaining > 0;
    _warning = shouldWarn;
    _remainingSec = remaining;
    _emit();
    if (remaining == 0) {
      // Fire once — mirrors the web guard's one-shot clear.
      _fired = true;
      _stop();
      _onWipe?.call(WipeReason.idle);
      _setInactive();
    }
  }
}

/// Injectable clock so tests drive time deterministically.
abstract interface class Clock {
  DateTime now();
}

final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}
