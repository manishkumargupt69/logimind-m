import 'package:transportation/core/services/api/endpoints.dart';

/// Centralized utility for resolving relative and absolute document / image URLs.
class UrlUtils {
  UrlUtils._();

  /// Resolves a raw document or image path/URL to a fully qualified HTTP/HTTPS URL
  /// using [Endpoints.baseUrl] when a relative path is provided.
  static String resolveUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final rootUrl = Endpoints.baseUrl.replaceAll('/api', '');
    if (trimmed.startsWith('/')) {
      return '$rootUrl$trimmed';
    }
    if (!trimmed.startsWith('/') &&
        !trimmed.contains(':\\') &&
        !trimmed.contains(':/') &&
        !trimmed.startsWith('data/')) {
      return '$rootUrl/$trimmed';
    }
    return trimmed;
  }
}
