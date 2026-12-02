class MapConstants {
  MapConstants._();

  /// Primary API key for Ola Maps Directions/Routing.
  /// Configurable via `--dart-define=OLA_MAPS_API_KEY=...` at build time.
  static const String olaMapsApiKey = String.fromEnvironment(
    'OLA_MAPS_API_KEY',
    defaultValue: '4x7VDkY21b4pOhhG6EPkljSQ5AnpptLGIrsRvE36',
  );

  /// Fallback keys in case primary key quota is exceeded.
  static const List<String> fallbackApiKeys = [
    '4x7VDkY21b4pOhhG6EPkljSQ5AnpptL',
    '4x7VDkY21b4pOhhG6EPkljSQ5AnpRvE36',
  ];
}
