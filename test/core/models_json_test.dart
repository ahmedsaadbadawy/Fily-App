import 'package:fily/core/models/doc_format.dart';
import 'package:fily/core/models/drive_source.dart';
import 'package:fily/core/models/fily_document.dart';
import 'package:fily/core/models/pdf_models.dart';
import 'package:fily/core/models/ppt_models.dart';
import 'package:fily/core/models/word_models.dart';
import 'package:fily/core/models/workspace_models.dart';
import 'package:fily/core/templates/initial_documents.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('web wire values', () {
    test('DriveSource round-trips snake_case', () {
      final drive = ConnectedDrive.fromJson(
        {'id': 'google_drive', 'name': 'n', 'statusText': 's'},
      );
      expect(drive.id, DriveSource.googleDrive);
      expect(drive.toJson()['id'], 'google_drive');

      final local =
          ConnectedDrive.fromJson({'id': 'local', 'name': 'n', 'statusText': 's'});
      expect(local.id, DriveSource.local);
      expect(local.toJson()['id'], 'local');
    });

    test('NoteColor keeps web string values', () {
      final note = PdfAnnotationNote.fromJson({
        'id': '1',
        'page': 1,
        'author': 'a',
        'timestamp': 't',
        'text': 'x',
        'color': 'emerald',
      });
      expect(note.color, NoteColor.emerald);
      expect(note.toJson()['color'], 'emerald');
    });

    test('PdfOpenMode round-trips "as-is"', () {
      final report = PdfSecurityReport.fromJson({
        'riskLevel': 'high',
        'openMode': 'as-is',
        'sha256': 's',
        'findings': ['f'],
        'removedItems': [],
        'hasDigitalSignature': false,
        'isEncrypted': false,
        'externalUrls': [],
      });
      expect(report.openMode, PdfOpenMode.asIs);
      expect(report.riskLevel, RiskLevel.high);
      expect(report.toJson()['openMode'], 'as-is');
    });

    test('PdfShapeKind round-trips "highlight-box"', () {
      final shape = PdfShapeOverlay.fromJson({
        'id': '1',
        'page': 1,
        'kind': 'highlight-box',
        'x': 0.1,
        'y': 0.2,
        'widthPct': 0.5,
        'heightPct': 0.3,
        'color': '#000000',
      });
      expect(shape.kind, PdfShapeKind.highlightBox);
      expect(shape.toJson()['kind'], 'highlight-box');
    });

    test('DocFormat round-trips single words', () {
      for (final (value, wire) in [
        (DocFormat.pdf, 'pdf'),
        (DocFormat.word, 'word'),
        (DocFormat.excel, 'excel'),
        (DocFormat.ppt, 'ppt'),
      ]) {
        expect(value.name, wire);
      }
    });

    test('word enums keep web values', () {
      final word = WordData.fromJson({
        'title': 't',
        'subtitle': 's',
        'sourceFormat': 'docx',
        'fontSize': 'sm',
        'fontFamily': 'mono',
        'textAlign': 'center',
      });
      expect(word.sourceFormat, WordSourceFormat.docx);
      expect(word.fontSize, WordFontSize.sm);
      expect(word.fontFamily, WordFontFamily.mono);
      expect(word.textAlign, WordTextAlign.center);
      final json = word.toJson();
      expect(json['sourceFormat'], 'docx');
      expect(json['fontSize'], 'sm');
      expect(json['fontFamily'], 'mono');
      expect(json['textAlign'], 'center');
    });

    test('SessionAction / SignatureStyle keep web values', () {
      const entry = SessionActivityEntry(
        id: 'e1',
        timestamp: 't',
        action: SessionAction.redact,
        detail: 'd',
      );
      expect(entry.toJson()['action'], 'redact');
      expect(
        SessionActivityEntry.fromJson(entry.toJson()).action,
        SessionAction.redact,
      );

      const sig = SavedSignature(
        id: 's1',
        name: 'n',
        createdAt: 'c',
        style: SignatureStyle.typed,
        typedText: 't',
      );
      expect(sig.toJson()['style'], 'typed');
      expect(
        SavedSignature.fromJson(sig.toJson()).style,
        SignatureStyle.typed,
      );
    });
  });

  group('FilyDocument JSON', () {
    test('parses a full web-wire document and round-trips it', () {
      final wire = <String, dynamic>{
        'id': 'doc-lease-pdf',
        'name': 'Lease_Agreement_2026.pdf',
        'format': 'pdf',
        'sizeLabel': '3.2 MB',
        'editedLabel': 'Edited 18 mins ago',
        'metaExtra': '6 pages',
        'pinned': true,
        'drive': 'google_drive',
        'pdfData': {
          'totalPages': 6,
          'currentPage': 3,
          'signed': true,
          'needsCounterSign': true,
          'pages': [
            {
              'pageNumber': 1,
              'headerLeft': 'H',
              'headerRight': 'R',
              'sections': [
                {
                  'heading': 'SECTION 1',
                  'body': 'B',
                  'highlightedPhrase': 'Suite 402',
                },
                {
                  'heading': 'SECTION 5',
                  'body': 'B',
                  'strikethroughPhrase': 'old',
                  'replacementPhrase': 'new',
                },
              ],
            },
          ],
          'notes': [
            {
              'id': 'note-1',
              'page': 3,
              'author': 'Sarah M.',
              'timestamp': '10 mins ago',
              'text': 't',
              'color': 'amber',
            },
          ],
          'strokes': <dynamic>[],
          'textBoxes': <dynamic>[],
          'stamps': <dynamic>[],
          'signatures': [
            {
              'id': 'placed-sig-1',
              'signerName': 'Alexander Wright',
              'role': 'TENANT',
              'signedAt': '2026-11-15',
              'valid': true,
              'page': 3,
            },
          ],
          'highlights': <String, dynamic>{},
        },
        'excelData': null,
        'wordData': null,
        'pptData': null,
      };
      final doc = FilyDocument.fromJson(wire);
      expect(doc.drive, DriveSource.googleDrive);
      expect(doc.format, DocFormat.pdf);
      expect(doc.pinned, isTrue);
      expect(doc.pdfData!.totalPages, 6);
      expect(doc.pdfData!.notes.single.color, NoteColor.amber);
      expect(
        doc.pdfData!.signatures.single.role,
        'TENANT',
      );

      // Round-trip: toJson -> fromJson must be lossless.
      final copy = FilyDocument.fromJson(doc.toJson());
      expect(copy, doc);
      expect(copy.toJson()['drive'], 'google_drive');
    });

    test('optional list/map fields default to empty on absence', () {
      final doc = FilyDocument.fromJson({
        'id': 'i',
        'name': 'n',
        'format': 'pdf',
        'sizeLabel': 's',
        'editedLabel': 'e',
        'metaExtra': 'm',
        'drive': 'local',
        'pdfData': {
          'totalPages': 1,
          'currentPage': 1,
          'signed': false,
          'needsCounterSign': false,
          'pages': [
            {
              'pageNumber': 1,
              'headerLeft': 'H',
              'headerRight': 'R',
              'sections': <dynamic>[],
            },
          ],
        },
      });
      expect(doc.pdfData!.notes, isEmpty);
      expect(doc.pdfData!.strokes, isEmpty);
      expect(doc.pdfData!.textBoxes, isEmpty);
      expect(doc.pdfData!.stamps, isEmpty);
      expect(doc.pdfData!.signatures, isEmpty);
      expect(doc.pdfData!.highlights, isEmpty);
    });
  });

  group('seed data (initial_documents)', () {
    test('matches the web INITIAL_* constants', () {
      expect(InitialDocuments.documents, hasLength(7));
      expect(InitialDocuments.signatures, hasLength(1));
      expect(InitialDocuments.drives, hasLength(3));

      final lease = InitialDocuments.documents.firstWhere(
        (d) => d.id == 'doc-lease-pdf',
      );
      expect(lease.format, DocFormat.pdf);
      expect(lease.drive, DriveSource.local);
      expect(lease.pinned, isTrue);
      expect(lease.pdfData!.totalPages, 6);
      expect(lease.pdfData!.signed, isTrue);

      final ppt =
          InitialDocuments.documents.firstWhere((d) => d.id == 'doc-pitch-ppt');
      expect(ppt.pptData!.slides.first.themeVariant, SlideThemeVariant.indigo);
      expect(
          ppt.pptData!.slides.singleWhere((s) => s.id == 'slide-4').metrics!
              .singleWhere((m) => m.label == 'Sync Reliability')
              .accent, isTrue);
    });

    test('every seed document JSON round-trips losslessly', () {
      for (final doc in InitialDocuments.documents) {
        expect(
          FilyDocument.fromJson(doc.toJson()),
          doc,
          reason: 'round-trip failed for ${doc.id}',
        );
      }
      for (final sig in InitialDocuments.signatures) {
        expect(SavedSignature.fromJson(sig.toJson()), sig);
      }
      for (final drive in InitialDocuments.drives) {
        expect(ConnectedDrive.fromJson(drive.toJson()), drive);
      }
    });
  });
}
