class AiDocumentTypes {
  static const String checkDuplicateImage = 'Check Duplicate Image';
  static const String classifyDocument = 'Classify Document';
  static const String extractDocumentDetail = 'Extract Document Detail';
  static const String containerNumber = 'Container Number';
  static const String extractCnDetails = 'Extract CN Details';
  static const String extractContractClauses = 'Extract Contract Clauses';
  static const String personWithLogo = 'Person With Logo';
  static const String tyreNumber = 'Tyre Number';
  static const String recognizeLicensePlate = 'Recognize License Plate';
  static const String validateNumberPlateWithHumanDetect = 'Validate Number Plate With Human Detect';
}

class DuplicateCheckResult {
  final bool isSuccess;
  final bool isDuplicate;
  final String message;

  const DuplicateCheckResult({
    required this.isSuccess,
    required this.isDuplicate,
    required this.message,
  });
}

class ClassifyDocumentResult {
  final bool isSuccess;
  final bool detected;
  final String message;

  const ClassifyDocumentResult({
    required this.isSuccess,
    required this.detected,
    required this.message,
  });
}

class SimpleAiResult {
  final bool isSuccess;
  final String message;
  final Map<String, dynamic>? rawData;

  const SimpleAiResult({
    required this.isSuccess,
    required this.message,
    this.rawData,
  });
}

class FreightDetails {
  final String grossFreight;
  final String cgst;
  final String sgst;
  final String igst;
  final String totalAmount;

  const FreightDetails({
    required this.grossFreight,
    required this.cgst,
    required this.sgst,
    required this.igst,
    required this.totalAmount,
  });

  factory FreightDetails.fromJson(Map<String, dynamic> json) {
    return FreightDetails(
      grossFreight: json['gross_freight']?.toString() ?? '',
      cgst: json['cgst']?.toString() ?? '',
      sgst: json['sgst']?.toString() ?? '',
      igst: json['igst']?.toString() ?? '',
      totalAmount: json['total_amount']?.toString() ?? '',
    );
  }
}

class ExtractedDocumentDetail {
  final String addressOfBookingOffice;
  final String addressOfDeliveryOffice;
  final String consignmentNote;
  final String date;
  final String time;
  final String consignorName;
  final String consignorAddress;
  final String consignorPhone;
  final String consignorGstNo;
  final String consigneeName;
  final String consigneeAddress;
  final String consigneePhone;
  final String consigneeGstNo;
  final String nos;
  final String totalPackages;
  final String fromCity;
  final String toCity;
  final FreightDetails? freightDetails;
  final String methodOfPkg;
  final String length;
  final String breadth;
  final String height;
  final String totalCft;
  final String valueOfGoods;
  final String toBillingParty;
  final String vehicleNo;
  final String cubeNo;
  final String actualWtOfGoods;
  final String chargeableWtOfGoods;
  final String godownDelivery;
  final String doorDelivery;
  final String unloadingByParty;
  final String unloadingByCarrier;
  final String? imagePath;
  final String? imageUrl;

  const ExtractedDocumentDetail({
    required this.addressOfBookingOffice,
    required this.addressOfDeliveryOffice,
    required this.consignmentNote,
    required this.date,
    required this.time,
    required this.consignorName,
    required this.consignorAddress,
    required this.consignorPhone,
    required this.consignorGstNo,
    required this.consigneeName,
    required this.consigneeAddress,
    required this.consigneePhone,
    required this.consigneeGstNo,
    required this.nos,
    required this.totalPackages,
    required this.fromCity,
    required this.toCity,
    this.freightDetails,
    required this.methodOfPkg,
    required this.length,
    required this.breadth,
    required this.height,
    required this.totalCft,
    required this.valueOfGoods,
    required this.toBillingParty,
    required this.vehicleNo,
    required this.cubeNo,
    required this.actualWtOfGoods,
    required this.chargeableWtOfGoods,
    required this.godownDelivery,
    required this.doorDelivery,
    required this.unloadingByParty,
    required this.unloadingByCarrier,
    this.imagePath,
    this.imageUrl,
  });

  factory ExtractedDocumentDetail.fromJson(Map<String, dynamic> json) {
    final freightRaw = json['freight_details'];
    FreightDetails? fd;
    if (freightRaw is Map) {
      fd = FreightDetails.fromJson(Map<String, dynamic>.from(freightRaw));
    }

    return ExtractedDocumentDetail(
      addressOfBookingOffice: json['address_of_booking_office']?.toString() ?? '',
      addressOfDeliveryOffice: json['address_of_delivery_office']?.toString() ?? '',
      consignmentNote: json['consignment_note']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
      consignorName: json['consignor_name']?.toString() ?? '',
      consignorAddress: json['consignor_address']?.toString() ?? '',
      consignorPhone: json['consignor_phone']?.toString() ?? '',
      consignorGstNo: json['consignor_gst_no']?.toString() ?? '',
      consigneeName: json['consignee_name']?.toString() ?? '',
      consigneeAddress: json['consignee_address']?.toString() ?? '',
      consigneePhone: json['consignee_phone']?.toString() ?? '',
      consigneeGstNo: json['consignee_gst_no']?.toString() ?? '',
      nos: json['nos']?.toString() ?? '',
      totalPackages: json['total_packages']?.toString() ?? '',
      fromCity: json['from_city']?.toString() ?? '',
      toCity: json['to_city']?.toString() ?? '',
      freightDetails: fd,
      methodOfPkg: json['method_of_pkg']?.toString() ?? '',
      length: json['length']?.toString() ?? '',
      breadth: json['breadth']?.toString() ?? '',
      height: json['height']?.toString() ?? '',
      totalCft: json['total_cft']?.toString() ?? '',
      valueOfGoods: json['value_of_goods']?.toString() ?? '',
      toBillingParty: json['to_billing_party']?.toString() ?? '',
      vehicleNo: json['vehicle_no']?.toString() ?? '',
      cubeNo: json['cube_no']?.toString() ?? '',
      actualWtOfGoods: json['actual_wt_of_goods']?.toString() ?? '',
      chargeableWtOfGoods: json['chargeable_wt_of_goods']?.toString() ?? '',
      godownDelivery: json['godown_delivery']?.toString() ?? '',
      doorDelivery: json['door_delivery']?.toString() ?? '',
      unloadingByParty: json['unloading_by_party']?.toString() ?? '',
      unloadingByCarrier: json['unloading_by_carrier']?.toString() ?? '',
      imagePath: json['imagePath']?.toString(),
      imageUrl: json['imageUrl']?.toString(),
    );
  }
}
