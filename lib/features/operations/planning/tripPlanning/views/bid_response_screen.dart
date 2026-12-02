import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import '../models/bid_summary_model.dart';
import '../models/tripPlanningModels.dart';
import '../controllers/tripPlanningController.dart';
import 'widgets/bid_response/bid_response_helpers.dart';
import 'widgets/bid_response/bid_trip_summary_card.dart';
import 'widgets/bid_response/bid_section_overview_card.dart';
import 'widgets/bid_response/bid_detail_card.dart';
import 'widgets/bid_response/bid_footer_actions.dart';

class BidResponseScreen extends StatefulWidget {
  final TripPlanningRecord? trip;

  const BidResponseScreen({super.key, this.trip});

  @override
  State<BidResponseScreen> createState() => _BidResponseScreenState();
}

class _BidResponseScreenState extends State<BidResponseScreen>
    with SingleTickerProviderStateMixin {
  late final TripPlanningRecord _trip;
  final TripPlanningController _controller = Get.find<TripPlanningController>();
  bool _isLoading = true;
  String? _errorMessage;
  BidSummaryModel? _summary;
  TabController? _tabController;
  List<_TabConfig> _tabs = [];
  String? _selectedVehicleSupplierId;
  final Map<String, String> _selectedHandlerSuppliers = {};
  final Map<String, String> _selectedEquipmentSuppliers = {};
  bool _isConfirming = false;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (widget.trip != null) {
      _trip = widget.trip!;
    } else if (args is TripPlanningRecord) {
      _trip = args;
    } else {
      _trip = _controller.selectedTrip.value ??
          TripPlanningRecord.fromJson({
            'id': '',
            'tripNumber': '—',
            'source': '—',
            'destination': '—',
            'totalWeight': 0,
            'totalVolume': 0,
            'routeKm': 0,
          });
    }
    _loadSummary();
  }

  void _initSelections(BidSummaryModel summary) {
    _selectedVehicleSupplierId = null;
    _selectedHandlerSuppliers.clear();
    _selectedEquipmentSuppliers.clear();

    // 1. Vehicle
    if (summary.vehicle != null) {
      if (summary.vehicle!.selectedBidSupplierId != null &&
          summary.vehicle!.selectedBidSupplierId!.isNotEmpty) {
        _selectedVehicleSupplierId = summary.vehicle!.selectedBidSupplierId;
      } else {
        for (final detail in summary.vehicle!.details) {
          for (final s in detail.suppliers) {
            if (s.isSelected && s.bidSupplierId != null) {
              _selectedVehicleSupplierId = s.bidSupplierId;
              break;
            }
          }
        }
      }
    }

    // 2. Handler
    if (summary.handler != null) {
      for (final detail in summary.handler!.details) {
        final dId = detail.detailId ?? '';
        if (dId.isEmpty) continue;
        if (detail.selectedBidSupplierId != null &&
            detail.selectedBidSupplierId!.isNotEmpty) {
          _selectedHandlerSuppliers[dId] = detail.selectedBidSupplierId!;
        } else {
          for (final s in detail.suppliers) {
            if (s.isSelected && s.bidSupplierId != null) {
              _selectedHandlerSuppliers[dId] = s.bidSupplierId!;
              break;
            }
          }
        }
      }
    }

    // 3. Equipment
    if (summary.equipment != null) {
      for (final detail in summary.equipment!.details) {
        final dId = detail.detailId ?? '';
        if (dId.isEmpty) continue;
        if (detail.selectedBidSupplierId != null &&
            detail.selectedBidSupplierId!.isNotEmpty) {
          _selectedEquipmentSuppliers[dId] = detail.selectedBidSupplierId!;
        } else {
          for (final s in detail.suppliers) {
            if (s.isSelected && s.bidSupplierId != null) {
              _selectedEquipmentSuppliers[dId] = s.bidSupplierId!;
              break;
            }
          }
        }
      }
    }
  }

  bool _isSupplierSelected(String type, String detailKey, String bidSupplierId) {
    if (bidSupplierId.isEmpty) return false;
    if (type == 'VEHICLE') {
      return _selectedVehicleSupplierId == bidSupplierId;
    } else if (type == 'HANDLER') {
      return _selectedHandlerSuppliers[detailKey] == bidSupplierId;
    } else if (type == 'EQUIPMENT') {
      return _selectedEquipmentSuppliers[detailKey] == bidSupplierId;
    }
    return false;
  }

  void _selectSupplier(String type, String detailKey, String bidSupplierId) {
    if (bidSupplierId.isEmpty) return;
    setState(() {
      if (type == 'VEHICLE') {
        if (_selectedVehicleSupplierId == bidSupplierId) {
          _selectedVehicleSupplierId = null;
        } else {
          _selectedVehicleSupplierId = bidSupplierId;
        }
      } else if (type == 'HANDLER') {
        if (_selectedHandlerSuppliers[detailKey] == bidSupplierId) {
          _selectedHandlerSuppliers.remove(detailKey);
        } else {
          _selectedHandlerSuppliers[detailKey] = bidSupplierId;
        }
      } else if (type == 'EQUIPMENT') {
        if (_selectedEquipmentSuppliers[detailKey] == bidSupplierId) {
          _selectedEquipmentSuppliers.remove(detailKey);
        } else {
          _selectedEquipmentSuppliers[detailKey] = bidSupplierId;
        }
      }
    });
  }

  bool get _hasAnySelection =>
      (_selectedVehicleSupplierId != null &&
          _selectedVehicleSupplierId!.isNotEmpty) ||
      _selectedHandlerSuppliers.isNotEmpty ||
      _selectedEquipmentSuppliers.isNotEmpty;

  Map<String, dynamic> _buildConfirmPayload() {
    final payload = <String, dynamic>{
      'tripId': _trip.id,
    };

    if (_selectedVehicleSupplierId != null &&
        _selectedVehicleSupplierId!.isNotEmpty) {
      payload['vehicleBidSupplierId'] = _selectedVehicleSupplierId;
    }

    if (_selectedHandlerSuppliers.isNotEmpty) {
      payload['handlerSelections'] = _selectedHandlerSuppliers.entries
          .map((e) => {
                'detailId': e.key,
                'bidSupplierId': e.value,
              })
          .toList();
    }

    if (_selectedEquipmentSuppliers.isNotEmpty) {
      payload['equipmentSelections'] = _selectedEquipmentSuppliers.entries
          .map((e) => {
                'detailId': e.key,
                'bidSupplierId': e.value,
              })
          .toList();
    }

    return payload;
  }

  Future<void> _onConfirmSelection() async {
    if (!_hasAnySelection) {
      Get.snackbar(
        'Validation',
        'Please select at least one vendor before confirming.',
        backgroundColor: Colors.amber.shade800,
        colorText: Colors.white,
      );
      return;
    }

    setState(() => _isConfirming = true);

    final payload = _buildConfirmPayload();
    final result = await _controller.confirmSupplierSelection(
      tripId: _trip.id,
      payload: payload,
    );

    if (!mounted) return;
    setState(() => _isConfirming = false);

    if (result.success) {
      Get.snackbar(
        'Success',
        result.message,
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
      );
      Get.back();
    } else {
      Get.snackbar(
        'Error',
        result.message,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _loadSummary() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _controller.fetchBidSummary(_trip.id);
      if (!mounted) return;

      BidSummaryModel? summary = result.model;

      // If API summary is null or has no sections, fallback to parsing from _trip
      if (summary == null ||
          (summary.vehicle == null &&
              summary.handler == null &&
              summary.equipment == null)) {
        final localSummary =
            BidSummaryModel.fromTripPlanningRecord(_trip);
        if (localSummary != null &&
            (localSummary.vehicle != null ||
                localSummary.handler != null ||
                localSummary.equipment != null)) {
          summary = localSummary;
        }
      }

      if (summary != null) {
        final tabs = <_TabConfig>[];
        if (summary.vehicle != null) {
          tabs.add(_TabConfig(
            title: 'Vehicle',
            icon: Icons.local_shipping_outlined,
            section: summary.vehicle!,
          ));
        }
        if (summary.handler != null) {
          tabs.add(_TabConfig(
            title: 'Handler',
            icon: Icons.people_alt_outlined,
            section: summary.handler!,
          ));
        }
        if (summary.equipment != null) {
          tabs.add(_TabConfig(
            title: 'Equipment',
            icon: Icons.construction_outlined,
            section: summary.equipment!,
          ));
        }

        _tabController?.dispose();
        if (tabs.isNotEmpty) {
          _tabController = TabController(length: tabs.length, vsync: this);
        }

        _initSelections(summary);

        setState(() {
          _summary = summary;
          _tabs = tabs;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = result.message ?? 'No bids found for this trip.';
          _isLoading = false;
        });
      }
    } catch (e, stack) {
      debugPrint("Error in _loadSummary: $e\n$stack");
      if (!mounted) return;
      final localSummary = BidSummaryModel.fromTripPlanningRecord(_trip);
      if (localSummary != null &&
          (localSummary.vehicle != null ||
              localSummary.handler != null ||
              localSummary.equipment != null)) {
        final tabs = <_TabConfig>[];
        if (localSummary.vehicle != null) {
          tabs.add(_TabConfig(
            title: 'Vehicle',
            icon: Icons.local_shipping_outlined,
            section: localSummary.vehicle!,
          ));
        }
        if (localSummary.handler != null) {
          tabs.add(_TabConfig(
            title: 'Handler',
            icon: Icons.people_alt_outlined,
            section: localSummary.handler!,
          ));
        }
        if (localSummary.equipment != null) {
          tabs.add(_TabConfig(
            title: 'Equipment',
            icon: Icons.construction_outlined,
            section: localSummary.equipment!,
          ));
        }
        _tabController?.dispose();
        if (tabs.isNotEmpty) {
          _tabController = TabController(length: tabs.length, vsync: this);
        }
        _initSelections(localSummary);
        setState(() {
          _summary = localSummary;
          _tabs = tabs;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Error loading bid summary: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
      appBar: AppBar(
        toolbarHeight: 72.0,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.alphaBlend(
                    Colors.white.withValues(alpha: 0.35), theme.primaryColor),
                Color.alphaBlend(
                    Colors.white.withValues(alpha: 0.10), theme.primaryColor),
                Color.alphaBlend(
                    Colors.black.withValues(alpha: 0.18), theme.primaryColor),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leadingWidth: 72,
        leading: Center(
          child: GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35), width: 1.0),
                color: Colors.white.withValues(alpha: 0.15),
              ),
              child: const Center(
                  child: Icon(Icons.arrow_back, size: 20, color: AppColors.white)),
            ),
          ),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Bid Response : ${_trip.tripNumber}',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: AppColors.white,
                letterSpacing: 0.5,
                fontSize: 17,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (_tabs.isNotEmpty) ...[
              const SizedBox(height: 3),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: _tabs
                    .map(
                      (t) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          t.title.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _loadSummary,
            icon: const Icon(Icons.refresh, color: AppColors.white),
            tooltip: 'Refresh',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 14),
                          Text(
                            'Loading bid responses...',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    )
                  : _errorMessage != null
                      ? _buildErrorView(theme, scheme)
                      : _buildContentView(theme, scheme),
            ),

            // Pinned Footer Actions
            BidFooterActions(
              canConfirm: _hasAnySelection && !_isConfirming,
              isConfirming: _isConfirming,
              onConfirm: _onConfirmSelection,
              onCancel: () => Get.back(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(ThemeData theme, ColorScheme scheme) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        // Always display the Trip Overview
        BidTripSummaryCard(localTrip: _trip),
        const SizedBox(height: 28),

        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: 36,
                    color: Colors.amber.shade800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _errorMessage ?? 'No bids found for this trip.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade800,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'There are currently no active quotations or vendor responses for this trip.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _loadSummary,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Refresh'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContentView(ThemeData theme, ColorScheme scheme) {
    return Column(
      children: [
        // 1. Common Basic Information Section
        BidTripSummaryCard(
          summaryTrip: _summary?.trip,
          localTrip: _trip,
        ),

        const Divider(height: 1, thickness: 1),

        // 2. Tab Bar for Handler, Equipment, Vehicle
        if (_tabs.isNotEmpty) ...[
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: TabBar(
              controller: _tabController,
              isScrollable: _tabs.length > 2,
              tabAlignment:
                  _tabs.length > 2 ? TabAlignment.start : TabAlignment.fill,
              labelColor: theme.primaryColor,
              unselectedLabelColor: Colors.grey.shade600,
              indicatorColor: theme.primaryColor,
              indicatorWeight: 3,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              tabs: _tabs
                  .map(
                    (t) {
                      String label;
                      if (t.section.type == 'VEHICLE') {
                        final allSuppliers =
                            t.section.details.expand((d) => d.suppliers).toList();
                        final responded =
                            allSuppliers.where((s) => s.response != null).length;
                        final total = allSuppliers.length;
                        label = '${t.title} ($responded/$total)';
                      } else {
                        label = '${t.title} (${t.section.details.length})';
                      }
                      return Tab(
                        icon: Icon(t.icon, size: 18),
                        text: label,
                      );
                    },
                  )
                  .toList(),
            ),
          ),
          const Divider(height: 1, thickness: 1),
        ],

        // 3. Tab Content
        Expanded(
          child: _tabs.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'No active handler or equipment bids for this trip.',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: _tabs.map((tab) {
                    final canSelect =
                        isBidDeadlinePassed(tab.section.lastResponseDate);
                    return ListView(
                      padding: const EdgeInsets.all(14),
                      children: [
                        // Section Overview (Bid Number, Ownership, Deadline, Detail Rows)
                        BidSectionOverviewCard(
                          section: tab.section,
                          canSelect: canSelect,
                        ),
                        const SizedBox(height: 14),

                        // Detail Rows & Vendor Responses
                        ...tab.section.details.map(
                          (detail) => BidDetailCard(
                            type: tab.section.type,
                            detail: detail,
                            canSelect: canSelect,
                            isSupplierSelected: _isSupplierSelected,
                            onSelectSupplier: _selectSupplier,
                            onLockedTap: _onLockedTap,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  void _onLockedTap() {
    Get.snackbar(
      'Selection Locked',
      'Vendor selection is disabled until the response deadline passes.',
      backgroundColor: Colors.amber.shade800,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

}

class _TabConfig {
  final String title;
  final IconData icon;
  final BidSummaryBidSection section;

  const _TabConfig({
    required this.title,
    required this.icon,
    required this.section,
  });
}
