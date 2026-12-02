import 'package:get/get.dart';
import 'package:transportation/core/models/user_data.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import '../repositories/bid_pending_repository.dart';

enum BidListFilter { pending, responded, all }

class BidSupplierStatus {
  final String? codeValue;

  const BidSupplierStatus({this.codeValue});

  factory BidSupplierStatus.fromJson(Map<String, dynamic> json) {
    return BidSupplierStatus(codeValue: json['codeValue']?.toString());
  }
}

class BidSupplier {
  final String? id;
  final String? statusId;
  final BidSupplierStatus? status;
  final String? supplierStatus;
  final String? statusString;

  const BidSupplier({
    this.id,
    this.statusId,
    this.status,
    this.supplierStatus,
    this.statusString,
  });

  factory BidSupplier.fromJson(Map<String, dynamic> json) {
    return BidSupplier(
      id: json['id']?.toString(),
      statusId: json['statusId']?.toString(),
      status: json['status'] is Map
          ? BidSupplierStatus.fromJson(Map<String, dynamic>.from(json['status']))
          : null,
      supplierStatus: json['supplierStatus']?.toString(),
      statusString: json['status'] is String ? json['status'] as String : null,
    );
  }
}

class BidListItem {
  final String id;
  final String? bidNumber;
  final String? bidType;
  final String? tripNumber;
  final String? rfqNumber;
  final num? askingPrice;
  final String? bidDate;
  final String? createdAt;
  final String? lastResponseDate;
  final String? status;
  final List<BidSupplier> bidSuppliers;
  final String? source;
  final String? destination;
  final String? startDate;
  final String? endDate;
  final String? mode;
  final String? vehicleType;
  final String? legBehavior;
  final String? totalWeight;
  final String? totalVolume;
  final String? customerRemark;
  final String? distance;
  final String? route;
  final bool? interested;
  final String? supplierStatus;

  const BidListItem({
    required this.id,
    this.bidNumber,
    this.bidType,
    this.tripNumber,
    this.rfqNumber,
    this.askingPrice,
    this.bidDate,
    this.createdAt,
    this.lastResponseDate,
    this.status,
    this.bidSuppliers = const [],
    this.source,
    this.destination,
    this.startDate,
    this.endDate,
    this.mode,
    this.vehicleType,
    this.legBehavior,
    this.totalWeight,
    this.totalVolume,
    this.customerRemark,
    this.distance,
    this.route,
    this.interested,
    this.supplierStatus,
  });

  static String? _readString(dynamic value) {
    if (value == null) return null;
    final s = value.toString().trim();
    if (s.isEmpty || s.toLowerCase() == 'null') return null;
    return s;
  }

  static dynamic _readPath(Map<String, dynamic> root, List<String> path) {
    dynamic cur = root;
    for (final key in path) {
      if (cur is Map<String, dynamic>) {
        cur = cur[key];
      } else if (cur is Map) {
        cur = cur[key];
      } else {
        return null;
      }
    }
    return cur;
  }

  static String? _readFirstStringFromPaths(
    Map<String, dynamic> root,
    List<List<String>> paths,
  ) {
    for (final path in paths) {
      final v = _readPath(root, path);
      final s = _readString(v);
      if (s != null) return s;
    }
    return null;
  }

  factory BidListItem.fromJson(Map<String, dynamic> json) {
    final suppliersRaw = json['bidSuppliers'];
    final suppliers = (suppliersRaw is List)
        ? suppliersRaw
            .whereType<Map>()
            .map((e) => BidSupplier.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <BidSupplier>[];

    final rfqRaw = json['rfq'];
    final rfq = rfqRaw is Map ? Map<String, dynamic>.from(rfqRaw) : null;

    final headerRaw = json['header'];
    final header = headerRaw is Map ? Map<String, dynamic>.from(headerRaw) : null;

    String? readField(List<List<String>> paths) {
      if (rfq != null) {
        final v = _readFirstStringFromPaths(rfq, paths);
        if (v != null) return v;
      }
      if (header != null) {
        final v = _readFirstStringFromPaths(header, paths);
        if (v != null) return v;
      }
      final v = _readFirstStringFromPaths(json, paths);
      if (v != null) return v;
      return null;
    }

    return BidListItem(
      id: json['id']?.toString() ?? '',
      bidNumber: json['bidNumber']?.toString(),
      bidType: json['bidType']?.toString(),
      tripNumber: json['tripNumber']?.toString(),
      rfqNumber: json['rfqNumber']?.toString(),
      askingPrice: json['askingPrice'] is num
          ? json['askingPrice'] as num
          : num.tryParse(json['askingPrice']?.toString() ?? ''),
      bidDate: json['bidDate']?.toString(),
      createdAt: json['createdAt']?.toString(),
      lastResponseDate: json['lastResponseDate']?.toString(),
      status: json['status']?.toString(),
      bidSuppliers: suppliers,
      source: readField(const [
        ['source'],
        ['origin'],
        ['from'],
        ['sourceName'],
        ['originName'],
        ['fromLocation'],
        ['sourceLocation'],
        ['source', 'name'],
        ['source', 'nameCode'],
        ['origin', 'name'],
        ['origin', 'nameCode'],
      ]),
      destination: readField(const [
        ['destination'],
        ['to'],
        ['destinationName'],
        ['toLocation'],
        ['destinationLocation'],
        ['destination', 'name'],
        ['destination', 'nameCode'],
        ['to', 'name'],
        ['to', 'nameCode'],
      ]),
      startDate: readField(const [
        ['startDate'],
        ['start_date'],
        ['fromDate'],
        ['pickupDate'],
        ['pickup_date'],
      ]),
      endDate: readField(const [
        ['endDate'],
        ['end_date'],
        ['toDate'],
        ['deliveryDate'],
        ['delivery_date'],
      ]),
      mode: readField(const [
        ['mode'],
        ['transportMode'],
        ['transport_mode'],
      ]),
      vehicleType: readField(const [
        ['vehicleType'],
        ['vehicle_type'],
        ['vehicleTypeName'],
        ['vehicleType', 'name'],
        ['vehicleType', 'nameCode'],
      ]),
      legBehavior: readField(const [
        ['legBehavior'],
        ['leg_behavior'],
        ['behavior'],
        ['legBehaviour'],
        ['leg_behaviour'],
      ]),
      totalWeight: readField(const [
        ['totalWeight'],
        ['total_weight'],
        ['weight'],
        ['totalGrossWeight'],
      ]),
      totalVolume: readField(const [
        ['totalVolume'],
        ['total_volume'],
        ['volume'],
        ['totalCft'],
      ]),
      customerRemark: readField(const [
        ['customerRemark'],
        ['customer_remark'],
        ['remark'],
        ['remarks'],
      ]),
      distance: readField(const [
        ['distance'],
        ['routeKm'],
      ]),
      route: readField(const [
        ['route'],
        ['routeName'],
      ]),
      interested: json['interested'] is bool
          ? json['interested'] as bool
          : (json['interested']?.toString().toLowerCase() == 'true'),
      supplierStatus: json['supplierStatus']?.toString(),
    );
  }

  String get supplierCodeValue {
    for (final s in bidSuppliers) {
      final v = s.supplierStatus ?? s.statusString ?? s.status?.codeValue;
      if (v != null && v.trim().isNotEmpty) return v.trim();
    }
    return '';
  }

  String get displayStatus {
    if (supplierStatus != null && supplierStatus!.isNotEmpty) {
      return supplierStatus!;
    }
    if (interested == true) {
      return 'Interested';
    }
    if (supplierCodeValue.isNotEmpty) {
      return supplierCodeValue;
    }
    if (status != null && status!.isNotEmpty) {
      return status!;
    }
    return 'Created';
  }
}

class BidPendingController extends GetxController {
  final BidPendingRepository _repository;

  BidPendingController({BidPendingRepository? repository})
      : _repository = repository ??
            (Get.isRegistered<BidPendingRepository>()
                ? Get.find<BidPendingRepository>()
                : Get.put(BidPendingRepository()));

  final RxList<BidListItem> bids = <BidListItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxInt totalRecords = 0.obs;

  final RxString query = ''.obs;
  final Rx<BidListFilter> filter = BidListFilter.pending.obs;

  final RxInt page = 1.obs;
  final RxInt limit = 25.obs;

  // Sorting & Filtering
  final RxString sortBy = 'tripNumber'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  String _vendorId = '';

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    final userData = await StorageHelper.getUserData();
    _vendorId = _readVendorId(userData);
    await fetchBids(resetPage: true);
  }

  String _readVendorId(UserData? userData) {
    final id = userData?.vendorId?.toString().trim();
    if (id == null) return '';
    return id;
  }

  void setFilter(BidListFilter next) {
    if (next == filter.value) return;
    filter.value = next;
    fetchBids(resetPage: true);
  }

  void applySorting(String field, String order) {
    sortBy.value = field;
    sortOrder.value = order;
    fetchBids(resetPage: true);
  }

  void resetSorting() {
    sortBy.value = 'tripNumber';
    sortOrder.value = 'desc';
    fetchBids(resetPage: true);
  }

  void applyDynamicFilters(Map<String, dynamic> filters) {
    activeFilters.assignAll(filters);
    fetchBids(resetPage: true);
  }

  void resetFilters() {
    activeFilters.clear();
    fetchBids(resetPage: true);
  }

  Future<void> fetchBids({bool resetPage = false}) async {
    if (isLoading.value) return;
    if (resetPage) page.value = 1;

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _repository.listBids(
        page: page.value,
        limit: limit.value,
        sortBy: sortBy.value,
        sortOrder: sortOrder.value,
        vendorId: _vendorId,
        responded: filter.value != BidListFilter.all ? filter.value == BidListFilter.responded : null,
        activeFilters: activeFilters,
      );

      if (response != null && response['status'] == 'success') {
        final dataObj = response['data'];
        if (dataObj is Map) {
          totalRecords.value =
              int.tryParse(dataObj['totalRecords']?.toString() ?? '') ?? 0;
          final listRaw = dataObj['data'];
          if (listRaw is List) {
            bids.assignAll(
              listRaw
                  .whereType<Map>()
                  .map((e) => BidListItem.fromJson(Map<String, dynamic>.from(e)))
                  .where((e) => e.id.trim().isNotEmpty)
                  .toList(),
            );
            return;
          }
        }
        bids.clear();
        return;
      }

      final msg = response?['message']?.toString() ?? 'Failed to load bids';
      errorMessage.value = msg;
      bids.clear();
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception:', '').trim();
      bids.clear();
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> submitResponse({
    required BidListItem item,
    required bool interested,
    required String remark,
    // VEHICLE fields
    String? price,
    String? vehicleNumber,
    String? driverName,
    String? driverCode,
    String? driverContact,
    // EQUIPMENT fields
    List<Map<String, dynamic>>? equipmentResponse,
    // HANDLER fields
    List<Map<String, dynamic>>? handlerResponse,
  }) async {
    final id = item.id.isNotEmpty ? item.id : item.bidNumber ?? '';
    if (id.isEmpty) return 'Invalid bid ID';

    try {
      final type = (item.bidType ?? '').toUpperCase();
      final body = <String, dynamic>{
        'interested': interested,
      };

      if (interested) {
        if (type == 'VEHICLE') {
          final p = num.tryParse(price ?? '');
          if (p != null) body['price'] = p;
          body['remarks'] = remark;
          body['vehicleNumber'] = vehicleNumber ?? '';
          body['driverName'] = driverName ?? '';
          body['driverContact'] = driverContact ?? '';
          body['driverCode'] = driverCode ?? '';
        } else if (type == 'EQUIPMENT') {
          body['remark'] = remark;
          body['response'] = equipmentResponse ?? [];
        } else if (type == 'HANDLER') {
          body['remark'] = remark;
          body['response'] = handlerResponse ?? [];
        } else {
          body['remark'] = remark;
        }
      } else {
        body['remark'] = remark;
      }

      final response = await _repository.updateSupplierResponse(bidId: id, body: body);

      if (response != null && response['status'] == 'success') {
        return null; // success
      }

      return response?['message']?.toString() ?? 'Failed to submit response';
    } catch (e) {
      return e.toString().replaceAll('Exception:', '').trim();
    }
  }

  Future<String?> markAsInterested(BidListItem item) async {
    final id = item.id.isNotEmpty ? item.id : item.bidNumber ?? '';
    if (id.isEmpty) return 'Invalid bid ID';

    try {
      final body = <String, dynamic>{
        'interested': true,
      };

      final response = await _repository.updateSupplierResponse(bidId: id, body: body);

      if (response != null && response['status'] == 'success') {
        await fetchBids(resetPage: false);
        return null; // success
      }

      return response?['message']?.toString() ?? 'Failed to record response';
    } catch (e) {
      return e.toString().replaceAll('Exception:', '').trim();
    }
  }

  Future<Map<String, dynamic>?> fetchBidDetails(BidListItem item) async {
    final id = item.id.isNotEmpty ? item.id : item.bidNumber ?? '';
    if (id.isEmpty) return null;

    try {
      return await _repository.fetchBidDetails(bidId: id, vendorId: _vendorId);
    } catch (_) {
      return null;
    }
  }
}
