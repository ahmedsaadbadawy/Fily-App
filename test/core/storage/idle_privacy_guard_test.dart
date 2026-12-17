import 'package:fake_async/fake_async.dart';
import 'package:fily/core/storage/idle_privacy_guard.dart';
import 'package:flutter_test/flutter_test.dart';

/// Deterministic [Clock] driven in lockstep with [FakeAsync] timer ticks:
/// the test advances it by exactly one 5 s step per tick of the guard's
/// periodic timer, mirroring the web `setInterval(..., 5000)` where wall
/// time and the interval observe the same moment.
final class ScriptedClock implements Clock {
  late DateTime _now;

  void advanceTo(DateTime t) => _now = t;

  @override
  DateTime now() => _now;
}

void main() {
  const tick = Duration(seconds: 5);
  final fakeBase = DateTime.utc(2026, 1, 1, 12);

  group('IdlePrivacyGuard (web: 15 min timeout, last-2-min warning)', () {
    late ScriptedClock clock;
    late IdlePrivacyGuard guard;
    final wipes = <WipeReason>[];

    setUp(() {
      clock = ScriptedClock()..advanceTo(fakeBase);
      wipes.clear();
      guard = IdlePrivacyGuard(clock: clock);
      guard.onWipe(wipes.add);
    });

    tearDown(() {
      guard.dispose();
    });

    /// Advances fake time by [d] (an exact multiple of the 5 s tick).
    /// The scripted wall clock follows one tick at a time, so every
    /// periodic tick observes the wall time it fires at.
    void advance(FakeAsync fake, Duration d) {
      final ticks = d.inSeconds ~/ tick.inSeconds;
      for (var i = 0; i < ticks; i++) {
        clock.advanceTo(clock.now().add(tick));
        fake.elapse(tick);
      }
    }

    test('start: active with a full 15:00 countdown, no warning', () {
      fakeAsync((fake) {
        guard.start();

        final s = guard.state;
        expect(s.isActive, isTrue);
        expect(s.warning, isFalse);
        expect(s.remainingSec, 900);
        expect(guard.isWarningActive, isFalse);
        expect(guard.remainingSec, 900);
        expect(guard.elapsedSinceActivity, Duration.zero);

        guard.stop(); // drop the periodic timer for fakeAsync
      });
    });

    test('warning engages in the last 2 minutes (at 13:00 elapsed)', () {
      fakeAsync((fake) {
        guard.start();
        expect(guard.state.warning, isFalse);

        // 780 s elapsed → 120 left: the web warn boundary
        // (`remaining <= 120 && remaining > 0`).
        advance(fake, const Duration(minutes: 13));
        expect(guard.state.warning, isTrue);
        expect(guard.state.remainingSec, 120);

        advance(fake, const Duration(minutes: 1)); // 14:00 elapsed → 60
        final s = guard.state;
        expect(s.isActive, isTrue);
        expect(s.warning, isTrue);
        expect(s.remainingSec, 60);
        expect(guard.isWarningActive, isTrue);

        // Still counting down, not yet wiped.
        advance(fake, tick); // 14:05 → 55 left
        expect(guard.state.warning, isTrue);
        expect(guard.state.remainingSec, 55);

        guard.stop();
      });
    });

    test(
        'markActivity in the last 2 minutes resets to 15:00 and '
        'clears the warning', () {
      fakeAsync((fake) {
        guard.start();
        advance(fake, const Duration(minutes: 14));
        expect(guard.state.warning, isTrue);
        expect(guard.state.remainingSec, 60);

        guard.markActivity();

        final s = guard.state;
        expect(s.warning, isFalse);
        expect(s.remainingSec, 900);
        expect(guard.elapsedSinceActivity, Duration.zero);

        // The cycle restarts: warning only again after another 13 min of
        // inactivity.
        advance(fake, const Duration(minutes: 13));
        expect(guard.state.warning, isTrue);
        expect(guard.state.remainingSec, 120);

        guard.stop();
      });
    });

    test('tick at 0 fires the idle wipe exactly once, then goes inactive',
        () {
      fakeAsync((fake) {
        guard.start();
        // Full 15 min of ticks: the boundary tick.
        advance(fake, const Duration(minutes: 15));

        // Web semantics: one-shot clear at the boundary.
        expect(wipes, [WipeReason.idle]);
        expect(guard.state.isActive, isFalse);
        expect(guard.state.warning, isFalse);
        expect(guard.state.remainingSec, isNull);

        // Timer is cancelled and the one-shot latch holds: no re-fire.
        advance(fake, const Duration(minutes: 10));
        expect(wipes, [WipeReason.idle]);
        expect(guard.state.isActive, isFalse);
      });
    });

    test('clearNow: manual wipe, fired once per cycle', () {
      fakeAsync((fake) {
        guard.start();
        advance(fake, const Duration(minutes: 5)); // 300 s: 10:00 left

        guard.clearNow();
        expect(wipes, [WipeReason.manual]);
        expect(guard.state.isActive, isFalse);

        // Idempotent while the cycle is closed.
        guard.clearNow();
        expect(wipes, [WipeReason.manual]);

        // start re-arms; a second clearNow fires again (new cycle).
        guard.start();
        expect(guard.state.remainingSec, 900);
        guard.clearNow();
        expect(wipes, [WipeReason.manual, WipeReason.manual]);
      });
    });

    test('stop: halts the timer without wiping; start re-arms', () {
      fakeAsync((fake) {
        guard.start();
        guard.stop();

        expect(guard.state.isActive, isFalse);
        expect(wipes, isEmpty);

        // The timer is gone: a full 16 minutes pass with no wipe.
        advance(fake, const Duration(minutes: 16));
        expect(wipes, isEmpty);
        expect(guard.state.isActive, isFalse);

        // Re-arm from stop.
        guard.start();
        expect(guard.state.isActive, isTrue);
        expect(guard.state.remainingSec, 900);
        guard.stop();
      });
    });

    test('dispose: cancels the timer and drops the wipe handler', () {
      fakeAsync((fake) {
        guard.start();
        guard.dispose();

        advance(fake, const Duration(minutes: 16));
        expect(wipes, isEmpty);
        expect(guard.state.isActive, isFalse);
      });
    });

    test('listeners are notified on state changes and can be removed', () {
      fakeAsync((fake) {
        var emissions = 0;
        void listener() => emissions++;
        guard.addListener(listener);

        guard.start(); // 1
        expect(emissions, 1);

        advance(fake, const Duration(minutes: 13)); // warning engages
        expect(emissions, greaterThan(1));

        final beforeReset = emissions;
        guard.markActivity(); // reset
        expect(emissions, beforeReset + 1);

        guard.removeListener(listener);
        guard.stop(); // would emit — but the listener is gone
        expect(emissions, beforeReset + 1);
      });
    });
  });
}
