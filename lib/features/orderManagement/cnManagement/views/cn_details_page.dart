import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/cards/common_card.dart';
import 'package:transportation/core/widgets/pages/common_custom_details_page.dart';
import 'package:transportation/features/orderManagement/bookingRequest/widgets/booking_request_details_tabs.dart';
import 'package:transportation/routes/app_routes.dart';
import '../filter/cn_filter.dart';
import '../models/cn_model.dart';
import '../widgets/cn_confirm_helper.dart';
import 'cn_form_screen.dart';

class CnDetailsPage extends StatefulWidget {
  final CnModel? model;
  final Map<String, dynamic>? data;

  const CnDetailsPage({
    super.key,
    this.model,
    this.data,
  });

  @override
  State<CnDetailsPage> createState() => _CnDetailsPageState();
}

class _CnDetailsPageState extends State<CnDetailsPage> {
  Map<String, dynamic>? _fullData;
  bool _isLoadingDetails = false;

  @override
  void initState() {
    super.initState();
    if (widget.data != null) {
      _fullData = Map<String, dynamic>.from(widget.data!);
    }
    _fetchFullDetailsIfNeeded();
  }

  String _resolveCnId() {
    final fromWidget = widget.model?.id ?? '';
    if (fromWidget.trim().isNotEmpty) return fromWidget.trim();
    final fromData = (_fullData ?? widget.data)?['id']?.toString() ?? '';
    return fromData.trim();
  }

  Map<String, dynamic> _mergeWithBase(Map<String, dynamic> fetched) {
    final base = widget.data ?? widget.model?.rawJson ?? const <String, dynamic>{};
    final merged = Map<String, dynamic>.from(base);
    fetched.forEach((key, value) {
      if (value != null) {
        merged[key] = value;
      } else if (!merged.containsKey(key)) {
        merged[key] = value;
      }
    });
    return merged;
  }

  Future<void> _fetchFullDetailsIfNeeded({bool force = false}) async {
    final id = _resolveCnId();
    if (id.isEmpty) return;
    if (!force && widget.data != null) return;

    if (mounted) {
      setState(() => _isLoadingDetails = true);
    }

    try {
      final apiService = Get.find<ApiService>();
      final response = await apiService.postJson(
        Endpoints.detailsGc(id),
        CNManagementFilter.fetchGcDetails,
      );

      if (response is Map && response['status'] == 'success') {
        final outer = response['data'];
        if (outer is Map && outer['data'] is Map) {
          if (mounted) {
            setState(() {
              _fullData = _mergeWithBase(
                Map<String, dynamic>.from(outer['data'] as Map),
              );
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Failed to load full CN details: $e');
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
        ? CnModel.fromJson(effectiveData)
        : (widget.model ?? const CnModel(id: ''));

    final id = item.id.isNotEmpty ? item.id : _resolveCnId();
    final number = item.displayGcNumber;
    final status = item.displayStatus;
    final isConfirmed = item.isConfirmed;
    final cnType = item.displayType;

    final articlesCount = extractBookingArticles(effectiveData, null).length;
    final shipmentsCount = extractBookingShipments(effectiveData, null).length;
    final chargesCount = extractBookingCharges(effectiveData, null).length;
    final jobsCount = extractBookingJobs(effectiveData).length;

    return CommonCustomDetailsPage(
      appBarTitle: 'CN Details',
      scrollable: false,
      padding: EdgeInsets.zero,
      appBarActions: [
        if (!isConfirmed && !item.isDraft && id.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.check_circle_outline, color: Colors.white),
            tooltip: 'Confirm CN',
            onPressed: () => _confirmCn(context, id, number, item, effectiveData),
          ),
        if (number.isNotEmpty && number != 'No CN')
          IconButton(
            icon: const Icon(Icons.track_changes_rounded, color: Colors.white),
            tooltip: 'CN Tracking',
            onPressed: () {
              Get.toNamed(
                AppRoutes.cnTracking,
                arguments: {
                  'gcId': id,
                  'gcNumber': number,
                  'cnNumber': number,
                },
              );
            },
          ),
        if (id.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.white),
            tooltip: 'Edit CN',
            onPressed: () => _navigateToEdit(id),
          ),
      ],
      body: DefaultTabController(
        length: 5,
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
                            'ORDER MANAGEMENT • CONSIGNMENT NOTE',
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
                            number.isNotEmpty ? number : 'No CN',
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
                            if (cnType.isNotEmpty)
                              CommonCardBadge.dot(
                                label: cnType.toUpperCase(),
                                color: cnType.toLowerCase() == 'commercial'
                                    ? const Color(0xFF047857)
                                    : const Color(0xFF1D4ED8),
                              ),
                            if (status.isNotEmpty)
                              CommonCardBadge.status(status),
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
                  ],
                ),
              ),
            ),
          ],
          body: TabBarView(
            children: [
              BookingBasicInfoTab(data: effectiveData),
              BookingArticleListTab(
                data: effectiveData,
                isLoading: _isLoadingDetails,
              ),
              BookingGoodsInfoTab(
                data: effectiveData,
                isLoading: _isLoadingDetails,
              ),
              BookingChargesTab(
                data: effectiveData,
                isLoading: _isLoadingDetails,
              ),
              BookingExecutionPlanTab(
                data: effectiveData,
                isLoading: _isLoadingDetails,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToEdit(String id) {
    Get.to(
      () => const CnFormScreen(),
      arguments: {'mode': 'edit', 'id': id},
    )?.then((_) {
      _fetchFullDetailsIfNeeded(force: true);
    });
  }

  Future<void> _confirmCn(
    BuildContext context,
    String gcId,
    String gcNumber,
    CnModel item,
    Map<String, dynamic> effectiveData,
  ) async {
    await CnConfirmHelper.confirmCn(
      context,
      gcId: gcId,
      gcNumber: gcNumber,
      item: item,
      data: effectiveData,
    );
    _fetchFullDetailsIfNeeded(force: true);
  }
}
