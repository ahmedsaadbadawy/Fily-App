/// Pure-Dart URL & filename safety guards.
///
/// Port of the web helpers split across `cryptoWorkspace.ts`
/// (`sanitizeFilename`, `isSafeExternalUrl`) and `documentMutations.ts`
/// (link-opening variant that also allows `mailto:`).
///
/// Decision (plan §3.3): the **canonical** safety check is
/// [isSafeExternalUrl] — `http:` / `https:` only — and is what the security
/// scanner uses to classify links. [isShareableUrl] is the looser rule used
/// only when the user explicitly opens a link.
abstract final class UrlSanitizer {
  /// Verbatim port of web `sanitizeFilename`.
  ///
  /// Strips control chars, neutralizes path separators & wildcard chars,
  /// collapses dot runs, trims, caps length at 120, and appends
  /// `fallbackExt` when the result doesn't already end with it.
  static String sanitizeFilename(String rawName, [String fallbackExt = '']) {
    var stripped = rawName
        .replaceAll(RegExp(r'[\u0000-\u001F\u007F]'), '')
        .replaceAll(RegExp(r'[\\/]+'), '_')
        .replaceAll(RegExp(r'\.+'), '.')
        .replaceAll(RegExp(r'[<>:"|?*]'), '_')
        .replaceAll(RegExp(r'^\.+'), '')
        .trim();

    final base = stripped.isEmpty ? 'fily_document' : stripped;
    const maxLen = 120;
    final bounded = base.length > maxLen ? base.substring(0, maxLen) : base;

    if (fallbackExt.isNotEmpty &&
        !bounded.toLowerCase().endsWith(fallbackExt.toLowerCase())) {
      return '$bounded$fallbackExt';
    }
    return bounded;
  }

  /// Canonical external-link safety check. Only `http:` / `https:` pass.
  ///
  /// Web `cryptoWorkspace.isSafeExternalUrl` — used by the PDF security
  /// scanner to split URIs into detected (safe) vs blocked (unsafe).
  static bool isSafeExternalUrl(String rawUrl) {
    try {
      final parsed = Uri.tryParse(rawUrl.trim());
      if (parsed == null) return false;
      final scheme = parsed.scheme.toLowerCase();
      return scheme == 'http' || scheme == 'https';
    } catch (_) {
      return false;
    }
  }

  /// Looser rule for user-initiated link opening:
  /// http/https plus `mailto:` (web `documentMutations` variant).
  static bool isShareableUrl(String rawUrl) {
    try {
      final parsed = Uri.tryParse(rawUrl.trim());
      if (parsed == null) return false;
      if (parsed.scheme.toLowerCase() == 'mailto') return true;
      return isSafeExternalUrl(rawUrl);
    } catch (_) {
      return false;
    }
  }
}
