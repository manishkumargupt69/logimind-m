import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/dialogs/image_preview_dialog.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/core/widgets/cards/common_item_card.dart';
import '../models/booking_request_model.dart';
import 'package:get/get.dart';
import '../../cnManagement/repositories/cn_repository.dart';
import '../repositories/booking_request_repository.dart';

/// Shows the POD List dialog for a booking request.
void showPodListDialog(BuildContext context, BookingRequestModel booking) {
  final bookingNo = booking.bookingNo ?? booking.displayBookingNo;
  final cleanBookingNo = bookingNo.replaceAll('#', '').trim();

  showCommonFormDialog(
    context: context,
    title: 'POD List - $cleanBookingNo',
    showCloseIcon: true,
    showFooter: true,
    showCloseButton: true,
    closeButtonText: 'Close',
    content: _PodListDialogContent(
      bookingId: booking.id,
      cleanBookingNo: cleanBookingNo,
    ),
  );
}

/// Shows the POD List dialog for a Consignment Note (CN).
void showCnPodListDialog(BuildContext context, {required String cnId, required String cnNumber}) {
  final cleanCnNo = cnNumber.replaceAll('#', '').trim();

  showCommonFormDialog(
    context: context,
    title: 'POD List - $cleanCnNo',
    showCloseIcon: true,
    showFooter: true,
    showCloseButton: true,
    closeButtonText: 'Close',
    content: _PodListDialogContent(
      cnId: cnId,
      cleanCnNo: cleanCnNo,
    ),
  );
}

class _PodListDialogContent extends StatefulWidget {
  final String? bookingId;
  final String? cleanBookingNo;
  final String? cnId;
  final String? cleanCnNo;

  const _PodListDialogContent({
    this.bookingId,
    this.cleanBookingNo,
    this.cnId,
    this.cleanCnNo,
  });

  @override
  State<_PodListDialogContent> createState() => _PodListDialogContentState();
}

class _PodListDialogContentState extends State<_PodListDialogContent> {
  final BookingRequestRepository _repository = BookingRequestRepository();

  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _podItems = [];
  bool _isTableView = false;

  @override
  void initState() {
    super.initState();
    _fetchPodData();
  }

  String _formatDate(dynamic dateVal) {
    if (dateVal == null) return '-';
    final str = dateVal.toString().trim();
    if (str.isEmpty || str == 'null' || str == '-') return '-';
    try {
      final dt = DateTime.tryParse(str);
      if (dt != null) {
        return DateFormat('dd-MMM-yyyy').format(dt.toLocal());
      }
    } catch (_) {}
    return str;
  }

  Future<void> _fetchPodData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (widget.cnId != null && widget.cnId!.isNotEmpty) {
        final repo = Get.isRegistered<CnRepository>()
            ? Get.find<CnRepository>()
            : Get.put(CnRepository());
        final data = await repo.fetchCnPodDetails(widget.cnId!);
        if (data == null) {
          if (mounted) {
            setState(() {
              _isLoading = false;
              _errorMessage = 'Failed to load POD details.';
            });
          }
          return;
        }

        final gcNumber = (data['gcNumber'] ?? widget.cleanCnNo ?? '-').toString();
        final rawAtts = (data['attachments'] as List?) ?? [];
        final List<Map<String, dynamic>> podList = [];

        for (final att in rawAtts) {
          if (att is! Map) continue;
          final docType = (att['documentType'] ?? '').toString().trim();
          final previewUrl = (att['signedUrl'] ?? att['attachmentUrl'] ?? att['url'] ?? '').toString().trim();
          podList.add({
            'cnNo': gcNumber,
            'documentNumber': (att['documentNumber'] ?? att['docNumber'] ?? '-').toString(),
            'documentType': docType.isNotEmpty ? docType : 'POD',
            'description': (att['description'] ?? att['desc'] ?? '-').toString(),
            'createdBy': (att['createdBy'] ?? '-').toString(),
            'createdByRole': (att['createdByRole'] ?? '').toString(),
            'createdAt': _formatDate(att['createdAt']),
            'previewUrl': previewUrl,
            'fileName': (att['documentNumber'] ?? 'POD_Attachment').toString(),
          });
        }

        final onlyPods = podList.where((p) => p['documentType'].toString().toUpperCase().contains('POD')).toList();
        final finalItems = onlyPods.isNotEmpty ? onlyPods : podList;

        if (mounted) {
          setState(() {
            _podItems = finalItems;
            _isLoading = false;
          });
        }
        return;
      }

      if (widget.bookingId == null || widget.bookingId!.isEmpty) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _errorMessage = 'Invalid ID provided.';
          });
        }
        return;
      }
      final details = await _repository.fetchBookingDetails(widget.bookingId!);
      if (details == null) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _errorMessage = 'Failed to load booking details.';
          });
        }
        return;
      }

      final rawGcs = (details['gcs'] as List?) ?? [];
      final rawRootAtts = (details['attachments'] as List?) ?? [];
      final List<Map<String, dynamic>> podList = [];

      for (final gc in rawGcs) {
        if (gc is! Map) continue;
        final gcNumber = (gc['gcNumber'] ?? gc['number'])?.toString().trim() ?? '-';
        final attachments = (gc['attachments'] as List?) ?? [];
        for (final att in attachments) {
          if (att is! Map) continue;
          final docType = (att['documentType'] ?? '').toString().trim();
          final previewUrl = (att['signedUrl'] ?? att['attachmentUrl'] ?? att['url'] ?? '').toString().trim();
          podList.add({
            'cnNo': gcNumber,
            'documentNumber': (att['documentNumber'] ?? att['docNumber'] ?? '-').toString(),
            'documentType': docType.isNotEmpty ? docType : 'POD',
            'description': (att['description'] ?? att['desc'] ?? '-').toString(),
            'createdBy': (att['createdBy'] ?? '-').toString(),
            'createdByRole': (att['createdByRole'] ?? '').toString(),
            'createdAt': _formatDate(att['createdAt']),
            'previewUrl': previewUrl,
            'fileName': (att['documentNumber'] ?? 'POD_Attachment').toString(),
          });
        }
      }

      for (final att in rawRootAtts) {
        if (att is! Map) continue;
        final docType = (att['documentType'] ?? '').toString().trim();
        final previewUrl = (att['signedUrl'] ?? att['attachmentUrl'] ?? att['url'] ?? '').toString().trim();
        podList.add({
          'cnNo': (details['gcNumber'] ?? details['bookingNo'] ?? '-').toString(),
          'documentNumber': (att['documentNumber'] ?? att['docNumber'] ?? '-').toString(),
          'documentType': docType.isNotEmpty ? docType : 'POD',
          'description': (att['description'] ?? att['desc'] ?? '-').toString(),
          'createdBy': (att['createdBy'] ?? '-').toString(),
          'createdByRole': (att['createdByRole'] ?? '').toString(),
          'createdAt': _formatDate(att['createdAt']),
          'previewUrl': previewUrl,
          'fileName': (att['documentNumber'] ?? 'POD_Attachment').toString(),
        });
      }

      final onlyPods = podList.where((p) => p['documentType'].toString().toUpperCase().contains('POD')).toList();
      final finalItems = onlyPods.isNotEmpty ? onlyPods : podList;

      if (mounted) {
        setState(() {
          _podItems = finalItems;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString();
        });
      }
    }
  }

  Future<void> _downloadAndShareFile(BuildContext context, String path, String fileName) async {
    if (path.isEmpty || path == 'null') {
      SnackbarHelper.showError('File URL not available', title: "Error");
      return;
    }
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      if (path.startsWith('http')) {
        final response = await http.get(Uri.parse(path));
        if (context.mounted) {
          Navigator.of(context).pop();
        }
        if (response.statusCode == 200) {
          final tempDir = await getTemporaryDirectory();
          final safeName = fileName.replaceAll(RegExp(r'[^\\w\\.-]'), '_');
          final ext = path.split('?').first.split('.').last;
          final finalFileName = safeName.contains('.') ? safeName : '$safeName.$ext';
          final tempFile = File('${tempDir.path}/$finalFileName');
          await tempFile.writeAsBytes(response.bodyBytes);
          await Share.shareXFiles([XFile(tempFile.path)], text: fileName);
        } else {
          SnackbarHelper.showError('Failed to download file from server', title: "Error");
        }
      } else {
        if (context.mounted) {
          Navigator.of(context).pop();
        }
        final file = File(path);
        if (await file.exists()) {
          await Share.shareXFiles([XFile(file.path)], text: fileName);
        } else {
          SnackbarHelper.showError('File not found', title: "Error");
        }
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      SnackbarHelper.showError('Error downloading file: $e', title: "Error");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 180,
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24.0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 36, color: Color(0xFFEF4444)),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _fetchPodData,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_podItems.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32.0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.assignment_turned_in_outlined, size: 40, color: Colors.grey.shade400),
              const SizedBox(height: 8),
              Text(
                widget.cnId != null
                    ? 'No POD documents found for this CN.'
                    : 'No POD documents found for this booking.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header bar with count and view switcher
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.receipt_long_rounded, size: 18, color: Color(0xFF6366F1)),
                const SizedBox(width: 6),
                Text(
                  'Total Documents: ${_podItems.length}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
            IconButton(
              tooltip: _isTableView ? 'Switch to Cards' : 'Switch to Table',
              onPressed: () => setState(() => _isTableView = !_isTableView),
              icon: Icon(
                _isTableView ? Icons.view_agenda_outlined : Icons.table_rows_outlined,
                size: 20,
                color: const Color(0xFF64748B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (_isTableView)
          _buildTableView()
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < _podItems.length; i++) ...[
                _buildPodCard(_podItems[i], i),
                if (i < _podItems.length - 1) const SizedBox(height: 10),
              ],
            ],
          ),
      ],
    );
  }

  Widget _buildPodCard(Map<String, dynamic> item, int index) {
    final previewUrl = item['previewUrl']?.toString() ?? '';
    final hasPreview = previewUrl.isNotEmpty && previewUrl != 'null';

    return CommonItemCard(
      index: index + 1,
      title: 'CN: ${item['cnNo']}',
      subtitle: item['documentNumber'] != null && item['documentNumber'] != '-'
          ? 'Doc: ${item['documentNumber']}'
          : null,
      tag: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFF93C5FD)),
        ),
        child: Text(
          item['documentType'] ?? 'POD',
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1D4ED8),
          ),
        ),
      ),
      actions: [
        if (hasPreview)
          InkWell(
            onTap: () => _downloadAndShareFile(
              context,
              previewUrl,
              item['fileName'] ?? 'POD_Attachment',
            ),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF0284C7).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.download_rounded, size: 15, color: Color(0xFF0284C7)),
                  SizedBox(width: 4),
                  Text(
                    'Download',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0284C7),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Document No:', item['documentNumber'] ?? '-'),
          const SizedBox(height: 6),
          _buildInfoRow('Description:', item['description'] ?? '-'),
          const SizedBox(height: 6),
          _buildInfoRow(
            'Created By:',
            '${item['createdBy']}${item['createdByRole'].toString().isNotEmpty ? " • ${item['createdByRole']}" : ""}',
          ),
          const SizedBox(height: 6),
          _buildInfoRow('Created At:', item['createdAt'] ?? '-'),
          if (hasPreview) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 10),
            Row(
              children: [
                GestureDetector(
                  onTap: () => showImagePreviewDialog(
                    context,
                    previewUrl,
                    item['documentNumber'] ?? 'POD Preview',
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 52,
                      height: 52,
                      color: const Color(0xFF0F172A),
                      child: Image.network(
                        previewUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.broken_image_outlined,
                          size: 24,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['fileName'] ?? 'POD Image',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Tap thumbnail to view full image',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF1E293B),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTableView() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE2E8F0)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(const Color(0xFF1E40AF)),
            headingTextStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
            dataRowMinHeight: 52,
            dataRowMaxHeight: 58,
            columns: const [
              DataColumn(label: Text('#')),
              DataColumn(label: Text('CN No')),
              DataColumn(label: Text('Document No.')),
              DataColumn(label: Text('Transaction Document')),
              DataColumn(label: Text('Description')),
              DataColumn(label: Text('Created By')),
              DataColumn(label: Text('Created At')),
              DataColumn(label: Text('Preview')),
            ],
            rows: _podItems.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final previewUrl = item['previewUrl']?.toString() ?? '';
              final hasPreview = previewUrl.isNotEmpty && previewUrl != 'null';

              return DataRow(
                color: WidgetStateProperty.resolveWith<Color?>((states) {
                  return index.isEven ? Colors.white : const Color(0xFFF8FAFC);
                }),
                cells: [
                  DataCell(Text('${index + 1}', style: const TextStyle(fontSize: 12))),
                  DataCell(Text(item['cnNo'] ?? '-', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
                  DataCell(Text(item['documentNumber'] ?? '-', style: const TextStyle(fontSize: 12))),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFF93C5FD)),
                      ),
                      child: Text(
                        item['documentType'] ?? 'POD',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                    ),
                  ),
                  DataCell(Text(item['description'] ?? '-', style: const TextStyle(fontSize: 12))),
                  DataCell(
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item['createdBy'] ?? '-', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        if (item['createdByRole'].toString().isNotEmpty)
                          Text(
                            item['createdByRole'],
                            style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                          ),
                      ],
                    ),
                  ),
                  DataCell(Text(item['createdAt'] ?? '-', style: const TextStyle(fontSize: 12))),
                  DataCell(
                    hasPreview
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: () => showImagePreviewDialog(
                                  context,
                                  previewUrl,
                                  item['documentNumber'] ?? 'POD Preview',
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: Image.network(
                                    previewUrl,
                                    width: 36,
                                    height: 36,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.broken_image_outlined,
                                      size: 18,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                icon: const Icon(Icons.download_rounded, size: 18),
                                tooltip: 'Download',
                                onPressed: () => _downloadAndShareFile(
                                  context,
                                  previewUrl,
                                  item['fileName'] ?? 'POD_Attachment',
                                ),
                              ),
                            ],
                          )
                        : const Text('-', style: TextStyle(fontSize: 12)),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
