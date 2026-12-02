/// Payload model for create / update GC (CN) API calls.
///
/// [toMap] returns a clean map — null, empty-string, and empty-list fields
/// are omitted automatically, matching the server's expectations.
class GcPayload {
  final bool submit;
  final String? bookingRequestId;
  final String? gcTypeId;
  final String customerId;
  final String customerCode;
  final String customerName;
  final String? customerContractId;
  final String transportServiceTypeId;
  final String? vehicleTypeId;
  final List<String> transportSubService;
  final String? gcDate;
  final String consignorId;
  final String consignorName;
  final String consignorCode;
  final String consignorAddress;
  final String consigneeId;
  final String consigneeName;
  final String consigneeCode;
  final String consigneeAddress;
  final String consigneeEmail;
  final String consigneeMobile;
  final String? bookingBranchId;
  final String? servingBranchId;
  final String? deliveryBranchId;
  final String? pickupDateTime;
  final String? rdd;
  final String? edd;
  final bool dropByConsignor;
  final bool pickupByConsignee;
  final num? loadWeight;
  final String? loadWeightUom;
  final String? riskCoverId;
  final num? riskCoverAmount;
  final String remarks;
  final List<dynamic> bookingService;
  final List<dynamic> bookingJobs;
  final List<dynamic> charges;
  final List<dynamic> articles;
  final List<dynamic> instructions;
  final List<dynamic> shipmentDetails;
  final List<dynamic> invoices;
  final String? serviceNetworkId;
  final num? totalDistance;
  final String? customerRef;
  final String? bookingRequestDate;
  final String? billingPartyId;
  final String? billingPartyName;

  final num? totalWeight;
  final num? totalVolume;
  final num? totalPackages;
  final String? gcStatusId;
  final String? gcNumber;

  const GcPayload({
    required this.submit,
    this.gcTypeId,
    required this.customerId,
    required this.customerCode,
    required this.customerName,
    required this.transportServiceTypeId,
    required this.transportSubService,
    this.gcDate,
    required this.consignorId,
    required this.consignorName,
    required this.consignorCode,
    required this.consignorAddress,
    required this.consigneeId,
    required this.consigneeName,
    required this.consigneeCode,
    required this.consigneeAddress,
    required this.consigneeEmail,
    required this.consigneeMobile,
    required this.dropByConsignor,
    required this.pickupByConsignee,
    required this.remarks,
    required this.bookingService,
    required this.bookingJobs,
    required this.charges,
    required this.articles,
    required this.instructions,
    required this.shipmentDetails,
    required this.invoices,
    this.bookingRequestId,
    this.customerContractId,
    this.vehicleTypeId,
    this.bookingBranchId,
    this.servingBranchId,
    this.deliveryBranchId,
    this.pickupDateTime,
    this.rdd,
    this.edd,
    this.loadWeight,
    this.loadWeightUom,
    this.riskCoverId,
    this.riskCoverAmount,
    this.serviceNetworkId,
    this.totalDistance,
    this.customerRef,
    this.bookingRequestDate,
    this.billingPartyId,
    this.billingPartyName,
    this.totalWeight,
    this.totalVolume,
    this.totalPackages,
    this.gcStatusId,
    this.gcNumber,
  });

  Map<String, dynamic> toMap() => {
    if (_notEmpty(bookingRequestId)) "bookingRequestId": bookingRequestId,
    "submit": submit,
    if (_notEmpty(gcTypeId)) "gcTypeId": gcTypeId,
    if (_notEmpty(customerId)) "customerId": customerId,
    if (_notEmpty(customerCode)) "customerCode": customerCode,
    if (_notEmpty(customerName)) "customerName": customerName,
    if (_notEmpty(customerContractId))
      "customerContractId": customerContractId,
    if (_notEmpty(transportServiceTypeId))
      "transportServiceTypeId": transportServiceTypeId,
    if (_notEmpty(vehicleTypeId)) "vehicleTypeId": vehicleTypeId,
    if (transportSubService.isNotEmpty)
      "transportSubService": transportSubService,
    if (_notEmpty(gcDate)) "gcDate": gcDate,
    if (_notEmpty(consignorId)) "consignorId": consignorId,
    if (_notEmpty(consignorName)) "consignorName": consignorName,
    if (_notEmpty(consignorCode)) "consignorCode": consignorCode,
    if (_notEmpty(consignorAddress)) "consignorAddress": consignorAddress,
    if (_notEmpty(consigneeId)) "consigneeId": consigneeId,
    if (_notEmpty(consigneeName)) "consigneeName": consigneeName,
    if (_notEmpty(consigneeCode)) "consigneeCode": consigneeCode,
    if (_notEmpty(consigneeAddress)) "consigneeAddress": consigneeAddress,
    if (_notEmpty(consigneeEmail)) "consigneeEmail": consigneeEmail,
    if (_notEmpty(consigneeMobile)) "consigneeMobile": consigneeMobile,
    if (_notEmpty(bookingBranchId)) "bookingBranchId": bookingBranchId,
    if (_notEmpty(servingBranchId)) "servingBranchId": servingBranchId,
    if (_notEmpty(deliveryBranchId)) "deliveryBranchId": deliveryBranchId,
    if (_notEmpty(pickupDateTime)) "pickupDateTime": pickupDateTime,
    if (rdd != null) "rdd": rdd,
    if (edd != null) "edd": edd,
    "dropByConsignor": dropByConsignor,
    "pickupByConsignee": pickupByConsignee,
    if (loadWeight != null) "loadWeight": loadWeight,
    if (_notEmpty(loadWeightUom)) "loadWeightUom": loadWeightUom,
    if (_notEmpty(riskCoverId)) "riskCoverId": riskCoverId,
    if (riskCoverAmount != null) "riskCoverAmount": riskCoverAmount,
    if (_notEmpty(remarks)) "remarks": remarks,
    if (bookingService.isNotEmpty) "BookingService": bookingService,
    if (bookingJobs.isNotEmpty) "bookingJobs": bookingJobs,
    "totalWeight": totalWeight ?? 0,
    "totalVolume": totalVolume ?? 0,
    "totalPackages": totalPackages ?? 0,
    if (_notEmpty(serviceNetworkId)) "serviceNetworkId": serviceNetworkId,
    if (totalDistance != null) "totalDistance": totalDistance,
    if (charges.isNotEmpty) "Charge": charges,
    if (articles.isNotEmpty) "articles": articles,
    "instructions": instructions,
    "shipmentDetails": shipmentDetails,
    "invoice": invoices,
    if (_notEmpty(customerRef)) "customerPRRef": customerRef,
    if (_notEmpty(bookingRequestDate)) "brDateTime": bookingRequestDate,
    if (_notEmpty(billingPartyId)) "billingPartyId": billingPartyId,
    if (_notEmpty(gcStatusId)) "gcStatusId": gcStatusId,
    if (_notEmpty(gcNumber)) "gcNumber": gcNumber,
  };

  static bool _notEmpty(String? v) => v != null && v.trim().isNotEmpty;
}