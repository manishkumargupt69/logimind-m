import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/enums/form_type.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/features/orderManagement/cnManagement/views/cn_form_screen.dart';
import 'package:transportation/routes/app_routes.dart';
import '../controllers/booking_request_controller.dart';
import '../models/booking_request_model.dart';
import '../views/booking_request_details_screen.dart';
import 'booking_cn_list_dialog.dart';
import 'booking_trip_list_dialog.dart';
import 'booking_execution_plan_dialog.dart';
import 'booking_pod_list_dialog.dart';

class BookingCard extends StatelessWidget {
  final BookingRequestModel booking;

  const BookingCard({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final isDark = theme.brightness == Brightness.dark;

    final id = booking.id;
    final bookingNo = booking.displayBookingNo;
    final gcNumber = booking.gcNumber ?? '';
    final isGCGenerated = booking.isGCGenerated;
    final customerRefNo = booking.customerRefNo ?? '';
    final status = booking.displayStatus;
    final customerName = booking.displayCustomerName;
    final consignorName = booking.consignorName ?? '';
    final consigneeName = booking.consigneeName ?? '';
    final pickup = booking.formattedPickupDate;
    final routeText = booking.routeText;
    final totalAmount = booking.formattedTotalAmount;
    final needPickup = booking.needPickupText;
    final isConfirmed = booking.isConfirmed;
    final isSubmitted = booking.isSubmitted;
    final weightDisplay = booking.weightDisplay;
    final serviceDisplay = booking.serviceDisplay;
    final extraMetricDisplay = booking.extraMetricDisplay;

    void openDetails() {
      Get.to(() => BookingRequestDetailsScreen(model: booking));
    }

    return CommonCard(
      onTap: openDetails,
      header: CommonCardHeader(
        title: bookingNo,
        date: pickup,
        subtitle: (isGCGenerated && gcNumber.isNotEmpty)
            ? gcNumber
            : (customerRefNo.isNotEmpty ? 'REF: $customerRefNo' : 'BOOKING REQUEST'),
        actions: [
          Theme(
            data: Theme.of(context).copyWith(
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
            ),
            child: PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              tooltip: 'More actions',
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: const Icon(
                  Icons.more_vert_rounded,
                  size: 16,
                  color: Color(0xFF475569),
                ),
              ),
              onSelected: (value) async {
                if (value == 'confirm') {
                  _showConfirmDialog(context, id, booking.bookingNo ?? '');
                } else if (value == 'view') {
                  openDetails();
                } else if (value == 'visibility') {
                  final bNumber = (booking.bookingNo ?? '').replaceAll('#', '').trim();
                  final target = bNumber.isNotEmpty ? bNumber : id;
                  if (target.isNotEmpty) {
                    Get.toNamed(
                      AppRoutes.orderVisibility,
                      arguments: {
                        'bookingNumber': target,
                        'bookingNo': target,
                        'bookingId': id,
                      },
                    );
                  }
                } else if (value == 'cn_list') {
                  showCnListDialog(context, booking);
                } else if (value == 'trip_list') {
                  showTripListDialog(context, booking);
                } else if (value == 'execution_plan') {
                  showExecutionPlanDialog(context, booking);
                } else if (value == 'pod') {
                  showPodListDialog(context, booking);
                } else if (value == 'edit') {
                  if (id.isNotEmpty) {
                    Get.to(
                      () => const CnFormScreen(formType: FormType.bookingRequest),
                      arguments: {
                        'mode': 'edit',
                        'id': id,
                        'formType': FormType.bookingRequest,
                      },
                    )?.then((_) {
                      if (Get.isRegistered<BookingRequestController>()) {
                        Get.find<BookingRequestController>().refreshList();
                      }
                    });
                  }
                }
              },
              itemBuilder: (context) => [
                if (isSubmitted && id.isNotEmpty)
                  const PopupMenuItem<String>(
                    value: 'confirm',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_outline_rounded, size: 16, color: Color(0xFF10B981)),
                        SizedBox(width: 8),
                        Text(
                          'Confirm Booking',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                const PopupMenuItem<String>(
                  value: 'view',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.visibility_outlined, size: 16, color: Color(0xFF1D4ED8)),
                      SizedBox(width: 8),
                      Text(
                        'View Details',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'visibility',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.track_changes_rounded, size: 16, color: Color(0xFFD97706)),
                      SizedBox(width: 8),
                      Text(
                        'Visibility',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'edit',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 16, color: primaryColor),
                      const SizedBox(width: 8),
                      const Text(
                        'Edit Booking',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ),
                if (id.isNotEmpty)
                  const PopupMenuItem<String>(
                    value: 'cn_list',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.list_alt_rounded, size: 16, color: Color(0xFF0284C7)),
                        SizedBox(width: 8),
                        Text(
                          'CN List',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (id.isNotEmpty)
                  const PopupMenuItem<String>(
                    value: 'trip_list',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.local_shipping_outlined, size: 16, color: Color(0xFF0D9488)),
                        SizedBox(width: 8),
                        Text(
                          'Trip List',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (id.isNotEmpty)
                  const PopupMenuItem<String>(
                    value: 'execution_plan',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.account_tree_outlined, size: 16, color: Color(0xFFD97706)),
                        SizedBox(width: 8),
                        Text(
                          'Execution Plan',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (id.isNotEmpty)
                  const PopupMenuItem<String>(
                    value: 'pod',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.assignment_turned_in_outlined, size: 16, color: Color(0xFF8B5CF6)),
                        SizedBox(width: 8),
                        Text(
                          'POD',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      bodyPadding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Customer Name | Badges (Pickup / Status)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  customerName,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (needPickup.isNotEmpty) ...[
                    CommonCardBadge.dot(
                      label: 'PICKUP: ${needPickup.toUpperCase()}',
                      color: (needPickup.toLowerCase() == 'yes' || needPickup.toLowerCase() == 'true')
                          ? const Color(0xFF047857)
                          : const Color(0xFFB45309),
                    ),
                    const SizedBox(width: 6),
                  ],
                  if (status.isNotEmpty)
                    CommonCardBadge.status(status),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 2: Route / Locations | Total Amount
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  routeText.isNotEmpty ? routeText : '—',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (totalAmount.isNotEmpty && totalAmount != '-') ...[
                const SizedBox(width: 12),
                RichText(
                  text: TextSpan(
                    text: 'TOTAL: ',
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF94A3B8),
                      letterSpacing: 0.5,
                    ),
                    children: [
                      TextSpan(
                        text: '₹$totalAmount',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),

          // Row 3: Metrics (3 columns with clean vertical dividers)
          CommonCardStatsRow(
            items: [
              CommonCardStatItem(
                label: 'WEIGHT',
                value: weightDisplay,
              ),
              CommonCardStatItem(
                label: 'SERVICE',
                value: serviceDisplay,
              ),
              CommonCardStatItem(
                label: 'VEHICLE / GC',
                value: extraMetricDisplay,
                alignment: CrossAxisAlignment.end,
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 4: Consignor & Consignee boxes
          CommonCardRow(
            leftLabel: 'CONSIGNOR',
            leftValue: consignorName.isNotEmpty ? consignorName : '—',
            rightLabel: 'CONSIGNEE',
            rightValue: consigneeName.isNotEmpty ? consigneeName : '—',
            rightAlignRightColumn: true,
          ),
        ],
      ),
    );
  }

  void _showConfirmDialog(
    BuildContext context,
    String id,
    String bookingNo,
  ) async {
    final confirmed = await showCommonConfirmationDialog(
      context: context,
      title: 'Confirm Booking',
      message: 'Are you sure you want to confirm booking #${bookingNo.isEmpty ? 'Request' : bookingNo}?',
      confirmText: 'Confirm Booking',
      confirmColor: const Color(0xFF10B981),
      icon: Icons.check_circle_outline_rounded,
      iconColor: const Color(0xFF10B981),
      iconBackgroundColor: const Color(0xFFECFDF5),
    );

    if (confirmed == true && id.isNotEmpty) {
      if (Get.isRegistered<BookingRequestController>()) {
        Get.find<BookingRequestController>().confirmBooking(id);
      }
    }
  }
}
