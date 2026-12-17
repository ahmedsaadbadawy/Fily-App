/// The 5 PDF redaction presets, ported verbatim (id, label, regex,
/// description) from `Fily-web/src/utils/cryptoWorkspace.ts`
/// (`REDACTION_PRESETS`).
abstract final class RedactionPresets {
  static final List<RedactionPreset> all = [
    emails,
    phones,
    cards,
    ibans,
    ids,
  ];

  static RedactionPreset byId(String id) =>
      all.firstWhere((p) => p.id == id, orElse: () => emails);

  static final RedactionPreset emails = RedactionPreset(
    id: 'emails',
    label: 'Emails',
    regex: RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'),
    description: 'Email addresses',
  );

  static final RedactionPreset phones = RedactionPreset(
    id: 'phones',
    label: 'Phones',
    regex: RegExp(
        r'(?:\+?\d{1,3}[\s.-]?)?(?:\(\d{2,4}\)|\d{2,4})[\s.-]\d{3,4}[\s.-]\d{3,4}'),
    description: 'Phone numbers',
  );

  static final RedactionPreset cards = RedactionPreset(
    id: 'cards',
    label: 'Card #',
    regex: RegExp(r'\b(?:\d{4}[ -]?){3}\d{4}\b'),
    description: '16-digit payment card numbers',
  );

  static final RedactionPreset ibans = RedactionPreset(
    id: 'ibans',
    label: 'IBAN',
    regex: RegExp(r'\b[A-Z]{2}\d{2}[A-Z0-9]{11,30}\b'),
    description: 'International bank account numbers',
  );

  static final RedactionPreset ids = RedactionPreset(
    id: 'ids',
    label: 'National ID',
    regex: RegExp(r'\b\d{3}-\d{2}-\d{4}\b'),
    description: 'Tax / National ID numbers (XXX-XX-XXXX)',
  );
}

/// One redaction preset.
final class RedactionPreset {
  const RedactionPreset({
    required this.id,
    required this.label,
    required this.regex,
    required this.description,
  });

  final String id;
  final String label;
  final RegExp regex;
  final String description;

  /// Applies the preset to `text`, replacing every match with
  /// `replacement` (web: `text.replace(regex, '••••')`).
  String applyTo(String text, [String replacement = '••••']) =>
      text.replaceAll(regex, replacement);
}
