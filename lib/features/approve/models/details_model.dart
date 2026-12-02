class DetailModel {
  final String? status;
  final String? message;
  final JobSheetDetailsData data;

  const DetailModel({
    this.status,
    this.message,
    required this.data,
  });

  factory DetailModel.fromJson(Map<String, dynamic> json) {
    dynamic innerData = json['data'];
    if (innerData is Map && innerData['data'] is Map) {
      innerData = innerData['data'];
    }
    return DetailModel(
      status: json['status']?.toString(),
      message: json['message']?.toString(),
      data: JobSheetDetailsData.fromJson(
        innerData is Map ? Map<String, dynamic>.from(innerData) : {},
      ),
    );
  }
}

class JobSheetDetailsData {
  final List<MaterialRequirement> materialRequirements;

  const JobSheetDetailsData({
    required this.materialRequirements,
  });

  factory JobSheetDetailsData.fromJson(Map<dynamic, dynamic> json) {
    final list = json['materialRequirements'] as List? ?? [];
    return JobSheetDetailsData(
      materialRequirements: list.map((i) {
        if (i is Map<String, dynamic>) {
          return MaterialRequirement.fromJson(i);
        }
        if (i is Map) {
          return MaterialRequirement.fromJson(Map<String, dynamic>.from(i));
        }
        return const MaterialRequirement();
      }).toList(),
    );
  }
}

class MaterialRequirement {
  final String? id;
  final double? requiredQty;
  final double? availableQty;
  final Item? item;

  const MaterialRequirement({
    this.id,
    this.requiredQty,
    this.availableQty,
    this.item,
  });

  factory MaterialRequirement.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic val) {
      if (val == null) return null;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString());
    }

    Item? parseItem(dynamic val) {
      if (val == null) return null;
      if (val is Map<String, dynamic>) return Item.fromJson(val);
      if (val is Map) return Item.fromJson(Map<String, dynamic>.from(val));
      return null;
    }

    return MaterialRequirement(
      id: json['id']?.toString(),
      requiredQty: parseDouble(json['requiredQty'] ?? json['requestedQty']),
      availableQty: parseDouble(json['availableQty'] ?? 0),
      item: parseItem(json['item']),
    );
  }
}

class Item {
  final String? nameCode;

  const Item({this.nameCode});

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      nameCode: json['nameCode']?.toString(),
    );
  }
}
