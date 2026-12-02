class EntityItemModel {
  final String id;
  final String code;
  final String name;
  final String displayName;
  final String entityType; // 'DRIVER', 'VENDOR', 'EMPLOYEE'
  final bool isExternal;
  final bool? faceRegistered;

  EntityItemModel({
    required this.id,
    required this.code,
    required this.name,
    required this.displayName,
    required this.entityType,
    required this.isExternal,
    this.faceRegistered,
  });

  factory EntityItemModel.fromDriverJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    final code = json['code']?.toString() ?? '';
    final name = json['name']?.toString() ?? '';
    final nameCode = json['nameCode']?.toString() ?? (name.isNotEmpty && code.isNotEmpty ? '$name ($code)' : name);
    final isExt = json['isExternal'] == true ||
        json['isExternal'] == 1 ||
        json['isExternal']?.toString().toLowerCase() == 'true' ||
        json['driverType']?.toString().toUpperCase() == 'EXTERNAL' ||
        json['type']?.toString().toUpperCase() == 'EXTERNAL';

    return EntityItemModel(
      id: id,
      code: code,
      name: name,
      displayName: nameCode,
      entityType: 'DRIVER',
      isExternal: isExt,
      faceRegistered: json['faceRegistered'] == true,
    );
  }

  factory EntityItemModel.fromVendorJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    final code = json['code']?.toString() ?? json['vendorCode']?.toString() ?? '';
    final name = json['name']?.toString() ?? json['vendorName']?.toString() ?? '';
    final nameCode = json['nameCode']?.toString() ?? (name.isNotEmpty && code.isNotEmpty ? '$name ($code)' : name);

    return EntityItemModel(
      id: id,
      code: code,
      name: name,
      displayName: nameCode.isNotEmpty ? nameCode : (name.isNotEmpty ? name : id),
      entityType: 'VENDOR',
      isExternal: true,
      faceRegistered: json['faceRegistered'] == true,
    );
  }

  factory EntityItemModel.fromEmployeeJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    final code = json['code']?.toString() ?? json['empCode']?.toString() ?? '';
    final name = json['name']?.toString() ?? json['empName']?.toString() ?? '';
    final nameCode = json['nameCode']?.toString() ?? (name.isNotEmpty && code.isNotEmpty ? '$name ($code)' : name);

    return EntityItemModel(
      id: id,
      code: code,
      name: name,
      displayName: nameCode.isNotEmpty ? nameCode : (name.isNotEmpty ? name : id),
      entityType: 'EMPLOYEE',
      isExternal: false,
      faceRegistered: json['faceRegistered'] == true,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EntityItemModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          entityType == other.entityType;

  @override
  int get hashCode => id.hashCode ^ entityType.hashCode;
}
