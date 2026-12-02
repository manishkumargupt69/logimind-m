import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/buttons/common_form_action_bar.dart';
import 'package:transportation/core/widgets/cards/common_card.dart';
import 'package:transportation/core/widgets/dropdowns/lazy_mockup_searchable_dropdown.dart';
import 'package:transportation/core/widgets/pages/common_module_page.dart';
import 'package:transportation/features/systemUtilities/aiUtility/controllers/ai_utility_controller.dart';
import 'package:transportation/features/systemUtilities/aiUtility/models/ai_utility_model.dart';

class AiUtilityScreen extends GetView<AiUtilityController> {
  const AiUtilityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CommonModulePage(
      backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
      title: 'AI Utility',
      subtitle: 'Document Processing & Verification',
      showSearch: false,
      showFilterSort: false,
      showRefresh: false,
      bottomNavigationBar: Obx(() {
        final docType = controller.selectedDocumentType.value;
        if (docType == null || docType.isEmpty) {
          return const SizedBox.shrink();
        }
        final isProc = controller.isProcessing.value;

        return CommonFormActionBar(
          actions: [
            CommonFormButton.outlined(
              onPressed: () => controller.resetForm(),
              label: 'Clear',
              icon: Icons.refresh_rounded,
            ),
            CommonFormButton.primary(
              onPressed: isProc ? null : () => controller.onProceed(),
              label: isProc ? 'Processing...' : 'Proceed',
              icon: isProc ? null : Icons.bolt_rounded,
              isLoading: isProc,
              backgroundColor: theme.primaryColor,
            ),
          ],
        );
      }),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Initial Document Type Selection Card
            _buildSectionHeader('SELECT DOCUMENT TYPE'),
            const SizedBox(height: 8),
            Obx(() {
              return LazyMockupSearchableDropdown<String>(
                isRequired: true,
                label: 'Document Type',
                hint: 'Select Document Type',
                value: controller.selectedDocumentType.value,
                endpoint: Endpoints.searchGeneralCode(),
                optionLabel: 'codeValue',
                optionValue: 'codeValue',
                labelField: 'codeValue',
                payload: const {
                  "filters": {
                    "codeType": "AiApiName"
                  },
                  "select": {
                    "codeValue": true
                  }
                },
                onChanged: (val) {
                  controller.onDocumentTypeChanged(val);
                },
              );
            }),
            const SizedBox(height: 16),

            // 2. Dynamic Secondary Fields Card
            Obx(() {
              final docType = controller.selectedDocumentType.value;
              if (docType == null || docType.isEmpty) {
                return const SizedBox.shrink();
              }

              if (docType == AiDocumentTypes.checkDuplicateImage) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader('CONFIGURATION'),
                    const SizedBox(height: 8),
                    Obx(() {
                      return LazyMockupSearchableDropdown<String>(
                        isRequired: true,
                        label: 'Folder Name',
                        hint: 'Select Folder Name',
                        value: controller.selectedFolderName.value,
                        endpoint: Endpoints.searchAiDocumentSubType(),
                        optionLabel: 'name',
                        optionValue: 'name',
                        labelField: 'name',
                        payload: const {
                          "filters": {
                            "documentType": {
                              "name": "Folder Name"
                            }
                          },
                          "select": {
                            "name": true
                          }
                        },
                        onChanged: (val) {
                          controller.selectedFolderName.value = val;
                        },
                      );
                    }),
                    const SizedBox(height: 16),
                  ],
                );
              }

              if (docType == AiDocumentTypes.classifyDocument || docType == AiDocumentTypes.extractDocumentDetail) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader('DOCUMENT CLASSIFICATION'),
                    const SizedBox(height: 8),
                    Obx(() {
                      final categoryFilterCode = docType == AiDocumentTypes.classifyDocument
                          ? "Document Classification"
                          : "Document Classification Extract";

                      return LazyMockupSearchableDropdown<String>(
                        isRequired: true,
                        label: 'Category Name',
                        hint: 'Select Category Name',
                        value: controller.selectedCategoryId.value,
                        endpoint: Endpoints.searchAiDocumentType(),
                        optionLabel: 'name',
                        optionValue: 'id',
                        labelField: 'name',
                        payload: {
                          "filters": {
                            "category": {
                              "codeValue": categoryFilterCode
                            }
                          },
                          "select": {
                            "name": true,
                            "id": true
                          }
                        },
                        onChanged: (val) {
                          controller.onCategoryChanged(val);
                        },
                        onOptionSelected: (data) {
                          if (data is Map) {
                            controller.selectedCategoryName.value = data['name']?.toString();
                          } else {
                            controller.selectedCategoryName.value = null;
                          }
                        },
                      );
                    }),
                    const SizedBox(height: 12),
                    Obx(() {
                      final categoryId = controller.selectedCategoryId.value;
                      if (categoryId == null || categoryId.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return LazyMockupSearchableDropdown<String>(
                        isRequired: true,
                        label: 'Document Sub Type',
                        hint: 'Select Document Sub Type',
                        value: controller.selectedSubType.value,
                        endpoint: Endpoints.searchAiDocumentSubType(),
                        optionLabel: 'name',
                        optionValue: 'name',
                        labelField: 'name',
                        payload: {
                          "filters": {
                            "documentTypeId": {
                              "equals": categoryId
                            }
                          },
                          "select": {
                            "name": true
                          }
                        },
                        onChanged: (val) {
                          controller.onSubTypeChanged(val);
                        },
                      );
                    }),
                    const SizedBox(height: 16),
                  ],
                );
              }

              return const SizedBox.shrink();
            }),

            // 3. Media Container (Camera & Gallery File Picker)
            Obx(() {
              if (controller.selectedDocumentType.value == null) {
                return const SizedBox.shrink();
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('UPLOAD MEDIA'),
                  const SizedBox(height: 8),
                  _MediaPickerCard(controller: controller),
                  const SizedBox(height: 24),
                ],
              );
            }),

            // 4. Extracted Result Section (for Extract Document Detail)
            Obx(() {
              final detail = controller.extractedDetail.value;
              if (detail == null) return const SizedBox.shrink();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('EXTRACTED DETAILS'),
                  const SizedBox(height: 8),
                  _ExtractedDetailCard(detail: detail, theme: theme),
                  const SizedBox(height: 24),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: Color(0xFF64748B),
        letterSpacing: 0.6,
      ),
    );
  }
}

class _MediaPickerCard extends StatelessWidget {
  final AiUtilityController controller;

  const _MediaPickerCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return CommonCard(
      bodyPadding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(() {
            final file = controller.selectedFile.value;
            final isPdf = controller.isPdf;

            return _DashedBorder(
              color: scheme.outline.withValues(alpha: 0.55),
              radius: 16,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 200,
                  child: file == null
                      ? Container(
                          color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: scheme.primaryContainer.withValues(alpha: 0.35),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.cloud_upload_outlined,
                                    size: 28,
                                    color: scheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Select or Capture File',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'JPG, PNG, GIF, PDF (Max 10MB)',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Stack(
                          fit: StackFit.expand,
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (!isPdf) {
                                  _openFullImagePreview(context, File(file.path));
                                }
                              },
                              child: isPdf
                                  ? Container(
                                      color: scheme.primaryContainer.withValues(alpha: 0.1),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.picture_as_pdf, size: 56, color: scheme.primary),
                                          const SizedBox(height: 8),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 16),
                                            child: Text(
                                              file.path.split(RegExp(r'[/\\]')).last,
                                              textAlign: TextAlign.center,
                                              style: theme.textTheme.bodyMedium?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : Image.file(
                                      File(file.path),
                                      fit: BoxFit.cover,
                                    ),
                            ),
                            Align(
                              alignment: Alignment.topRight,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: IconButton.filled(
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.black.withValues(alpha: 0.6),
                                  ),
                                  onPressed: () {
                                    controller.selectedFile.value = null;
                                  },
                                  icon: const Icon(Icons.close, color: Colors.white, size: 18),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => controller.pickFromCamera(),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: Icon(Icons.camera_alt_outlined, color: theme.primaryColor),
                  label: Text(
                    'Camera',
                    style: TextStyle(fontWeight: FontWeight.bold, color: theme.primaryColor),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => controller.pickFile(),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: Icon(Icons.photo_library_outlined, color: theme.primaryColor),
                  label: Text(
                    'Gallery / File',
                    style: TextStyle(fontWeight: FontWeight.bold, color: theme.primaryColor),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _openFullImagePreview(BuildContext context, File file) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(8),
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  minScale: 0.6,
                  maxScale: 5,
                  child: Center(child: Image.file(file, fit: BoxFit.contain)),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton.filledTonal(
                  onPressed: () => Navigator.of(ctx).pop(),
                  icon: const Icon(Icons.close),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ExtractedDetailCard extends StatelessWidget {
  final ExtractedDocumentDetail detail;
  final ThemeData theme;

  const _ExtractedDetailCard({required this.detail, required this.theme});

  @override
  Widget build(BuildContext context) {
    return CommonCard(
      header: const CommonCardHeader(
        title: 'EXTRACTED CONSIGNMENT NOTE DETAILS',
        titleFontSize: 13,
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      bodyPadding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _detailRow('Consignment Note', detail.consignmentNote),
          _detailRow('Booking Office', detail.addressOfBookingOffice),
          _detailRow('Delivery Office', detail.addressOfDeliveryOffice),
          _detailRow('Date & Time', '${detail.date} ${detail.time}'.trim()),
          _detailRow('From City -> To City', '${detail.fromCity} -> ${detail.toCity}'),
          const Divider(height: 20),
          _detailRow('Consignor Name', detail.consignorName),
          _detailRow('Consignor Address', detail.consignorAddress),
          _detailRow('Consignor GST', detail.consignorGstNo),
          const Divider(height: 20),
          _detailRow('Consignee Name', detail.consigneeName),
          _detailRow('Consignee Address', detail.consigneeAddress),
          _detailRow('Consignee GST', detail.consigneeGstNo),
          const Divider(height: 20),
          _detailRow('Vehicle No', detail.vehicleNo),
          _detailRow('Total Packages', detail.totalPackages),
          _detailRow('Value of Goods', detail.valueOfGoods),
          _detailRow('Method of Pkg', detail.methodOfPkg),
          if (detail.freightDetails != null) ...[
            const Divider(height: 20),
            Text(
              'FREIGHT DETAILS',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: theme.primaryColor,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 6),
            _detailRow('Gross Freight', detail.freightDetails!.grossFreight),
            _detailRow('CGST / SGST / IGST', '${detail.freightDetails!.cgst} / ${detail.freightDetails!.sgst} / ${detail.freightDetails!.igst}'),
            _detailRow('Total Amount', detail.freightDetails!.totalAmount),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedBorder extends StatelessWidget {
  final Widget child;
  final Color color;
  final double radius;

  const _DashedBorder({
    required this.child,
    required this.color,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(color: color, radius: radius),
      child: child,
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    const dash = 7.0;
    const gap = 5.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final len = math.min(dash, metric.length - distance);
        final extract = metric.extractPath(distance, distance + len);
        canvas.drawPath(extract, paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}
