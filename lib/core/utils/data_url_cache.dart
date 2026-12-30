import 'dart:convert';
import 'dart:typed_data';

/// Bounded in-memory cache for decoded `data:...;base64,...` image bytes.
///
/// Avoids calling [base64Decode] and allocating a fresh [Uint8List] on every
/// widget rebuild/scroll frame, keeping Flutter's image cache stable.
abstract final class DataUrlCache {
  static const int _maxEntries = 64;
  static final Map<String, Uint8List> _cache = <String, Uint8List>{};

  static Uint8List? decode(String? dataUrl) {
    if (dataUrl == null || dataUrl.isEmpty) return null;
    final cached = _cache[dataUrl];
    if (cached != null) return cached;

    final comma = dataUrl.indexOf(',');
    if (comma < 0) return null;
    try {
      final bytes = base64Decode(dataUrl.substring(comma + 1));
      if (_cache.length >= _maxEntries) {
        _cache.remove(_cache.keys.first);
      }
      _cache[dataUrl] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  static void clear() => _cache.clear();
}
