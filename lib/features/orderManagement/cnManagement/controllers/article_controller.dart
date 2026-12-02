import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'dart:io';
import 'package:excel/excel.dart' hide Border;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:transportation/core/widgets/buttons/custom_icon_buttons.dart';
import 'package:transportation/features/orderManagement/cnManagement/filter/article_filter.dart';
import 'package:transportation/features/orderManagement/cnManagement/models/article_model.dart';




class ArticleController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  // Dropdown data
  final articleCategories = <Map<String, String>>[].obs;
  final articleLocations = <Map<String, String>>[].obs;
  
  // Articles list
  final allArticles = <ArticleModel>[].obs;
  final filteredArticles = <ArticleModel>[].obs;
  
  // Selected articles for CN
  final selectedArticles = <ArticleItem>[].obs;
  
  // Loading states
  final isLoadingCategories = false.obs;
  final isLoadingLocations = false.obs;
  final isLoadingArticles = false.obs;
  
  // Search/filter
  final searchQuery = ''.obs;
  final selectedCategoryId = RxnString();
  final selectedLocationId = RxnString();

  // Form for adding article
  final quantityController = TextEditingController();
  final unitPriceController = TextEditingController();
  final scrollController = ScrollController();
  final selectedArticle = Rxn<ArticleModel>();
  final selectedAddCategoryId = RxnString();
  final selectedAddArticleId = RxnString();
  final selectedAddLocationId = RxnString();
  final addArticleOptions = <ArticleModel>[].obs;
  final packingRequired = false.obs;
  final editingIndex = RxnInt(); // index of ArticleItem in selectedArticles, null if not editing


  
  @override
  void onInit() {
    super.onInit();
    fetchArticleCategories();
    fetchArticleLocations();
    fetchArticles();
  }

  @override
  void onClose() {
    quantityController.dispose();
    unitPriceController.dispose();
    scrollController.dispose();
    super.onClose();
  }
  
  void selectAddCategory(String? categoryId) {
    selectedAddCategoryId.value = categoryId;
    selectedAddArticleId.value = null;
    selectedAddLocationId.value = null;
    selectedArticle.value = null;
    packingRequired.value = false;
    quantityController.text = '1';
    unitPriceController.text = '0';
    addArticleOptions.clear();
    if (categoryId != null && categoryId.isNotEmpty) {
      fetchArticlesByCategory(categoryId);
    }
  }

  void selectAddArticleById(String? articleId) {
    selectedAddArticleId.value = articleId;
    if (articleId == null || articleId.isEmpty) {
      selectedArticle.value = null;
      selectedAddLocationId.value = null;
      packingRequired.value = false;
      return;
    }
    final article = addArticleOptions.firstWhereOrNull((a) => a.id == articleId) ??
        allArticles.firstWhereOrNull((a) => a.id == articleId);
    selectedArticle.value = article;
    if (article?.articleLocationId != null && article!.articleLocationId.isNotEmpty) {
      selectedAddLocationId.value = article.articleLocationId;
    }
    packingRequired.value = article?.cratingRequired ?? false;
  }

  void _syncAddArticleOptions() {
    final cat = selectedAddCategoryId.value;
    if (cat == null || cat.isEmpty) {
      addArticleOptions.assignAll(allArticles);
      return;
    }
    addArticleOptions.assignAll(
      allArticles.where((a) => a.articleCategoryId == cat).toList(),
    );
  }

  void clearAddForm() {
    selectedAddCategoryId.value = null;
    selectedAddArticleId.value = null;
    selectedAddLocationId.value = null;
    selectedArticle.value = null;
    packingRequired.value = false;
    quantityController.text = '1';
    unitPriceController.text = '0';
    editingIndex.value = null;
    addArticleOptions.clear();
  }

  Future<void> fetchArticlesByCategory(String categoryId) async {
    try {
      isLoadingArticles.value = true;
      final uri = Endpoints.searchArticle();
      final body = ArticleFilter.fetchArticlesByCategory(categoryId);
      final response = await _apiService.postJson(uri, body);

      if (response != null && response['data'] != null) {
        final List<dynamic> list = response['data']['data'] ?? [];
        final articles = list
            .map((e) {
              final map = Map<String, dynamic>.from(e as Map);
              map['articleCategoryId'] ??= categoryId;
              return ArticleModel.fromJson(map);
            })
            .where((a) => a.isActive)
            .toList();
        addArticleOptions.assignAll(articles);
        for (var a in articles) {
          if (!allArticles.any((existing) => existing.id == a.id)) {
            allArticles.add(a);
          }
        }
      }
    } catch (e) {
      log('Error fetching articles by category: $e');
    } finally {
      isLoadingArticles.value = false;
    }
  }

  Future<void> fetchArticleCategories() async {
    try {
      isLoadingCategories.value = true;
      final uri = Endpoints.searchGeneralCode();
      final body = ArticleFilter.fetchArticleCategories;
      final response = await _apiService.postJson(uri, body);
      
      if (response != null && response['data'] != null) {
        final List<dynamic> list = response['data']['data'] ?? [];
        final mapped = list
            .map((e) => {
                  "id": e['id']?.toString() ?? '',
                  "value": e['codeValue']?.toString() ?? '',
                })
            .where((m) => (m['id'] ?? '').isNotEmpty && (m['value'] ?? '').isNotEmpty)
            .toList();
        articleCategories.assignAll(mapped);
      }
    } catch (e) {
      log('Error fetching categories: $e');
    } finally {
      isLoadingCategories.value = false;
    }
  }
  
  Future<void> fetchArticleLocations() async {
    try {
      isLoadingLocations.value = true;
      final uri = Endpoints.searchGeneralCode();
      var response = await _apiService.postJson(uri, ArticleFilter.fetchArticleLocations);
      List<dynamic> list = response?['data']?['data'] ?? [];

      // If ArticleLocation returns empty, try fallback HHGArticleLocation
      if (list.isEmpty) {
        final fallbackBody = Map<String, dynamic>.from(ArticleFilter.fetchArticleLocations)
          ..['filters'] = {'codeType': 'HHGArticleLocation'};
        response = await _apiService.postJson(uri, fallbackBody);
        list = response?['data']?['data'] ?? [];
      }

      final mapped = list
          .map((e) => {
                "id": e['id']?.toString() ?? '',
                "value": e['codeValue']?.toString() ?? '',
              })
          .where((m) => (m['id'] ?? '').isNotEmpty && (m['value'] ?? '').isNotEmpty)
          .toList();
      articleLocations.assignAll(mapped);
    } catch (e) {
      log('Error fetching locations: $e');
    } finally {
      isLoadingLocations.value = false;
    }
  }
  
  Future<void> fetchArticles() async {
    try {
      isLoadingArticles.value = true;
      final uri = Endpoints.searchArticle();
      final body = ArticleFilter.fetchArticles;
      final response = await _apiService.postJson(uri, body);
      
      if (response != null && response['data'] != null) {
        final List<dynamic> list = response['data']['data'] ?? [];
        final articles = list
            .map((e) => ArticleModel.fromJson(e as Map<String, dynamic>))
            .where((a) => a.isActive)
            .toList();
        allArticles.assignAll(articles);
        _syncAddArticleOptions();
        _applyFilters();
      }
    } catch (e) {
      log('Error fetching articles: $e');
    } finally {
      isLoadingArticles.value = false;
    }
  }

  Future<void> downloadArticleSample() async {
    try {
      var excel = Excel.createExcel();

      // 1. Rename default sheet to "Article List"
      String defaultSheet = excel.getDefaultSheet() ?? 'Sheet1';
      excel.rename(defaultSheet, 'Article List');
      var sheet = excel['Article List'];

      // Define headers
      List<CellValue> headers = [
        TextCellValue('Category*'),
        TextCellValue('Article*'),
        TextCellValue('Location*'),
        TextCellValue('Quantity*'),
        TextCellValue('Unit Price*'),
        TextCellValue('Packing Required (Y/N)'),
      ];
      sheet.appendRow(headers);

      // Extract lists of options from controller state
      final categories = articleCategories.map((e) => e['value'] ?? '').toList();
      final locations = articleLocations.map((e) => e['value'] ?? '').toList();
      final articles = allArticles.map((e) => e.articleName).toList();

      // Get first item of each option list for the sample row (with fallbacks if empty)
      final sampleCategory = categories.isNotEmpty ? categories[0] : 'Furniture';
      final sampleArticle = articles.isNotEmpty ? articles[0] : 'Dining Table';
      final sampleLocation = locations.isNotEmpty ? locations[0] : 'Living Room';

      // Add sample row using the first options
      sheet.appendRow([
        TextCellValue(sampleCategory),
        TextCellValue(sampleArticle),
        TextCellValue(sampleLocation),
        IntCellValue(1),
        DoubleCellValue(5000.0),
        TextCellValue('Y'),
      ]);

      // Style Header Cells (Bold & Light Blue background)
      CellStyle headerStyle = CellStyle(
        bold: true,
        backgroundColorHex: ExcelColor.fromHexString('#FFDDEBF7'),
      );

      for (int col = 0; col < headers.length; col++) {
        var cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0));
        cell.cellStyle = headerStyle;
        sheet.setColumnWidth(col, 25);
      }

      // 2. Add "LOV" reference sheet for Categories, Locations, and Articles
      var lovSheet = excel['LOV'];
      lovSheet.appendRow([
        TextCellValue('Categories'),
        TextCellValue('Locations'),
        TextCellValue('Articles'),
      ]);

      // Calculate max length among Categories, Locations, and Articles
      int maxLen = categories.length;
      if (locations.length > maxLen) maxLen = locations.length;
      if (articles.length > maxLen) maxLen = articles.length;

      for (int i = 0; i < maxLen; i++) {
        lovSheet.appendRow([
          TextCellValue(i < categories.length ? categories[i] : ''),
          TextCellValue(i < locations.length ? locations[i] : ''),
          TextCellValue(i < articles.length ? articles[i] : ''),
        ]);
      }

      // 3. Write Excel to a temporary file
      var fileBytes = excel.save();
      if (fileBytes == null) return;

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/article_import_sample.xlsx');
      await file.writeAsBytes(fileBytes);

      // 4. Share/Download File using the SharePlus API
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Download Article Import Sample Template',
        ),
      );

    } catch (e) {
      log('Error creating/saving sample Excel: $e');
      SnackbarHelper.showError('Failed to download sample: $e');
    }
  }

  // ── Excel Upload & Parsing ───────────────────────────────────────────────

  Future<void> uploadArticleExcel(BuildContext context) async {
    try {
      // 1. Pick the excel file from the device
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );

      if (result == null || result.files.single.path == null) return;

      final file = File(result.files.single.path!);
      var bytes = file.readAsBytesSync();
      var excel = Excel.decodeBytes(bytes);

      if (excel.tables.keys.isEmpty) {
        SnackbarHelper.showError('Excel file is empty');
        return;
      }

      var tableName = excel.tables.keys.first;
      var table = excel.tables[tableName]!;

      // 2. Parse the rows (skipping header row at index 0)
      final parsedRows = <ExcelImportRow>[];

      for (int i = 1; i < table.maxRows; i++) {
        var rowData = table.rows[i];
        if (rowData.isEmpty) continue;

        // Skip completely empty rows
        bool isRowEmpty = true;
        for (var cell in rowData) {
          if (cell != null && cell.value != null && cell.value.toString().trim().isNotEmpty) {
            isRowEmpty = false;
            break;
          }
        }
        if (isRowEmpty) continue;

        // Extract cells safely
        String category = _getCellValueString(rowData, 0);
        String articleName = _getCellValueString(rowData, 1);
        String location = _getCellValueString(rowData, 2);
        int quantity = _getCellValueInt(rowData, 3, 1);
        double unitPrice = _getCellValueDouble(rowData, 4, 0.0);

        String packingVal = _getCellValueString(rowData, 5).toLowerCase().trim();
        bool packingRequired = packingVal == 'y' || packingVal == 'yes' || packingVal == 'true';

        final row = ExcelImportRow(
          rowIndex: i + 1, // 1-indexed (matching spreadsheet row numbers)
          category: category,
          articleName: articleName,
          location: location,
          quantity: quantity,
          unitPrice: unitPrice,
          packingRequired: packingRequired,
        );

        validateExcelRow(row);
        parsedRows.add(row);
      }

      if (parsedRows.isEmpty) {
        SnackbarHelper.showError('No data rows found in Excel sheet');
        return;
      }

      // 3. Show the Excel Import Preview sheet
      if (context.mounted) {
        _showImportPreviewSheet(context, parsedRows);
      }

    } catch (e) {
      log('Error importing Excel: $e');
      SnackbarHelper.showError('Failed to import Excel: $e');
    }
  }

  // Safe Excel Cell Value Parsers
  String _getCellValueString(List<Data?> row, int index) {
    if (index >= row.length || row[index] == null || row[index]?.value == null) return '';
    return row[index]!.value.toString().trim();
  }

  int _getCellValueInt(List<Data?> row, int index, int fallback) {
    if (index >= row.length || row[index] == null || row[index]?.value == null) return fallback;
    final valStr = row[index]!.value.toString().trim();
    return int.tryParse(valStr) ?? fallback;
  }

  double _getCellValueDouble(List<Data?> row, int index, double fallback) {
    if (index >= row.length || row[index] == null || row[index]?.value == null) return fallback;
    final valStr = row[index]!.value.toString().trim();
    return double.tryParse(valStr) ?? fallback;
  }

  // ── Validation logic (matches browser behaviour) ──────────────────────

  void validateExcelRow(ExcelImportRow row) {
    row.error = null;
    row.isValid = true;
    row.categoryId = null;
    row.articleId = null;
    row.locationId = null;

    // 1. Validate Category name exists in database options
    final matchedCat = articleCategories.firstWhereOrNull(
          (c) => c['value']?.toLowerCase().trim() == row.category.toLowerCase().trim(),
    );
    if (matchedCat == null) {
      row.error = 'Category "${row.category}" not found.';
      row.isValid = false;
      return;
    }
    row.categoryId = matchedCat['id'];

    // 2. Validate Article name belongs to that category
    final matchedArticle = allArticles.firstWhereOrNull(
          (a) =>
      a.articleCategoryId == row.categoryId &&
          a.articleName.toLowerCase().trim() == row.articleName.toLowerCase().trim(),
    );
    if (matchedArticle == null) {
      row.error = 'Article "${row.articleName}" not found.';
      row.isValid = false;
      return;
    }
    row.articleId = matchedArticle.id;

    // 3. Validate Location name exists in database options
    final matchedLoc = articleLocations.firstWhereOrNull(
          (l) => l['value']?.toLowerCase().trim() == row.location.toLowerCase().trim(),
    );
    if (matchedLoc == null) {
      row.error = 'Location "${row.location}" not found.';
      row.isValid = false;
      return;
    }
    row.locationId = matchedLoc['id'];

    // 4. Validate quantity
    if (row.quantity <= 0) {
      row.error = 'Quantity must be greater than 0.';
      row.isValid = false;
      return;
    }
  }

  // ── Import Logic ─────────────────────────────────────────────────────────

  void importValidExcelRows(List<ExcelImportRow> rows) {
    for (final row in rows) {
      if (row.isSelected && row.isValid) {
        final article = allArticles.firstWhereOrNull((a) => a.id == row.articleId);
        if (article != null) {
          final articleItem = ArticleItem(
            id: article.id,
            articleName: article.articleName,
            articleCode: article.articleCode,
            articleCategory: row.category,
            articleLocation: row.location,
            quantity: row.quantity,
            unitPrice: row.unitPrice,
            totalPrice: row.quantity * row.unitPrice,
            packingRequired: row.packingRequired,
            details: article.copyWith(
              cratingRequired: row.packingRequired,
              articleLocationId: row.locationId,
            ),
          );
          selectedArticles.add(articleItem);
        }
      }
    }
    selectedArticles.refresh();
  }

  // ── Show Import Sheet ──────────────────────────────────────────────────

  void _showImportPreviewSheet(BuildContext context, List<ExcelImportRow> initialRows) {
    final theme = Theme.of(context);
    final rows = List<ExcelImportRow>.from(initialRows);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            int validCount = rows.where((r) => r.isValid).length;
            int invalidCount = rows.where((r) => !r.isValid).length;
            int selectedCount = rows.where((r) => r.isSelected).length;

            bool isAllSelected = rows.isNotEmpty && rows.every((r) => r.isSelected);
            bool hasInvalidSelection = rows.any((r) => r.isSelected && !r.isValid);

            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  // Title Bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Article List - Excel Import Preview',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),

                  // Indicators row
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Row(
                      children: [
                        _buildStatusIndicator('$validCount Valid', Colors.green),
                        const SizedBox(width: 8),
                        _buildStatusIndicator('$invalidCount Invalid', Colors.red),
                        const SizedBox(width: 8),
                        _buildStatusIndicator('$selectedCount Selected', Colors.blue),
                        const Spacer(),
                        Row(
                          children: [
                            Checkbox(
                              value: isAllSelected,
                              onChanged: (val) {
                                setState(() {
                                  for (var r in rows) {
                                    r.isSelected = val ?? false;
                                  }
                                });
                              },
                            ),
                            const Text('Select all', style: TextStyle(fontSize: 12)),
                          ],
                        )
                      ],
                    ),
                  ),
                  const Divider(height: 1),

                  // List of imported cards
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: rows.length,
                      itemBuilder: (context, index) {
                        final row = rows[index];
                        return _ExcelImportRowCard(
                          row: row,
                          categories: articleCategories,
                          allArticles: allArticles,
                          locations: articleLocations,
                          onDelete: () {
                            setState(() {
                              rows.removeAt(index);
                            });
                          },
                          onRefresh: () {
                            setState(() {
                              validateExcelRow(row);
                            });
                          },
                          onSelectionChanged: () {
                            setState(() {});
                          },
                        );
                      },
                    ),
                  ),
                  const Divider(height: 1),

                  // Footer section
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: theme.cardColor,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, -3),
                          )
                        ]
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(
                              hasInvalidSelection ? Icons.error_outline : Icons.check_circle_outline,
                              color: hasInvalidSelection ? theme.colorScheme.error : Colors.green,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                hasInvalidSelection
                                    ? 'Resolve duplicates and mandatory fields (including location) to enable Import.'
                                    : 'Selection is valid and ready for import.',
                                style: TextStyle(
                                  color: hasInvalidSelection ? theme.colorScheme.error : Colors.green,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: CustomOutlinedIconButton(
                                text: 'Cancel',
                                onPressed: () => Navigator.pop(ctx),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: CustomOutlinedIconButton(
                                text: 'Validate',
                                onPressed: () {
                                  setState(() {
                                    for (var r in rows) {
                                      validateExcelRow(r);
                                    }
                                  });
                                  SnackbarHelper.showSuccess(
                                    'Validation completed.',
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: CustomFilledIconButton(
                                text: 'Import ($selectedCount)',
                                onPressed: (hasInvalidSelection || selectedCount == 0)
                                    ? null
                                    : () {
                                  importValidExcelRows(rows);
                                  Navigator.pop(ctx);
                                  SnackbarHelper.showSuccess(
                                    'Imported $selectedCount articles.',
                                  );
                                },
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
      },
    );
  }

  Widget _buildStatusIndicator(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
  
  void searchArticles(String query) {
    searchQuery.value = query;
    _applyFilters();
  }
  
  void filterByCategory(String? categoryId) {
    selectedCategoryId.value = categoryId;
    _applyFilters();
  }
  
  void filterByLocation(String? locationId) {
    selectedLocationId.value = locationId;
    _applyFilters();
  }
  
  void clearFilters() {
    searchQuery.value = '';
    selectedCategoryId.value = null;
    selectedLocationId.value = null;
    _applyFilters();
  }
  
  void _applyFilters() {
    var articles = List<ArticleModel>.from(allArticles);
    
    // Apply search
    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      articles = articles.where((a) =>
          a.articleName.toLowerCase().contains(query) ||
          a.articleCode.toLowerCase().contains(query) ||
          (a.nameCode.toLowerCase().contains(query))).toList();
    }
    
    // Apply category filter
    if (selectedCategoryId.value != null && selectedCategoryId.value!.isNotEmpty) {
      articles = articles.where((a) => a.articleCategoryId == selectedCategoryId.value).toList();
    }
    
    // Apply location filter
    if (selectedLocationId.value != null && selectedLocationId.value!.isNotEmpty) {
      articles = articles.where((a) => a.articleLocationId == selectedLocationId.value).toList();
    }
    
    filteredArticles.assignAll(articles);
  }
  
  void selectArticle(ArticleModel article) {
    selectedArticle.value = article;
    quantityController.text = '1';
    unitPriceController.text = '0';
  }

  void startEditingArticle(int index) {
    if (index < 0 || index >= selectedArticles.length) return;
    editingIndex.value = index;

    final item = selectedArticles[index];

    // Fill category
    final category = articleCategories.firstWhereOrNull((c) => c['value'] == item.articleCategory);
    selectedAddCategoryId.value = category?['id'];

    // Fill article
    selectedAddArticleId.value = item.id;
    selectedArticle.value = item.details;

    if (item.details != null) {
      addArticleOptions.assignAll([item.details!]);
    } else if (item.id.isNotEmpty && item.articleName.isNotEmpty) {
      addArticleOptions.assignAll([
        ArticleModel(
          id: item.id,
          articleName: item.articleName,
          articleCategoryId: category?['id'] ?? '',
          articleCode: item.articleCode,
          nameCode: item.articleName,
          articleLocationId: '',
          fragile: false,
          cratingRequired: false,
          weightKg: 0,
          pieces: 1,
          installationRequired: false,
          deinstallationRequired: false,
          isActive: true,
        ),
      ]);
    }

    if (category?['id'] != null && category!['id']!.isNotEmpty) {
      fetchArticlesByCategory(category['id']!);
    }

    // Fill location
    final location = articleLocations.firstWhereOrNull((l) => l['value'] == item.articleLocation);
    selectedAddLocationId.value = location?['id'];

    // Fill quantity and rate
    quantityController.text = item.quantity.toString();
    unitPriceController.text = item.unitPrice.toString();

    // Packing required (if item has it or details is available)
    packingRequired.value = item.packingRequired || (item.details?.cratingRequired ?? false);

    // Smooth scroll back to top of screen so the user sees the filled form
    if (scrollController.hasClients) {
      scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void addArticleToSelection() {
    final article = selectedArticle.value;
    if (article == null) return;

    final quantity = int.tryParse(quantityController.text) ?? 1;
    final unitPrice = double.tryParse(unitPriceController.text) ?? 0;
    final totalPrice = quantity * unitPrice;

    // Get category name
    final category = articleCategories.firstWhereOrNull(
          (c) => c['id'] == (selectedAddCategoryId.value ?? article.articleCategoryId),
    );

    // Get location name
    final location = articleLocations.firstWhereOrNull(
          (l) => l['id'] == (selectedAddLocationId.value ?? article.articleLocationId),
    );

    final isPacking = packingRequired.value;
    final resolvedCatId = category?['id'] ?? selectedAddCategoryId.value ?? article.articleCategoryId;
    final resolvedLocId = location?['id'] ?? selectedAddLocationId.value ?? article.articleLocationId;
    final updatedDetails = article.copyWith(
      cratingRequired: isPacking,
      articleCategoryId: resolvedCatId,
      articleLocationId: resolvedLocId,
    );

    final articleItem = ArticleItem(
      id: article.id,
      articleName: article.articleName,
      articleCode: article.articleCode.isNotEmpty ? article.articleCode : (article.nameCode.isNotEmpty ? article.nameCode : article.articleName),
      articleCategory: category?['value'] ?? '',
      articleLocation: location?['value'] ?? '',
      quantity: quantity,
      unitPrice: unitPrice,
      totalPrice: totalPrice,
      packingRequired: isPacking,
      details: updatedDetails,
    );

    final idx = editingIndex.value;
    if (idx != null && idx >= 0 && idx < selectedArticles.length) {
      selectedArticles[idx] = articleItem;
      editingIndex.value = null; // Clear edit mode
    } else {
      selectedArticles.add(articleItem);
    }

    clearAddForm();
  }
  
  void removeArticle(int index) {
    if (index >= 0 && index < selectedArticles.length) {
      selectedArticles.removeAt(index);
    }
  }
  
  void updateArticleQuantity(int index, int newQuantity) {
    if (index >= 0 && index < selectedArticles.length) {
      final article = selectedArticles[index];
      final updated = article.copyWith(
        quantity: newQuantity,
        totalPrice: newQuantity * article.unitPrice,
      );
      selectedArticles[index] = updated;
      selectedArticles.refresh();
    }
  }
  
  void updateArticleUnitPrice(int index, double newPrice) {
    if (index >= 0 && index < selectedArticles.length) {
      final article = selectedArticles[index];
      final updated = article.copyWith(
        unitPrice: newPrice,
        totalPrice: article.quantity * newPrice,
      );
      selectedArticles[index] = updated;
      selectedArticles.refresh();
    }
  }
  
  double get totalArticlesValue {
    return selectedArticles.fold(0, (sum, item) => sum + item.totalPrice);
  }
  
  int get totalQuantity {
    return selectedArticles.fold(0, (sum, item) => sum + item.quantity);
  }
}

// ── Excel Import Support Helper Classes ──────────────────────────────────

class ExcelImportRow {
  final int rowIndex;
  bool isSelected;
  String category;
  String articleName;
  String location;
  int quantity;
  double unitPrice;
  bool packingRequired;

  String? error;
  bool isValid;

  String? categoryId;
  String? articleId;
  String? locationId;

  ExcelImportRow({
    required this.rowIndex,
    this.isSelected = true,
    required this.category,
    required this.articleName,
    required this.location,
    required this.quantity,
    required this.unitPrice,
    required this.packingRequired,
    this.error,
    this.isValid = false,
    this.categoryId,
    this.articleId,
    this.locationId,
  });
}

class _ExcelImportRowCard extends StatefulWidget {
  final ExcelImportRow row;
  final List<Map<String, String>> categories;
  final List<ArticleModel> allArticles;
  final List<Map<String, String>> locations;
  final VoidCallback onDelete;
  final VoidCallback onRefresh;
  final VoidCallback onSelectionChanged;

  const _ExcelImportRowCard({
    required this.row,
    required this.categories,
    required this.allArticles,
    required this.locations,
    required this.onDelete,
    required this.onRefresh,
    required this.onSelectionChanged,
  });

  @override
  State<_ExcelImportRowCard> createState() => _ExcelImportRowCardState();
}

class _ExcelImportRowCardState extends State<_ExcelImportRowCard> {
  late TextEditingController _qtyController;
  late TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    _qtyController = TextEditingController(text: widget.row.quantity.toString());
    _priceController = TextEditingController(text: widget.row.unitPrice.toString());
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  List<String> _getFilteredArticles() {
    final catId = widget.row.categoryId;
    if (catId == null || catId.isEmpty) {
      return widget.allArticles.map((a) => a.articleName).toList();
    }
    return widget.allArticles
        .where((a) => a.articleCategoryId == catId)
        .map((a) => a.articleName)
        .toList();
  }

  void _onCategoryChanged(String? val) {
    if (val == null) return;
    setState(() {
      widget.row.category = val;
      final matchedCat = widget.categories.firstWhereOrNull((c) => c['value'] == val);
      widget.row.categoryId = matchedCat?['id'];

      // Clear selected article since category changed
      widget.row.articleName = '';
      widget.row.articleId = null;
    });
    widget.onRefresh();
  }

  void _onArticleChanged(String? val) {
    if (val == null) return;
    setState(() {
      widget.row.articleName = val;
      final matchedArticle = widget.allArticles.firstWhereOrNull((a) => a.articleName == val);
      widget.row.articleId = matchedArticle?.id;
    });
    widget.onRefresh();
  }

  void _onQtyChanged(String val) {
    final qty = int.tryParse(val) ?? 0;
    widget.row.quantity = qty;
    widget.onSelectionChanged(); // update totals in footer
  }

  void _onPriceChanged(String val) {
    final price = double.tryParse(val) ?? 0.0;
    widget.row.unitPrice = price;
    widget.onSelectionChanged(); // update totals in footer
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final row = widget.row;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: row.isValid
              ? Colors.grey.withValues(alpha: 0.2)
              : theme.colorScheme.error.withValues(alpha: 0.5),
          width: row.isValid ? 1 : 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card Header
            Row(
              children: [
                Checkbox(
                  value: row.isSelected,
                  onChanged: (val) {
                    setState(() {
                      row.isSelected = val ?? false;
                    });
                    widget.onSelectionChanged();
                  },
                ),
                Text(
                  'Row #${row.rowIndex}',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: row.isValid
                        ? Colors.green.withValues(alpha: 0.1)
                        : theme.colorScheme.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    row.isValid ? 'Ready' : 'Action Required',
                    style: TextStyle(
                      color: row.isValid ? Colors.green : theme.colorScheme.error,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 16),

            // 1. Category Dropdown Selector
            _buildDropdownRow(
              label: 'Category:',
              value: widget.categories.any((c) => c['value'] == row.category) ? row.category : null,
              hint: 'Select Category',
              isError: row.categoryId == null,
              items: widget.categories.map((c) => c['value'] ?? '').toList(),
              onChanged: _onCategoryChanged,
            ),
            const SizedBox(height: 8),

            // 2. Item Name Dropdown Selector (filtered by category)
            _buildDropdownRow(
              label: 'Item Name:',
              value: _getFilteredArticles().contains(row.articleName) ? row.articleName : null,
              hint: 'Select Item Name',
              isError: row.articleId == null,
              items: _getFilteredArticles(),
              onChanged: _onArticleChanged,
            ),
            const SizedBox(height: 8),

            // 3. Location Dropdown Selector
            _buildDropdownRow(
              label: 'Location:',
              value: widget.locations.any((l) => l['value'] == row.location) ? row.location : null,
              hint: 'Select Location',
              isError: row.locationId == null,
              items: widget.locations.map((l) => l['value'] ?? '').toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    row.location = val;
                  });
                  widget.onRefresh();
                }
              },
            ),
            const SizedBox(height: 10),

            // 4. Quantity, Unit Price and Total calculation
            Row(
              children: [
                Expanded(
                  child: _buildTextFieldRow(
                    label: 'Qty',
                    controller: _qtyController,
                    keyboardType: TextInputType.number,
                    onChanged: _onQtyChanged,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTextFieldRow(
                    label: 'Price',
                    controller: _priceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: _onPriceChanged,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '₹${(row.quantity * row.unitPrice).toStringAsFixed(2)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Error Message Banner
            if (row.error != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.error.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline, size: 16, color: theme.colorScheme.error),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        row.error!,
                        style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const Divider(height: 16),

            // Footer Card Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.refresh, size: 20),
                  onPressed: widget.onRefresh,
                  tooltip: 'Re-validate',
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, size: 20, color: theme.colorScheme.error),
                  onPressed: widget.onDelete,
                  tooltip: 'Delete',
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownRow({
    required String label,
    required String? value,
    required String hint,
    required bool isError,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final theme = Theme.of(context);
    final uniqueItems = items.toSet().toList();

    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.grey, fontSize: 13),
          ),
        ),
        Expanded(
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              border: Border.all(
                color: isError
                    ? theme.colorScheme.error
                    : Colors.grey.withValues(alpha: 0.3),
                width: isError ? 1.5 : 1.0,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: value != null && uniqueItems.contains(value) ? value : null,
                hint: Text(hint, style: const TextStyle(fontSize: 13)),
                style: theme.textTheme.bodyMedium,
                items: uniqueItems.map((val) {
                  return DropdownMenuItem<String>(
                    value: val,
                    child: Text(val, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextFieldRow({
    required String label,
    required TextEditingController controller,
    required TextInputType keyboardType,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 40,
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
              ),
            ),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
