import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/storage/settings_store.dart';
import '../../../../core/theme/fily_colors.dart';
import '../../../../core/theme/fily_typography.dart';
import '../../../../features/hub/document_hub.dart';
import '../../../../generated/locale_keys.g.dart';
import '../cubit/splash_cubit.dart';

/// Fily splash (port of `Fily-web/src/components/SplashScreen.tsx`).
///
/// 3.7 s progress animation (web: 3700 ms CSS `cubic-bezier(0.22, 1,
/// 0.36, 1)` ≈ `Curves.easeOutQuint`, 3800 ms completion timer), 2×2
/// feature pillars with staggered fade-down (web: 0.3 + idx·0.09 s),
/// skippable ("Skip" → hub). Progress direction is RTL-aware
/// (web `fily-progress-rtl`).
class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<SplashCubit>()..start(),
      child: const _SplashBody(),
    );
  }
}

class _SplashBody extends StatefulWidget {
  const _SplashBody();

  @override
  State<_SplashBody> createState() => _SplashBodyState();
}

class _SplashBodyState extends State<_SplashBody>
    with TickerProviderStateMixin {
  late final AnimationController _progress;

  /// Web: 3700 ms CSS animation; navigation is triggered on completion
  /// (the web's 3800 ms timeout is the same wall-clock moment).
  static const Duration _total = Duration(milliseconds: 3700);

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(vsync: this, duration: _total);
    _progress.addStatusListener((status) {
      if (status == AnimationStatus.completed) _goToHub();
    });
    _progress.forward();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _goToHub() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const DocumentHubView()),
    );
  }

  void _toggleLang() {
    final next =
        Localizations.localeOf(context).languageCode == 'ar' ? 'en' : 'ar';
    sl<SettingsStore>().update((s) => s.lang = next);
    EasyLocalization.of(context)!.setLocale(Locale(next));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final onVariant = scheme.onSurfaceVariant;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar ─────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 8.h, 12.w, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      LocaleKeys.splash_workspace.tr(),
                      style: FilyTypography.headline(
                        context,
                        size: 13.sp,
                        weight: FontWeight.w600,
                        color: onVariant,
                        arabic: arabic,
                      ),
                    ),
                  ),
                  _LangTogglePill(arabic: arabic, onTap: _toggleLang),
                  SizedBox(width: 8.w),
                  _SkipButton(arabic: arabic, onTap: _goToHub),
                ],
              ),
            ),
            // ── Hero brand ──────────────────────────────────────────
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * .8,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _StagedIn(
                          controller: _progress,
                          startMs: 0,
                          child: _FilyEmblem(surface: scheme.surface),
                        ),
                        SizedBox(height: 28.h),
                        _StagedIn(
                          controller: _progress,
                          startMs: 200,
                          child:
                              _SplashTitle(arabic: arabic, onVariant: onVariant),
                        ),
                        SizedBox(height: 28.h),
                        _PillarGrid(controller: _progress),
                        SizedBox(height: 24.h),
                        _StagedIn(
                          controller: _progress,
                          startMs: 700,
                          child: _FormatStrip(onVariant: onVariant),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // ── Bottom progress & hint ──────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
              child: Column(
                children: [
                  _FilyProgressBar(
                    controller: _progress,
                    arabic: arabic,
                    track: scheme.surfaceContainerHighest,
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    LocaleKeys.splash_preparing.tr(),
                    style: FilyTypography.label(
                      context,
                      size: 11.sp,
                      weight: FontWeight.w500,
                      color: onVariant,
                      arabic: arabic,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Staggered fade + rise (web: `animate-rise` on each element with
/// `animation-delay: <startMs>`). Total splash timeline is 3700 ms.
class _StagedIn extends StatelessWidget {
  const _StagedIn({
    required this.controller,
    required this.startMs,
    required this.child,
  });

  final AnimationController controller;
  final int startMs;
  final Widget child;

  /// Web `animate-rise` duration (0.5 s).
  static const int _duration = 500;

  @override
  Widget build(BuildContext context) {
    const total = 3700.0;
    final interval = Interval(
      (startMs / total).clamp(0.0, 0.85),
      ((startMs + _duration) / total).clamp(0.0, 1.0),
      curve: Curves.easeOut,
    );
    final opacity = CurvedAnimation(parent: controller, curve: interval);
    final position = CurvedAnimation(parent: controller, curve: interval)
        .drive(Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero));
    return FadeTransition(
      opacity: opacity,
      child: SlideTransition(position: position, child: child),
    );
  }
}

class _SplashTitle extends StatelessWidget {
  const _SplashTitle({required this.arabic, required this.onVariant});

  final bool arabic;
  final Color onVariant;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Fily',
          style: FilyTypography.display(context, size: 32.sp, arabic: arabic),
        ),
        SizedBox(height: 6.h),
        Text(
          LocaleKeys.splash_subtitle.tr(),
          style: FilyTypography.headline(
            context,
            size: 15.sp,
            weight: FontWeight.w500,
            color: onVariant,
            arabic: arabic,
          ),
        ),
      ],
    );
  }
}

class _LangTogglePill extends StatelessWidget {
  const _LangTogglePill({required this.arabic, required this.onTap});

  final bool arabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(12.w),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12.w),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.translate_rounded, size: 14.w, color: FilyColors.accent),
            SizedBox(width: 6.w),
            Text(
              arabic ? 'EN' : 'AR',
              style: FilyTypography.label(context, size: 11.sp),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.arabic, required this.onTap});

  final bool arabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            LocaleKeys.splash_skip.tr(),
            style: FilyTypography.label(
              context,
              size: 13.sp,
              color: FilyColors.accent,
            ),
          ),
          SizedBox(width: 4.w),
          Transform(
            // Web `rtl:rotate-180` on the arrow.
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(arabic ? -1 : 1, 1, 1),
            child: const Icon(Icons.arrow_forward, size: 16),
          ),
        ],
      ),
    );
  }
}

/// Rounded accent emblem with the 2×2 file-type quad grid + the emerald
/// bolt badge at the bottom-end corner (web: `rtl:left-auto rtl:right-0`,
/// i.e. always the reading-side end).
class _FilyEmblem extends StatelessWidget {
  const _FilyEmblem({required this.surface});

  final Color surface;

  static const _icons = [
    Icons.picture_as_pdf_outlined,
    Icons.description_outlined,
    Icons.table_chart_outlined,
    Icons.slideshow_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    return SizedBox(
      width: 96.w,
      height: 96.w,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              color: FilyColors.accent,
              borderRadius: BorderRadius.circular(24.w),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .18),
                  blurRadius: 16.w,
                  offset: Offset(0, 6.h),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.all(10.w),
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 6.w,
                crossAxisSpacing: 6.w,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (var i = 0; i < 4; i++)
                    Center(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .2),
                          borderRadius: BorderRadius.circular(8.w),
                        ),
                        child:
                            Icon(_icons[i], color: Colors.white, size: 20.w),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            left: arabic ? -4.w : null,
            right: arabic ? null : -4.w,
            bottom: -4.h,
            child: Container(
              width: 28.w,
              height: 28.w,
              decoration: BoxDecoration(
                color: const Color(0xFF059669),
                shape: BoxShape.circle,
                border: Border.all(color: surface, width: 2.w),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .1),
                    blurRadius: 4.w,
                  ),
                ],
              ),
              child: Icon(Icons.bolt_rounded,
                  color: Colors.white, size: 14.w),
            ),
          ),
        ],
      ),
    );
  }
}

/// 2×2 pillar cards, staggered like the web (`0.3 + idx*0.09` s).
class _PillarGrid extends StatelessWidget {
  const _PillarGrid({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _PillarCard(
        icon: Icons.draw_outlined,
        titleKey: LocaleKeys.splash_pdfEditor,
        descriptionKey: LocaleKeys.splash_pdfEditorDesc,
        color: FilyColors.docPdf,
        container: FilyColors.docPdfContainer,
      ),
      _PillarCard(
        icon: Icons.description_outlined,
        titleKey: LocaleKeys.splash_wordDocs,
        descriptionKey: LocaleKeys.splash_wordDocsDesc,
        color: FilyColors.docWord,
        container: FilyColors.docWordContainer,
      ),
      _PillarCard(
        icon: Icons.table_chart_outlined,
        titleKey: LocaleKeys.splash_excelSheets,
        descriptionKey: LocaleKeys.splash_excelSheetsDesc,
        color: FilyColors.docExcel,
        container: FilyColors.docExcelContainer,
      ),
      _PillarCard(
        icon: Icons.slideshow_outlined,
        titleKey: LocaleKeys.splash_presentations,
        descriptionKey: LocaleKeys.splash_presentationsDesc,
        color: FilyColors.docPpt,
        container: FilyColors.docPptContainer,
      ),
    ];

    final gap = 12.0;
    final cardW = (MediaQuery.of(context).size.width * .8 - gap) / 2;

    return Column(
      children: [
        for (var row = 0; row < 2; row++)
          Padding(
            padding: EdgeInsets.only(bottom: row == 0 ? gap.h : 0),
            child: Row(
              children: [
                for (var c = 0; c < 2; c++)
                  Padding(
                    padding: EdgeInsetsDirectional.only(end: c == 0 ? gap.w : 0),
                    child: _StagedIn(
                      // Web: 0.3 s + idx * 0.09 s (idx is card order).
                      controller: controller,
                      startMs: 300 + (row * 2 + c) * 90,
                      child: SizedBox(
                        width: cardW,
                        child: cards[row * 2 + c],
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PillarCard extends StatelessWidget {
  const _PillarCard({
    required this.icon,
    required this.titleKey,
    required this.descriptionKey,
    required this.color,
    required this.container,
  });

  final IconData icon;
  final String titleKey;
  final String descriptionKey;
  final Color color;
  final Color container;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: container.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(16.w),
        border: Border.all(color: color.withValues(alpha: .2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32.w,
            height: 32.w,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8.w),
            ),
            child: Icon(icon, color: Colors.white, size: 16.w),
          ),
          SizedBox(height: 8.h),
          Text(
            titleKey.tr(),
            style: FilyTypography.label(context, size: 11.sp, color: color),
          ),
          SizedBox(height: 2.h),
          Text(
            descriptionKey.tr(),
            style: FilyTypography.body(
              context,
              size: 11.sp,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// `.PDF · .DOCX · .XLSX · .PPTX` strip (web: `dir="ltr"`, tabular mono).
class _FormatStrip extends StatelessWidget {
  const _FormatStrip({required this.onVariant});

  final Color onVariant;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ui.TextDirection.ltr,
      child: Text(
        '.PDF  ·  .DOCX  ·  .XLSX  ·  .PPTX',
        style: FilyTypography.mono(size: 11.sp, color: onVariant),
      ),
    );
  }
}

/// Progress bar (web `animate-fily-progress`): accent fill on a
/// `surfaceContainerHighest` track, filling from the reading edge
/// (LTR: left→right, RTL: right→left) over 3.7 s.
class _FilyProgressBar extends StatelessWidget {
  const _FilyProgressBar({
    required this.controller,
    required this.arabic,
    required this.track,
  });

  final AnimationController controller;
  final bool arabic;
  final Color track;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        // Web: `cubic-bezier(0.22, 1, 0.36, 1)` ≈ easeOutQuint.
        final value = Curves.easeOutQuint.transform(controller.value);
        return Container(
          height: 6.h,
          width: 192.w,
          decoration: BoxDecoration(
            color: track,
            borderRadius: BorderRadius.circular(3.h),
          ),
          alignment: arabic ? Alignment.centerRight : Alignment.centerLeft,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3.h),
            child: FractionallySizedBox(
              widthFactor: value.clamp(0.0, 1.0),
              child: Container(color: FilyColors.accent),
            ),
          ),
        );
      },
    );
  }
}
