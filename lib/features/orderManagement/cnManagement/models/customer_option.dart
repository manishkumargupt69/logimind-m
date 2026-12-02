class CustomerOption {
  final String id;

  /// Display name (nameCode from API — may include code suffix).
  final String name;

  /// Plain name without code suffix.
  final String plainName;

  final String code;
  final bool prePrinted;

  const CustomerOption({
    required this.id,
    required this.name,
    required this.plainName,
    required this.code,
    this.prePrinted = false,
  });
}
