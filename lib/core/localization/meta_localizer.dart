import '../models/drive_source.dart';

/// The two supported app languages (web `AppLanguage`).
enum AppLanguage {
  en,
  ar;
}

/// Pure-Dart port of `Fily-web/src/utils/i18n.ts` — the small set of
/// localized "meta" strings (drive names, drive status, stamp labels,
/// document meta labels) that live outside the main translation
/// catalog. All lookups are locale-gated: Arabic gets the dedicated
/// strings, every other locale falls back to the pre-localized text.
abstract final class MetaLocalizer {
  static String pickText(AppLanguage lang, String en, String ar) =>
      lang == AppLanguage.ar ? ar : en;

  /// Web `localizeDriveName`.
  static String localizeDriveName(
    AppLanguage lang,
    DriveSource driveId, [
    String fallback = '',
  ]) {
    if (lang != AppLanguage.ar) return fallback;
    return switch (driveId) {
      DriveSource.googleDrive => 'جوجل درايف',
      DriveSource.onedrive => 'ون درايف',
      DriveSource.local => 'تخزين الجهاز',
    };
  }

  /// Web `localizeDriveStatus`.
  static String localizeDriveStatus(
    AppLanguage lang,
    bool connected, [
    String fallback = '',
  ]) {
    if (lang != AppLanguage.ar) return fallback;
    return connected ? 'جاهز للجلسة' : 'متوقف مؤقتا';
  }

  /// Web `localizeStampLabel`.
  static String localizeStampLabel(
    AppLanguage lang,
    String label,
  ) {
    if (lang != AppLanguage.ar) return label;
    const map = {
      'APPROVED': 'معتمد',
      'REVIEWED': 'تمت المراجعة',
      'CONFIDENTIAL': 'سري للغاية',
      'FINAL': 'نسخة نهائية',
    };
    return map[label] ?? label;
  }

  /// Web `localizeDocMeta` — exact phrases plus numeric
  /// "N pages/slides/sections/rows" transforms.
  static String localizeDocMeta(
    AppLanguage lang,
    String text,
  ) {
    if (lang != AppLanguage.ar) return text;
    const exactMap = {
      'Just now': 'الآن',
      'Edited just now': 'تم التعديل الآن',
      'Renamed just now': 'تمت إعادة التسمية الآن',
      'Duplicated just now': 'تم التكرار الآن',
      'Sorted just now': 'تم الفرز الآن',
      'Redacted permanently': 'تم الحجب نهائياً',
      'Yesterday': 'أمس',
      '2 days ago': 'منذ يومين',
      '3 days ago': 'منذ 3 أيام',
      '10m ago': 'منذ 10 دقائق',
      '2h ago': 'منذ ساعتين',
      'Sheet 1 Active': 'الورقة 1 نشطة',
      '1 section': 'قسم واحد',
      'Synced': 'متزامن',
      'Offline ready': 'متاح محليا',
      'Session ready': 'جاهز للجلسة',
      'Paused': 'متوقف مؤقتا',
    };
    final exact = exactMap[text];
    if (exact != null) return exact;

    return text
        .replaceAllMapped(
          RegExp(r'\b(\d+)\s+pages\b', caseSensitive: false),
          (m) => '${m.group(1)} صفحات',
        )
        .replaceAllMapped(
          RegExp(r'\b1\s+page\b', caseSensitive: false),
          (m) => 'صفحة واحدة',
        )
        .replaceAllMapped(
          RegExp(r'\b(\d+)\s+slides\b', caseSensitive: false),
          (m) => '${m.group(1)} شرائح',
        )
        .replaceAllMapped(
          RegExp(r'\b1\s+slide\b', caseSensitive: false),
          (m) => 'شريحة واحدة',
        )
        .replaceAllMapped(
          RegExp(r'\b(\d+)\s+sections\b', caseSensitive: false),
          (m) => '${m.group(1)} أقسام',
        )
        .replaceAllMapped(
          RegExp(r'\b1\s+section\b', caseSensitive: false),
          (m) => 'قسم واحد',
        )
        .replaceAllMapped(
          RegExp(r'\b(\d+)\s+rows\b', caseSensitive: false),
          (m) => '${m.group(1)} صفوف',
        );
  }
}
