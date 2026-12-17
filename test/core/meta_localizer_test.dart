import 'package:fily/core/localization/meta_localizer.dart';
import 'package:fily/core/models/drive_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MetaLocalizer', () {
    test('pickText switches on locale', () {
      expect(
        MetaLocalizer.pickText(AppLanguage.en, 'Hello', 'مرحبا'),
        'Hello',
      );
      expect(
        MetaLocalizer.pickText(AppLanguage.ar, 'Hello', 'مرحبا'),
        'مرحبا',
      );
    });

    group('localizeDriveName', () {
      test('en falls back, ar maps to Arabic names', () {
        expect(
          MetaLocalizer.localizeDriveName(
              AppLanguage.en, DriveSource.googleDrive, 'Google Drive'),
          'Google Drive',
        );
        expect(
          MetaLocalizer.localizeDriveName(
              AppLanguage.ar, DriveSource.googleDrive, 'Google Drive'),
          'جوجل درايف',
        );
        expect(
          MetaLocalizer.localizeDriveName(AppLanguage.ar, DriveSource.onedrive,
              'OneDrive'),
          'ون درايف',
        );
        expect(
          MetaLocalizer.localizeDriveName(AppLanguage.ar, DriveSource.local,
              'Device Storage'),
          'تخزين الجهاز',
        );
      });
    });

    group('localizeDriveStatus', () {
      test('ar returns ready/paused, en falls back', () {
        expect(
          MetaLocalizer.localizeDriveStatus(AppLanguage.ar, true),
          'جاهز للجلسة',
        );
        expect(
          MetaLocalizer.localizeDriveStatus(AppLanguage.ar, false),
          'متوقف مؤقتا',
        );
        expect(
          MetaLocalizer.localizeDriveStatus(AppLanguage.en, true, 'Sync active'),
          'Sync active',
        );
      });
    });

    group('localizeStampLabel', () {
      test('ar maps the 4 stamp labels', () {
        expect(MetaLocalizer.localizeStampLabel(AppLanguage.ar, 'APPROVED'),
            'معتمد');
        expect(MetaLocalizer.localizeStampLabel(AppLanguage.ar, 'REVIEWED'),
            'تمت المراجعة');
        expect(
            MetaLocalizer.localizeStampLabel(AppLanguage.ar, 'CONFIDENTIAL'),
            'سري للغاية');
        expect(MetaLocalizer.localizeStampLabel(AppLanguage.ar, 'FINAL'),
            'نسخة نهائية');
      });
      test('en passes label through; ar unknown label passes through', () {
        expect(MetaLocalizer.localizeStampLabel(AppLanguage.en, 'APPROVED'),
            'APPROVED');
        expect(
          MetaLocalizer.localizeStampLabel(AppLanguage.ar, 'UNKNOWN'),
          'UNKNOWN',
        );
      });
    });

    group('localizeDocMeta', () {
      test('ar maps exact phrases', () {
        expect(MetaLocalizer.localizeDocMeta(AppLanguage.ar, 'Just now'), 'الآن');
        // 'تم الحجب نهائيا' + tanwīn fath (U+064B), verbatim from the web.
        expect(
          MetaLocalizer.localizeDocMeta(AppLanguage.ar, 'Redacted permanently'),
          'تم الحجب نهائيا\u064B',
        );
        expect(
          MetaLocalizer.localizeDocMeta(AppLanguage.ar, 'Offline ready'),
          'متاح محليا',
        );
        expect(
          MetaLocalizer.localizeDocMeta(AppLanguage.ar, 'Session ready'),
          'جاهز للجلسة',
        );
      });

      test('ar applies N pages/slides/sections/rows transforms', () {
        expect(MetaLocalizer.localizeDocMeta(AppLanguage.ar, '12 pages'),
            '12 صفحات');
        expect(MetaLocalizer.localizeDocMeta(AppLanguage.ar, '1 page'),
            'صفحة واحدة');
        expect(MetaLocalizer.localizeDocMeta(AppLanguage.ar, '24 slides'),
            '24 شرائح');
        expect(MetaLocalizer.localizeDocMeta(AppLanguage.ar, '1 slide'),
            'شريحة واحدة');
        expect(MetaLocalizer.localizeDocMeta(AppLanguage.ar, '8 sections'),
            '8 أقسام');
        expect(MetaLocalizer.localizeDocMeta(AppLanguage.ar, '1 section'),
            'قسم واحد');
        expect(MetaLocalizer.localizeDocMeta(AppLanguage.ar, '5 rows'),
            '5 صفوف');
      });

      test('en passes text through unchanged', () {
        expect(
          MetaLocalizer.localizeDocMeta(AppLanguage.en, '12 pages'),
          '12 pages',
        );
        expect(
          MetaLocalizer.localizeDocMeta(AppLanguage.en, 'Just now'),
          'Just now',
        );
      });

      test('ar unmatched text is returned unchanged', () {
        expect(MetaLocalizer.localizeDocMeta(AppLanguage.ar, 'Hello world'),
            'Hello world');
      });
    });
  });
}
