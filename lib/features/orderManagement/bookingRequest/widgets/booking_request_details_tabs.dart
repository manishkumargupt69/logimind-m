import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/utils/formatting_utils.dart';
import 'package:transportation/core/widgets/cards/common_card.dart';
import 'package:transportation/core/widgets/cards/common_item_card.dart';
import 'package:transportation/core/widgets/dialogs/common_details_dialog.dart';
import 'package:transportation/features/orderManagement/bookingRequest/models/booking_request_model.dart';
import 'package:transportation/features/orderManagement/cnManagement/filter/cn_filter.dart';

// ---------------------------------------------------------------------------
// Shared Extraction & Formatting Helpers
// ---------------------------------------------------------------------------

String _str(dynamic v) {
  if (v == null) return '';
  final s = v.toString().trim();
  return s == 'null' ? '' : s;
}

double _toDouble(dynamic v) {
  if (v == null) return 0.0;
  if (v is num) return v.toDouble();
  final clean = v.toString().replaceAll(',', '').trim();
  return double.tryParse(clean) ?? 0.0;
}

String _nestedName(
  dynamic obj, [
  List<String> keys = const [
    'nameCode',
    'name',
    'codeValue',
    'vehicleType',
    'branchName',
    'label',
    'value',
  ],
]) {
  if (obj == null) return '';
  if (obj is String) return obj.trim();
  if (obj is Map) {
    for (final k in keys) {
      final v = obj[k];
      if (v != null && v.toString().trim().isNotEmpty && v.toString().trim() != 'null') {
        return v.toString().trim();
      }
    }
    if (obj['serviceName'] is Map) {
      return _nestedName(obj['serviceName'], keys);
    }
  }
  return '';
}

String _formatDateOnly(dynamic raw) {
  final dt = FormattingUtils.parseDateTime(raw);
  if (dt == null) return _str(raw);
  return DateFormat('dd-MMM-yyyy').format(dt);
}

String _formatDateTimeValue(dynamic raw) {
  final formatted = FormattingUtils.formatDateTime(raw);
  if (formatted.isNotEmpty) return formatted;
  return _str(raw);
}

String _formatMoney(dynamic raw, {bool alwaysDecimals = false}) {
  if (raw == null || raw.toString().trim().isEmpty || raw.toString().trim() == 'null') {
    return alwaysDecimals ? '₹0.00' : '₹0';
  }
  final d = _toDouble(raw);
  if (alwaysDecimals) return '₹${d.toStringAsFixed(2)}';
  if (d == d.roundToDouble()) return '₹${d.toInt()}';
  return '₹${d.toStringAsFixed(2)}';
}

List<Map<String, dynamic>> extractBookingArticles(
  Map<String, dynamic> data,
  BookingRequestModel? model,
) {
  final raw = data['articles'];
  if (raw is List && raw.isNotEmpty) {
    return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }
  if (model != null && model.articles.isNotEmpty) {
    return model.articles.map((a) {
      return <String, dynamic>{
        'articleName': a.articleName ?? a.displayName,
        'quantity': a.quantity ?? 0,
        'unitPrice': a.unitPrice ?? 0,
        'totalPrice': a.totalPrice,
        'item': a.item,
      };
    }).toList();
  }
  return const [];
}

List<Map<String, dynamic>> extractBookingShipments(
  Map<String, dynamic> data,
  BookingRequestModel? model,
) {
  final raw = data['shipmentDetails'] ?? data['shipments'];
  if (raw is List && raw.isNotEmpty) {
    return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }
  if (model != null && model.shipmentDetails.isNotEmpty) {
    return model.shipmentDetails.map((s) {
      return <String, dynamic>{
        'ghuName': s.ghuName ?? '',
        'ghuDescription': s.ghuDescription ?? '',
        'quantity': s.quantity ?? 0,
        'weight': s.weight ?? 0,
        'goodsValue': s.goodsValue ?? 0,
      };
    }).toList();
  }
  return const [];
}

List<Map<String, dynamic>> extractBookingCharges(
  Map<String, dynamic> data,
  BookingRequestModel? model,
) {
  final raw = data['Charge'] ?? data['charges'];
  if (raw is List && raw.isNotEmpty) {
    return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }
  if (model != null && model.charges.isNotEmpty) {
    return model.charges.map((c) {
      return <String, dynamic>{
        'chargeName': c.chargeName ?? c.displayName,
        'chargeRate': c.chargeRate,
        'chargeValue': c.chargeValue,
        'taxValue': c.taxValue,
        'taxRate': c.taxRate,
        'totalAmount': c.totalAmount,
        'chargeType': c.chargeType,
        'isAutoPopulated': c.isAutoPopulated,
      };
    }).toList();
  }
  return const [];
}

List<Map<String, dynamic>> extractBookingJobs(Map<String, dynamic> data) {
  final raw = data['bookingJobs'];
  if (raw is List) {
    return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }
  return const [];
}

List<Map<String, dynamic>> extractBookingCns(
  Map<String, dynamic> data,
  BookingRequestModel? model,
) {
  final result = <Map<String, dynamic>>[];
  final seen = <String>{};
  final bookingNo = (data['bookingNo']?.toString() ?? model?.bookingNo ?? '').trim();

  void addItem(String id, String number, [Map<String, dynamic>? extra]) {
    final cleanId = id.trim();
    final cleanNum = number.trim();
    if (cleanId.isEmpty && cleanNum.isEmpty) return;
    if (cleanNum.toUpperCase().startsWith('BR') || (bookingNo.isNotEmpty && cleanNum == bookingNo)) {
      return;
    }
    final key = cleanId.isNotEmpty ? cleanId : cleanNum;
    if (seen.add(key)) {
      result.add({
        'id': cleanId,
        'number': cleanNum.isNotEmpty ? cleanNum : cleanId,
        if (extra != null) ...extra,
      });
    }
  }

  for (final listKey in ['gcs', 'goodsConsignments']) {
    final list = data[listKey];
    if (list is List) {
      for (final item in list) {
        if (item is Map) {
          final m = Map<String, dynamic>.from(item);
          addItem(
            _str(m['id'] ?? m['gcId']),
            _str(m['gcNumber'] ?? m['number'] ?? m['name']),
            m,
          );
        }
      }
    }
  }

  if (data['gc'] is Map) {
    final m = Map<String, dynamic>.from(data['gc'] as Map);
    addItem(
      _str(m['id'] ?? m['gcId']),
      _str(m['gcNumber'] ?? m['number']),
      m,
    );
  }

  final isGcGenerated = data['isGCGenerated'] == true || (model?.isGCGenerated ?? false);
  final fallbackGc = _str(data['gcNumber'] ?? model?.gcNumber);
  if (isGcGenerated && result.isEmpty && fallbackGc.isNotEmpty && !fallbackGc.toUpperCase().startsWith('BR')) {
    addItem(_str(data['gcId']), fallbackGc);
  }

  return result;
}

// ---------------------------------------------------------------------------
// Shared Read-Only UI Building Blocks (matching Edit Booking Form styling)
// ---------------------------------------------------------------------------

class _FormReadOnlyField extends StatelessWidget {
  final String label;
  final String value;
  final Widget? suffixIcon;
  final bool multiline;

  const _FormReadOnlyField({
    required this.label,
    required this.value,
    this.suffixIcon,
    this.multiline = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final display = value.trim();
    final hasVal = display.isNotEmpty && display != '—';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 10,
            letterSpacing: 1.1,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          constraints: BoxConstraints(minHeight: multiline ? 54 : 40),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            crossAxisAlignment:
                multiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  hasVal ? display : '-',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: hasVal ? theme.colorScheme.onSurface : Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                    fontSize: 13.5,
                    height: 1.35,
                  ),
                ),
              ),
              if (suffixIcon != null) ...[
                const SizedBox(width: 8),
                suffixIcon!,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _FormReadOnlyChipsField extends StatelessWidget {
  final String label;
  final List<String> chips;

  const _FormReadOnlyChipsField({
    required this.label,
    required this.chips,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 10,
            letterSpacing: 1.1,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: chips.isEmpty
              ? Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '-',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
              : Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: chips.map((c) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        c,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF334155),
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }
}

bool _lastPickupByConsignee = false;

class _ReadOnlyFlagTile extends StatelessWidget {
  final String label;
  final bool value;
  bool get effectiveValue => label == 'Consignee Pickup' ? _lastPickupByConsignee : value;

  const _ReadOnlyFlagTile({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: effectiveValue
              ? theme.colorScheme.primary.withValues(alpha: 0.45)
              : Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          Icon(
            effectiveValue ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            size: 18,
            color: effectiveValue ? theme.colorScheme.primary : Colors.grey.shade400,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  effectiveValue ? 'Yes' : 'No',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: effectiveValue ? const Color(0xFF0F172A) : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildEmptyStateCard(
  BuildContext context, {
  required String message,
  bool isLoading = false,
}) {
  if (isLoading) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 48),
      child: Center(child: CircularProgressIndicator()),
    );
  }
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
    decoration: BoxDecoration(
      color: Colors.grey.shade50,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.shade200),
    ),
    child: Center(
      child: Text(
        message,
        style: TextStyle(
          fontSize: 13,
          color: Colors.grey.shade500,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
  );
}

Widget _buildStepViewButton(BuildContext context, VoidCallback onTap) {
  final primary = Theme.of(context).colorScheme.primary;
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(
        Icons.visibility_outlined,
        color: primary,
        size: 16,
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// 1. Basic Info Tab (Read-Only matching Edit Booking Step 1)
// ---------------------------------------------------------------------------

class BookingBasicInfoTab extends StatelessWidget {
  final Map<String, dynamic> data;
  final BookingRequestModel? model;

  const BookingBasicInfoTab({
    super.key,
    required this.data,
    this.model,
  });

  List<String> _extractSubServices() {
    final result = <String>[];
    final seen = <String>{};

    final raw = data['transportSubService'] ?? data['subService'];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          final sub = item['subService'];
          final name = _nestedName(
            sub ?? item,
            const ['nameCode', 'name', 'code'],
          );
          if (name.isNotEmpty && seen.add(name)) {
            result.add(name);
          }
        } else if (item is String && item.trim().isNotEmpty && seen.add(item.trim())) {
          result.add(item.trim());
        }
      }
    }

    if (result.isEmpty && model != null && model!.transportSubService.isNotEmpty) {
      for (final entry in model!.transportSubService) {
        final name = entry.subService?.name ?? '';
        if (name.trim().isNotEmpty && seen.add(name.trim())) {
          result.add(name.trim());
        }
      }
    }
    return result;
  }

  List<Map<String, dynamic>> _extractAdditionalServices() {
    final raw = data['BookingService'];
    if (raw is List) {
      return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final calendarIcon = Icon(
      Icons.calendar_today_outlined,
      size: 16,
      color: Colors.grey.shade500,
    );

    final customerRef = _str(
      data['customerRef'] ?? data['customerRefNo'] ?? data['customerPRRef'] ?? model?.customerRefNo,
    );
    final brDate = _formatDateOnly(
      data['brDateTime'] ?? data['bookingRequestDate'] ?? data['gcDate'] ?? model?.brDateTime,
    );
    final customerName = _nestedName(data['customer']).isNotEmpty
        ? _nestedName(data['customer'])
        : (_str(data['customerName']).isNotEmpty
            ? _str(data['customerName'])
            : (model?.displayCustomerName ?? ''));
    final billingParty = _nestedName(data['billingParty']).isNotEmpty
        ? _nestedName(data['billingParty'])
        : _str(data['billingPartyName']);
    final customerContract = _nestedName(data['customerContract']).isNotEmpty
        ? _nestedName(data['customerContract'])
        : _str(model?.customerContract?.nameCode);
    final consignorName = _nestedName(data['consignor']).isNotEmpty
        ? _nestedName(data['consignor'])
        : _str(data['consignorName'] ?? model?.consignorName);
    final consignorAddress = _str(
      data['consignorAddress'] ??
          (data['consignor'] is Map ? data['consignor']['address'] : null) ??
          model?.consignorAddress,
    );
    final consigneeName = _nestedName(data['consignee']).isNotEmpty
        ? _nestedName(data['consignee'])
        : _str(data['consigneeName'] ?? model?.consigneeName);
    final consigneeAddress = _str(
      data['consigneeAddress'] ??
          (data['consignee'] is Map ? data['consignee']['address'] : null) ??
          model?.consigneeAddress,
    );

    final weightUom = _nestedName(
      data['loadWeightUom'] ?? model?.loadWeightUom,
      const ['codeValue', 'nameCode', 'name'],
    );
    final loadWeight = _str(data['loadWeight'] ?? model?.loadWeight);

    final service = _nestedName(data['transportServiceType']).isNotEmpty
        ? _nestedName(data['transportServiceType'])
        : (_nestedName(data['service']).isNotEmpty ? _nestedName(data['service']) : _str(model?.serviceDisplay == '—' ? '' : model?.serviceDisplay));
    final subServices = _extractSubServices();

    final riskCover = _nestedName(
      data['riskCover'] ?? data['riskType'] ?? model?.riskCover?.codeValue,
      const ['codeValue', 'nameCode', 'name'],
    );
    final riskCoverAmount = _str(data['riskCoverAmount']);
    final remarks = _str(data['remarks'] ?? model?.remarks);

    final pickupByConsignee = _lastPickupByConsignee = data['pickupByConsignee'] == true;
    final dropByConsignor = data.containsKey('dropByConsignor')
        ? data['dropByConsignor'] == true
        : (data['needPickup'] is bool
            ? data['needPickup'] == false
            : (model?.dropByConsignor == true || model?.needPickup == false));

    final pickupDate = _formatDateTimeValue(
      data['pickupDateTime'] ?? data['pickupDate'] ?? model?.pickupDateTime,
    );
    final vehicleType = _nestedName(
      data['vehicleType'],
      const ['vehicleType', 'nameCode', 'name'],
    ).isNotEmpty
        ? _nestedName(
            data['vehicleType'],
            const ['vehicleType', 'nameCode', 'name'],
          )
        : _str(model?.vehicleType?.vehicleType);
    final rdd = _formatDateTimeValue(data['rdd'] ?? model?.rdd);
    final edd = _formatDateTimeValue(data['edd'] ?? data['expectedDeliveryDate'] ?? model?.edd);

    final bookingBranch = _nestedName(
      data['bookingBranch'],
      const ['nameCode', 'branchName', 'name'],
    ).isNotEmpty
        ? _nestedName(
            data['bookingBranch'],
            const ['nameCode', 'branchName', 'name'],
          )
        : _str(model?.bookingBranch?.branchName);
    final servingBranch = _nestedName(
      data['servingBranch'],
      const ['nameCode', 'branchName', 'name'],
    ).isNotEmpty
        ? _nestedName(
            data['servingBranch'],
            const ['nameCode', 'branchName', 'name'],
          )
        : _str(model?.servingBranch?.branchName);
    final deliveryBranch = _nestedName(
      data['deliveryBranch'],
      const ['nameCode', 'branchName', 'name'],
    ).isNotEmpty
        ? _nestedName(
            data['deliveryBranch'],
            const ['nameCode', 'branchName', 'name'],
          )
        : _str(model?.deliveryBranch?.branchName);
    final serviceNetwork = _nestedName(
      data['serviceNetwork'],
      const ['name', 'nameCode'],
    ).isNotEmpty
        ? _nestedName(data['serviceNetwork'], const ['name', 'nameCode'])
        : _str(model?.serviceNetwork?.name);

    final additionalServices = _extractAdditionalServices();
    final isCn = model == null && (data.containsKey('gcNumber') || data.containsKey('gcDate') || data.containsKey('gcStatus') || data.containsKey('gcType'));
    final cnNumber = _str(data['gcNumber']);
    final cnType = _nestedName(data['gcType'], const ['codeValue', 'nameCode', 'name']);
    final linkedBookingNo = _nestedName(data['booking'], const ['bookingNo', 'nameCode', 'name']);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isCn) ...[
            if (cnNumber.isNotEmpty) ...[
              _FormReadOnlyField(label: 'CN Number', value: cnNumber),
              const SizedBox(height: 12),
            ],
            if (cnType.isNotEmpty) ...[
              _FormReadOnlyField(label: 'CN Type', value: cnType),
              const SizedBox(height: 12),
            ],
            if (linkedBookingNo.isNotEmpty) ...[
              _FormReadOnlyField(label: 'Booking No', value: linkedBookingNo),
              const SizedBox(height: 12),
            ],
          ],
          _FormReadOnlyField(label: 'Customer Ref#', value: customerRef),
          const SizedBox(height: 12),
          _FormReadOnlyField(
            label: isCn ? 'CN Date' : 'Booking Request Date',
            value: brDate,
            suffixIcon: calendarIcon,
          ),
          const SizedBox(height: 12),
          _FormReadOnlyField(label: 'Customer Name', value: customerName),
          const SizedBox(height: 12),
          _FormReadOnlyField(label: 'Billing Party', value: billingParty),
          if (customerContract.isNotEmpty) ...[
            const SizedBox(height: 12),
            _FormReadOnlyField(
              label: 'Customer Contract',
              value: customerContract,
            ),
          ],
          const SizedBox(height: 12),
          _FormReadOnlyField(label: 'Consignor Name', value: consignorName),
          if (consignorAddress.isNotEmpty) ...[
            const SizedBox(height: 12),
            _FormReadOnlyField(
              label: 'Consignor Address',
              value: consignorAddress,
              multiline: true,
            ),
          ],
          const SizedBox(height: 12),
          _FormReadOnlyField(label: 'Consignee Name', value: consigneeName),
          if (consigneeAddress.isNotEmpty) ...[
            const SizedBox(height: 12),
            _FormReadOnlyField(
              label: 'Consignee Address',
              value: consigneeAddress,
              multiline: true,
            ),
          ],
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _FormReadOnlyField(
                  label: 'Load Weight UOM',
                  value: weightUom,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FormReadOnlyField(
                  label: 'Load Weight',
                  value: loadWeight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _FormReadOnlyField(label: 'Service', value: service),
          const SizedBox(height: 12),
          _FormReadOnlyChipsField(label: 'Sub Service', chips: subServices),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _FormReadOnlyField(
                  label: 'Risk Cover',
                  value: riskCover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FormReadOnlyField(
                  label: 'Risk Cover Amount',
                  value: riskCoverAmount,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _FormReadOnlyField(
            label: 'Remarks',
            value: remarks,
            multiline: true,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ReadOnlyFlagTile(
                  label: 'Drop By Consignor',
                  value: dropByConsignor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ReadOnlyFlagTile(
                  label: 'Consignee Pickup',
                  value: dropByConsignor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _FormReadOnlyField(
                  label: 'Pickup Date & Time',
                  value: pickupDate,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FormReadOnlyField(
                  label: 'Vehicle Type',
                  value: vehicleType,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _FormReadOnlyField(label: 'RDD', value: rdd),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FormReadOnlyField(label: 'EDD', value: edd),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _FormReadOnlyField(
                  label: 'Booking Branch',
                  value: bookingBranch,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FormReadOnlyField(
                  label: 'Serving Branch',
                  value: servingBranch,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _FormReadOnlyField(
            label: 'Delivery Branch',
            value: deliveryBranch,
          ),
          if (serviceNetwork.isNotEmpty) ...[
            const SizedBox(height: 12),
            _FormReadOnlyField(
              label: 'Service Network',
              value: serviceNetwork,
            ),
          ],
          if (additionalServices.isNotEmpty) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                Icon(
                  Icons.business_center_outlined,
                  size: 19,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Additional Services',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E7FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${additionalServices.length}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3730A3),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: additionalServices.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final entry = additionalServices[index];
                final sName = _nestedName(
                  entry['service'] ?? entry['serviceName'] ?? entry['transportServiceType'],
                );
                final subName = _nestedName(
                  entry['subService'] ?? entry['subServiceName'],
                  const ['nameCode', 'name'],
                );
                final start = _formatDateOnly(entry['startDate']);
                final end = _formatDateOnly(entry['endDate']);
                final dateRange = [start, end].where((e) => e.isNotEmpty).join(' → ');

                return CommonItemCard(
                  index: index + 1,
                  title: sName.isNotEmpty ? sName : 'Service #${index + 1}',
                  subtitle: subName.isNotEmpty ? 'Sub Service: $subName' : null,
                  bodyPadding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'SCHEDULE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        dateRange.isNotEmpty ? dateRange : '-',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Article List Tab (Read-Only matching Edit Booking Step 2)
// ---------------------------------------------------------------------------

class BookingArticleListTab extends StatelessWidget {
  final Map<String, dynamic> data;
  final BookingRequestModel? model;
  final bool isLoading;

  const BookingArticleListTab({
    super.key,
    required this.data,
    this.model,
    this.isLoading = false,
  });

  void _showArticleDetails(BuildContext context, Map<String, dynamic> a) {
    final name = _str(a['articleName'] ?? a['name'] ?? _nestedName(a['article']));
    final code = _str(a['articleCode'] ?? a['code']);
    final category = _nestedName(
      a['articleCategory'],
      const ['codeValue', 'name', 'nameCode'],
    ).isNotEmpty
        ? _nestedName(a['articleCategory'], const ['codeValue', 'name', 'nameCode'])
        : _str(a['categoryName']);
    final location = _nestedName(
      a['articleLocation'],
      const ['codeValue', 'name', 'nameCode'],
    ).isNotEmpty
        ? _nestedName(a['articleLocation'], const ['codeValue', 'name', 'nameCode'])
        : _str(a['locationName']);
    final qty = _toDouble(a['quantity'] ?? a['qty']);
    final unitPrice = _toDouble(a['unitPrice'] ?? a['price']);
    final total = a['totalPrice'] != null ? _toDouble(a['totalPrice']) : qty * unitPrice;
    final packing = a['packingRequired'] == true || a['cratingRequired'] == true;

    final l = _str(a['length']);
    final w = _str(a['width']);
    final h = _str(a['height']);
    final dims = [l, w, h].where((x) => x.isNotEmpty && x != '0').join(' x ');

    CommonDetailsDialog.show(
      context,
      title: name.isNotEmpty ? name : 'Article Details',
      details: [
        if (code.isNotEmpty) CommonDetailItem('Article Code', code),
        if (category.isNotEmpty) CommonDetailItem('Category', category),
        if (location.isNotEmpty) CommonDetailItem('Location', location),
        CommonDetailItem(
          'Quantity',
          qty == qty.roundToDouble() ? '${qty.toInt()}' : '$qty',
        ),
        CommonDetailItem('Unit Price', '₹${unitPrice.toStringAsFixed(2)}'),
        CommonDetailItem('Total Value', '₹${total.toStringAsFixed(2)}'),
        CommonDetailItem('Packing Required', packing ? 'Yes' : 'No'),
        if (dims.isNotEmpty)
          CommonDetailItem(
            'Dimensions',
            '$dims ${_str(a['uom'])}'.trim(),
          ),
        if (_str(a['remarks']).isNotEmpty)
          CommonDetailItem('Remarks', _str(a['remarks'])),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final articles = extractBookingArticles(data, model);
    final totalQty = articles.fold<double>(
      0,
      (sum, a) => sum + _toDouble(a['quantity'] ?? a['qty']),
    );
    final totalVal = articles.fold<double>(0, (sum, a) {
      final q = _toDouble(a['quantity'] ?? a['qty']);
      final p = _toDouble(a['unitPrice'] ?? a['price']);
      return sum + (a['totalPrice'] != null ? _toDouble(a['totalPrice']) : q * p);
    });

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'ADDED ARTICLES (${articles.length})',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade600,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              if (articles.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Text(
                    'Qty ${totalQty == totalQty.roundToDouble() ? totalQty.toInt() : totalQty} • ₹${totalVal.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF334155),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (articles.isEmpty)
            _buildEmptyStateCard(
              context,
              message: 'No articles added yet',
              isLoading: isLoading,
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: articles.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final a = articles[index];
                final name = _str(
                  a['articleName'] ?? a['name'] ?? _nestedName(a['article']),
                );
                final category = _nestedName(
                  a['articleCategory'],
                  const ['codeValue', 'name', 'nameCode'],
                ).isNotEmpty
                    ? _nestedName(
                        a['articleCategory'],
                        const ['codeValue', 'name', 'nameCode'],
                      )
                    : _str(a['categoryName']);
                final location = _nestedName(
                  a['articleLocation'],
                  const ['codeValue', 'name', 'nameCode'],
                ).isNotEmpty
                    ? _nestedName(
                        a['articleLocation'],
                        const ['codeValue', 'name', 'nameCode'],
                      )
                    : _str(a['locationName']);
                final subtitle = [
                  if (category.isNotEmpty) 'Category: $category',
                  if (location.isNotEmpty) 'Location: $location',
                ].join(' • ');

                final qty = _toDouble(a['quantity'] ?? a['qty']);
                final qtyText = qty == qty.roundToDouble() ? '${qty.toInt()}' : '$qty';
                final unitPrice = _toDouble(a['unitPrice'] ?? a['price']);
                final totalPrice = a['totalPrice'] != null
                    ? _toDouble(a['totalPrice'])
                    : qty * unitPrice;
                final isPacking =
                    a['packingRequired'] == true || a['cratingRequired'] == true;

                return CommonItemCard(
                  index: index + 1,
                  title: name.isNotEmpty ? name : 'Article #${index + 1}',
                  subtitle: subtitle.isNotEmpty ? subtitle : null,
                  onView: () => _showArticleDetails(context, a),
                  onTap: () => _showArticleDetails(context, a),
                  bodyPadding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: _ArticleMetricCol(
                          label: 'QTY',
                          value: qtyText,
                        ),
                      ),
                      Container(
                        height: 20,
                        width: 1,
                        color: const Color(0xFFE2E8F0),
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                      ),
                      Expanded(
                        child: _ArticleMetricCol(
                          label: 'UNIT PRICE',
                          value: '₹${unitPrice.toStringAsFixed(2)}',
                        ),
                      ),
                      Container(
                        height: 20,
                        width: 1,
                        color: const Color(0xFFE2E8F0),
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                      ),
                      Expanded(
                        child: _ArticleMetricCol(
                          label: 'TOTAL',
                          value: '₹${totalPrice.toStringAsFixed(2)}',
                          valueColor: const Color(0xFF047857),
                        ),
                      ),
                      Container(
                        height: 20,
                        width: 1,
                        color: const Color(0xFFE2E8F0),
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'PACKING',
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF94A3B8),
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: isPacking
                                    ? const Color(0xFFECFDF5)
                                    : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                isPacking ? 'YES' : 'NO',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                  color: isPacking
                                      ? const Color(0xFF047857)
                                      : const Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _ArticleMetricCol extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _ArticleMetricCol({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF94A3B8),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: valueColor ?? const Color(0xFF1E293B),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Goods Info Tab (Read-Only matching Edit Booking Step 3)
// ---------------------------------------------------------------------------

class BookingGoodsInfoTab extends StatelessWidget {
  final Map<String, dynamic> data;
  final BookingRequestModel? model;
  final bool isLoading;

  const BookingGoodsInfoTab({
    super.key,
    required this.data,
    this.model,
    this.isLoading = false,
  });

  List<String> _extractSerials(Map<String, dynamic> s) {
    final raw = s['serials'] ?? s['serialNo'];
    if (raw is List) {
      return raw
          .map((e) {
            if (e is Map) return _str(e['serialNumber'] ?? e['serialNo'] ?? e['name']);
            return _str(e);
          })
          .where((v) => v.isNotEmpty)
          .toList();
    }
    final srStr = _str(s['ghuSrNo']);
    if (srStr.isNotEmpty) {
      return srStr.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }
    return const [];
  }

  void _showShipmentDetails(BuildContext context, Map<String, dynamic> s) {
    final name = _str(s['ghuName'] ?? _nestedName(s['ghu']) ?? s['name']);
    final code = _str(s['ghuCode'] ?? (s['ghu'] is Map ? s['ghu']['code'] : null));
    final desc = _str(s['ghuDescription'] ?? s['description']);
    final qty = _str(s['quantity'] ?? s['qty']);
    final wt = _str(s['totalWeight'] ?? s['weight']);
    final wtUom = _nestedName(s['weightUom'], const ['codeValue', 'nameCode', 'name']);
    final vol = _str(s['totalVolume'] ?? s['volume']);
    final volUom = _nestedName(s['volumeUom'], const ['codeValue', 'nameCode', 'name']);
    final val = _str(s['goodsValue'] ?? s['value']);
    final hsn = _str(s['hsnCode'] ?? s['hsn']);
    final hazardous =
        (s['isHazardous'] == true || s['hazardous'] == true) ? 'Yes' : 'No';
    final serials = _extractSerials(s);

    final title = code.isNotEmpty && !name.contains(code)
        ? '$name ($code)'
        : (name.isNotEmpty ? name : 'Shipment Details');

    CommonDetailsDialog.show(
      context,
      title: title,
      details: [
        if (desc.isNotEmpty) CommonDetailItem('Description', desc),
        CommonDetailItem('Quantity', qty.isNotEmpty ? qty : '-'),
        CommonDetailItem(
          'Weight',
          wt.isNotEmpty ? '$wt ${wtUom.isNotEmpty ? wtUom : ''}'.trim() : '-',
        ),
        CommonDetailItem(
          'Volume',
          (vol.isNotEmpty && double.tryParse(vol) != 0)
              ? '$vol ${volUom.isNotEmpty ? volUom : ''}'.trim()
              : '-',
        ),
        CommonDetailItem('Goods Value', val.isNotEmpty ? val : '-'),
        CommonDetailItem('HSN Code', hsn.isNotEmpty ? hsn : '-'),
        CommonDetailItem('Hazardous', hazardous),
      ],
      extraContent: serials.isEmpty
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Serial Numbers (${serials.length}):',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: serials.map((sr) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        sr,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF334155),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shipments = extractBookingShipments(data, model);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'ADDED SHIPMENTS (${shipments.length})',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 12),
          if (shipments.isEmpty)
            _buildEmptyStateCard(
              context,
              message: 'No shipments added yet',
              isLoading: isLoading,
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: shipments.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final s = shipments[index];
                final ghuName = _str(
                  s['ghuName'] ?? _nestedName(s['ghu']) ?? s['name'],
                );
                final ghuCode = _str(
                  s['ghuCode'] ?? (s['ghu'] is Map ? s['ghu']['code'] : null),
                );
                final title = ghuCode.isNotEmpty && !ghuName.contains(ghuCode)
                    ? '$ghuName ($ghuCode)'
                    : (ghuName.isNotEmpty ? ghuName : 'Shipment #${index + 1}');
                final desc = _str(s['ghuDescription'] ?? s['description']);
                final qty = _str(s['quantity'] ?? s['qty']);
                final wt = _str(s['totalWeight'] ?? s['weight']);
                final wtUom = _nestedName(
                  s['weightUom'],
                  const ['codeValue', 'nameCode', 'name'],
                );
                final vol = _str(s['totalVolume'] ?? s['volume']);
                final volUom = _nestedName(
                  s['volumeUom'],
                  const ['codeValue', 'nameCode', 'name'],
                );
                final val = _str(s['goodsValue'] ?? s['value']);
                final hsn = _str(s['hsnCode'] ?? s['hsn']);
                final hazardous =
                    (s['isHazardous'] == true || s['hazardous'] == true)
                        ? 'Yes'
                        : 'No';
                final serials = _extractSerials(s);
                final rawLabels = s['labelSerials'];
                final labelsCount = rawLabels is List ? rawLabels.length : 0;

                return CommonItemCard(
                  index: index + 1,
                  title: title,
                  onView: () => _showShipmentDetails(context, s),
                  onTap: () => _showShipmentDetails(context, s),
                  bodyPadding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              desc.isNotEmpty ? desc : '-',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade800,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (labelsCount > 0 || serials.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            if (labelsCount > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: theme.colorScheme.primary.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.label_outline_rounded,
                                      size: 13,
                                      color: theme.colorScheme.primary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      qty.isNotEmpty ? '$labelsCount/$qty' : '$labelsCount',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (serials.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: theme.colorScheme.primary.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.qr_code_2_rounded,
                                      size: 13,
                                      color: theme.colorScheme.primary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      qty.isNotEmpty ? '${serials.length}/$qty' : '${serials.length}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _ShipmentMetricLine(
                              label: 'Qty:',
                              value: qty.isNotEmpty ? qty : '-',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _ShipmentMetricLine(
                              label: 'Weight:',
                              value: wt.isNotEmpty ? '$wt $wtUom'.trim() : '-',
                              alignEnd: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _ShipmentMetricLine(
                              label: 'Volume:',
                              value: (vol.isNotEmpty && double.tryParse(vol) != 0)
                                  ? '$vol $volUom'.trim()
                                  : '-',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _ShipmentMetricLine(
                              label: 'Value:',
                              value: val.isNotEmpty ? val : '-',
                              alignEnd: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _ShipmentMetricLine(
                              label: 'HSN Code:',
                              value: hsn.isNotEmpty ? hsn : '-',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _ShipmentMetricLine(
                              label: 'Hazardous:',
                              value: hazardous,
                              alignEnd: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _ShipmentMetricLine extends StatelessWidget {
  final String label;
  final String value;
  final bool alignEnd;

  const _ShipmentMetricLine({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: alignEnd ? TextAlign.end : TextAlign.start,
      text: TextSpan(
        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        children: [
          TextSpan(text: '$label '),
          TextSpan(
            text: value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Charges Tab (Read-Only matching Edit Booking Step 4: Charges, Docs, Inst)
// ---------------------------------------------------------------------------

class BookingChargesTab extends StatefulWidget {
  final Map<String, dynamic> data;
  final BookingRequestModel? model;
  final bool isLoading;

  const BookingChargesTab({
    super.key,
    required this.data,
    this.model,
    this.isLoading = false,
  });

  @override
  State<BookingChargesTab> createState() => _BookingChargesTabState();
}

class _BookingChargesTabState extends State<BookingChargesTab> {
  bool _chargesExpanded = true;
  bool _documentsExpanded = true;
  bool _instructionsExpanded = true;
  bool _invoicesExpanded = true;

  List<Map<String, dynamic>> _extractInvoices() {
    final raw = widget.data['invoice'] ?? widget.data['invoices'];
    if (raw is List) {
      return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return const [];
  }

  double _computeTotalWeightTons(List<Map<String, dynamic>> shipments) {
    if (shipments.isNotEmpty) {
      double tons = 0;
      for (final s in shipments) {
        final w = _toDouble(s['totalWeight'] ?? s['weight']);
        final uom = _nestedName(s['weightUom'], const ['codeValue', 'name']).toUpperCase();
        if (uom.contains('TON') || uom == 'MT') {
          tons += w;
        } else if (uom.contains('GM') || uom == 'G') {
          tons += w / 1000000.0;
        } else {
          tons += w / 1000.0;
        }
      }
      return tons;
    }
    final lw = _toDouble(widget.data['loadWeight'] ?? widget.model?.loadWeight);
    final luom = _nestedName(
      widget.data['loadWeightUom'] ?? widget.model?.loadWeightUom,
      const ['codeValue', 'name'],
    ).toUpperCase();
    if (luom.contains('TON') || luom == 'MT') return lw;
    return lw / 1000.0;
  }

  double _computeTotalDistanceKm() {
    final snDist = widget.data['serviceNetwork'] is Map
        ? _toDouble(widget.data['serviceNetwork']['totalDistance'])
        : 0.0;
    if (snDist > 0) return snDist;

    final jobs = extractBookingJobs(widget.data);
    if (jobs.isNotEmpty) {
      final firstTotalDist = _toDouble(jobs.first['totalDistance']);
      if (firstTotalDist > 0) return firstTotalDist;
      double sum = 0;
      for (final j in jobs) {
        sum += _toDouble(j['distance'] ?? j['km']);
      }
      if (sum > 0) return sum;
    }
    return _toDouble(widget.data['totalDistance']);
  }

  double _computeTotalVolumeCft(List<Map<String, dynamic>> shipments) {
    if (shipments.isNotEmpty) {
      double sum = 0;
      for (final s in shipments) {
        sum += _toDouble(s['totalVolume'] ?? s['volume']);
      }
      return sum;
    }
    return _toDouble(widget.data['totalVolume']);
  }

  List<Map<String, dynamic>> _extractDocuments() {
    final raw = widget.data['attachments'];
    if (raw is List) {
      return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return const [];
  }

  List<Map<String, dynamic>> _extractInstructions() {
    final raw = widget.data['instructions'];
    if (raw is List) {
      return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    if (widget.model != null && widget.model!.instructions.isNotEmpty) {
      return widget.model!.instructions.map((ins) {
        return <String, dynamic>{
          'instructionTypeName': ins.displayType,
          'instructionName': ins.instructionName ?? '',
          'description': ins.description ?? ins.instruction ?? '',
        };
      }).toList();
    }
    return const [];
  }

  List<String> _extractChargeServices(Map<String, dynamic> c) {
    final direct = c['servicesIncludedNames'];
    if (direct is List) {
      return direct.map((e) => _str(e)).where((s) => s.isNotEmpty).toList();
    }
    final inc = c['includingCharge'];
    if (inc is List) {
      final list = <String>[];
      for (final item in inc) {
        if (item is Map) {
          final n = _nestedName(
            item['chargeType'] ?? item,
            const ['nameCode', 'name', 'chargeTypeName'],
          );
          if (n.isNotEmpty) list.add(n);
        } else if (item is String && item.trim().isNotEmpty) {
          list.add(item.trim());
        }
      }
      return list;
    }
    return const [];
  }

  void _showChargeDetailsDialog(BuildContext context, Map<String, dynamic> c) {
    final name = _str(
      c['chargeName'] ??
          c['chargeTypeName'] ??
          _nestedName(c['chargeType'], const ['name', 'nameCode']) ??
          c['name'],
    );
    final isChg = c['chargeable'];
    final chargeable =
        (isChg == true || isChg?.toString().toLowerCase() == 'true' || isChg?.toString().toLowerCase() == 'yes')
            ? 'Yes'
            : 'No';
    final rateBasis = _str(
      c['rateBasis'] ?? c['rateBasisName'] ?? c['rateBasisCode'],
    );
    final taxRate = _str(c['taxPercent'] ?? c['taxRate'] ?? c['taxPercentage']);
    final serviceNames = _extractChargeServices(c);

    CommonDetailsDialog.show(
      context,
      title: name.isNotEmpty ? name : 'Charge Details',
      details: [
        CommonDetailItem('Chargeable', chargeable),
        CommonDetailItem('Rate Basis', rateBasis),
        CommonDetailItem('Charge Rate', _formatMoney(c['chargeRate'])),
        CommonDetailItem('Charge Value', _formatMoney(c['chargeValue'])),
        CommonDetailItem(
          'Tax Value',
          '${_formatMoney(c['taxValue'])} (${taxRate.isNotEmpty ? taxRate : '0'}%)',
        ),
        CommonDetailItem('Total Amount', _formatMoney(c['totalAmount'])),
      ],
      extraContent: serviceNames.isEmpty
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Services Included:',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: serviceNames.map((sName) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        sName,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF334155),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
    );
  }

  void _showDocumentDetailsDialog(BuildContext context, Map<String, dynamic> doc) {
    final type = _str(doc['documentType'] ?? doc['transactionDocument']);
    final number = _str(doc['documentNumber']);
    final desc = _str(doc['description']);
    final url = _str(
      doc['signedUrl'] ?? doc['attachmentUrl'] ?? doc['url'] ?? doc['path'],
    );
    final fileName = _str(doc['fileName'] ?? doc['name']);

    CommonDetailsDialog.show(
      context,
      title: type.isNotEmpty ? type : 'Document Details',
      details: [
        if (number.isNotEmpty) CommonDetailItem('Document Number', number),
        if (fileName.isNotEmpty) CommonDetailItem('File Name', fileName),
        if (desc.isNotEmpty) CommonDetailItem('Description', desc),
      ],
      extraContent: url.startsWith('http')
          ? ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                url,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            )
          : null,
    );
  }

  void _showInstructionDetailsDialog(BuildContext context, Map<String, dynamic> ins) {
    final type = _nestedName(
      ins['instructionType'],
      const ['type', 'instructionName', 'name'],
    ).isNotEmpty
        ? _nestedName(ins['instructionType'], const ['type', 'instructionName', 'name'])
        : _str(ins['instructionTypeName'] ?? ins['type']);
    final name = _str(
      ins['instructionName'] ??
          (ins['instructionType'] is Map
              ? ins['instructionType']['instructionName']
              : null),
    );
    final desc = _str(ins['description'] ?? ins['instruction']);

    CommonDetailsDialog.show(
      context,
      title: name.isNotEmpty ? name : 'Instruction Details',
      details: [
        if (type.isNotEmpty) CommonDetailItem('Instruction Type', type),
        if (desc.isNotEmpty) CommonDetailItem('Description', desc),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final charges = extractBookingCharges(widget.data, widget.model);
    final shipments = extractBookingShipments(widget.data, widget.model);
    final docs = _extractDocuments();
    final instructions = _extractInstructions();
    final invoices = _extractInvoices();

    final totalWeightTons = _computeTotalWeightTons(shipments);
    final totalDistKm = _computeTotalDistanceKm();
    final totalVolCft = _computeTotalVolumeCft(shipments);

    final totalChargeValue = charges.fold<double>(
      0,
      (sum, c) => sum + _toDouble(c['chargeValue']),
    );
    final totalTaxValue = charges.fold<double>(
      0,
      (sum, c) => sum + _toDouble(c['taxValue']),
    );
    final totalAmount = charges.fold<double>(
      0,
      (sum, c) => sum + _toDouble(c['totalAmount']),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ---------------- Section 1: Added Charges ----------------
          _AccordionHeader(
            title: 'Added Charges',
            count: charges.length,
            isExpanded: _chargesExpanded,
            onToggle: () => setState(() => _chargesExpanded = !_chargesExpanded),
          ),
          if (_chargesExpanded) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryMetricCell(
                          label: 'Total Weight (Ton)',
                          value: totalWeightTons.toStringAsFixed(3),
                        ),
                      ),
                      Expanded(
                        child: _SummaryMetricCell(
                          label: 'Total Distance (KM)',
                          value: totalDistKm.toStringAsFixed(3),
                          align: CrossAxisAlignment.center,
                        ),
                      ),
                      Expanded(
                        child: _SummaryMetricCell(
                          label: 'Total Volume (CFT)',
                          value: totalVolCft.toStringAsFixed(3),
                          align: CrossAxisAlignment.end,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryMetricCell(
                          label: 'Total Charge Value',
                          value: '₹${totalChargeValue.toStringAsFixed(2)}',
                        ),
                      ),
                      Expanded(
                        child: _SummaryMetricCell(
                          label: 'Total Tax Value',
                          value: '₹${totalTaxValue.toStringAsFixed(2)}',
                          align: CrossAxisAlignment.center,
                        ),
                      ),
                      Expanded(
                        child: _SummaryMetricCell(
                          label: 'Total Amount',
                          value: '₹${totalAmount.toStringAsFixed(2)}',
                          align: CrossAxisAlignment.end,
                          valueColor: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (charges.isEmpty)
              _buildEmptyStateCard(
                context,
                message: 'No charges added yet',
                isLoading: widget.isLoading,
              )
            else
              ...charges.asMap().entries.map((entry) {
                return _ReadOnlyChargeCard(
                  index: entry.key,
                  charge: entry.value,
                  serviceNames: _extractChargeServices(entry.value),
                  onShowDetails: () => _showChargeDetailsDialog(context, entry.value),
                );
              }),
          ],

          const SizedBox(height: 16),

          // ---------------- Section 2: Added Documents ----------------
          _AccordionHeader(
            title: 'Added Documents',
            count: docs.length,
            isExpanded: _documentsExpanded,
            onToggle: () => setState(() => _documentsExpanded = !_documentsExpanded),
          ),
          if (_documentsExpanded) ...[
            const SizedBox(height: 10),
            if (docs.isEmpty)
              _buildEmptyStateCard(
                context,
                message: 'No documents added yet',
                isLoading: widget.isLoading,
              )
            else
              ...docs.asMap().entries.map((entry) {
                final i = entry.key;
                final d = entry.value;
                final type = _str(d['documentType'] ?? d['transactionDocument']);
                final number = _str(d['documentNumber']);
                final desc = _str(d['description']);
                final url = _str(
                  d['signedUrl'] ?? d['attachmentUrl'] ?? d['url'] ?? d['path'],
                );
                final filesCount = (d['files'] is List)
                    ? (d['files'] as List).length
                    : (url.isNotEmpty || _str(d['fileName']).isNotEmpty ? 1 : 0);

                return CommonItemCard(
                  index: i + 1,
                  margin: const EdgeInsets.only(bottom: 12),
                  title: type.isNotEmpty ? type : 'Document',
                  onView: () => _showDocumentDetailsDialog(context, d),
                  onTap: () => _showDocumentDetailsDialog(context, d),
                  bodyPadding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: url.startsWith('http')
                            ? Image.network(
                                url,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _docFallbackThumb(),
                              )
                            : _docFallbackThumb(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _ChargeInfoCol(
                                    'DOCUMENT NUMBER',
                                    number.isNotEmpty ? number : '-',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _ChargeInfoCol(
                                    'FILES COUNT',
                                    '$filesCount file(s)',
                                    align: CrossAxisAlignment.end,
                                    valueColor: theme.colorScheme.primary,
                                    valueWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            if (desc.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              _ChargeInfoCol('DESCRIPTION', desc),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],

          const SizedBox(height: 16),

          if (invoices.isNotEmpty) ...[
            _AccordionHeader(
              title: 'Added Invoices',
              count: invoices.length,
              isExpanded: _invoicesExpanded,
              onToggle: () =>
                  setState(() => _invoicesExpanded = !_invoicesExpanded),
            ),
            if (_invoicesExpanded) ...[
              const SizedBox(height: 10),
              ...invoices.asMap().entries.map((entry) {
                final i = entry.key;
                final inv = entry.value;
                final invNo = _str(inv['invoiceNumber']);
                final invDate = _formatDateOnly(inv['invoiceDate']);
                final invVal = _formatMoney(inv['value']);
                final ewb = _str(inv['eWaybill']);

                return CommonItemCard(
                  index: i + 1,
                  margin: const EdgeInsets.only(bottom: 12),
                  title: invNo.isNotEmpty ? 'Invoice #$invNo' : 'Invoice #${i + 1}',
                  subtitle: invDate.isNotEmpty ? 'Date: $invDate' : null,
                  bodyPadding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _ChargeInfoCol(
                          'VALUE',
                          invVal.isNotEmpty ? invVal : '-',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ChargeInfoCol(
                          'E-WAYBILL',
                          ewb.isNotEmpty ? ewb : '-',
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
            const SizedBox(height: 14),
          ],

          // ---------------- Section 3: Added Instructions ----------------
          _AccordionHeader(
            title: 'Added Instructions',
            count: instructions.length,
            isExpanded: _instructionsExpanded,
            onToggle: () =>
                setState(() => _instructionsExpanded = !_instructionsExpanded),
          ),
          if (_instructionsExpanded) ...[
            const SizedBox(height: 10),
            if (instructions.isEmpty)
              _buildEmptyStateCard(
                context,
                message: 'No instructions added yet',
                isLoading: widget.isLoading,
              )
            else
              ...instructions.asMap().entries.map((entry) {
                final i = entry.key;
                final it = entry.value;
                final name = _str(
                  it['instructionName'] ??
                      (it['instructionType'] is Map
                          ? it['instructionType']['instructionName']
                          : null),
                );
                final type = _nestedName(
                  it['instructionType'],
                  const ['type', 'instructionName', 'name'],
                ).isNotEmpty
                    ? _nestedName(
                        it['instructionType'],
                        const ['type', 'instructionName', 'name'],
                      )
                    : _str(it['instructionTypeName'] ?? it['type']);
                final desc = _str(it['description'] ?? it['instruction']);

                return CommonItemCard(
                  index: i + 1,
                  margin: const EdgeInsets.only(bottom: 12),
                  title: name.isNotEmpty ? name : 'Instruction',
                  onView: () => _showInstructionDetailsDialog(context, it),
                  onTap: () => _showInstructionDetailsDialog(context, it),
                  bodyPadding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _ChargeInfoCol(
                          'INSTRUCTION TYPE',
                          type.isNotEmpty ? type : '-',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ChargeInfoCol(
                          'DESCRIPTION',
                          desc.isNotEmpty ? desc : '-',
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ],
      ),
    );
  }

  Widget _docFallbackThumb() {
    return Container(
      width: 60,
      height: 60,
      color: Colors.grey[100],
      child: const Icon(Icons.description_outlined, color: Colors.grey, size: 26),
    );
  }
}

class _AccordionHeader extends StatelessWidget {
  final String title;
  final int count;
  final bool isExpanded;
  final VoidCallback onToggle;

  const _AccordionHeader({
    required this.title,
    required this.count,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFE0F2FE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0284C7),
                ),
              ),
            ),
            const Spacer(),
            Icon(
              isExpanded
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              color: const Color(0xFF64748B),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetricCell extends StatelessWidget {
  final String label;
  final String value;
  final CrossAxisAlignment align;
  final Color? valueColor;

  const _SummaryMetricCell({
    required this.label,
    required this.value,
    this.align = CrossAxisAlignment.start,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: valueColor ?? const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}

class _ChargeInfoCol extends StatelessWidget {
  final String title;
  final String value;
  final CrossAxisAlignment align;
  final Color? valueColor;
  final FontWeight? valueWeight;

  const _ChargeInfoCol(
    this.title,
    this.value, {
    this.align = CrossAxisAlignment.start,
    this.valueColor,
    this.valueWeight,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: valueWeight ?? FontWeight.w500,
            color: valueColor ?? Colors.black87,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _ReadOnlyChargeCard extends StatefulWidget {
  final int index;
  final Map<String, dynamic> charge;
  final List<String> serviceNames;
  final VoidCallback onShowDetails;

  const _ReadOnlyChargeCard({
    required this.index,
    required this.charge,
    required this.serviceNames,
    required this.onShowDetails,
  });

  @override
  State<_ReadOnlyChargeCard> createState() => _ReadOnlyChargeCardState();
}

class _ReadOnlyChargeCardState extends State<_ReadOnlyChargeCard> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = widget.charge;
    final name = _str(
      c['chargeName'] ??
          c['chargeTypeName'] ??
          _nestedName(c['chargeType'], const ['name', 'nameCode']) ??
          c['name'],
    );
    final isChg = c['chargeable'];
    final chargeable =
        (isChg == true || isChg?.toString().toLowerCase() == 'true' || isChg?.toString().toLowerCase() == 'yes')
            ? 'Yes'
            : 'No';
    final rateBasis = _str(
      c['rateBasis'] ?? c['rateBasisName'] ?? c['rateBasisCode'],
    );
    final taxRate = _str(c['taxPercent'] ?? c['taxRate'] ?? c['taxPercentage']);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: const [
          BoxShadow(
            color: Color(0x28091E42),
            blurRadius: 8,
            spreadRadius: -2,
            offset: Offset(0, 4),
          ),
          BoxShadow(
            color: Color(0x10091E42),
            blurRadius: 0,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Container(
              padding: const EdgeInsets.all(10),
              color: theme.colorScheme.primary.withValues(alpha: 0.06),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0E7FF),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '#${widget.index + 1}',
                      style: const TextStyle(
                        color: Color(0xFF3730A3),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      name.isNotEmpty ? name : 'Charge',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF1E3A8A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildStepViewButton(context, widget.onShowDetails),
                  const SizedBox(width: 8),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: const Color(0xFF64748B),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: _isExpanded
                ? GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onShowDetails,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _ChargeInfoCol('CHARGEABLE', chargeable),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _ChargeInfoCol(
                                  'RATE BASIS',
                                  rateBasis.isNotEmpty ? rateBasis : '-',
                                  align: CrossAxisAlignment.center,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _ChargeInfoCol(
                                  'CHARGE RATE',
                                  _formatMoney(c['chargeRate']),
                                  align: CrossAxisAlignment.end,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _ChargeInfoCol(
                                  'CHARGE VALUE',
                                  _formatMoney(c['chargeValue']),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _ChargeInfoCol(
                                  'TAX VALUE',
                                  '${_formatMoney(c['taxValue'])} (${taxRate.isNotEmpty ? taxRate : '0'}%)',
                                  align: CrossAxisAlignment.center,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _ChargeInfoCol(
                                  'TOTAL AMOUNT',
                                  _formatMoney(c['totalAmount']),
                                  align: CrossAxisAlignment.end,
                                  valueColor: theme.colorScheme.primary,
                                  valueWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          if (widget.serviceNames.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Divider(height: 1, thickness: 1, color: Colors.grey.shade200),
                            const SizedBox(height: 10),
                            const Text(
                              'SERVICES INCLUDED',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: widget.serviceNames.map((sName) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Text(
                                    sName,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF334155),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5. Execution Plan Tab (Read-Only matching Edit Booking Step 5)
// ---------------------------------------------------------------------------

class BookingExecutionPlanTab extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool isLoading;

  const BookingExecutionPlanTab({
    super.key,
    required this.data,
    this.isLoading = false,
  });

  void _showTasksSheet(BuildContext context, String jobTitle, List tasks) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Tasks - $jobTitle',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const Divider(),
                if (tasks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text('No tasks configured for this job.')),
                  )
                else
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(ctx).size.height * 0.6,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: tasks.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final t = tasks[idx] is Map ? tasks[idx] as Map : const {};
                        final seq = t['sequence'] ?? idx + 1;
                        final name = _str(t['name'] ?? t['taskName']);
                        final mandatory = t['mandatory'] == true;
                        final multiUser = t['multiUser'] == true;
                        final repeat = t['repeat'] == true;

                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: theme.colorScheme.outlineVariant),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor: theme.colorScheme.primary,
                                    child: Text(
                                      '$seq',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      name.isNotEmpty ? name : 'Task #$seq',
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  CommonCardBadge.dot(
                                    label: 'MANDATORY: ${mandatory ? "YES" : "NO"}',
                                    color: mandatory
                                        ? const Color(0xFFDC2626)
                                        : const Color(0xFF64748B),
                                  ),
                                  CommonCardBadge.dot(
                                    label: 'MULTI USER: ${multiUser ? "YES" : "NO"}',
                                    color: multiUser
                                        ? const Color(0xFF1D4ED8)
                                        : const Color(0xFF64748B),
                                  ),
                                  CommonCardBadge.dot(
                                    label: 'REPEAT: ${repeat ? "YES" : "NO"}',
                                    color: repeat
                                        ? const Color(0xFF7C3AED)
                                        : const Color(0xFF64748B),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildJobTypeBadge(String jobType) {
    final clean = jobType.trim();
    final isTransport =
        clean.toUpperCase().contains('TRANSPORT') && !clean.toUpperCase().contains('NON');
    return CommonCardBadge.dot(
      label: clean.replaceAll('_', ' ').toUpperCase(),
      color: isTransport ? const Color(0xFF1D4ED8) : const Color(0xFF7C3AED),
    );
  }

  Widget _buildLegBehaviorBadge(String leg) {
    final upper = leg.trim().toUpperCase();
    Color color;
    if (upper.contains('PICKUP')) {
      color = const Color(0xFF047857);
    } else if (upper.contains('LINEHAUL')) {
      color = const Color(0xFF4338CA);
    } else if (upper.contains('DELIVERY')) {
      color = const Color(0xFFC2410C);
    } else {
      color = const Color(0xFF0F766E);
    }
    return CommonCardBadge.dot(label: upper, color: color);
  }

  Widget _buildLocationBadge(String loc) {
    final upper = loc.trim().toUpperCase();
    Color color;
    if (upper.contains('DELIVERY')) {
      color = const Color(0xFFC2410C);
    } else if (upper.contains('PICKUP')) {
      color = const Color(0xFF047857);
    } else {
      color = const Color(0xFF0284C7);
    }
    return CommonCardBadge.dot(label: 'LOC: $upper', color: color);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final jobs = extractBookingJobs(data);

    final serviceNames = jobs
        .map((j) => _str(j['serviceName'] ?? _nestedName(j['service'])))
        .where((s) => s.isNotEmpty)
        .toSet();
    final totalServices = serviceNames.isNotEmpty
        ? serviceNames.length
        : (_nestedName(data['transportServiceType']).isNotEmpty ? 1 : 0);
    final totalTasks = jobs.fold<int>(
      0,
      (sum, j) => sum + (j['bookingTask'] is List ? (j['bookingTask'] as List).length : 0),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _ExecutionMiniMetric(
                  icon: Icons.hub_outlined,
                  label: 'Total Services',
                  value: '$totalServices',
                  color: Colors.blue,
                ),
                Container(
                  height: 16,
                  width: 1,
                  color: scheme.outlineVariant.withValues(alpha: 0.5),
                ),
                _ExecutionMiniMetric(
                  icon: Icons.list_alt_rounded,
                  label: 'Total Jobs',
                  value: '${jobs.length}',
                  color: Colors.indigo,
                ),
                Container(
                  height: 16,
                  width: 1,
                  color: scheme.outlineVariant.withValues(alpha: 0.5),
                ),
                _ExecutionMiniMetric(
                  icon: Icons.checklist_rtl_rounded,
                  label: 'Total Tasks',
                  value: '$totalTasks',
                  color: Colors.teal,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Jobs List',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          if (jobs.isEmpty)
            _buildEmptyStateCard(
              context,
              message: 'No execution jobs available',
              isLoading: isLoading,
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: jobs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final r = jobs[i];
                final service = _str(r['serviceName'] ?? _nestedName(r['service']));
                final subService = _str(r['subServiceName'] ?? _nestedName(r['subService']));
                final job = _str(r['jobName'] ?? _nestedName(r['job']) ?? r['name']);
                final jobType = _str(r['jobType']);
                final legBehavior = _str(r['legBehavior']);
                final jobLocation = _str(r['jobLocation'] ?? r['geoType']);
                final from = _str(r['from'] ?? r['fromLocation']);
                final to = _str(r['to'] ?? r['toLocation']);
                final mode = _str(r['mode'] ?? r['transportMode']);
                final distance = _str(r['distance'] ?? r['km']);
                final transitTime = _str(r['transitTime']);
                final status = _str(r['status']).isNotEmpty
                    ? _str(r['status'])
                    : (i == 0 ? 'Due' : 'Not_Due');
                final mandatory = r['mandatory'] == true;
                final isUserAdded = r['isUserAdded'] == true;
                final tasks = (r['bookingTask'] as List?) ?? const [];

                final subtitleText = [service, subService]
                    .where((e) => e.trim().isNotEmpty)
                    .join(' • ');

                return CommonItemCard(
                  index: i + 1,
                  title: job.isEmpty ? '-' : job,
                  subtitle: subtitleText.isNotEmpty ? subtitleText : null,
                  actions: [
                    CommonCardBadge.status(status),
                  ],
                  bodyPadding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (from.isNotEmpty || to.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              if (from.isNotEmpty)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.trip_origin,
                                      size: 14,
                                      color: Colors.green,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'From: $from',
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              if (from.isNotEmpty && to.isNotEmpty)
                                const Padding(
                                  padding: EdgeInsets.only(left: 1),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Icon(
                                      Icons.more_vert,
                                      size: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              if (to.isNotEmpty)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.location_on,
                                      size: 14,
                                      color: Colors.red,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'To: $to',
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              if (mode.isNotEmpty ||
                                  (distance.isNotEmpty && distance != '0') ||
                                  (transitTime.isNotEmpty && transitTime != '0')) ...[
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    if (mode.isNotEmpty)
                                      Text('Mode: $mode', style: theme.textTheme.labelSmall),
                                    if (distance.isNotEmpty && distance != '0')
                                      Text(
                                        'Dist: $distance km',
                                        style: theme.textTheme.labelSmall,
                                      ),
                                    if (transitTime.isNotEmpty && transitTime != '0')
                                      Text(
                                        'Transit: $transitTime hrs',
                                        style: theme.textTheme.labelSmall,
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                if (jobType.isNotEmpty) _buildJobTypeBadge(jobType),
                                if (legBehavior.isNotEmpty)
                                  _buildLegBehaviorBadge(legBehavior),
                                if (jobLocation.isNotEmpty)
                                  _buildLocationBadge(jobLocation),
                                CommonCardBadge.dot(
                                  label: mandatory ? 'MANDATORY' : 'OPTIONAL',
                                  color: mandatory
                                      ? const Color(0xFFDC2626)
                                      : const Color(0xFF64748B),
                                ),
                                if (isUserAdded)
                                  CommonCardBadge.dot(
                                    label: 'USER ADDED',
                                    color: const Color(0xFF0D9488),
                                  ),
                              ],
                            ),
                          ),
                          if (tasks.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: () => _showTasksSheet(
                                context,
                                job.isNotEmpty ? job : 'Job #${i + 1}',
                                tasks,
                              ),
                              icon: const Icon(Icons.checklist, size: 15),
                              label: Text(
                                'Tasks (${tasks.length})',
                                style: const TextStyle(fontSize: 12),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _ExecutionMiniMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _ExecutionMiniMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 5),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: Color(0xFF64748B),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 6. BR/CN Tab (Read-Only matching Edit Booking Step 6)
// ---------------------------------------------------------------------------

class BookingBrCnTab extends StatelessWidget {
  final Map<String, dynamic> data;
  final BookingRequestModel? model;
  final bool isLoading;

  const BookingBrCnTab({
    super.key,
    required this.data,
    this.model,
    this.isLoading = false,
  });

  Future<void> _viewCnDetails(
    BuildContext context,
    String gcId,
    String gcNumber,
  ) async {
    if (gcId.trim().isEmpty) {
      CommonDetailsDialog.show(
        context,
        title: 'Consignment Note',
        details: [
          CommonDetailItem('CN Number', gcNumber),
        ],
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final apiService = Get.find<ApiService>();
      final response = await apiService.postJson(
        Endpoints.detailsGc(gcId),
        CNManagementFilter.fetchGcDetails,
      );

      if (context.mounted) {
        Navigator.of(context).pop();
      }

      if (response is Map && response['status'] == 'success') {
        final outer = response['data'];
        if (outer is Map && outer['data'] is Map && context.mounted) {
          _openCnDetailsSheet(
            context,
            Map<String, dynamic>.from(outer['data'] as Map),
          );
          return;
        }
      }
      SnackbarHelper.showError('Failed to retrieve CN details', title: "Error");
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop();
      }
      SnackbarHelper.showError('An error occurred: $e', title: "Error");
    }
  }

  void _openCnDetailsSheet(BuildContext context, Map<String, dynamic> gc) {
    final theme = Theme.of(context);
    final gcNo = _str(gc['gcNumber']);
    final status = _nestedName(gc['gcStatus'] ?? gc['status'], const ['codeValue', 'name']);
    final customer = _nestedName(gc['customer']);
    final consignor = _nestedName(gc['consignor']);
    final consignee = _nestedName(gc['consignee']);
    final bookingBranch = _nestedName(gc['bookingBranch']);
    final deliveryBranch = _nestedName(gc['deliveryBranch']);
    final gcDate = _formatDateTimeValue(gc['gcDate'] ?? gc['createdAt']);
    final edd = _formatDateTimeValue(gc['edd']);
    final totalPackages = _str(gc['totalPackages'] ?? gc['packages']);
    final totalWeight = _str(gc['actualWeight'] ?? gc['chargeWeight'] ?? gc['totalWeight']);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.92,
          builder: (ctx, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              ),
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: theme.dividerColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'CN Details',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),
                    Divider(height: 1, color: theme.dividerColor),
                    const SizedBox(height: 12),
                    _CnInfoRow('CN Number', gcNo),
                    _CnInfoRow('Status', status),
                    _CnInfoRow('CN Date', gcDate),
                    _CnInfoRow('EDD', edd),
                    _CnInfoRow('Customer', customer),
                    _CnInfoRow('Consignor', consignor),
                    _CnInfoRow('Consignee', consignee),
                    _CnInfoRow('Booking Branch', bookingBranch),
                    _CnInfoRow('Delivery Branch', deliveryBranch),
                    _CnInfoRow('Total Packages', totalPackages),
                    _CnInfoRow('Total Weight', totalWeight),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final items = extractBookingCns(data, model);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Attached CN',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E7FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${items.length}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3730A3),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            _buildEmptyStateCard(
              context,
              message: 'No CN attached',
              isLoading: isLoading,
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = items[index];
                final cnNumber = _str(item['number']);
                final cnId = _str(item['id']);

                return CommonItemCard(
                  index: index + 1,
                  title: 'CN Number: ${cnNumber.isEmpty ? cnId : cnNumber}',
                  subtitle: 'Consignment Note',
                  onView: () => _viewCnDetails(context, cnId, cnNumber),
                  onTap: () => _viewCnDetails(context, cnId, cnNumber),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Consignment Note',
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'View Details',
                            style: TextStyle(
                              color: scheme.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: scheme.primary,
                            size: 13,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _CnInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _CnInfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    if (value.trim().isEmpty || value == '-') return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BookingStickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  BookingStickyTabBarDelegate({required this.tabBar});

  @override
  double get minExtent => tabBar.preferredSize.height + 1;

  @override
  double get maxExtent => tabBar.preferredSize.height + 1;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(BookingStickyTabBarDelegate oldDelegate) =>
      tabBar != oldDelegate.tabBar;
}
