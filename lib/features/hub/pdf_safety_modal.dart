import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/models/pdf_models.dart';
import '../../core/security/security_scanner.dart';
import '../../core/theme/fily_colors.dart';
import '../../core/theme/fily_typography.dart';
import '../../generated/locale_keys.g.dart';

/// Port of `Fily-web/src/components/PdfSafetyModal.tsx`.
///
/// Displays the pre-scan risk badge, SHA-256 fingerprint, findings list,
/// optional password input, and the three open-mode actions (Safe Copy /
/// Rasterized / As-Is).
class PdfSafetyModal extends StatefulWidget {
  const PdfSafetyModal({
    super.key,
    required this.scan,
    this.passwordError,
    this.isOpening = false,
    required this.onChooseMode,
    required this.onCancel,
  });

  final PdfPreScanResult scan;
  final String? passwordError;
  final bool isOpening;
  final void Function(PdfOpenMode mode, String? password) onChooseMode;
  final VoidCallback onCancel;

  @override
  State<PdfSafetyModal> createState() => _PdfSafetyModalState();
}

class _PdfSafetyModalState extends State<PdfSafetyModal> {
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  String? get _effectivePassword {
    final trimmed = _passwordController.text;
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final scan = widget.scan;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final (riskLabel, riskBg, riskFg, riskIcon) = switch (scan.riskLevel) {
      'high' => (
          LocaleKeys.safety_highRisk.tr(),
          isDark
              ? FilyColors.docPdf.withValues(alpha: 0.22)
              : FilyColors.docPdfContainer,
          isDark ? const Color(0xFFFCA5A5) : FilyColors.docPdf,
          Icons.gpp_maybe_rounded,
        ),
      'medium' => (
          LocaleKeys.safety_mediumRisk.tr(),
          isDark
              ? FilyColors.warning.withValues(alpha: 0.24)
              : const Color(0xFFFEF3C7),
          isDark ? const Color(0xFFFCD34D) : const Color(0xFF92400E),
          Icons.warning_amber_rounded,
        ),
      _ => (
          LocaleKeys.safety_lowRisk.tr(),
          isDark
              ? FilyColors.success.withValues(alpha: 0.22)
              : const Color(0xFFD1FAE5),
          isDark ? const Color(0xFF6EE7B7) : FilyColors.success,
          Icons.verified_user_rounded,
        ),
    };

    final shortHash = scan.sha256.length > 24
        ? '${scan.sha256.substring(0, 24)}…'
        : '${scan.sha256}…';
    final showPassword = scan.isEncrypted || widget.passwordError != null;

    return PopScope(
      canPop: !widget.isOpening,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !widget.isOpening) {
          widget.onCancel();
        }
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () {
            if (!widget.isOpening) widget.onCancel();
          },
        },
        child: Focus(
          autofocus: true,
          child: Dialog(
            backgroundColor: scheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: scheme.outlineVariant),
            ),
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: riskBg,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(riskIcon, size: 14, color: riskFg),
                                        const SizedBox(width: 4),
                                        Text(
                                          riskLabel,
                                          style: FilyTypography.label(
                                            context,
                                            size: 11,
                                            color: riskFg,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (scan.hasDigitalSignature)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: FilyColors.accent
                                            .withValues(alpha: 0.12),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.fact_check_outlined,
                                            size: 14,
                                            color: FilyColors.accent,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            LocaleKeys.safety_signedPdf.tr(),
                                            style: FilyTypography.label(
                                              context,
                                              size: 11,
                                              weight: FontWeight.w600,
                                              color: FilyColors.accent,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${LocaleKeys.safety_scanTitlePrefix.tr()} ${scan.fileName}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: FilyTypography.headline(
                                  context,
                                  size: 16,
                                  color: scheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Directionality(
                                textDirection: ui.TextDirection.ltr,
                                child: Text(
                                  'SHA-256: $shortHash · ~${scan.estimatedPages} ${LocaleKeys.common_pages.tr()}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: FilyTypography.mono(
                                    size: 11,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: LocaleKeys.common_cancel.tr(),
                          onPressed: widget.isOpening ? null : widget.onCancel,
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Inspection report block
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            LocaleKeys.safety_inspectionReport.tr(),
                            style: FilyTypography.label(
                              context,
                              size: 12,
                              weight: FontWeight.w600,
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (final finding in scan.findings)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    margin: const EdgeInsets.only(top: 6),
                                    decoration: const BoxDecoration(
                                      color: FilyColors.accent,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      finding,
                                      style: FilyTypography.body(
                                        context,
                                        size: 12,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Password block
                    if (showPassword) ...[
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            size: 15,
                            color: FilyColors.docPdf,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            LocaleKeys.safety_passwordRequired.tr(),
                            style: FilyTypography.label(
                              context,
                              size: 12,
                              weight: FontWeight.w600,
                              color: scheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        enabled: !widget.isOpening,
                        decoration: InputDecoration(
                          hintText: LocaleKeys.safety_passwordPlaceholder.tr(),
                          filled: true,
                          fillColor: scheme.surfaceContainerLow,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: scheme.outline),
                          ),
                        ),
                      ),
                      if (widget.passwordError != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          widget.passwordError!,
                          style: FilyTypography.label(
                            context,
                            size: 12,
                            weight: FontWeight.w500,
                            color: FilyColors.docPdf,
                          ),
                        ),
                      ],
                    ],

                    const SizedBox(height: 18),

                    // Primary: Open Safe Copy
                    SizedBox(
                      height: 46,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: FilyColors.accent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        onPressed: widget.isOpening
                            ? null
                            : () => widget.onChooseMode(
                                  PdfOpenMode.safeCopy,
                                  _effectivePassword,
                                ),
                        child: Row(
                          children: [
                            if (widget.isOpening)
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            else
                              const Icon(Icons.verified_user_outlined, size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                scan.riskLevel != 'low'
                                    ? '${LocaleKeys.safety_openSafeCopy.tr()} ${LocaleKeys.safety_recommended.tr()}'
                                    : LocaleKeys.safety_openSafeCopy.tr(),
                                overflow: TextOverflow.ellipsis,
                                style: FilyTypography.label(
                                  context,
                                  size: 12,
                                  weight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Text(
                              LocaleKeys.safety_safeCopyCaption.tr(),
                              style: FilyTypography.body(
                                context,
                                size: 10,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Secondary: Open Rasterized
                    SizedBox(
                      height: 42,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: scheme.surfaceContainerLow,
                          side: BorderSide(color: scheme.outline),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        onPressed: widget.isOpening
                            ? null
                            : () => widget.onChooseMode(
                                  PdfOpenMode.rasterized,
                                  _effectivePassword,
                                ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                LocaleKeys.safety_openRasterized.tr(),
                                overflow: TextOverflow.ellipsis,
                                style: FilyTypography.label(
                                  context,
                                  size: 12,
                                  weight: FontWeight.w600,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            Text(
                              LocaleKeys.safety_rasterizedCaption.tr(),
                              style: FilyTypography.body(
                                context,
                                size: 10,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Row: Open as-is + Cancel
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: scheme.outline),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: widget.isOpening
                                ? null
                                : () => widget.onChooseMode(
                                      PdfOpenMode.asIs,
                                      _effectivePassword,
                                    ),
                            child: Text(
                              LocaleKeys.safety_openAsIs.tr(),
                              style: FilyTypography.label(
                                context,
                                size: 12,
                                weight: FontWeight.w500,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: scheme.outline),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed:
                                widget.isOpening ? null : widget.onCancel,
                            child: Text(
                              LocaleKeys.common_cancel.tr(),
                              style: FilyTypography.label(
                                context,
                                size: 12,
                                weight: FontWeight.w500,
                                color: FilyColors.docPdf,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
