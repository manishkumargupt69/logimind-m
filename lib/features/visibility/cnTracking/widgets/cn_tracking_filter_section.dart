import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/core/utils/formatting_utils.dart';
import '../controllers/cn_tracking_controller.dart';
import '../models/cn_tracking_model.dart';
import '../../common/widgets/visibility_common_widgets.dart';

class CnTrackingTopBanner extends StatelessWidget {
  final CnTrackingSummaryModel cn;

  const CnTrackingTopBanner({super.key, required this.cn});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final gcNo = cn.cnNumber ?? '--';
    final statusStr = cn.status ?? 'Active';
    final custName = cn.customer?.trim() ?? '';
    final custCode = cn.customerCode ?? '';
    final custStr = custName.isNotEmpty
        ? (custCode.isNotEmpty ? "$custName ($custCode)" : custName)
        : custCode;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: getCardBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          "CN: $gcNo",
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                            color: isDark ? Colors.white : theme.primaryColor,
                          ),
                        ),
                        if (cn.cnType != null && cn.cnType!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: theme.primaryColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              cn.cnType!,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: theme.primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (custStr.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        "Customer: $custStr",
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: getSecondaryTextColor(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              CommonCardBadge.status(statusStr),
            ],
          ),
          if ((cn.bookingDate != null && cn.bookingDate!.isNotEmpty) ||
              (cn.service != null && cn.service!.isNotEmpty)) ...[
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (cn.bookingDate != null && cn.bookingDate!.isNotEmpty)
                  Text(
                    "Booking Date: ${FormattingUtils.formatDateString(cn.bookingDate) ?? cn.bookingDate}",
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: getSecondaryTextColor(context),
                    ),
                  ),
                if (cn.service != null && cn.service!.isNotEmpty)
                  Text(
                    "Service: ${cn.service}",
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: theme.primaryColor,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class CnTrackingFilterSection extends StatelessWidget {
  final CnTrackingController controller;

  const CnTrackingFilterSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Obx(() {
        final mode = controller.searchType.value;
        final hasCustomer = controller.selectedCustomerId.value.isNotEmpty;
        final hasBooking = controller.selectedBookingId.value.isNotEmpty;

        return Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: SearchableDropdown<String>(
                    label: "cn_tracking_search_by".tr,
                    hint: "cn_tracking_select_mode".tr,
                    value: mode,
                    items: [
                      SearchableDropdownItem(value: 'Customer', label: 'cn_tracking_customer'.tr),
                      SearchableDropdownItem(value: 'Booking', label: 'cn_tracking_booking'.tr),
                      SearchableDropdownItem(value: 'CN', label: 'CN'),
                    ],
                    onChanged: (val) {
                      if (val != null) controller.onSearchTypeChanged(val);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildPrimarySelectorForMode(mode),
                ),
              ],
            ),
            if (mode == 'Customer' && hasCustomer) ...[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: _buildBookingDropdownForCustomer(controller.selectedCustomerId.value),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: hasBooking
                        ? _buildGcDropdownForBooking(controller.selectedBookingId.value)
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ] else if (mode == 'Booking' && hasBooking) ...[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: _buildGcDropdownForBooking(controller.selectedBookingId.value),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(child: SizedBox.shrink()),
                ],
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _buildPrimarySelectorForMode(String mode) {
    if (mode == 'Customer') {
      return LazyMockupSearchableDropdown<String>(
        label: "cn_tracking_customer".tr,
        hint: "cn_tracking_select_customer".tr,
        value: controller.selectedCustomerId.value.isEmpty ? null : controller.selectedCustomerId.value,
        selectedOptionData: controller.selectedCustomerId.value.isEmpty ? null : controller.selectedCustomerData,
        endpoint: controller.customerSearchEndpoint,
        payload: controller.customerSearchPayload,
        optionLabel: "nameCode",
        optionValue: "id",
        labelField: "nameCode",
        onChanged: (val) {},
        onOptionSelected: (data) {
          if (data != null) {
            controller.onCustomerSelected(data['id']?.toString(), Map<String, dynamic>.from(data));
          } else {
            controller.onCustomerSelected(null, null);
          }
        },
      );
    } else if (mode == 'Booking') {
      return LazyMockupSearchableDropdown<String>(
        label: "cn_tracking_booking".tr,
        hint: "cn_tracking_select_booking".tr,
        value: controller.selectedBookingId.value.isEmpty ? null : controller.selectedBookingId.value,
        selectedOptionData: controller.selectedBookingId.value.isEmpty ? null : controller.selectedBookingData,
        endpoint: controller.bookingSearchEndpoint,
        payload: controller.bookingSearchPayload,
        optionLabel: "bookingNo",
        optionValue: "bookingNo",
        labelField: "bookingNo",
        onChanged: (val) {},
        onOptionSelected: (data) {
          if (data != null) {
            controller.onBookingSelected(data['bookingNo']?.toString(), Map<String, dynamic>.from(data));
          } else {
            controller.onBookingSelected(null, null);
          }
        },
      );
    } else {
      return LazyMockupSearchableDropdown<String>(
        label: "cn_tracking_cn_number".tr,
        hint: "cn_tracking_select_cn".tr,
        value: controller.selectedGcId.value.isEmpty ? null : controller.selectedGcId.value,
        selectedOptionData: controller.selectedGcId.value.isEmpty ? null : controller.selectedGcData,
        endpoint: controller.gcSearchEndpoint,
        payload: controller.gcSearchPayload,
        optionLabel: "gcNumber",
        optionValue: "gcNumber",
        labelField: "gcNumber",
        onChanged: (val) {},
        onOptionSelected: (data) {
          if (data != null) {
            controller.onGcSelected(data['gcNumber']?.toString(), Map<String, dynamic>.from(data));
          } else {
            controller.onGcSelected(null, null);
          }
        },
      );
    }
  }

  Widget _buildBookingDropdownForCustomer(String customerId) {
    return LazyMockupSearchableDropdown<String>(
      label: "cn_tracking_booking".tr,
      hint: "cn_tracking_select_booking".tr,
      value: controller.selectedBookingId.value.isEmpty ? null : controller.selectedBookingId.value,
      selectedOptionData: controller.selectedBookingId.value.isEmpty ? null : controller.selectedBookingData,
      endpoint: controller.bookingSearchEndpoint,
      payload: controller.getBookingSearchPayloadForCustomer(customerId),
      optionLabel: "bookingNo",
      optionValue: "bookingNo",
      labelField: "bookingNo",
      onChanged: (val) {},
      onOptionSelected: (data) {
        if (data != null) {
          controller.onBookingSelected(data['bookingNo']?.toString(), Map<String, dynamic>.from(data));
        } else {
          controller.onBookingSelected(null, null);
        }
      },
    );
  }

  Widget _buildGcDropdownForBooking(String bookingId) {
    final targetId = controller.selectedBookingData['id']?.toString() ?? bookingId;
    return LazyMockupSearchableDropdown<String>(
      label: "cn_tracking_cn_number".tr,
      hint: "cn_tracking_select_cn".tr,
      value: controller.selectedGcId.value.isEmpty ? null : controller.selectedGcId.value,
      selectedOptionData: controller.selectedGcId.value.isEmpty ? null : controller.selectedGcData,
      endpoint: controller.gcSearchEndpoint,
      payload: controller.getGcSearchPayloadForBooking(targetId),
      optionLabel: "gcNumber",
      optionValue: "gcNumber",
      labelField: "gcNumber",
      onChanged: (val) {},
      onOptionSelected: (data) {
        if (data != null) {
          controller.onGcSelected(data['gcNumber']?.toString(), Map<String, dynamic>.from(data));
        } else {
          controller.onGcSelected(null, null);
        }
      },
    );
  }
}
