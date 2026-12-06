import 'dart:math' as math;

/// Utility class for generating unique alphanumeric and UUID identifiers.
class IdUtils {
  const IdUtils._();

  /// Generates a random 19-character alphanumeric identifier.
  static String generate19CharId() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final rand = math.Random();
    return List.generate(19, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  /// Generates a standard RFC 4122 v4 UUID string.
  static String generateUuid() {
    final rand = math.Random();
    final bytes = List<int>.generate(16, (_) => rand.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
