import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../dialogs/common_form_dialog.dart';
import '../inputs/custom_text_field.dart';
import '../../utils/local_storage/storage_helper.dart';

// ─── DATA MODELS ─────────────────────────────────────────────────────────────

enum SerialEntryType { single, range }

class SerialEntryData {
  final SerialEntryType type;
  final String from;
  final String to;

  SerialEntryData({
    required this.type,
    required this.from,
    this.to = '',
  });

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'from': from,
        'to': to,
      };

  factory SerialEntryData.fromJson(Map<String, dynamic> json) => SerialEntryData(
        type: SerialEntryType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => SerialEntryType.single,
        ),
        from: json['from']?.toString() ?? '',
        to: json['to']?.toString() ?? '',
      );
}

class SerialEntry {
  final SerialEntryType type;
  final TextEditingController fromNumber;
  final TextEditingController toNumber;

  SerialEntry.single({String initial = ''})
      : type = SerialEntryType.single,
        fromNumber = TextEditingController(text: initial),
        toNumber = TextEditingController();

  SerialEntry.range({String from = '', String to = ''})
      : type = SerialEntryType.range,
        fromNumber = TextEditingController(text: from),
        toNumber = TextEditingController(text: to);

  void dispose() {
    fromNumber.dispose();
    toNumber.dispose();
  }
}

// ─── UTILITY HELPERS ─────────────────────────────────────────────────────────

class SerialUtils {
  /// Expands numeric ("1001".."1020") or alphanumeric ("PKG-001".."PKG-050", "QW02Qt".."QW04Qt") ranges.
  /// Looks for the last group of digits in the string, preserving any prefix and suffix.
  static List<String> expandRange(String fromStr, String toStr) {
    if (fromStr.isEmpty || toStr.isEmpty) return [];

    final regex = RegExp(r'^(.*?)(\d+)(\D*)$');
    final matchFrom = regex.firstMatch(fromStr.trim());
    final matchTo = regex.firstMatch(toStr.trim());

    if (matchFrom != null && matchTo != null) {
      final prefixFrom = matchFrom.group(1) ?? '';
      final digitsFrom = matchFrom.group(2)!;
      final suffixFrom = matchFrom.group(3) ?? '';

      final prefixTo = matchTo.group(1) ?? '';
      final digitsTo = matchTo.group(2)!;
      final suffixTo = matchTo.group(3) ?? '';

      if ((prefixFrom == prefixTo && suffixFrom == suffixTo) ||
          (prefixTo.isEmpty && suffixTo.isEmpty)) {
        final fromNum = int.tryParse(digitsFrom);
        final toNum = int.tryParse(digitsTo);

        if (fromNum != null && toNum != null && fromNum <= toNum) {
          final padWidth = math.max(digitsFrom.length, digitsTo.length);
          final result = <String>[];
          for (var i = fromNum; i <= toNum; i++) {
            result.add('$prefixFrom${i.toString().padLeft(padWidth, '0')}$suffixFrom');
          }
          return result;
        }
      }
    }

    final fromNum = int.tryParse(fromStr.trim());
    final toNum = int.tryParse(toStr.trim());
    if (fromNum != null && toNum != null && fromNum <= toNum) {
      final padWidth = math.max(fromStr.trim().length, toStr.trim().length);
      final result = <String>[];
      for (var i = fromNum; i <= toNum; i++) {
        result.add(i.toString().padLeft(padWidth, '0'));
      }
      return result;
    }

    return [];
  }

  /// Calculates the "to" serial given a "from" serial and the required count.
  /// Works for numeric ("1001" + 3 -> "1003"), alphanumeric ("GHU001" + 3 -> "GHU003"),
  /// and alphanumeric with suffix ("QW02Qt" + 3 -> "QW04Qt").
  static String calculateToSerial(String fromStr, int count) {
    final trimmed = fromStr.trim();
    if (trimmed.isEmpty || count <= 0) return '';

    final regex = RegExp(r'^(.*?)(\d+)(\D*)$');
    final match = regex.firstMatch(trimmed);
    if (match != null) {
      final prefix = match.group(1) ?? '';
      final digits = match.group(2)!;
      final suffix = match.group(3) ?? '';
      final startNum = int.tryParse(digits);
      if (startNum != null) {
        final endNum = startNum + count - 1;
        final padWidth = math.max(digits.length, endNum.toString().length);
        final endDigits = endNum.toString().padLeft(padWidth, '0');
        return '$prefix$endDigits$suffix';
      }
    }

    final fromNum = int.tryParse(trimmed);
    if (fromNum != null) {
      final endNum = fromNum + count - 1;
      final padWidth = math.max(trimmed.length, endNum.toString().length);
      return endNum.toString().padLeft(padWidth, '0');
    }

    return '';
  }

  /// Generates timestamped unique serial keys (e.g. GHU-261008123000-1024_1)
  static String generateUniqueKey({required String prefix, required int index}) {
    final now = DateTime.now();
    final dateStr =
        "${now.year.toString().substring(2)}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}";
    final timeStr =
        "${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}";
    final randomStr = (1000 + (now.microsecond % 9000) + index).toString();
    return "$prefix-$dateStr$timeStr-${randomStr}_${index + 1}";
  }
}

// ─── MAIN COMMON FORM DIALOG WIDGET ──────────────────────────────────────────

class SerialNumbersSheet extends StatefulWidget {
  final int requiredCount;
  final List<SerialEntryData>? existingEntries;
  final List<String>? existingSerials;
  final String title;
  final String prefix;
  final bool allowManual;
  final bool allowSingle;
  final bool allowRange;
  final bool allowScan;
  final bool allowRandom;
  final bool allowGenerate;
  final bool sequentialGenerate;
  final bool allowPrint;

  // Template printing metadata
  final String? companyName;
  final String? ghuName;
  final String? labelName;
  final String? labelCnNo;
  final String? labelGcNo;
  final String? labelFrom;
  final String? labelTo;
  final String? labelArticleName;
  final String? labelWeight;
  final String labelHelpline;

  const SerialNumbersSheet({
    super.key,
    required this.requiredCount,
    this.existingEntries,
    this.existingSerials,
    this.title = 'Serial Numbers',
    this.prefix = 'GHU',
    this.allowManual = true,
    this.allowSingle = true,
    this.allowRange = true,
    this.allowScan = true,
    this.allowRandom = true,
    this.allowGenerate = true,
    this.sequentialGenerate = false,
    this.allowPrint = true,
    this.companyName,
    this.ghuName,
    this.labelName,
    this.labelCnNo,
    this.labelGcNo,
    this.labelFrom,
    this.labelTo,
    this.labelArticleName,
    this.labelWeight,
    this.labelHelpline = '9 300 300 300',
  });

  /// Opens the Serial Numbers manager in a standardized [CommonFormDialog].
  static Future<Map<String, dynamic>?> show({
    required BuildContext context,
    required int requiredCount,
    List<SerialEntryData>? existingEntries,
    List<String>? existingSerials,
    String title = 'Serial Numbers',
    String prefix = 'GHU',
    bool allowManual = true,
    bool allowSingle = true,
    bool allowRange = true,
    bool allowScan = true,
    bool allowRandom = true,
    bool allowGenerate = true,
    bool sequentialGenerate = false,
    bool allowPrint = true,
    String? companyName,
    String? ghuName,
    String? labelName,
    String? labelCnNo,
    String? labelGcNo,
    String? labelFrom,
    String? labelTo,
    String? labelArticleName,
    String? labelWeight,
    String labelHelpline = '9 300 300 300',
  }) {
    return showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SerialNumbersSheet(
        requiredCount: requiredCount,
        existingEntries: existingEntries,
        existingSerials: existingSerials,
        title: title,
        prefix: prefix,
        allowManual: allowManual,
        allowSingle: allowSingle,
        allowRange: allowRange,
        allowScan: allowScan,
        allowRandom: allowRandom,
        allowGenerate: allowGenerate,
        sequentialGenerate: sequentialGenerate,
        allowPrint: allowPrint,
        companyName: companyName,
        ghuName: ghuName,
        labelName: labelName,
        labelCnNo: labelCnNo,
        labelGcNo: labelGcNo,
        labelFrom: labelFrom,
        labelTo: labelTo,
        labelArticleName: labelArticleName,
        labelWeight: labelWeight,
        labelHelpline: labelHelpline,
      ),
    );
  }

  @override
  State<SerialNumbersSheet> createState() => _SerialNumbersSheetState();
}

class _SerialNumbersSheetState extends State<SerialNumbersSheet> {
  final List<SerialEntry> _entries = [];
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _initializeEntries();
  }

  void _initializeEntries() {
    if (widget.existingEntries != null && widget.existingEntries!.isNotEmpty) {
      for (final data in widget.existingEntries!) {
        final entry = data.type == SerialEntryType.single
            ? SerialEntry.single(initial: data.from)
            : SerialEntry.range(from: data.from, to: data.to);
        entry.fromNumber.addListener(_rebuild);
        if (entry.type == SerialEntryType.range) entry.toNumber.addListener(_rebuild);
        _entries.add(entry);
      }
    } else if (widget.existingSerials != null && widget.existingSerials!.isNotEmpty) {
      for (final serial in widget.existingSerials!) {
        final entry = SerialEntry.single(initial: serial);
        entry.fromNumber.addListener(_rebuild);
        _entries.add(entry);
      }
    } else {
      if (widget.allowManual) {
        if (widget.allowSingle) {
          final entry = SerialEntry.single();
          entry.fromNumber.addListener(_rebuild);
          _entries.add(entry);
        } else if (widget.allowRange) {
          final entry = SerialEntry.range();
          entry.fromNumber.addListener(_rebuild);
          entry.toNumber.addListener(_rebuild);
          _entries.add(entry);
        }
      }
    }
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _scrollController.dispose();
    for (final entry in _entries) {
      entry.dispose();
    }
    super.dispose();
  }

  int get _count {
    var total = 0;
    for (final entry in _entries) {
      if (entry.type == SerialEntryType.single) {
        if (entry.fromNumber.text.trim().isNotEmpty) total += 1;
      } else {
        final expanded = SerialUtils.expandRange(
          entry.fromNumber.text.trim(),
          entry.toNumber.text.trim(),
        );
        total += expanded.length;
      }
    }
    return total;
  }

  List<String> get _serials {
    final out = <String>[];
    for (final entry in _entries) {
      if (entry.type == SerialEntryType.single) {
        final value = entry.fromNumber.text.trim();
        if (value.isNotEmpty) out.add(value);
      } else {
        final expanded = SerialUtils.expandRange(
          entry.fromNumber.text.trim(),
          entry.toNumber.text.trim(),
        );
        out.addAll(expanded);
      }
    }
    return out;
  }

  List<SerialEntryData> get _entryData {
    return _entries.map((entry) {
      return SerialEntryData(
        type: entry.type,
        from: entry.fromNumber.text.trim(),
        to: entry.toNumber.text.trim(),
      );
    }).toList();
  }

  bool get _canSave => _count == widget.requiredCount;

  // ─── ACTION HANDLERS ───────────────────────────────────────────────────────

  void _addSingle({String initial = ''}) {
    setState(() {
      final entry = SerialEntry.single(initial: initial);
      entry.fromNumber.addListener(_rebuild);
      _entries.add(entry);
    });
    _scrollToBottom();
  }

  void _autoGenerateToSerial(SerialEntry rangeEntry) {
    final fromText = rangeEntry.fromNumber.text.trim();
    if (fromText.isEmpty) {
      rangeEntry.toNumber.clear();
      _rebuild();
      return;
    }

    var otherCount = 0;
    for (final e in _entries) {
      if (e == rangeEntry) continue;
      if (e.type == SerialEntryType.single) {
        if (e.fromNumber.text.trim().isNotEmpty) otherCount += 1;
      } else {
        final expanded = SerialUtils.expandRange(
          e.fromNumber.text.trim(),
          e.toNumber.text.trim(),
        );
        otherCount += expanded.length;
      }
    }

    final remaining = widget.requiredCount - otherCount;
    final count = remaining > 0 ? remaining : (widget.requiredCount > 0 ? widget.requiredCount : 1);

    final calculatedTo = SerialUtils.calculateToSerial(fromText, count);
    if (calculatedTo.isNotEmpty) {
      rangeEntry.toNumber.text = calculatedTo;
      _rebuild();
    }
  }

  void _addRange() {
    setState(() {
      final entry = SerialEntry.range();
      entry.fromNumber.addListener(_rebuild);
      entry.toNumber.addListener(_rebuild);
      _entries.add(entry);
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        final maxScroll = _scrollController.position.maxScrollExtent;
        if (maxScroll > _scrollController.offset) {
          _scrollController.animateTo(
            maxScroll,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      }
    });
  }

  /// Spawns N blank single fields for manual typing/scanning of random vendor codes
  void _addRandom() {
    HapticFeedback.lightImpact();
    setState(() {
      _clearAllInternal();
      for (int i = 0; i < widget.requiredCount; i++) {
        final entry = SerialEntry.single();
        entry.fromNumber.addListener(_rebuild);
        _entries.add(entry);
      }
    });
  }

  /// Auto-generates N unique system tracking barcodes
  void _generateAllSerialNos() {
    HapticFeedback.mediumImpact();
    setState(() {
      _clearAllInternal();
      for (int i = 0; i < widget.requiredCount; i++) {
        final serial = widget.sequentialGenerate
            ? '${widget.prefix}${(i + 1).toString().padLeft(4, '0')}'
            : SerialUtils.generateUniqueKey(prefix: widget.prefix, index: i);
        final entry = SerialEntry.single(initial: serial);
        entry.fromNumber.addListener(_rebuild);
        _entries.add(entry);
      }
    });
  }

  void _scanSingleField(int index) async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const _SingleCameraScannerView(),
      ),
    );

    if (result != null && result.isNotEmpty && mounted) {
      setState(() {
        if (index < _entries.length && _entries[index].type == SerialEntryType.single) {
          _entries[index].fromNumber.text = result;
        }
      });
    }
  }

  void _onBatchScanPressed() async {
    final remainingCount = widget.requiredCount - _count;
    if (remainingCount <= 0) {
      Get.snackbar(
        'Complete',
        'All required serials are already filled.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.withValues(alpha: 0.15),
        colorText: Colors.green.shade800,
        margin: const EdgeInsets.all(12),
        borderRadius: 12,
      );
      return;
    }

    final List<String>? scannedSerials = await Navigator.of(context).push<List<String>>(
      MaterialPageRoute(
        builder: (_) => _BatchScannerView(
          requiredCount: remainingCount,
          existingSerials: _serials,
        ),
      ),
    );

    if (scannedSerials != null && scannedSerials.isNotEmpty && mounted) {
      setState(() {
        for (final serial in scannedSerials) {
          final emptyIndex = _entries.indexWhere(
            (e) => e.type == SerialEntryType.single && e.fromNumber.text.trim().isEmpty,
          );

          if (emptyIndex != -1) {
            _entries[emptyIndex].fromNumber.text = serial;
          } else {
            final entry = SerialEntry.single(initial: serial);
            entry.fromNumber.addListener(_rebuild);
            _entries.add(entry);
          }
        }
      });
    }
  }

  void _removeAt(int index) {
    HapticFeedback.lightImpact();
    setState(() {
      if (index < 0 || index >= _entries.length) return;
      _entries[index].dispose();
      _entries.removeAt(index);
    });
  }

  void _clearAllInternal() {
    for (final entry in _entries) {
      entry.dispose();
    }
    _entries.clear();
  }

  void _clearAll() {
    HapticFeedback.selectionClick();
    setState(() {
      _clearAllInternal();
      if (widget.allowSingle) {
        final entry = SerialEntry.single();
        entry.fromNumber.addListener(_rebuild);
        _entries.add(entry);
      } else if (widget.allowRange) {
        final entry = SerialEntry.range();
        entry.fromNumber.addListener(_rebuild);
        entry.toNumber.addListener(_rebuild);
        _entries.add(entry);
      }
    });
  }

  void _onConfirm() {
    if (!_canSave) {
      Get.snackbar(
        'Action Required',
        'Please provide all ${widget.requiredCount} required serial numbers.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.amber.withValues(alpha: 0.2),
        colorText: Colors.orange.shade900,
        margin: const EdgeInsets.all(12),
        borderRadius: 12,
      );
      return;
    }

    HapticFeedback.mediumImpact();
    Navigator.of(context).pop({
      'serials': _serials,
      'entries': _entryData,
    });
  }

  // ─── PDF PRINTING ──────────────────────────────────────────────────────────

  String get _effectiveGhuName {
    if (widget.ghuName != null && widget.ghuName!.trim().isNotEmpty) {
      return widget.ghuName!.trim();
    }
    if (widget.labelArticleName != null && widget.labelArticleName!.trim().isNotEmpty) {
      return widget.labelArticleName!.trim();
    }
    if (widget.prefix.isNotEmpty) {
      return widget.prefix;
    }
    return 'GHU';
  }

  void _openPrintSelectionDialog() async {
    final currentSerials = _serials;
    if (currentSerials.isEmpty) {
      Get.snackbar(
        'Print Warning',
        'No serial numbers to print.',
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    final effectiveName = _effectiveGhuName;
    final items = List.generate(
      currentSerials.length,
      (i) => _GhuPrintItem(
        index: i,
        ghuName: effectiveName,
        serial: currentSerials[i],
      ),
    );

    final selected = await showDialog<List<_GhuPrintItem>>(
      context: context,
      barrierDismissible: true,
      builder: (_) => _SelectLabelsToPrintDialog(items: items),
    );

    if (selected != null && selected.isNotEmpty) {
      await _printSelectedQrCodes(selected);
    }
  }

  Future<String> _resolveCompanyName() async {
    if (widget.companyName != null && widget.companyName!.trim().isNotEmpty) {
      return widget.companyName!.trim();
    }
    try {
      final stored = await StorageHelper.getSelectedCompany();
      if (stored != null && stored.trim().isNotEmpty) {
        return stored.trim();
      }
    } catch (_) {}
    return 'INNOLABS TECH SOLUTIONS PRIVATE LIMITED';
  }

  Future<void> _printIndividualLabel(String serial, int index) async {
    try {
      final companyName = await _resolveCompanyName();
      pw.MemoryImage? logoImage;
      try {
        final bytes = await rootBundle.load('assets/jivonex.png');
        logoImage = pw.MemoryImage(bytes.buffer.asUint8List());
      } catch (_) {}

      final doc = pw.Document();
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(24),
          build: (_) => pw.Column(
            children: [
              _buildGhuLabelCard(
                serialNumber: serial,
                index: index,
                totalCount: widget.requiredCount,
                logoImage: logoImage,
                companyName: companyName,
              ),
            ],
          ),
        ),
      );

      await Printing.layoutPdf(
        onLayout: (format) async => doc.save(),
        name: 'GHU_Label_$serial',
      );
    } catch (e) {
      Get.snackbar('Print Error', e.toString(), snackPosition: SnackPosition.TOP);
    }
  }

  Future<void> _printSelectedQrCodes(List<_GhuPrintItem> selectedItems) async {
    try {
      if (selectedItems.isEmpty) {
        Get.snackbar(
          'Print Warning',
          'No serial numbers to print.',
          snackPosition: SnackPosition.TOP,
        );
        return;
      }

      final companyName = await _resolveCompanyName();
      pw.MemoryImage? logoImage;
      try {
        final bytes = await rootBundle.load('assets/jivonex.png');
        logoImage = pw.MemoryImage(bytes.buffer.asUint8List());
      } catch (_) {}

      final doc = pw.Document();
      for (int i = 0; i < selectedItems.length; i += 2) {
        final item1 = selectedItems[i];
        final item2 = (i + 1 < selectedItems.length) ? selectedItems[i + 1] : null;

        doc.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(24),
            build: (_) => pw.Column(
              children: [
                _buildGhuLabelCard(
                  serialNumber: item1.serial,
                  index: item1.index,
                  totalCount: widget.requiredCount,
                  logoImage: logoImage,
                  companyName: companyName,
                ),
                if (item2 != null) ...[
                  pw.SizedBox(height: 20),
                  _buildGhuLabelCard(
                    serialNumber: item2.serial,
                    index: item2.index,
                    totalCount: widget.requiredCount,
                    logoImage: logoImage,
                    companyName: companyName,
                  ),
                ],
              ],
            ),
          ),
        );
      }

      await Printing.layoutPdf(
        onLayout: (format) async => doc.save(),
        name: 'GHU_Labels_Selected',
      );
    } catch (e) {
      Get.snackbar('Print Error', e.toString(), snackPosition: SnackPosition.TOP);
    }
  }

  Future<void> _printAllQrCodes() async {
    _openPrintSelectionDialog();
  }

  pw.Widget _buildGhuLabelCard({
    required String serialNumber,
    required int index,
    required int totalCount,
    pw.MemoryImage? logoImage,
    String companyName = 'INNOLABS TECH SOLUTIONS PRIVATE LIMITED',
  }) {
    final effectiveCompanyName = companyName.isNotEmpty
        ? companyName
        : 'INNOLABS TECH SOLUTIONS PRIVATE LIMITED';
    final effectiveCnNo = widget.labelCnNo ?? widget.labelGcNo ?? '';

    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400, width: 1.0),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
        color: PdfColors.white,
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          // ─── Header: App Logo | Company Name | QR Code + Serial ───
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // 1. App Logo on Left
              pw.Container(
                width: 52,
                height: 52,
                alignment: pw.Alignment.centerLeft,
                child: logoImage != null
                    ? pw.Image(logoImage, width: 48, height: 48, fit: pw.BoxFit.contain)
                    : pw.Text(
                        'JX',
                        style: pw.TextStyle(
                          color: PdfColor.fromHex('#B71C1C'),
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
              ),

              // 2. Company Name in Center
              pw.Expanded(
                child: pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 10),
                  child: pw.Text(
                    effectiveCompanyName.toUpperCase(),
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(
                      fontSize: 12.5,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#B71C1C'),
                      letterSpacing: 0.5,
                      lineSpacing: 2,
                    ),
                  ),
                ),
              ),

              // 3. QR Code with Serial directly underneath
              pw.Column(
                mainAxisSize: pw.MainAxisSize.min,
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.BarcodeWidget(
                    barcode: pw.Barcode.qrCode(),
                    data: serialNumber,
                    width: 58,
                    height: 58,
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text(
                    serialNumber,
                    style: pw.TextStyle(
                      fontSize: 9.5,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.black,
                    ),
                  ),
                ],
              ),
            ],
          ),

          pw.SizedBox(height: 14),

          // ─── Detail Rows ───
          _buildDottedRow('Name', widget.labelName ?? ''),
          pw.SizedBox(height: 10),
          _buildDottedRow('CN No.', effectiveCnNo),
          pw.SizedBox(height: 10),
          _buildDottedRow('From', widget.labelFrom ?? ''),
          pw.SizedBox(height: 10),
          _buildDottedRow('To', widget.labelTo ?? ''),
          pw.SizedBox(height: 10),
          _buildDottedRow('GHU Name', _effectiveGhuName),
          pw.SizedBox(height: 10),
          _buildDottedRow('Weight', widget.labelWeight ?? ''),
        ],
      ),
    );
  }

  pw.Widget _buildDottedRow(String label, String value) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.SizedBox(
          width: 85,
          child: pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 10.5,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.black,
            ),
          ),
        ),
        pw.Expanded(
          child: pw.Container(
            padding: const pw.EdgeInsets.only(bottom: 2),
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                bottom: pw.BorderSide(
                  color: PdfColors.grey500,
                  width: 0.8,
                  style: pw.BorderStyle.dotted,
                ),
              ),
            ),
            child: pw.Text(
              value,
              style: const pw.TextStyle(
                fontSize: 10,
                color: PdfColors.black,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── TOOLBAR ACTION BUTTONS ────────────────────────────────────────────────

  Widget _buildToolbarChip({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    bool isPrimary = false,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final primary = theme.primaryColor;

    if (isPrimary) {
      return SizedBox(
        height: 32,
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 14, color: Colors.white),
          label: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      );
    }

    return SizedBox(
      height: 32,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 14, color: primary),
        label: Text(
          label,
          style: TextStyle(
            color: scheme.onSurface,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.grey.shade300),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final mediaQuery = MediaQuery.of(context);
    final currentCount = _count;
    final progress = widget.requiredCount > 0 ? (currentCount / widget.requiredCount).clamp(0.0, 1.0) : 0.0;
    final isComplete = _canSave;

    return CommonFormDialog(
      title: widget.title,
      badgeText: isComplete
          ? 'All ${widget.requiredCount} Ready'
          : '$currentCount / ${widget.requiredCount} Entered',
      onClose: () => Navigator.of(context).pop(),
      headerTrailing: (widget.allowPrint && _serials.isNotEmpty)
          ? IconButton(
              icon: const Icon(Icons.print_outlined, color: Colors.white, size: 20),
              onPressed: _printAllQrCodes,
              tooltip: 'Print Labels',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            )
          : null,
      scrollable: false,
      contentPadding: EdgeInsets.zero,
      maxHeight: mediaQuery.size.height * 0.88,
      maxWidth: mediaQuery.size.width * 0.95,
      showFooter: true,
      showCloseButton: true,
      closeButtonText: 'Close',
      customActions: [
        if (widget.allowManual) ...[
          OutlinedButton(
            onPressed: _entries.isEmpty ? null : _clearAll,
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.red.shade300),
              foregroundColor: Colors.red.shade700,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(17),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
            ),
            child: const Text(
              'Clear',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
        ],
        ElevatedButton(
          onPressed: isComplete ? _onConfirm : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: scheme.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor: scheme.primary.withValues(alpha: 0.35),
            disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(17),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 0),
          ),
          child: Text(
            isComplete ? 'Confirm & Save' : 'Confirm ($currentCount/${widget.requiredCount})',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
      ],
      content: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            // Action Toolbar Chips Bar
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              child: Row(
                children: [
                  if (widget.allowScan) ...[
                    _buildToolbarChip(
                      label: 'Scan Camera',
                      icon: Icons.qr_code_scanner_rounded,
                      onPressed: _onBatchScanPressed,
                      isPrimary: true,
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (widget.allowManual) ...[
                    if (widget.allowSingle) ...[
                      _buildToolbarChip(
                        label: '+ Single',
                        icon: Icons.add_circle_outline_rounded,
                        onPressed: _addSingle,
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (widget.allowRange) ...[
                      _buildToolbarChip(
                        label: 'Range',
                        icon: Icons.linear_scale_rounded,
                        onPressed: _addRange,
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                  if (widget.allowRandom) ...[
                    _buildToolbarChip(
                      label: 'Random',
                      icon: Icons.shuffle_rounded,
                      onPressed: _addRandom,
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (widget.allowGenerate) ...[
                    _buildToolbarChip(
                      label: 'Generate',
                      icon: Icons.auto_awesome_rounded,
                      onPressed: _generateAllSerialNos,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Scrollable Form Area
            Flexible(
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const ClampingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_entries.isEmpty) ...[
                      _buildEmptyState(context),
                    ] else ...[
                      ..._entries.asMap().entries.map((entryItem) {
                        final index = entryItem.key;
                        final entry = entryItem.value;

                        if (entry.type == SerialEntryType.single) {
                          return _buildSingleEntryCard(context, entry, index);
                        } else {
                          return _buildRangeEntryCard(context, entry, index);
                        }
                      }),
                    ],
                    const SizedBox(height: 8),

                    // Status & Progress Card
                    _buildProgressSummaryCard(context, isComplete, progress, currentCount),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  // ─── SINGLE ENTRY CARD (CUSTOM TEXT FIELD) ─────────────────────────────────

  Widget _buildSingleEntryCard(BuildContext context, SerialEntry entry, int index) {
    final theme = Theme.of(context);
    final currentText = entry.fromNumber.text.trim();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CustomTextField(
        label: 'Serial No. ${index + 1}',
        isRequired: true,
        hintText: 'Enter Serial No.',
        controller: entry.fromNumber,
        readOnly: !widget.allowManual,
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.allowScan)
              IconButton(
                icon: Icon(Icons.qr_code_scanner_rounded, size: 18, color: theme.colorScheme.primary),
                onPressed: () => _scanSingleField(index),
                tooltip: 'Scan Serial',
                padding: const EdgeInsets.all(6),
                constraints: const BoxConstraints(),
              ),
            if (widget.allowPrint && currentText.isNotEmpty) ...[
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.print_rounded, size: 18, color: Colors.blue),
                onPressed: () => _printIndividualLabel(currentText, index),
                tooltip: 'Print Label',
                padding: const EdgeInsets.all(6),
                constraints: const BoxConstraints(),
              ),
            ],
            if (widget.allowManual && _entries.length > 1) ...[
              const SizedBox(width: 4),
              IconButton(
                icon: Icon(Icons.delete_outline_rounded, size: 18, color: theme.colorScheme.error),
                onPressed: () => _removeAt(index),
                tooltip: 'Delete',
                padding: const EdgeInsets.all(6),
                constraints: const BoxConstraints(),
              ),
            ],
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }

  // ─── RANGE ENTRY CARD ──────────────────────────────────────────────────────

  Widget _buildRangeEntryCard(BuildContext context, SerialEntry entry, int index) {
    final theme = Theme.of(context);
    final expanded = SerialUtils.expandRange(
      entry.fromNumber.text.trim(),
      entry.toNumber.text.trim(),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'RANGE SEQUENCE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                  letterSpacing: 1.1,
                ),
              ),
              if (widget.allowManual)
                GestureDetector(
                  onTap: () => _removeAt(index),
                  child: Icon(Icons.delete_outline_rounded, size: 18, color: theme.colorScheme.error),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'From Serial',
                  isRequired: true,
                  hintText: 'e.g. 1001',
                  controller: entry.fromNumber,
                  readOnly: !widget.allowManual,
                  onChanged: (_) => _autoGenerateToSerial(entry),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomTextField(
                  label: 'To Serial',
                  isRequired: true,
                  hintText: 'e.g. 1020',
                  controller: entry.toNumber,
                  readOnly: !widget.allowManual,
                ),
              ),
            ],
          ),
          if (expanded.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '✓ Expands to ${expanded.length} serials (${expanded.first} ... ${expanded.last})',
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─── EMPTY STATE ───────────────────────────────────────────────────────────

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.playlist_add_rounded, size: 32, color: theme.primaryColor),
            ),
            const SizedBox(height: 10),
            Text(
              'No serial numbers added yet',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap + Single, Random, Range or Generate above',
              style: TextStyle(
                fontSize: 11.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── PROGRESS & SUMMARY CARD ───────────────────────────────────────────────

  Widget _buildProgressSummaryCard(
    BuildContext context,
    bool isComplete,
    double progress,
    int currentCount,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isComplete ? Colors.green.shade300 : Colors.grey.shade300,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isComplete ? Icons.check_circle_rounded : Icons.info_outline_rounded,
                    size: 16,
                    color: isComplete ? Colors.green : theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Entered: $currentCount / ${widget.requiredCount}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isComplete ? Colors.green.shade700 : theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              if (widget.allowPrint && _serials.isNotEmpty)
                GestureDetector(
                  onTap: _printAllQrCodes,
                  child: Row(
                    children: [
                      Icon(Icons.print_rounded, size: 14, color: theme.colorScheme.primary),
                      const SizedBox(width: 4),
                      Text(
                        'Print Labels',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(
                isComplete ? Colors.green : theme.colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── BATCH SCANNER ───────────────────────────────────────────────────────────

class _BatchScannerView extends StatefulWidget {
  final int requiredCount;
  final List<String> existingSerials;

  const _BatchScannerView({
    required this.requiredCount,
    required this.existingSerials,
  });

  @override
  State<_BatchScannerView> createState() => _BatchScannerViewState();
}

class _BatchScannerViewState extends State<_BatchScannerView> {
  final MobileScannerController controller = MobileScannerController();
  final Set<String> _scannedSet = {};
  bool _isFinished = false;

  void _onDetect(BarcodeCapture capture) {
    if (_isFinished) return;

    for (final barcode in capture.barcodes) {
      final String code = barcode.rawValue?.trim() ?? '';
      if (code.isEmpty) continue;

      if (!_scannedSet.contains(code) && !widget.existingSerials.contains(code)) {
        _playBeep();
        setState(() {
          _scannedSet.add(code);
        });

        if (_scannedSet.length >= widget.requiredCount) {
          _isFinished = true;
          Future.delayed(const Duration(milliseconds: 400), () {
            if (mounted) Navigator.of(context).pop(_scannedSet.toList());
          });
        }
      }
    }
  }

  void _playBeep() {
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.heavyImpact();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Batch Barcode / QR Scanner'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, state, child) {
              final TorchState torchState = state.torchState;
              return IconButton(
                icon: Icon(
                  torchState == TorchState.on ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                  color: torchState == TorchState.on ? Colors.amber : Colors.white70,
                ),
                onPressed: () => controller.toggleTorch(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.flip_camera_ios_rounded),
            onPressed: () => controller.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: controller,
            onDetect: _onDetect,
          ),
          Container(
            decoration: ShapeDecoration(
              shape: _ScannerOverlayShape(
                borderColor: theme.primaryColor,
                borderRadius: 16,
                borderLength: 32,
                borderWidth: 5,
                cutOutSize: 260,
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: theme.primaryColor.withValues(alpha: 0.25),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.qr_code_scanner_rounded, color: theme.primaryColor, size: 18),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Scanned: ${_scannedSet.length} / ${widget.requiredCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Point camera at Barcode / QR to scan continuously',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_scannedSet.isNotEmpty)
            Positioned(
              top: 16,
              right: 16,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pop(_scannedSet.toList()),
                icon: const Icon(Icons.check_rounded, size: 18),
                label: Text('Done (${_scannedSet.length})'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── SINGLE SCANNER ──────────────────────────────────────────────────────────

class _SingleCameraScannerView extends StatefulWidget {
  const _SingleCameraScannerView();

  @override
  State<_SingleCameraScannerView> createState() => _SingleCameraScannerViewState();
}

class _SingleCameraScannerViewState extends State<_SingleCameraScannerView> {
  final MobileScannerController controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scan Package Code'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, state, child) {
              final TorchState torchState = state.torchState;
              return IconButton(
                icon: Icon(
                  torchState == TorchState.on ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                  color: torchState == TorchState.on ? Colors.amber : Colors.white70,
                ),
                onPressed: () => controller.toggleTorch(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.flip_camera_ios_rounded),
            onPressed: () => controller.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: controller,
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              if (barcodes.isNotEmpty) {
                final String? code = barcodes.first.rawValue?.trim();
                if (code != null && code.isNotEmpty) {
                  SystemSound.play(SystemSoundType.click);
                  HapticFeedback.lightImpact();
                  Navigator.of(context).pop(code);
                }
              }
            },
          ),
          Container(
            decoration: ShapeDecoration(
              shape: _ScannerOverlayShape(
                borderColor: scheme.primary,
                borderRadius: 16,
                borderLength: 32,
                borderWidth: 5,
                cutOutSize: 260,
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                ),
                child: const Text(
                  'Align Barcode / QR Code inside the box',
                  style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── OVERLAY PAINTER ─────────────────────────────────────────────────────────

class _ScannerOverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderWidth;
  final double borderLength;
  final double borderRadius;
  final double cutOutSize;

  const _ScannerOverlayShape({
    this.borderColor = Colors.white,
    this.borderWidth = 4,
    this.borderLength = 20,
    this.borderRadius = 0,
    this.cutOutSize = 250,
  });

  @override
  EdgeInsetsGeometry get dimensions => const EdgeInsets.all(10);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => Path();

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..addRect(rect)
      ..addRect(Rect.fromCenter(center: rect.center, width: cutOutSize, height: cutOutSize))
      ..fillType = PathFillType.evenOdd;
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final paint = Paint()
      ..color = Colors.black54
      ..style = PaintingStyle.fill;

    final backgroundPath = Path()
      ..addRect(rect)
      ..addRect(Rect.fromCenter(center: rect.center, width: cutOutSize, height: cutOutSize))
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(backgroundPath, paint);

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    final cutOutRect = Rect.fromCenter(center: rect.center, width: cutOutSize, height: cutOutSize);

    canvas.drawPath(
      Path()
        ..moveTo(cutOutRect.left, cutOutRect.top + borderLength)
        ..lineTo(cutOutRect.left, cutOutRect.top)
        ..lineTo(cutOutRect.left + borderLength, cutOutRect.top),
      borderPaint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(cutOutRect.right, cutOutRect.top + borderLength)
        ..lineTo(cutOutRect.right, cutOutRect.top)
        ..lineTo(cutOutRect.right - borderLength, cutOutRect.top),
      borderPaint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(cutOutRect.left, cutOutRect.bottom - borderLength)
        ..lineTo(cutOutRect.left, cutOutRect.bottom)
        ..lineTo(cutOutRect.left + borderLength, cutOutRect.bottom),
      borderPaint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(cutOutRect.right, cutOutRect.bottom - borderLength)
        ..lineTo(cutOutRect.right, cutOutRect.bottom)
        ..lineTo(cutOutRect.right - borderLength, cutOutRect.bottom),
      borderPaint,
    );
  }

  @override
  ShapeBorder scale(double t) => this;
}

// ─── PRINT SELECTION DIALOG ─────────────────────────────────────────────────

class _GhuPrintItem {
  final int index;
  final String ghuName;
  final String serial;

  const _GhuPrintItem({
    required this.index,
    required this.ghuName,
    required this.serial,
  });
}

class _SelectLabelsToPrintDialog extends StatefulWidget {
  final List<_GhuPrintItem> items;

  const _SelectLabelsToPrintDialog({
    required this.items,
  });

  @override
  State<_SelectLabelsToPrintDialog> createState() => _SelectLabelsToPrintDialogState();
}

class _SelectLabelsToPrintDialogState extends State<_SelectLabelsToPrintDialog> {
  final TextEditingController _searchCtrl = TextEditingController();
  final Set<int> _selectedIndices = {};
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedIndices.addAll(widget.items.map((e) => e.index));
    _searchCtrl.addListener(() {
      final q = _searchCtrl.text.trim().toLowerCase();
      if (q != _searchQuery) {
        setState(() {
          _searchQuery = q;
        });
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<_GhuPrintItem> get _filteredItems {
    if (_searchQuery.isEmpty) return widget.items;
    return widget.items.where((item) {
      final name = item.ghuName.toLowerCase();
      final serial = item.serial.toLowerCase();
      final sl = (item.index + 1).toString();
      return name.contains(_searchQuery) || serial.contains(_searchQuery) || sl.contains(_searchQuery);
    }).toList();
  }

  bool? get _selectAllState {
    final filtered = _filteredItems;
    if (filtered.isEmpty) return false;
    final allSelected = filtered.every((item) => _selectedIndices.contains(item.index));
    if (allSelected) return true;
    final anySelected = filtered.any((item) => _selectedIndices.contains(item.index));
    if (anySelected) return null;
    return false;
  }

  void _toggleSelectAll() {
    final filtered = _filteredItems;
    if (filtered.isEmpty) return;
    final allSelected = filtered.every((item) => _selectedIndices.contains(item.index));
    setState(() {
      if (allSelected) {
        for (final item in filtered) {
          _selectedIndices.remove(item.index);
        }
      } else {
        for (final item in filtered) {
          _selectedIndices.add(item.index);
        }
      }
    });
  }

  void _toggleItem(int index) {
    setState(() {
      if (_selectedIndices.contains(index)) {
        _selectedIndices.remove(index);
      } else {
        _selectedIndices.add(index);
      }
    });
  }

  void _onPrintSelected() {
    final selected = widget.items.where((item) => _selectedIndices.contains(item.index)).toList();
    if (selected.isEmpty) {
      Get.snackbar(
        'Print Warning',
        'Please select at least one label to print.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.amber.withValues(alpha: 0.2),
        colorText: Colors.orange.shade900,
        margin: const EdgeInsets.all(12),
        borderRadius: 12,
      );
      return;
    }
    Navigator.of(context).pop(selected);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);
    final filtered = _filteredItems;
    final selectAll = _selectAllState;

    return CommonFormDialog(
      title: 'Select Labels to Print',
      badgeText: '${_selectedIndices.length} / ${widget.items.length} Selected',
      onClose: () => Navigator.of(context).pop(),
      scrollable: false,
      contentPadding: EdgeInsets.zero,
      maxHeight: mediaQuery.size.height * 0.82,
      maxWidth: mediaQuery.size.width * 0.94,
      topContent: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Search Bar
            SizedBox(
              height: 38,
              child: TextField(
                controller: _searchCtrl,
                style: const TextStyle(fontSize: 12.5),
                decoration: InputDecoration(
                  hintText: 'Search by GHU Name or Serial No...',
                  hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                  prefixIcon: Icon(Icons.search_rounded, size: 18, color: Colors.grey.shade500),
                  prefixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 16, color: Colors.grey),
                          splashRadius: 16,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          onPressed: () => _searchCtrl.clear(),
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Master Select All Bar
            InkWell(
              onTap: _toggleSelectAll,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  children: [
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: Checkbox(
                        value: selectAll,
                        tristate: true,
                        onChanged: (_) => _toggleSelectAll(),
                        activeColor: theme.colorScheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Select All',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${_selectedIndices.length} of ${widget.items.length} selected',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Divider(height: 1, color: Color(0xFFE5E7EB)),
          ],
        ),
      ),
      content: SizedBox(
        width: double.infinity,
        child: filtered.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'No matching labels found',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                  ),
                ),
              )
            : ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final item = filtered[i];
                  final isSelected = _selectedIndices.contains(item.index);
                  return _buildItemCard(context, item, isSelected);
                },
              ),
      ),
      showCloseButton: true,
      closeButtonText: 'Cancel',
      onCloseButton: () => Navigator.of(context).pop(),
      customActions: [
        ElevatedButton.icon(
          onPressed: _onPrintSelected,
          icon: const Icon(Icons.print_rounded, size: 15),
          label: Text(
            _selectedIndices.isEmpty
                ? 'Print Selected'
                : 'Print Selected (${_selectedIndices.length})',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF16A34A),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(17),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
          ),
        ),
      ],
    );
  }

  Widget _buildItemCard(BuildContext context, _GhuPrintItem item, bool isSelected) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: () => _toggleItem(item.index),
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.04)
              : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary.withValues(alpha: 0.5)
                : Colors.grey.shade200,
            width: isSelected ? 1.4 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? theme.colorScheme.primary.withValues(alpha: 0.06)
                  : Colors.black.withValues(alpha: 0.02),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: isSelected,
                onChanged: (_) => _toggleItem(item.index),
                activeColor: theme.colorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '#${item.index + 1}',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item.ghuName,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F2937),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(
                        Icons.qr_code_2_rounded,
                        size: 14,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Serial: ',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          item.serial,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                            color: theme.colorScheme.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
