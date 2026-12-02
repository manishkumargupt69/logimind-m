import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/routes/app_routes.dart';
import '../controllers/vendor_dashboard_controller.dart';
import 'widgets/bid_summary_card.dart';
import 'widgets/bid_donut_chart.dart';
import 'widgets/bid_by_type_card.dart';

class VendorDashboardScreen extends GetView<VendorDashboardController> {
  const VendorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr = DateFormat('MMMM d, yyyy').format(DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Vendor Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: () => controller.fetchDashboardData(),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline_rounded, size: 48, color: Colors.redAccent),
                  const SizedBox(height: 12),
                  Text(
                    controller.errorMessage.value,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, color: Colors.redAccent),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => controller.fetchDashboardData(),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final data = controller.dashboardData.value;
        if (data == null) {
          return const Center(child: Text('No dashboard data found.'));
        }

        return RefreshIndicator(
          onRefresh: controller.fetchDashboardData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Section 1: BID SUMMARY Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: theme.primaryColor.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.poll_rounded,
                            size: 18,
                            color: theme.primaryColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'BID SUMMARY',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      dateStr,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 2-Column Grid of 6 Status Cards
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.95,
                  children: [
                    BidSummaryCard(
                      title: 'Total Bids',
                      count: data.total,
                      icon: Icons.format_list_bulleted_rounded,
                      accentColor: const Color(0xFF2563EB),
                    ),
                    BidSummaryCard(
                      title: 'Pending',
                      count: data.pending,
                      icon: Icons.hourglass_empty_rounded,
                      accentColor: const Color(0xFFEAB308),
                      onTap: () => Get.toNamed(AppRoutes.bidPending),
                    ),
                    BidSummaryCard(
                      title: 'Completed',
                      count: data.completed,
                      icon: Icons.check_circle_outline_rounded,
                      accentColor: const Color(0xFF22C55E),
                      onTap: () => Get.toNamed(AppRoutes.bidCompleted),
                    ),
                    BidSummaryCard(
                      title: 'Interested',
                      count: data.interested,
                      icon: Icons.visibility_outlined,
                      accentColor: const Color(0xFF6366F1),
                    ),
                    BidSummaryCard(
                      title: 'Responded',
                      count: data.responded,
                      icon: Icons.chat_bubble_outline_rounded,
                      accentColor: const Color(0xFF06B6D4),
                    ),
                    BidSummaryCard(
                      title: 'Not Interested',
                      count: data.notInterested,
                      icon: Icons.cancel_outlined,
                      accentColor: const Color(0xFFEF4444),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Section 2: BID BY TYPE
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Navy Strip Header
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: const BoxDecoration(
                          color: Color(0xFF1E293B),
                          borderRadius: BorderRadius.vertical(top: Radius.circular(13)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.pie_chart_outline_rounded, size: 18, color: Colors.white),
                            SizedBox(width: 8),
                            Text(
                              'Bid by Type',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Donut Chart
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                        child: BidDonutChart(
                          segments: data.byType.chartSegments,
                          totalBids: data.total,
                        ),
                      ),

                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Divider(height: 1),
                      ),

                      // Category Breakdown Cards Grid
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.98,
                          children: data.byType.chartSegments.map((category) {
                            return BidByTypeCard(category: category);
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      }),
    );
  }
}
