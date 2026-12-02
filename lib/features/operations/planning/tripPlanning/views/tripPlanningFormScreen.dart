import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import '../controllers/tripPlanningFormController.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'steps/step1_route_options_view.dart';
import 'steps/step2_jobs_selection_view.dart';
import 'steps/step3_route_overview_view.dart';
import 'steps/step4_review_view.dart';
import 'widgets/advanced_trip_filters_dialog.dart';

class TripPlanningFormScreen extends GetView<TripPlanningFormController> {
  const TripPlanningFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Get.isDarkMode
          ? AppColors.black
          : Colors.grey.shade50, // Premium light background
      appBar: AppBar(
        toolbarHeight: 56.0,
        backgroundColor: theme.primaryColor,
        elevation: 2,
        shadowColor: theme.primaryColor.withValues(alpha: 0.15),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 20, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Obx(() {
          final isEdit = controller.isEditing;
          final numStr = controller.tripNumber.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isEdit ? 'Update Trip' : 'New Trip',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              if (isEdit && numStr.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2.0),
                  child: Text(
                    'Trip No: $numStr',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          );
        }),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final step = controller.currentStep.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [


              Expanded(
                child: step == 1
                    ? const Step2JobsSelectionView()
                    : SingleChildScrollView(
                        padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 16.0, bottom: 20.0),
                        child: _buildCurrentStepContent(context),
                      ),
              ),
              _buildBottomNavigationBar(context),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildCurrentStepContent(BuildContext context) {
    final step = controller.currentStep.value;

    switch (step) {
      case 0:
        return const Step1RouteOptionsView();
      case 1:
        return const Step2JobsSelectionView();
      case 2:
        return const Step3RouteOverviewView();
      case 3:
        return const Step4ReviewView();
      default:
        return const SizedBox.shrink();
    }
  }




  Widget _buildBottomNavigationBar(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Display summary info on all steps (every tab)
          Obx(() {
            final selectedVehicle = controller.vehicleTypesList
                .firstWhereOrNull(
                  (v) => v['id'] == controller.selectedVehicleTypeId.value,
                );
            final capacityNum =
                double.tryParse(
                  selectedVehicle?['capacity']?.toString() ?? '',
                ) ??
                0.0;
            final capacityText = capacityNum > 0
                ? '${(capacityNum / 1000.0).toStringAsFixed(3)} Ton'
                : '0.000 Ton';
            final durationText =
                controller.totalRouteDuration.value.trim().isEmpty
                ? '-'
                : controller.totalRouteDuration.value;

            return Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
              decoration: const BoxDecoration(
                color: Color(
                  0xFFF2F6FC,
                ), // Extremely light blue-grey background
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE2E8F0), width: 0.5),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSummaryInfo(
                    context,
                    '${controller.totalRouteDistance.value.toStringAsFixed(2)} Km',
                    icon: Icons.alt_route_rounded,
                  ),
                  _buildSummaryInfo(
                    context,
                    durationText,
                    icon: Icons.access_time_outlined,
                  ),
                  _buildSummaryInfo(
                    context,
                    'Max: ${controller.peakLoadWeight.value.toStringAsFixed(3)} Ton',
                    icon: Icons.info_outline,
                  ),
                  _buildSummaryInfo(
                    context,
                    capacityText,
                    icon: Icons.local_shipping_outlined,
                  ),
                ],
              ),
            );
          }),

          // Navigation buttons with horizontal padding
          Padding(
            padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 12.0),
            child: Obx(() {
              final step = controller.currentStep.value;
              final activeTab = controller.selectedJobTab.value;

              final List<Widget> rowChildren = [];

              // 1. BACK Button
              if (step > 0) {
                rowChildren.add(
                  Expanded(
                    flex: 1,
                    child: OutlinedButton(
                      onPressed: () {
                        if (step == 1 && activeTab == 2) {
                          controller.selectedJobTab.value = 1;
                        } else {
                          controller.previousStep();
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: theme.primaryColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: Text(
                        'BACK',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.primaryColor,
                        ),
                      ),
                    ),
                  ),
                );
              }

              // 2. SCAN / REVERT Button (Only on Step 2 / step == 1 and not on Planned tab)
              if (step == 1 && activeTab != 2) {
                if (rowChildren.isNotEmpty) {
                  rowChildren.add(const SizedBox(width: 12));
                }

                final hasSelection = activeTab == 0
                    ? controller.eligibleTabSelection.isNotEmpty
                    : controller.scannedTabSelection.isNotEmpty;

                rowChildren.add(
                  Expanded(
                    flex: 1,
                    child: InkWell(
                      onTap: () {
                        if (activeTab == 0) {
                          controller.scanSelectedJobs();
                        } else {
                          controller.revertSelectedJobs();
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: hasSelection
                              ? theme.primaryColor
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          activeTab == 0 ? 'SCAN' : 'UNPLAN',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }

              // 3. PLAN / SEARCH Button (Hidden on Step 2 in Eligible tab)
              final showPlanButton = !(step == 1 && activeTab == 0);
              if (showPlanButton) {
                if (rowChildren.isNotEmpty) {
                  rowChildren.add(const SizedBox(width: 12));
                }

                if (step == 0 && (controller.isEditing || controller.isFromAddTrip.value)) {
                  rowChildren.add(
                    Expanded(
                      flex: 1,
                      child: ElevatedButton(
                        onPressed: () => controller.nextStep(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: const Text(
                          'SEARCH',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  );

                  rowChildren.add(const SizedBox(width: 12));

                  rowChildren.add(
                    Expanded(
                      flex: 1,
                      child: OutlinedButton(
                        onPressed: () => controller.navigateToStep2(),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: theme.primaryColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: Text(
                          'NEXT',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor,
                          ),
                        ),
                      ),
                    ),
                  );
                } else {
                  rowChildren.add(
                    Expanded(
                      flex: (step == 1) ? 1 : 2,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (step == 0) {
                            controller.nextStep();
                          } else if (step == 1) {
                            if (activeTab == 2) {
                              controller.savePlanning();
                            } else {
                              if (controller.selectedJobIds.isEmpty) {
                                showCommonDialog(
                                  title: 'Validation Error',
                                  message: 'Please scan at least one job.',
                                  isError: true,
                                );
                                return;
                              }
                              controller.isLoading.value = true;
                              try {
                                await controller.optimizeAndPlanRoute();
                                controller.selectedJobTab.value = 2;
                              } catch (e) {
                                showCommonDialog(
                                  title: 'Error',
                                  message: 'Failed to plan route: $e',
                                  isError: true,
                                );
                              } finally {
                                controller.isLoading.value = false;
                              }
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: Text(
                          step == 0
                              ? 'SEARCH'
                              : (activeTab == 2
                                  ? (controller.isEditing ? 'UPDATE PLANNING' : 'SAVE PLANNING')
                                  : 'PLAN'),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  );
                }
                // Append the Filter Icon button on Step 1 if source/destination are selected
                if (step == 0 &&
                    controller.selectedSource.value != null &&
                    controller.selectedDestination.value != null) {
                  rowChildren.add(const SizedBox(width: 10));

                  // Filter icon button
                  rowChildren.add(
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => _openAdvancedFilters(context),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          side: BorderSide(color: theme.primaryColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Icon(Icons.tune, color: theme.primaryColor),
                      ),
                    ),
                  );
                }
              }

              return Row(children: rowChildren);
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryInfo(
    BuildContext context,
    String value, {
    IconData? icon,
  }) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(
            icon,
            size: 12,
            color: theme.primaryColor,
          ), // Slightly smaller icons
          const SizedBox(width: 3),
        ],
        Text(
          value,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 9.0, // Reduced font size to 9.0 for a cleaner look
            color: theme.primaryColor,
          ),
        ),
      ],
    );
  }

  void _openAdvancedFilters(BuildContext context) {
    AdvancedTripFiltersDialog.show(context);
  }

}
