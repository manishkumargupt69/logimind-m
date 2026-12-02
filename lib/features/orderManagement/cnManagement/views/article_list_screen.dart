import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import '../controllers/article_controller.dart';
import 'package:transportation/features/orderManagement/cnManagement/models/article_model.dart';

class ArticleListScreen extends StatelessWidget {
  final bool embedded;
  final List<ArticleItem>? initialSelected;
  final VoidCallback? onBack;
  final ValueChanged<List<ArticleItem>>? onDone;

  const ArticleListScreen({
    super.key,
    this.embedded = false,
    this.initialSelected,
    this.onBack,
    this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ArticleController>(
      init: ArticleController(),
      builder: (c) {
        final theme = Theme.of(context);

        if (initialSelected != null &&
            initialSelected!.isNotEmpty &&
            c.selectedArticles.isEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            c.selectedArticles.assignAll(initialSelected!);
          });
        }

        Widget buildContent() {
          return Column(
            children: [
              Expanded(
                child: Obx(() {
                  if (c.isLoadingArticles.value ||
                      c.isLoadingCategories.value ||
                      c.isLoadingLocations.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return SingleChildScrollView(
                    controller: c.scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Action Toolbar (Download Sample, Upload Excel, + Add Article)
                        Row(
                          children: [
                            Expanded(
                              child: Obx(() {
                                final count = c.selectedArticles.length;
                                return Text(
                                  'ADDED ARTICLES ($count)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade500,
                                    letterSpacing: 0.5,
                                  ),
                                );
                              }),
                            ),
                            // Download Sample Icon Button
                            IconButton(
                              tooltip: 'Download Sample',
                              onPressed: () => c.downloadArticleSample(),
                              icon: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Icon(Icons.download_outlined, size: 16, color: theme.colorScheme.primary),
                              ),
                              constraints: const BoxConstraints(),
                              padding: EdgeInsets.zero,
                            ),
                            const SizedBox(width: 8),
                            // Upload Excel Icon Button
                            IconButton(
                              tooltip: 'Upload Excel',
                              onPressed: () => c.uploadArticleExcel(context),
                              icon: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Icon(Icons.upload_file_outlined, size: 16, color: theme.colorScheme.primary),
                              ),
                              constraints: const BoxConstraints(),
                              padding: EdgeInsets.zero,
                            ),
                            const SizedBox(width: 8),
                            // Add Article Button
                            ElevatedButton.icon(
                              onPressed: () {
                                c.clearAddForm();
                                _showArticleFormDialog(context, c);
                              },
                              icon: const Icon(Icons.add, size: 14),
                              label: const Text(
                                'Add Article',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.08),
                                foregroundColor: theme.colorScheme.primary,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: BorderSide(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // List of Article Cards
                        _SelectedArticlesList(
                          controller: c,
                          onEdit: (idx) {
                            c.startEditingArticle(idx);
                            _showArticleFormDialog(context, c, editIndex: idx);
                          },
                          onView: (article) {
                            _showArticleDetailsDialog(context, article);
                          },
                        ),
                      ],
                    ),
                  );
                }),
              ),
              Obx(() {
                if (c.selectedArticles.isEmpty || embedded) return const SizedBox.shrink();
                return Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    boxShadow: [
                      BoxShadow(
                        color: theme.shadowColor.withValues(alpha: 0.12),
                        blurRadius: 10,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Selected: ${c.selectedArticles.length}',
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Qty ${c.totalQuantity} • ₹${c.totalArticlesValue.toStringAsFixed(2)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CustomFilledIconButton(
                        text: 'Done',
                        icon: Icons.check,
                        onPressed: () => Get.back(result: c.selectedArticles.toList()),
                      ),
                    ],
                  ),
                );
              }),
            ],
          );
        }

        if (embedded) {
          return SafeArea(
            child: buildContent(),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Article List'),
            centerTitle: true,
            actions: [
              Obx(
                () => TextButton(
                  onPressed: c.selectedArticles.isEmpty
                      ? null
                      : () => Get.back(result: c.selectedArticles.toList()),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
          body: buildContent(),
        );
      },
    );
  }

  void _showArticleFormDialog(BuildContext context, ArticleController c, {int? editIndex}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEditing = editIndex != null;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
              maxWidth: MediaQuery.of(context).size.width > 650 ? 550 : MediaQuery.of(context).size.width * 0.95,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Header Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isEditing ? 'Edit Article' : 'Add New Article',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Obx(() {
                            final count = c.selectedArticles.length;
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$count Added',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          c.clearAddForm();
                          Navigator.pop(ctx);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Dialog Body Content
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Field 1: Article Category Dropdown
                        Obx(() {
                          final catItems = c.articleCategories
                              .map((e) => SearchableDropdownItem<String>(
                                    value: e['id'] ?? '',
                                    label: e['value'] ?? '',
                                  ))
                              .where((e) => e.value.isNotEmpty)
                              .toList();

                          return SearchableDropdown<String>(
                            label: 'Article Category *',
                            hint: 'Select Category',
                            isRequired: true,
                            value: c.selectedAddCategoryId.value,
                            items: catItems,
                            onChanged: (val) {
                              c.selectAddCategory(val);
                            },
                          );
                        }),
                        const SizedBox(height: 14),

                        // Field 2: Article Name Dropdown
                        Obx(() {
                          final currentCat = c.selectedAddCategoryId.value ?? '';
                          final articleItems = c.addArticleOptions
                              .map((a) => SearchableDropdownItem<String>(
                                    value: a.id,
                                    label: a.articleName,
                                  ))
                              .toList();

                          return SearchableDropdown<String>(
                            label: 'Article Name *',
                            hint: currentCat.isEmpty
                                ? 'Select Category First'
                                : (c.isLoadingArticles.value ? 'Loading Articles...' : 'Select Article'),
                            isLoading: c.isLoadingArticles.value,
                            isRequired: true,
                            value: c.selectedAddArticleId.value,
                            items: articleItems,
                            onChanged: (val) {
                              c.selectAddArticleById(val);
                            },
                          );
                        }),
                        const SizedBox(height: 14),

                        // Field 3: Article Location Dropdown
                        Obx(() {
                          final locationItems = c.articleLocations
                              .map((e) => SearchableDropdownItem<String>(
                                    value: e['id'] ?? '',
                                    label: e['value'] ?? '',
                                  ))
                              .where((e) => e.value.isNotEmpty)
                              .toList();

                          return SearchableDropdown<String>(
                            label: 'Article Location *',
                            hint: 'Select Location',
                            isRequired: true,
                            value: c.selectedAddLocationId.value,
                            items: locationItems,
                            onChanged: (val) {
                              c.selectedAddLocationId.value = val;
                            },
                          );
                        }),
                        const SizedBox(height: 14),

                        // Field 4 & 5: Equipment Quantity & Unit Price in a Row
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: c.quantityController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                decoration: InputDecoration(
                                  labelText: 'Equipment Quantity *',
                                  hintText: '1',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: c.unitPriceController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                                ],
                                decoration: InputDecoration(
                                  labelText: 'Unit Price',
                                  hintText: '0',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Field 6: Total Amount & Packing Required Row
                        Row(
                          children: [
                            Expanded(
                              child: AnimatedBuilder(
                                animation: Listenable.merge([
                                  c.quantityController,
                                  c.unitPriceController,
                                ]),
                                builder: (context, _) {
                                  final qty = int.tryParse(c.quantityController.text) ?? 0;
                                  final price = double.tryParse(c.unitPriceController.text) ?? 0;
                                  final total = qty * price;
                                  return InputDecorator(
                                    decoration: InputDecoration(
                                      labelText: 'Total Amount',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                    ),
                                    child: Text(
                                      '₹${total.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Obx(() {
                                return InkWell(
                                  onTap: () => c.packingRequired.value = !c.packingRequired.value,
                                  borderRadius: BorderRadius.circular(12),
                                  child: InputDecorator(
                                    decoration: InputDecoration(
                                      labelText: 'Packing Required',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Checkbox(
                                          value: c.packingRequired.value,
                                          onChanged: (v) => c.packingRequired.value = v ?? false,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          c.packingRequired.value ? 'Yes' : 'No',
                                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Action Buttons Row (Close | Save | Save & Close)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Left: Close Button
                            OutlinedButton(
                              onPressed: () {
                                c.clearAddForm();
                                Navigator.pop(ctx);
                              },
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Colors.grey.shade300),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(17),
                                ),
                                foregroundColor: Colors.grey.shade700,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                              ),
                              child: const Text(
                                'Close',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            // Right: Save & Save & Close Buttons
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Save Button
                                ElevatedButton(
                                  onPressed: () {
                                    final catId = c.selectedAddCategoryId.value?.trim() ?? '';
                                    final articleId = c.selectedAddArticleId.value?.trim() ?? '';
                                    final locationId = c.selectedAddLocationId.value?.trim() ?? '';
                                    final qty = int.tryParse(c.quantityController.text) ?? 0;

                                    if (catId.isEmpty || articleId.isEmpty || locationId.isEmpty || qty <= 0) {
                                      SnackbarHelper.showWarning(
                                        'Please fill all required fields.',
                                        title: 'Required Field',
                                      );
                                      return;
                                    }

                                    final wasEditing = isEditing;
                                    c.addArticleToSelection();

                                    SnackbarHelper.showSuccess(
                                      wasEditing ? 'Article updated successfully.' : 'Article added successfully.',
                                    );

                                    if (!wasEditing) {
                                      c.clearAddForm();
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: colorScheme.primary,
                                    elevation: 0,
                                    side: BorderSide(color: colorScheme.primary, width: 1.0),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(17),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                  ),
                                  child: const Text(
                                    'Save',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),

                                // Save & Close Button
                                ElevatedButton(
                                  onPressed: () {
                                    final catId = c.selectedAddCategoryId.value?.trim() ?? '';
                                    final articleId = c.selectedAddArticleId.value?.trim() ?? '';
                                    final locationId = c.selectedAddLocationId.value?.trim() ?? '';
                                    final qty = int.tryParse(c.quantityController.text) ?? 0;

                                    if (catId.isEmpty || articleId.isEmpty || locationId.isEmpty || qty <= 0) {
                                      SnackbarHelper.showWarning(
                                        'Please fill all required fields.',
                                        title: 'Required Field',
                                      );
                                      return;
                                    }

                                    final wasEditing = isEditing;
                                    c.addArticleToSelection();
                                    Navigator.pop(ctx);

                                    SnackbarHelper.showSuccess(
                                      wasEditing ? 'Article updated successfully.' : 'Article added successfully.',
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colorScheme.primary,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(17),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                  ),
                                  child: const Text(
                                    'Save & Close',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showArticleDetailsDialog(BuildContext context, ArticleItem a) {
    CommonDetailsDialog.show(
      context,
      title: a.articleName,
      details: [
        CommonDetailItem('Category', a.articleCategory),
        CommonDetailItem('Location', a.articleLocation),
        CommonDetailItem('Quantity', a.quantity.toString()),
        CommonDetailItem('Unit Price', '₹${a.unitPrice.toStringAsFixed(2)}'),
        CommonDetailItem('Total Price', '₹${a.totalPrice.toStringAsFixed(2)}'),
        CommonDetailItem('Packing Required', (a.packingRequired || a.details?.cratingRequired == true) ? 'Yes' : 'No'),
        if (a.details?.weightKg != null && a.details!.weightKg > 0)
          CommonDetailItem('Weight', '${a.details!.weightKg} kg'),
        if (a.details?.pieces != null && a.details!.pieces > 1)
          CommonDetailItem('Pieces', a.details!.pieces.toString()),
        CommonDetailItem('Installation Required', (a.details?.installationRequired == true) ? 'Yes' : 'No'),
        CommonDetailItem('Deinstallation Required', (a.details?.deinstallationRequired == true) ? 'Yes' : 'No'),
        CommonDetailItem('Remarks', a.details?.remarks ?? ''),
      ],
    );
  }
}

class _SelectedArticlesList extends StatelessWidget {
  final ArticleController controller;
  final ValueChanged<int> onEdit;
  final ValueChanged<ArticleItem> onView;

  const _SelectedArticlesList({
    required this.controller,
    required this.onEdit,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Obx(() {
      final list = controller.selectedArticles;

      if (list.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
          child: Center(
            child: Text(
              'No articles added yet. Click "+ Add Article" to start.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        );
      }

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: list.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final a = list[index];

          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x40091E42),
                  blurRadius: 8,
                  spreadRadius: -2,
                  offset: Offset(0, 4),
                ),
                BoxShadow(
                  color: Color(0x14091E42),
                  blurRadius: 0,
                  spreadRadius: 1,
                  offset: Offset(0, 0),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Card Header Row (Matching Driver Complaints card style)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.06),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Sequence Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0E7FF),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '#${index + 1}',
                          style: const TextStyle(
                            color: Color(0xFF3730A3),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Title and Category/Location subtitle
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              a.articleName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF1E3A8A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Category: ${a.articleCategory.isNotEmpty ? a.articleCategory : '—'} • Location: ${a.articleLocation.isNotEmpty ? a.articleLocation : '—'}',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Action Buttons (View, Edit, Delete)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // View details button
                          GestureDetector(
                            onTap: () => onView(a),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDBEAFE),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(
                                Icons.visibility_outlined,
                                color: Color(0xFF2563EB),
                                size: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Edit button
                          GestureDetector(
                            onTap: () => onEdit(index),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE2E8F0),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(
                                Icons.edit_outlined,
                                color: Color(0xFF475569),
                                size: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Delete button
                          GestureDetector(
                            onTap: () => controller.removeArticle(index),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEE2E2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(
                                Icons.delete_outline,
                                color: Color(0xFFDC2626),
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Card Body Content (Metrics row with dividers)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          // Metric 1: Quantity
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'QTY',
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF94A3B8),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${a.quantity}',
                                  style: const TextStyle(
                                    fontSize: 12,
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
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                          ),
                          // Metric 2: Unit Price
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'UNIT PRICE',
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF94A3B8),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '₹${a.unitPrice.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 12,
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
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                          ),
                          // Metric 3: Total Amount
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'TOTAL',
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF94A3B8),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '₹${a.totalPrice.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF047857),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            height: 20,
                            width: 1,
                            color: const Color(0xFFE2E8F0),
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                          ),
                          // Metric 4: Packing
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'PACKING',
                                  textAlign: TextAlign.end,
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF94A3B8),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Builder(
                                  builder: (context) {
                                    final isPacking = a.packingRequired || (a.details?.cratingRequired == true);
                                    return Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                      decoration: BoxDecoration(
                                        color: isPacking
                                            ? const Color(0xFFECFDF5)
                                            : const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        isPacking ? 'YES' : 'NO',
                                        textAlign: TextAlign.end,
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.bold,
                                          color: isPacking
                                              ? const Color(0xFF047857)
                                              : const Color(0xFF64748B),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }
}

