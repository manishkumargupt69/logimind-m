import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/enums/form_type.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/utils/formatting_utils.dart';
import 'package:transportation/core/widgets/cards/common_item_card.dart';
import 'package:transportation/features/orderManagement/bookingRequest/views/booking_request_details_screen.dart';
import 'package:transportation/features/orderManagement/cnManagement/filter/cn_filter.dart';
import 'package:transportation/features/orderManagement/cnManagement/views/cn_form_screen.dart';
import '../controllers/cn_form_controller.dart';

class BrCnStep extends StatelessWidget {
  final CnFormController controller;

  const BrCnStep({super.key, required this.controller});

  void _createCnFromBooking(BuildContext context) async {
    final bookingId = controller.editingGcId.value ?? controller.selectedBookingId.value;
    if (bookingId == null || bookingId.isEmpty) {
      SnackbarHelper.showInfo(
        'Please save the booking request first before adding a CN.',
        title: 'Notice',
      );
      return;
    }
    final uniqueTag = 'cn_create_${bookingId}_${DateTime.now().millisecondsSinceEpoch}';
    await Get.to(
      () => CnFormScreen(
        formType: FormType.cn,
        tag: uniqueTag,
        initialBookingId: bookingId,
      ),
      arguments: {
        'mode': 'createFromBooking',
        'formType': FormType.cn,
        'bookingId': bookingId,
        'bookingNo': controller.editingGcNumber.value ?? controller.booking.value ?? '',
        'customerId': controller.selectedCustomerId.value ?? '',
        'customerName': controller.customer.value ?? '',
      },
      preventDuplicates: false,
    );

    if (bookingId.isNotEmpty) {
      controller.loadGcForEdit(bookingId);
    }
  }

  Future<void> _viewBookingDetails(BuildContext context, String bookingId) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      final apiService = Get.find<ApiService>();
      final uri = Endpoints.detailsBooking(bookingId);
      final body = CNManagementFilter.fetchBookingDetails;
      final response = await apiService.postJson(uri, body);

      if (context.mounted) {
        Navigator.of(context).pop();
      }

      if (response is Map && response['status'] == 'success') {
        final data = response['data'];
        if (data is Map && data['data'] is Map && context.mounted) {
          Get.to(() => BookingRequestDetailsScreen(data: Map<String, dynamic>.from(data['data'] as Map)));
        } else {
          SnackbarHelper.showError('Unable to parse booking details response');
        }
      } else {
        SnackbarHelper.showError('Failed to retrieve booking details');
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop();
      }
      SnackbarHelper.showError('An error occurred: $e');
    }
  }

  Future<void> _viewCnDetails(BuildContext context, String gcId) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      final apiService = Get.find<ApiService>();
      final uri = Endpoints.detailsGc(gcId);
      final body = CNManagementFilter.fetchGcDetails;
      final response = await apiService.postJson(uri, body);

      if (context.mounted) {
        Navigator.of(context).pop();
      }

      if (response is Map && response['status'] == 'success') {
        final data = response['data'];
        if (data is Map && data['data'] is Map && context.mounted) {
          _openDetailsSheet(context, Map<String, dynamic>.from(data['data'] as Map), title: 'CN Details');
        } else {
          SnackbarHelper.showError('Unable to parse CN details response');
        }
      } else {
        SnackbarHelper.showError('Failed to retrieve CN details');
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop();
      }
      SnackbarHelper.showError('An error occurred: $e');
    }
  }

  void _openDetailsSheet(BuildContext context, Map<String, dynamic> data, {required String title}) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.78,
          minChildSize: 0.45,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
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
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Get.back(),
                          child: Icon(
                            Icons.close,
                            size: 20,
                            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Divider(height: 1, color: theme.dividerColor),
                    const SizedBox(height: 10),

                    _Section(
                      title: 'Basic',
                      children: [
                        _InfoRow(
                          label: title.contains('CN') ? 'CN Number' : 'Booking Number',
                          value: FormattingUtils.s(data['gcNumber'] ?? data['bookingNo']),
                          icon: Icons.tag,
                        ),
                        _InfoRow(
                          label: 'Status',
                          value: FormattingUtils.s(FormattingUtils.map(data['gcStatus'] ?? data['brStatus'])?['codeValue']),
                          icon: Icons.info_outline,
                        ),
                        _InfoRow(
                          label: 'Date',
                          value: FormattingUtils.formatDateTime(data['gcDate'] ?? data['brDateTime'] ?? data['bookingRequestDate']),
                          icon: Icons.calendar_today_outlined,
                        ),
                      ],
                    ),

                    _Section(
                      title: 'Customer & Contract',
                      children: [
                        _InfoRow(
                          label: 'Customer',
                          value: FormattingUtils.s(FormattingUtils.map(data['customer'])?['customerName'] ?? data['customerName']),
                          icon: Icons.business,
                        ),
                        _InfoRow(
                          label: 'Contract',
                          value: FormattingUtils.s(FormattingUtils.map(data['customerContract'])?['nameCode']),
                          icon: Icons.description_outlined,
                        ),
                      ],
                    ),

                    _Section(
                      title: 'Shipping Parties',
                      children: [
                        _InfoRow(
                          label: 'Consignor',
                          value: FormattingUtils.s(FormattingUtils.map(data['consignor'])?['name'] ?? data['consignorName']),
                          icon: Icons.storefront,
                        ),
                        _InfoRow(
                          label: 'Consignor Address',
                          value: FormattingUtils.s(data['consignorAddress']),
                          icon: Icons.location_on_outlined,
                        ),
                        _InfoRow(
                          label: 'Consignee',
                          value: FormattingUtils.s(FormattingUtils.map(data['consignee'])?['name'] ?? data['consigneeName']),
                          icon: Icons.person_outline,
                        ),
                        _InfoRow(
                          label: 'Consignee Address',
                          value: FormattingUtils.s(data['consigneeAddress']),
                          icon: Icons.location_on_outlined,
                        ),
                      ],
                    ),

                    _Section(
                      title: 'Branches & Service',
                      children: [
                        _InfoRow(
                          label: 'Booking Branch',
                          value: FormattingUtils.s(FormattingUtils.map(data['bookingBranch'])?['nameCode']),
                          icon: Icons.account_tree_outlined,
                        ),
                        _InfoRow(
                          label: 'Serving Branch',
                          value: FormattingUtils.s(FormattingUtils.map(data['servingBranch'])?['nameCode']),
                          icon: Icons.local_shipping_outlined,
                        ),
                        _InfoRow(
                          label: 'Delivery Branch',
                          value: FormattingUtils.s(FormattingUtils.map(data['deliveryBranch'])?['nameCode']),
                          icon: Icons.warehouse_outlined,
                        ),
                        _InfoRow(
                          label: 'Service',
                          value: FormattingUtils.s(FormattingUtils.map(data['service'])?['serviceName']),
                          icon: Icons.miscellaneous_services_outlined,
                        ),
                      ],
                    ),

                    _Section(
                      title: 'Audit',
                      children: [
                        _InfoRow(
                          label: 'Created By',
                          value: FormattingUtils.s(data['createdBy']),
                          icon: Icons.person_outline,
                        ),
                        _InfoRow(
                          label: 'Created At',
                          value: FormattingUtils.formatDateTime(data['createdAt']),
                          icon: Icons.schedule,
                        ),
                      ],
                    ),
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

    return Obx(() {
      final isBooking = controller.formType.value == FormType.bookingRequest;
      final rawItems = controller.relatedBrCnItems;

      final currentBookingNo = (controller.editingGcNumber.value ?? controller.booking.value ?? '').trim();
      final items = <Map<String, dynamic>>[];
      if (rawItems.isNotEmpty) {
        if (isBooking) {
          // Booking form: ONLY show generated CNs!
          items.addAll(rawItems.where((it) {
            final t = it['type']?.toString().toUpperCase() ?? '';
            final num = it['number']?.toString().trim() ?? '';
            if (t != 'CN') return false;
            if (num.isEmpty) return false;
            if (num.toUpperCase().startsWith('BR')) return false;
            if (currentBookingNo.isNotEmpty && num == currentBookingNo) return false;
            return true;
          }));
        } else {
          // CN management form: ONLY show generated bookings!
          items.addAll(rawItems.where((it) {
            final t = it['type']?.toString().toUpperCase() ?? '';
            final num = it['number']?.toString().trim() ?? '';
            final id = it['id']?.toString().trim() ?? '';
            if (t != 'BR') return false;
            if (num.isEmpty && id.isEmpty) return false;
            return true;
          }));
        }
      } else if (!isBooking) {
        final bId = controller.selectedBookingId.value?.trim() ?? '';
        final bNo = controller.booking.value?.trim() ?? '';
        if (bId.isNotEmpty || bNo.isNotEmpty) {
          items.add({
            'id': bId.isNotEmpty ? bId : bNo,
            'number': bNo.isNotEmpty ? bNo : bId,
            'type': 'BR',
          });
        }
      }

      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isBooking ? 'Attached CN' : 'Attached BR',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isBooking) ...[
                      ElevatedButton.icon(
                        onPressed: () => _createCnFromBooking(context),
                        icon: const Icon(Icons.add, size: 16, color: Colors.white),
                        label: const Text(
                          'Add CN',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD97706),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${items.length}',
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (items.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.link_off_rounded,
                        size: 56,
                        color: theme.disabledColor,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        isBooking ? 'No CN Attached Yet' : 'No Booking Attached',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isBooking
                            ? 'Tap "Add CN" to generate a Consignment Note from this booking request.'
                            : 'Go back to Basic Info and select a booking from the list.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      if (isBooking) ...[
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _createCnFromBooking(context),
                          icon: const Icon(Icons.add, size: 18, color: Colors.white),
                          label: const Text(
                            'Add CN',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD97706),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final itemType = item['type']?.toString().toUpperCase() ?? (isBooking ? 'CN' : 'BR');
                  final itemNumber = item['number']?.toString() ?? '';
                  final itemId = item['id']?.toString() ?? '';
                  final isBr = itemType == 'BR';

                  return CommonItemCard(
                    index: index + 1,
                    title: '${isBr ? "Booking Number" : "CN Number"}: ${itemNumber.isEmpty ? itemId : itemNumber}',
                    subtitle: isBr ? 'Booking Request' : 'Consignment Note',
                    onView: () {
                      if (isBr) {
                        _viewBookingDetails(context, itemId);
                      } else {
                        _viewCnDetails(context, itemId);
                      }
                    },
                    onTap: () {
                      if (isBr) {
                        _viewBookingDetails(context, itemId);
                      } else {
                        _viewCnDetails(context, itemId);
                      }
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isBr ? 'Booking Details' : 'Consignment Note',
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
    });
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visibleChildren = children.where((child) => child is! SizedBox).toList();
    if (visibleChildren.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              color: theme.primaryColor,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          ...visibleChildren,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;

  const _InfoRow({required this.label, required this.value, this.icon});

  @override
  Widget build(BuildContext context) {
    if (value.trim().isEmpty || value == '-') return const SizedBox.shrink();

    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: theme.colorScheme.primary.withValues(alpha: 0.7)),
            const SizedBox(width: 8),
          ],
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
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}