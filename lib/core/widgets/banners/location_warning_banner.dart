import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../constants/app_colors.dart';
import '../../services/location/location_service.dart';

/// An app-wide persistent warning banner (Uber-style) that appears at the top
/// of the app whenever device location (GPS) is turned off or permissions are missing.
class LocationWarningBanner extends StatelessWidget {
  const LocationWarningBanner({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<LocationService>()) {
      return const SizedBox.shrink();
    }

    final locationService = LocationService.instance;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      final hasIssue = locationService.hasLocationIssue.value;
      final issueMessage = locationService.locationIssueText.value;

      return AnimatedCrossFade(
        duration: const Duration(milliseconds: 250),
        crossFadeState:
            hasIssue ? CrossFadeState.showFirst : CrossFadeState.showSecond,
        firstChild: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => locationService.resolveLocationIssue(),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF451A03)
                    : const Color(0xFFFEF3C7),
                border: Border(
                  bottom: BorderSide(
                    color: isDark
                        ? const Color(0xFF78350F)
                        : const Color(0xFFFDE68A),
                    width: 1,
                  ),
                ),
              ),
              child: SafeArea(
                bottom: false,
                top: true,
                child: Row(
                  children: [
                    Icon(
                      Icons.location_off_rounded,
                      size: 16,
                      color: isDark
                          ? const Color(0xFFFBBF24)
                          : const Color(0xFFD97706),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        issueMessage.isNotEmpty
                            ? issueMessage
                            : 'Location is required',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? const Color(0xFFFDE68A)
                              : const Color(0xFF92400E),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Enable',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        secondChild: const SizedBox.shrink(),
      );
    });
  }
}
