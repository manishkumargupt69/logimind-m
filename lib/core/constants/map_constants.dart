import 'package:transportation/core/utils/crypto/app_secrets.dart';

class MapConstants {
  MapConstants._();

  static const String _cliOlaKey = String.fromEnvironment('OLA_MAPS_API_KEY');

  /// Primary API key for Ola Maps.
  /// Reads from `.env` automatically; `--dart-define=OLA_MAPS_API_KEY=...` overrides if passed.
  static String get olaMapsApiKey =>
      _cliOlaKey.isNotEmpty ? _cliOlaKey : AppSecrets.olaMapsApiKey;

  /// Optional fallback keys from `.env` in case primary key quota is exceeded.
  static List<String> get fallbackApiKeys => AppSecrets.olaMapsFallbackKeys;

  /// Non-empty list of all configured Ola Maps API keys (primary + fallbacks).
  static List<String> get allApiKeys => [
        if (olaMapsApiKey.isNotEmpty) olaMapsApiKey,
        ...fallbackApiKeys,
      ];
}