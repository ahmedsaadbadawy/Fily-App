
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/di/injection.dart';
import '../../core/storage/idle_privacy_guard.dart';
import '../../core/storage/workspace_store.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import '../../generated/locale_keys.g.dart';

/// Wraps the app navigator so the [IdlePrivacyGuard] observes user activity
/// (pointer + scroll, mirroring the web `resetActivity`) and shows the
/// amber warning banner during the final 2 minutes.
///
/// Ephemeral mode only — [FilyApp] applies this builder exclusively when
/// the workspace mode is [FilyWorkspaceMode.ephemeral].
final class IdleGuardScope extends StatefulWidget {
  const IdleGuardScope({
    super.key,
    required this.guard,
    required this.child,
  });

  final IdlePrivacyGuard guard;
  final Widget child;

  @override
  State<IdleGuardScope> createState() => _IdleGuardScopeState();
}

class _IdleGuardScopeState extends State<IdleGuardScope> {
  void _markActivity() => widget.guard.markActivity();

  void _onWipe(WipeReason reason) {
    // Web gate: the idle auto-clear only fires when there is session
    // content (documents or signatures) in memory.
    final store = sl<WorkspaceStore>();
    if (store.isEmpty) return;
    store.clear(reason: reason);
  }

  @override
  void initState() {
    super.initState();
    widget.guard.onWipe(_onWipe);
    widget.guard.addListener(_onGuard);
    widget.guard.start();
  }

  @override
  void deactivate() {
    // A workspace-mode switch rebuilds FilyApp without IdleGuardScope:
    // stop the timer now so it does not keep running (the guard stays
    // registered and can be re-armed by a future ephemeral session).
    if (!mounted) {
      widget.guard.removeListener(_onGuard);
      _deactivateGuard();
    }
    super.deactivate();
  }

  @override
  void dispose() {
    widget.guard.removeListener(_onGuard);
    _deactivateGuard();
    super.dispose();
  }

  void _deactivateGuard() => widget.guard.stop();

  void _onGuard() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Listener(
          onPointerDown: (_) => _markActivity(),
          onPointerMove: (_) => _markActivity(),
          child: NotificationListener<ScrollUpdateNotification>(
            onNotification: (_) {
              _markActivity();
              return false;
            },
            child: widget.child,
          ),
        ),
        if (widget.guard.isWarningActive)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _IdlePrivacyBanner(
              guard: widget.guard,
              onKeepSession: _markActivity,
            ),
          ),
      ],
    );
  }
}

/// 1 Hz amber banner (web `IdlePrivacyBanner`): per-second countdown,
/// "Clear now" wipe. Tapping anywhere else on screen resets the clock via
/// the [IdleGuardScope] Listener.
final class _IdlePrivacyBanner extends StatefulWidget {
  const _IdlePrivacyBanner({
    required this.guard,
    required this.onKeepSession,
  });

  final IdlePrivacyGuard guard;
  final VoidCallback onKeepSession;

  @override
  State<_IdlePrivacyBanner> createState() => _IdlePrivacyBannerState();
}

class _IdlePrivacyBannerState extends State<_IdlePrivacyBanner> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    // Web banner: a 1 s interval recomputes `remainingSec` from the last
    // activity timestamp.
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.guard.remainingSec;
    return Material(
      color: FilyColors.warning, // web: bg-amber-600
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
          child: Row(
            children: [
              const Icon(Icons.shield, size: 16, color: Colors.white),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  LocaleKeys.idle_countdown.tr(
                    namedArgs: {'sec': '$remaining'},
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FilyTypography.label(
                    context,
                    size: 11.sp,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              TextButton(
                onPressed: widget.guard.clearNow,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.delete_outline, size: 14),
                    SizedBox(width: 4.w),
                    Text(
                      LocaleKeys.idle_clearNow.tr(),
                      style: FilyTypography.label(
                        context,
                        size: 11.sp,
                        color: Colors.white,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
