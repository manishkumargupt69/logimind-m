import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/enums/form_type.dart';
import 'package:transportation/core/utils/formatting_utils.dart';
import 'package:transportation/core/widgets/cards/common_card.dart';
import 'package:transportation/core/widgets/pages/common_custom_details_page.dart';
import 'package:transportation/features/orderManagement/cnManagement/views/cn_form_screen.dart';
import 'package:transportation/routes/app_routes.dart';
import '../controllers/booking_request_controller.dart';
import '../models/booking_request_model.dart';

import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/features/orderManagement/bookingRequest/widgets/booking_request_details_tabs.dart';
import 'package:transportation/features/orderManagement/cnManagement/filter/cn_filter.dart';

class BookingRequestDetailsScreen extends StatefulWidget {
  final BookingRequestModel? model;
  final Map<String, dynamic>? data;

  const BookingRequestDetailsScreen({
    super.key,
    this.model,
    this.data,
  });

  @override
  State<BookingRequestDetailsScreen> createState() =>
      _BookingRequestDetailsScreenState();
}

class _BookingRequestDetailsScreenState extends State<BookingRequestDetailsScreen> {
  Map<String, dynamic>? _fullData;
  bool _isLoadingDetails = false;

  BookingRequestModel? get model => widget.model;
  Map<String, dynamic>? get data => _fullData ?? widget.data;

  @override
  void initState() {
    super.initState();
    if (widget.data != null) {
      _fullData = Map<String, dynamic>.from(widget.data!);
    }
    _fetchFullDetailsIfNeeded();
  }

  String _resolveBookingId() {
    final fromWidget = widget.model?.id ?? '';
    if (fromWidget.trim().isNotEmpty) return fromWidget.trim();
    final fromData = data?['id']?.toString() ?? '';
    return fromData.trim();
  }

  Future<void> _fetchFullDetailsIfNeeded({bool force = false}) async {
    final id = _resolveBookingId();
    if (id.isEmpty) return;
    if (!force && widget.data != null) return;

    if (mounted) {
      setState(() => _isLoadingDetails = true);
    }

    try {
      final apiService = Get.find<ApiService>();
      final response = await apiService.postJson(
        Endpoints.detailsBooking(id),
        CNManagementFilter.fetchBookingDetails,
      );

      if (response is Map && response['status'] == 'success') {
        final outer = response['data'];
        if (outer is Map && outer['data'] is Map) {
          if (mounted) {
            setState(() {
              _fullData = Map<String, dynamic>.from(outer['data'] as Map);
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Failed to load full booking details: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoadingDetails = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    final effectiveData = _fullData ??
        widget.data ??
        (widget.model?.rawJson ?? const <String, dynamic>{});
    final item = effectiveData.isNotEmpty
        ? BookingRequestModel.fromJson(effectiveData)
        : (widget.model ?? const BookingRequestModel(id: ''));

    final id = item.id.isNotEmpty ? item.id : _resolveBookingId();
    final bookingNo = item.displayBookingNo;
    final status = item.displayStatus;
    final needPickup = item.needPickupText;
    final isSubmitted = item.isSubmitted;

    final articlesCount = extractBookingArticles(effectiveData, item).length;
    final shipmentsCount = extractBookingShipments(effectiveData, item).length;
    final chargesCount = extractBookingCharges(effectiveData, item).length;
    final jobsCount = extractBookingJobs(effectiveData).length;
    final cnCount = extractBookingCns(effectiveData, item).length;

    return CommonCustomDetailsPage(
      appBarTitle: 'Booking Details',
      scrollable: false,
      padding: EdgeInsets.zero,
      appBarActions: [
        if (isSubmitted && id.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.check_circle_outline, color: Colors.white),
            tooltip: 'Confirm Booking',
            onPressed: () => _confirmBooking(context, id, item.bookingNo ?? ''),
          ),
        if (item.bookingNo != null && item.bookingNo!.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.track_changes_rounded, color: Colors.white),
            tooltip: 'Order Visibility',
            onPressed: () {
              final bNumber = (item.bookingNo ?? '').replaceAll('#', '').trim();
              if (bNumber.isNotEmpty) {
                Get.toNamed(
                  AppRoutes.orderVisibility,
                  arguments: {
                    'bookingNumber': bNumber,
                    'bookingNo': bNumber,
                    'bookingId': id,
                  },
                );
              }
            },
          ),
        if (id.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.white),
            tooltip: 'Edit Booking Request',
            onPressed: () => _navigateToEdit(context, id),
          ),
      ],
      body: DefaultTabController(
        length: 6,
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'ORDER MANAGEMENT • BOOKING REQUEST',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        if (_isLoadingDetails)
                          SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: primaryColor,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            bookingNo,
                            style: TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.w900,
                              fontSize: 20,
                              letterSpacing: -0.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          alignment: WrapAlignment.end,
                          children: [
                            if (needPickup.isNotEmpty)
                              CommonCardBadge.dot(
                                label: 'PICKUP: ${needPickup.toUpperCase()}',
                                color: (needPickup.toLowerCase() == 'yes' ||
                                        needPickup.toLowerCase() == 'true')
                                    ? const Color(0xFF047857)
                                    : const Color(0xFFB45309),
                              ),
                            if (status.isNotEmpty) CommonCardBadge.status(status),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: BookingStickyTabBarDelegate(
                tabBar: TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelColor: primaryColor,
                  unselectedLabelColor: const Color(0xFF64748B),
                  indicatorColor: primaryColor,
                  indicatorWeight: 3,
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  tabs: [
                    const Tab(text: 'Basic Info'),
                    Tab(text: 'Article List ($articlesCount)'),
                    Tab(text: 'Goods Info ($shipmentsCount)'),
                    Tab(text: 'Charges ($chargesCount)'),
                    Tab(text: 'Execution Plan ($jobsCount)'),
                    Tab(text: 'BR/CN ($cnCount)'),
                  ],
                ),
              ),
            ),
          ],
          body: TabBarView(
            children: [
              BookingBasicInfoTab(data: effectiveData, model: item),
              BookingArticleListTab(
                data: effectiveData,
                model: item,
                isLoading: _isLoadingDetails,
              ),
              BookingGoodsInfoTab(
                data: effectiveData,
                model: item,
                isLoading: _isLoadingDetails,
              ),
              BookingChargesTab(
                data: effectiveData,
                model: item,
                isLoading: _isLoadingDetails,
              ),
              BookingExecutionPlanTab(
                data: effectiveData,
                isLoading: _isLoadingDetails,
              ),
              BookingBrCnTab(
                data: effectiveData,
                model: item,
                isLoading: _isLoadingDetails,
              ),
            ],
          ),
        ),
      ),
    );
  }


  void _navigateToEdit(BuildContext context, String id) {
    Get.to(
      () => const CnFormScreen(formType: FormType.bookingRequest),
      arguments: {
        'mode': 'edit',
        'id': id,
        'formType': FormType.bookingRequest,
      },
    )?.then((_) {
      _fetchFullDetailsIfNeeded(force: true);
      if (Get.isRegistered<BookingRequestController>()) {
        Get.find<BookingRequestController>().refreshList();
      }
    });
  }

  void _confirmBooking(BuildContext context, String id, String bookingNo) {
    Get.dialog(
      AlertDialog(
        title: const Text('Confirm Booking'),
        content: Text('Are you sure you want to confirm booking #${bookingNo.isEmpty ? 'Request' : bookingNo}?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              Get.back();
              if (Get.isRegistered<BookingRequestController>()) {
                Get.find<BookingRequestController>().confirmBooking(id);
              }
            },
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF047857)),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}
