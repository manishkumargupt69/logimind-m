import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/bid_completed_controller.dart';
import '../widgets/response_sheet.dart';
import 'package:transportation/features/vendorPortal/bid_pending/controllers/bid_pending_controller.dart';

class BidCompletedScreen extends StatelessWidget {
  const BidCompletedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.isRegistered<BidCompletedController>()
        ? Get.find<BidCompletedController>()
        : Get.put(BidCompletedController());

    return Obx(() {
      final isSorted =
          c.sortBy.value.isNotEmpty && c.sortBy.value != 'tripNumber';
      final hasActiveFilters = c.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      final count =
          c.totalRecords.value > 0 ? c.totalRecords.value : c.bids.length;

      final q = c.query.value.trim().toLowerCase();
      final filteredList = c.bids.where((b) {
        if (q.isEmpty) return true;
        final hay = [
          b.bidNumber,
          b.tripNumber,
          b.rfqNumber,
          b.status,
          b.supplierCodeValue,
          b.bidType,
        ].whereType<String>().join(' ').toLowerCase();
        return hay.contains(q);
      }).toList();

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'Bid Completed',
        subtitle: 'Total $count completed bids',
        showSearch: true,
        isSearchActive: c.query.value.isNotEmpty,
        onSearchClosed: () {
          c.query.value = '';
        },
        searchBar: CommonSearchBar(
          hintText: 'Search by Bid, Trip, Type or Status...',
          initialValue: c.query.value,
          onSearch: (val) {
            c.query.value = val;
          },
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context, c),
        showRefresh: true,
        onRefresh: () => c.fetchBids(resetPage: true),
        body: CommonPagedListView<BidListItem>(
          items: filteredList,
          isLoading: c.isLoading.value && c.bids.isEmpty,
          isLoadingMore: c.isLoading.value && c.bids.isNotEmpty,
          totalRecords: c.totalRecords.value,
          errorMessage: c.errorMessage.value,
          onRefresh: () => c.fetchBids(resetPage: true),
          onLoadMore: () => c.fetchBids(resetPage: false),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
          emptyIcon: Icons.gavel_outlined,
          emptyTitle: 'No completed bids found',
          emptySubtitle: c.errorMessage.value.isEmpty
              ? 'Try modifying your search or click refresh.'
              : c.errorMessage.value,
          itemBuilder: (context, bid, index) => _BidCompletedCard(bid: bid),
        ),
      );
    });
  }

  Future<void> _showFilterSortSheet(
    BuildContext context,
    BidCompletedController c,
  ) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'Trip Number',
          field: 'tripNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Bid Number',
          field: 'bidNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Bid Type',
          field: 'bidType',
          type: ColumnDataType.dropdown,
          options: ['VEHICLE', 'EQUIPMENT', 'HANDLER'],
        ),
        FilterColumn(
          label: 'Asking Price',
          field: 'askingPrice',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Bid Date',
          field: 'bidDate',
          type: ColumnDataType.date,
        ),
        FilterColumn(
          label: 'Last Response Date',
          field: 'lastResponseDate',
          type: ColumnDataType.date,
        ),
        FilterColumn(
          label: 'Status',
          field: 'supplierStatus',
          type: ColumnDataType.dropdown,
          options: [
            'CANCELLED',
            'RESPONDED',
            'SELECTED',
            'COMPLETED',
            'REJECTED',
          ],
        ),
      ],
      initialFilters: c.activeFilters,
      sortOptions: const [
        SortOption(label: 'Trip Number', value: 'tripNumber'),
        SortOption(label: 'Bid Number', value: 'bidNumber'),
        SortOption(label: 'Bid Type', value: 'bidType'),
        SortOption(label: 'Asking Price', value: 'askingPrice'),
        SortOption(label: 'Bid Date', value: 'bidDate'),
        SortOption(label: 'Last Response Date', value: 'lastResponseDate'),
        SortOption(label: 'Status', value: 'supplierStatus'),
      ],
      initialSortBy: c.sortBy.value,
      initialSortOrder: c.sortOrder.value,
    );

    if (result != null) {
      c.activeFilters.assignAll(result.filters);
      c.sortBy.value = result.sortBy;
      c.sortOrder.value = result.sortOrder;
      c.fetchBids(resetPage: true);
    }
  }
}

class _BidCompletedCard extends StatelessWidget {
  final BidListItem bid;

  const _BidCompletedCard({required this.bid});

  Widget _typeBadge(String text) {
    Color bg;
    Color textColor;
    Color dotColor;

    final lower = text.toLowerCase();
    if (lower.contains('vehicle')) {
      bg = const Color(0xFFECFDF5);
      textColor = const Color(0xFF047857);
      dotColor = const Color(0xFF10B981);
    } else if (lower.contains('equipment')) {
      bg = const Color(0xFFEFF6FF);
      textColor = const Color(0xFF1D4ED8);
      dotColor = const Color(0xFF3B82F6);
    } else if (lower.contains('handler')) {
      bg = const Color(0xFFF3E8FF);
      textColor = const Color(0xFF5B30A6);
      dotColor = const Color(0xFF8B5CF6);
    } else {
      bg = const Color(0xFFFFFBEB);
      textColor = const Color(0xFFB45309);
      dotColor = const Color(0xFFF59E0B);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            text.toUpperCase(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: textColor,
              fontSize: 9.5,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color bg;
    Color textColor;
    final val = status.toUpperCase().trim();

    if (val == 'COMPLETED' ||
        val == 'APPROVED' ||
        val == 'RESPONDED' ||
        val == 'SELECTED') {
      bg = const Color(0xFFECFDF5);
      textColor = const Color(0xFF047857);
    } else if (val == 'DRAFT' || val == 'CREATED') {
      bg = const Color(0xFFF3E8FF);
      textColor = const Color(0xFF5B30A6);
    } else if (val == 'UNDER REVIEW' ||
        val == 'PENDING' ||
        val == 'INTERESTED') {
      bg = const Color(0xFFEFF6FF);
      textColor = const Color(0xFF1D4ED8);
    } else if (val == 'CANCELLED' || val == 'REJECTED') {
      bg = const Color(0xFFFFF1F2);
      textColor = const Color(0xFFBE123C);
    } else {
      bg = const Color(0xFFFFFBEB);
      textColor = const Color(0xFFB45309);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        val,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: textColor,
          fontSize: 9.5,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildInfoBox({
    required String label,
    required String value,
    CrossAxisAlignment alignment = CrossAxisAlignment.start,
  }) {
    return Column(
      crossAxisAlignment: alignment,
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
          style: const TextStyle(
            fontSize: 11.0,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF5B30A6);

    final bidNumber =
        (bid.bidNumber != null && bid.bidNumber!.trim().isNotEmpty)
            ? bid.bidNumber!.trim()
            : 'Bid #${bid.id.substring(0, min(6, bid.id.length))}';
    final tripNumber = (bid.tripNumber ?? '').trim();
    final rfqNumber = (bid.rfqNumber ?? '').trim();

    final status = (bid.supplierCodeValue.isNotEmpty
            ? bid.supplierCodeValue
            : (bid.displayStatus.isNotEmpty
                ? bid.displayStatus
                : (bid.status ?? '')))
        .trim();
    final bidType = (bid.bidType ?? '').trim();
    final askingPrice = bid.askingPrice;

    String formattedBidDate = '';
    try {
      final raw = bid.bidDate ?? bid.createdAt;
      if (raw != null && raw.isNotEmpty) {
        final parsed = DateTime.parse(raw.replaceFirst(' ', 'T')).toLocal();
        formattedBidDate = DateFormat('dd/MM/yyyy').format(parsed);
      }
    } catch (_) {
      formattedBidDate = bid.bidDate ?? bid.createdAt ?? '';
    }

    String formattedFullBidDate = '';
    try {
      final raw = bid.bidDate ?? bid.createdAt;
      if (raw != null && raw.isNotEmpty) {
        final parsed = DateTime.parse(raw.replaceFirst(' ', 'T')).toLocal();
        formattedFullBidDate = DateFormat('dd-MMM-yyyy, HH:mm').format(parsed);
      }
    } catch (_) {
      formattedFullBidDate = bid.bidDate ?? bid.createdAt ?? '—';
    }

    String formattedLastResponseDate = '';
    try {
      final raw = bid.lastResponseDate;
      if (raw != null && raw.isNotEmpty) {
        final parsed = DateTime.parse(raw.replaceFirst(' ', 'T')).toLocal();
        formattedLastResponseDate =
            DateFormat('dd-MMM-yyyy, HH:mm').format(parsed);
      }
    } catch (_) {
      formattedLastResponseDate = bid.lastResponseDate ?? '—';
    }

    final routeText = (bid.source != null &&
            bid.source!.isNotEmpty &&
            bid.destination != null &&
            bid.destination!.isNotEmpty)
        ? '${bid.source!.trim()} ➔ ${bid.destination!.trim()}'
        : (bid.route != null && bid.route!.isNotEmpty
            ? bid.route!.trim()
            : '—');

    final modeText = (bid.mode ?? '—').trim();
    final typeText = bidType.isEmpty ? '—' : bidType;

    String distanceText = '—';
    if (bid.distance != null && bid.distance!.isNotEmpty) {
      final distNum = double.tryParse(bid.distance!);
      if (distNum != null) {
        distanceText = distNum > 0
            ? '${NumberFormat('#,##,###.#').format(distNum)} km'
            : '—';
      } else {
        distanceText = '${bid.distance} km';
      }
    }

    final weightText = (bid.totalWeight != null &&
            bid.totalWeight!.isNotEmpty &&
            bid.totalWeight != '0')
        ? '${bid.totalWeight} T'
        : '—';
    final volumeText = (bid.totalVolume != null &&
            bid.totalVolume!.isNotEmpty &&
            bid.totalVolume != '0')
        ? '${bid.totalVolume} CFT'
        : '—';
    final weightVolText = '$weightText / $volumeText';

    return CommonCard(
      header: CommonCardHeader(
        title: bidNumber,
        subtitle: tripNumber.isNotEmpty
            ? 'Trip: $tripNumber'
            : (rfqNumber.isNotEmpty ? 'RFQ: $rfqNumber' : 'ID: ${bid.id}'),
        date: formattedBidDate.isNotEmpty ? formattedBidDate : null,
        actions: [
          // Response Edit Button (Brand Purple with gavel icon)
          InkWell(
            onTap: () => openCompletedResponseDialog(context, bid),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.gavel_outlined,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 6),
          // View Button
          CommonCardViewButton(
            onTap: () => _showBidDetailSheet(context, bid),
            color: const Color(0xFF1D4ED8),
          ),
        ],
      ),
      bodyPadding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Item Category / Display Name & Type + Status Badges
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  bidType.isNotEmpty
                      ? '$bidType BID'
                      : (routeText != '—' ? routeText : 'BID DETAILS'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (bidType.isNotEmpty) ...[
                    _typeBadge(bidType),
                    const SizedBox(width: 6),
                  ],
                  _statusBadge(status.isNotEmpty ? status : 'COMPLETED'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 2: Mode | Type
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  text: 'MODE: ',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF94A3B8),
                    letterSpacing: 0.5,
                  ),
                  children: [
                    TextSpan(
                      text: modeText.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
              RichText(
                text: TextSpan(
                  text: 'TYPE: ',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF94A3B8),
                    letterSpacing: 0.5,
                  ),
                  children: [
                    TextSpan(
                      text: typeText.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 3: Asking Price | Distance | Weight & Vol
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ASKING PRICE',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      askingPrice == null
                          ? '₹0'
                          : '₹${NumberFormat('#,##,###').format(askingPrice)}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 20,
                width: 1,
                color: const Color(0xFFE2E8F0),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'DISTANCE',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      distanceText,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 20,
                width: 1,
                color: const Color(0xFFE2E8F0),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'WEIGHT / VOL',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      weightVolText,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (formattedFullBidDate.isNotEmpty ||
              formattedLastResponseDate.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: _buildInfoBox(
                    label: 'BID DATE',
                    value: formattedFullBidDate.isNotEmpty
                        ? formattedFullBidDate
                        : '—',
                    alignment: CrossAxisAlignment.start,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: _buildInfoBox(
                    label: 'LAST RESPONSE DATE',
                    value: formattedLastResponseDate.isNotEmpty
                        ? formattedLastResponseDate
                        : '—',
                    alignment: CrossAxisAlignment.end,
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

// Launches CommonDetailsSheet populated with BidCompleted properties (JobSheet style)
void _showBidDetailSheet(BuildContext context, BidListItem bid) {
  final bidNumber =
      (bid.bidNumber != null && bid.bidNumber!.trim().isNotEmpty)
          ? bid.bidNumber!.trim()
          : 'Bid #${bid.id.substring(0, min(6, bid.id.length))}';
  final tripNumber = (bid.tripNumber ?? '').trim();
  final rfqNumber = (bid.rfqNumber ?? '').trim();
  final status = (bid.supplierCodeValue.isNotEmpty
          ? bid.supplierCodeValue
          : (bid.displayStatus.isNotEmpty
              ? bid.displayStatus
              : (bid.status ?? '')))
      .trim();
  final bidType = (bid.bidType ?? '').trim();
  final typeText = bidType.isEmpty ? '-' : bidType;
  final modeText = (bid.mode ?? '-').trim();
  final askingPrice = bid.askingPrice;

  // Dates
  String formattedFullBidDate = '-';
  try {
    final raw = bid.bidDate ?? bid.createdAt;
    if (raw != null && raw.isNotEmpty) {
      final parsed = DateTime.parse(raw.replaceFirst(' ', 'T')).toLocal();
      formattedFullBidDate = DateFormat('dd-MMM-yyyy, HH:mm').format(parsed);
    }
  } catch (_) {
    formattedFullBidDate = bid.bidDate ?? bid.createdAt ?? '-';
  }

  String formattedLastResponseDate = '-';
  try {
    final raw = bid.lastResponseDate;
    if (raw != null && raw.isNotEmpty) {
      final parsed = DateTime.parse(raw.replaceFirst(' ', 'T')).toLocal();
      formattedLastResponseDate =
          DateFormat('dd-MMM-yyyy, HH:mm').format(parsed);
    }
  } catch (_) {
    formattedLastResponseDate = bid.lastResponseDate ?? '-';
  }

  // Distance
  String distanceText = '-';
  if (bid.distance != null && bid.distance!.isNotEmpty) {
    final distNum = double.tryParse(bid.distance!);
    if (distNum != null) {
      distanceText =
          distNum > 0 ? '${NumberFormat('#,##,###.#').format(distNum)} km' : '-';
    } else {
      distanceText = '${bid.distance} km';
    }
  }

  // Weight & Volume
  final weightText = (bid.totalWeight != null &&
          bid.totalWeight!.isNotEmpty &&
          bid.totalWeight != '0')
      ? '${bid.totalWeight} T'
      : '-';
  final volumeText = (bid.totalVolume != null &&
          bid.totalVolume!.isNotEmpty &&
          bid.totalVolume != '0')
      ? '${bid.totalVolume} CFT'
      : '-';

  openCommonDetailsPage(
    context: context,
    appBarTitle: 'Bid Details',
    title: bidNumber,
    subtitle: tripNumber.isNotEmpty
        ? 'Trip: $tripNumber'
        : (rfqNumber.isNotEmpty ? 'RFQ: $rfqNumber' : 'ID: ${bid.id}'),
    statusText: status.isNotEmpty ? status : 'COMPLETED',
    sections: [
      DetailSection(
        title: 'Bid & Route Information',
        items: [
          DetailItem(label: 'Bid Number', value: bidNumber, icon: Icons.tag_outlined),
          DetailItem(label: 'Trip Number', value: tripNumber.isNotEmpty ? tripNumber : '-', icon: Icons.route_outlined),
          DetailItem(label: 'RFQ Number', value: rfqNumber.isNotEmpty ? rfqNumber : '-', icon: Icons.receipt_long_outlined),
          DetailItem(label: 'Bid Type', value: typeText, icon: Icons.category_outlined),
          DetailItem(label: 'Source', value: bid.source?.trim() ?? '-', icon: Icons.trip_origin_outlined),
          DetailItem(label: 'Destination', value: bid.destination?.trim() ?? '-', icon: Icons.location_on_outlined),
          DetailItem(label: 'Route', value: (bid.route != null && bid.route!.isNotEmpty) ? bid.route!.trim() : '-', icon: Icons.alt_route_outlined),
          DetailItem(label: 'Distance', value: distanceText, icon: Icons.straighten_outlined),
        ],
      ),
      DetailSection(
        title: 'Vehicle & Transport Details',
        items: [
          DetailItem(label: 'Mode', value: modeText, icon: Icons.directions_transit_outlined),
          DetailItem(label: 'Vehicle Type', value: bid.vehicleType?.trim() ?? '-', icon: Icons.local_shipping_outlined),
          DetailItem(label: 'Leg Behavior', value: bid.legBehavior?.trim() ?? '-', icon: Icons.timeline_outlined),
          DetailItem(label: 'Total Weight', value: weightText, icon: Icons.scale_outlined),
          DetailItem(label: 'Total Volume', value: volumeText, icon: Icons.aspect_ratio_outlined),
        ],
      ),
      DetailSection(
        title: 'Pricing & Status',
        items: [
          DetailItem(label: 'Status', value: status.isNotEmpty ? status : '-', icon: Icons.info_outline),
          DetailItem(label: 'Asking Price', value: askingPrice != null ? '₹$askingPrice' : '-', icon: Icons.currency_rupee_outlined),
          DetailItem(
            label: 'Customer Remark',
            value: (bid.customerRemark != null && bid.customerRemark!.trim().isNotEmpty && bid.customerRemark!.trim() != '-')
                ? bid.customerRemark!.trim()
                : '-',
            icon: Icons.comment_outlined,
          ),
        ],
      ),
      DetailSection(
        title: 'Dates & Timeline',
        items: [
          DetailItem(label: 'Bid Date', value: formattedFullBidDate, icon: Icons.calendar_today_outlined),
          DetailItem(label: 'Last Response Date', value: formattedLastResponseDate, icon: Icons.access_time_outlined),
        ],
      ),
    ],
  );
}
