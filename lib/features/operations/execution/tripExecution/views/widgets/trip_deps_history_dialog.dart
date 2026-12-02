import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/utils/url_utils.dart';
import 'package:transportation/core/widgets/cards/common_card.dart';
import 'package:transportation/core/widgets/cards/common_item_card.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import '../../controllers/trip_execution_detail_controller.dart';

class TripDepsIncidentItem {
  final int seq;
  final String caseNumber;
  final String incidentNumber;
  final String locationEvent;
  final String incidentDate;
  final String reportedDate;
  final String type;
  final String damageType;
  final String severity;
  final String remarks;
  final List<String> images;

  TripDepsIncidentItem({
    required this.seq,
    required this.caseNumber,
    required this.incidentNumber,
    required this.locationEvent,
    required this.incidentDate,
    required this.reportedDate,
    required this.type,
    required this.damageType,
    required this.severity,
    required this.remarks,
    this.images = const [],
  });

  factory TripDepsIncidentItem.fromMap(
    Map<String, dynamic> map,
    int seq, {
    String? defaultCaseNumber,
  }) {
    String formatDate(dynamic dt) {
      if (dt == null) return '—';
      final s = dt.toString().trim();
      if (s.isEmpty) return '—';
      try {
        final d = DateTime.parse(s);
        return DateFormat('dd-MMM-yyyy hh:mm a').format(d.isUtc ? d.toLocal() : d);
      } catch (_) {
        return s;
      }
    }

    final caseNum = (map['depsCaseNumber'] ??
            map['caseNumber'] ??
            map['caseNo'] ??
            defaultCaseNumber ??
            '—')
        .toString();
    final incNum = (map['depsIncidentNumber'] ??
            map['incidentNumber'] ??
            map['incidentNo'] ??
            '—')
        .toString();

    String loc = (map['incidentLocation'] ?? map['location'] ?? '').toString();
    String evt = (map['incidentEvent'] ?? map['event'] ?? '').toString();
    String locEvt = loc;
    if (evt.isNotEmpty) {
      locEvt = loc.isNotEmpty ? '$loc / $evt' : evt;
    }
    if (locEvt.isEmpty) locEvt = '—';

    final incDate = formatDate(map['incidentDateTime'] ?? map['incidentDate']);
    final repDate = formatDate(
        map['incidentReportingDateTime'] ?? map['reportDate'] ?? map['reportedDate'] ?? map['createdAt']);

    String t = (map['depsType'] ?? map['incidentType'] ?? map['type'] ?? '').toString().trim();
    if (t.isEmpty || t == '—') {
      final desc = (map['incidentDescription'] ?? map['description'] ?? '').toString().toLowerCase();
      if (desc.contains('shortage')) {
        t = 'Shortage';
      } else if (desc.contains('damage')) {
        t = 'Damage';
      } else if (desc.contains('excess')) {
        t = 'Excess';
      } else if (desc.contains('pilferage')) {
        t = 'Pilferage';
      } else {
        t = '—';
      }
    }
    final dt = (map['damageType'] ?? map['damage_type'] ?? '—').toString();
    final sev = (map['damageSeverity'] ?? map['severity'] ?? map['depsSeverity'] ?? '—').toString();
    final rem = (map['incidentDescription'] ??
            map['damageRemark'] ??
            map['description'] ??
            map['remarks'] ??
            map['remark'] ??
            '—')
        .toString();

    List<String> imgs = [];
    final rawImgs = map['photosVideos'] ?? map['images'] ?? map['photos'];
    if (rawImgs is List) {
      for (final e in rawImgs) {
        if (e is Map) {
          final sUrl = e['signedUrl'] ??
              e['signed_url'] ??
              e['signedURL'] ??
              e['url'] ??
              e['path'] ??
              e['fileUrl'] ??
              e['file_url'];
          if (sUrl != null && sUrl.toString().trim().isNotEmpty) {
            imgs.add(sUrl.toString().trim());
          }
        } else if (e != null) {
          final s = e.toString().trim();
          if (s.isNotEmpty) {
            if (s.startsWith('{') && (s.contains('signedUrl') || s.contains('url'))) {
              try {
                final decoded = jsonDecode(s);
                if (decoded is Map) {
                  final sUrl = decoded['signedUrl'] ?? decoded['signed_url'] ?? decoded['url'];
                  if (sUrl != null && sUrl.toString().trim().isNotEmpty) {
                    imgs.add(sUrl.toString().trim());
                    continue;
                  }
                }
              } catch (_) {}
            }
            imgs.add(s);
          }
        }
      }
    } else if (rawImgs is Map) {
      final sUrl = rawImgs['signedUrl'] ??
          rawImgs['signed_url'] ??
          rawImgs['signedURL'] ??
          rawImgs['url'] ??
          rawImgs['path'] ??
          rawImgs['fileUrl'] ??
          rawImgs['file_url'];
      if (sUrl != null && sUrl.toString().trim().isNotEmpty) {
        imgs.add(sUrl.toString().trim());
      }
    } else if (rawImgs is String && rawImgs.isNotEmpty) {
      final trimmed = rawImgs.trim();
      if (trimmed.startsWith('[') || trimmed.startsWith('{')) {
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is List) {
            for (final e in decoded) {
              if (e is Map) {
                final sUrl = e['signedUrl'] ?? e['signed_url'] ?? e['url'];
                if (sUrl != null && sUrl.toString().trim().isNotEmpty) {
                  imgs.add(sUrl.toString().trim());
                }
              } else if (e != null) {
                final s = e.toString().trim();
                if (s.isNotEmpty) imgs.add(s);
              }
            }
          } else if (decoded is Map) {
            final sUrl = decoded['signedUrl'] ?? decoded['signed_url'] ?? decoded['url'];
            if (sUrl != null && sUrl.toString().trim().isNotEmpty) {
              imgs.add(sUrl.toString().trim());
            }
          }
        } catch (_) {
          imgs = [trimmed];
        }
      } else {
        imgs = [trimmed];
      }
    }

    return TripDepsIncidentItem(
      seq: seq,
      caseNumber: caseNum.isEmpty ? '—' : caseNum,
      incidentNumber: incNum.isEmpty ? '—' : incNum,
      locationEvent: locEvt,
      incidentDate: incDate,
      reportedDate: repDate,
      type: t.isEmpty ? '—' : t,
      damageType: dt.isEmpty ? '—' : dt,
      severity: sev.isEmpty ? '—' : sev,
      remarks: rem.isEmpty ? '—' : rem,
      images: imgs,
    );
  }
}

/// Helper to ensure images have a valid HTTP/HTTPS URL
String resolveDepsImageUrl(String url) {
  return UrlUtils.resolveUrl(url);
}

/// Displays the DEPS Image Preview dialog with pinch-zoom, download, and close actions
void showDepsImagePreviewDialog(BuildContext context, String imageUrl) {
  final fullUrl = resolveDepsImageUrl(imageUrl);
  if (fullUrl.isEmpty) return;
  showDialog(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (ctx) => DepsImagePreviewDialog(imageUrl: fullUrl),
  );
}

class DepsImagePreviewDialog extends StatefulWidget {
  final String imageUrl;

  const DepsImagePreviewDialog({
    super.key,
    required this.imageUrl,
  });

  @override
  State<DepsImagePreviewDialog> createState() => _DepsImagePreviewDialogState();
}

class _DepsImagePreviewDialogState extends State<DepsImagePreviewDialog> {
  bool _isDownloading = false;

  Future<void> _downloadImage() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);
    try {
      SnackbarHelper.showInfo('Downloading image...', title: 'Download');
      final res = await http.get(Uri.parse(widget.imageUrl));
      if (res.statusCode == 200) {
        final dir = await getTemporaryDirectory();
        final ext = widget.imageUrl.split('?').first.split('.').last;
        final cleanExt = (ext.isNotEmpty && ext.length <= 4) ? ext : 'jpg';
        final fileName = 'deps_${DateTime.now().millisecondsSinceEpoch}.$cleanExt';
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(res.bodyBytes);
        SnackbarHelper.showSuccess('Image downloaded successfully', title: 'Download');
      } else {
        SnackbarHelper.showError('Failed to download image (HTTP ${res.statusCode})', title: 'Error');
      }
    } catch (e) {
      SnackbarHelper.showError('Error downloading image: $e', title: 'Error');
    } finally {
      if (mounted) {
        setState(() => _isDownloading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 560),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Modal Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Image Preview',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEAB308),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),

            // Image Area
            Padding(
              padding: const EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.52,
                    minHeight: 200,
                  ),
                  color: const Color(0xFF0F172A),
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 4.0,
                    child: Center(
                      child: Image.network(
                        widget.imageUrl,
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            height: 240,
                            alignment: Alignment.center,
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                              color: const Color(0xFFEAB308),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 200,
                          alignment: Alignment.center,
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.broken_image_outlined,
                                size: 42,
                                color: Color(0xFF94A3B8),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Unable to preview image',
                                style: TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),

            // Footer Actions
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    onPressed: _isDownloading ? null : _downloadImage,
                    icon: _isDownloading
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF1E293B),
                            ),
                          )
                        : const Icon(
                            Icons.file_download_outlined,
                            size: 16,
                            color: Color(0xFF1E293B),
                          ),
                    label: Text(
                      _isDownloading ? 'Downloading...' : 'Download',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEAB308),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 15, color: Colors.white),
                    label: const Text(
                      'Close',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF475569),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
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

class TripDepsHistoryDialog extends StatefulWidget {
  final String cnId;
  final String cnNumber;
  final TripExecutionDetailController controller;

  const TripDepsHistoryDialog({
    super.key,
    required this.cnId,
    required this.cnNumber,
    required this.controller,
  });

  @override
  State<TripDepsHistoryDialog> createState() => _TripDepsHistoryDialogState();
}

class _TripDepsHistoryDialogState extends State<TripDepsHistoryDialog> {
  final ScrollController _horizontalScrollController = ScrollController();
  final ScrollController _verticalScrollController = ScrollController();
  bool _isLoading = true;
  bool _isTableView = false;
  List<TripDepsIncidentItem> _incidents = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _horizontalScrollController.dispose();
    _verticalScrollController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
    });

    final effectiveId = widget.cnId.isNotEmpty ? widget.cnId : widget.cnNumber;
    final res = await widget.controller.fetchDepsHistory(effectiveId);

    if (!mounted) return;

    if (res != null) {
      final List<TripDepsIncidentItem> parsed = [];
      final data = res['data'];

      if (data is List) {
        for (int i = 0; i < data.length; i++) {
          final item = data[i];
          if (item is Map<String, dynamic>) {
            parsed.add(TripDepsIncidentItem.fromMap(item, i + 1));
          }
        }
      } else if (data is Map<String, dynamic>) {
        final rawIncidents = data['incidents'] ??
            data['depsIncidents'] ??
            data['items'] ??
            data['history'];
        final defaultCaseNum =
            data['depsCaseNumber']?.toString() ?? data['caseNumber']?.toString();

        if (rawIncidents is List) {
          for (int i = 0; i < rawIncidents.length; i++) {
            final inc = rawIncidents[i];
            if (inc is Map<String, dynamic>) {
              parsed.add(TripDepsIncidentItem.fromMap(
                inc,
                i + 1,
                defaultCaseNumber: defaultCaseNum,
              ));
            }
          }
        } else {
          // Single case record
          parsed.add(TripDepsIncidentItem.fromMap(data, 1));
        }
      }

      setState(() {
        _incidents = parsed;
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
        _incidents = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;
    final screenW = MediaQuery.of(context).size.width;

    return CommonFormDialog(
      title: 'DEPS History - ${widget.cnNumber}',
      badgeText: '${_incidents.length} records',
      maxHeight: screenH * 0.88,
      maxWidth: screenW.clamp(320.0, 850.0),
      headerColor: const Color(0xFF385386),
      showCloseIcon: true,
      onClose: () => Get.back(),
      headerTrailing: Container(
        height: 28,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildViewToggleButton(
              icon: Icons.view_agenda_rounded,
              label: 'Cards',
              isSelected: !_isTableView,
              onTap: () => setState(() => _isTableView = false),
            ),
            _buildViewToggleButton(
              icon: Icons.table_chart_rounded,
              label: 'Table',
              isSelected: _isTableView,
              onTap: () => setState(() => _isTableView = true),
            ),
          ],
        ),
      ),
      scrollable: false,
      contentPadding: EdgeInsets.zero,
      showFooter: true,
      customFooter: _buildFooter(context),
      content: _isLoading
          ? const SizedBox(
              height: 180,
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF385386)),
                ),
              ),
            )
          : _incidents.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 48),
                  child: Center(
                    child: Text(
                      'No DEPS history records found for this consignment.',
                      style: TextStyle(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: Color(0xFF64748B),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : _isTableView
                  ? _buildTableView()
                  : _buildCardsView(),
    );
  }

  Widget _buildViewToggleButton({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(5),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: isSelected ? const Color(0xFF385386) : Colors.white70,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? const Color(0xFF385386) : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardsView() {
    return Scrollbar(
      controller: _verticalScrollController,
      thumbVisibility: true,
      child: ListView.builder(
        controller: _verticalScrollController,
        padding: const EdgeInsets.all(12),
        itemCount: _incidents.length,
        itemBuilder: (context, index) => _buildIncidentCard(_incidents[index]),
      ),
    );
  }

  Widget _buildTableView() {
    const headerBgColor = Color(0xFF2F439B);

    return Scrollbar(
      controller: _horizontalScrollController,
      thumbVisibility: true,
      trackVisibility: true,
      child: SingleChildScrollView(
        controller: _horizontalScrollController,
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 1260),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Table Header Row
              Container(
                color: headerBgColor,
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: const [
                    _HeaderCell('Seq', width: 50),
                    _HeaderCell('Case Number', width: 130),
                    _HeaderCell('Incident Number', width: 140),
                    _HeaderCell('Location / Event', width: 140),
                    _HeaderCell('Incident Date', width: 145),
                    _HeaderCell('Reported Date', width: 145),
                    _HeaderCell('Type', width: 95),
                    _HeaderCell('Damage Type', width: 110),
                    _HeaderCell('Severity', width: 95),
                    _HeaderCell('Remarks', width: 220),
                    _HeaderCell('Images', width: 80),
                  ],
                ),
              ),

              // Table Body
              Expanded(
                child: Scrollbar(
                  controller: _verticalScrollController,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: _verticalScrollController,
                    child: Column(
                      children: _incidents.map((inc) {
                        final isEven = inc.seq % 2 == 0;
                        return Container(
                          decoration: BoxDecoration(
                            color: isEven ? const Color(0xFFF8FAFC) : Colors.white,
                            border: const Border(
                              bottom: BorderSide(
                                color: Color(0xFFE2E8F0),
                                width: 0.8,
                              ),
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          child: Row(
                            children: [
                              _DataCell('${inc.seq}', width: 50),
                              _DataCell(inc.caseNumber, width: 130),
                              _DataCell(inc.incidentNumber, width: 140),
                              _DataCell(inc.locationEvent, width: 140),
                              _DataCell(inc.incidentDate, width: 145),
                              _DataCell(inc.reportedDate, width: 145),
                              _DataCell(inc.type, width: 95),
                              _DataCell(inc.damageType, width: 110),
                              _DataCell(inc.severity, width: 95),
                              _DataCell(inc.remarks, width: 220),
                              inc.images.isEmpty
                                  ? const _DataCell('—', width: 80)
                                  : Container(
                                      width: 80,
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      alignment: Alignment.centerLeft,
                                      child: InkWell(
                                        onTap: () => showDepsImagePreviewDialog(
                                          context,
                                          inc.images.first,
                                        ),
                                        borderRadius: BorderRadius.circular(4),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEFF6FF),
                                            borderRadius: BorderRadius.circular(4),
                                            border: Border.all(
                                              color: const Color(0xFFBFDBFE),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.image,
                                                size: 12,
                                                color: Color(0xFF2563EB),
                                              ),
                                              const SizedBox(width: 3),
                                              Text(
                                                '${inc.images.length}',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF2563EB),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ElevatedButton.icon(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.close, size: 15, color: Colors.white),
            label: const Text(
              'Close',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF475569),
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 9,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase().trim()) {
      case 'critical':
        return const Color(0xFFDC2626);
      case 'severe':
        return const Color(0xFFEA580C);
      case 'moderate':
        return const Color(0xFFD97706);
      case 'minor':
        return const Color(0xFF10B981);
      default:
        return const Color(0xFF64748B);
    }
  }

  Widget _buildIncidentCard(TripDepsIncidentItem inc) {
    final titleText = inc.incidentNumber != '—' && inc.incidentNumber.isNotEmpty
        ? (inc.caseNumber != '—' && inc.caseNumber.isNotEmpty
            ? '${inc.caseNumber} • ${inc.incidentNumber}'
            : inc.incidentNumber)
        : (inc.caseNumber != '—' ? inc.caseNumber : 'Incident #${inc.seq}');

    final subtitleText = inc.locationEvent != '—' ? inc.locationEvent : null;
    final severityColor = _getSeverityColor(inc.severity);

    return CommonItemCard(
      index: inc.seq,
      margin: const EdgeInsets.only(bottom: 10),
      title: titleText,
      subtitle: subtitleText,
      tag: inc.severity != '—'
          ? CommonCardBadge(
              label: inc.severity,
              backgroundColor: severityColor.withValues(alpha: 0.12),
              textColor: severityColor,
            )
          : null,
      actions: [
        if (inc.damageType != '—' || inc.type != '—')
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: Text(
              inc.damageType != '—' ? inc.damageType : inc.type,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1D4ED8),
              ),
            ),
          ),
      ],
      bodyPadding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildCardStatTile(
                  icon: Icons.calendar_month_outlined,
                  label: 'Incident Date',
                  value: inc.incidentDate,
                  color: const Color(0xFF3B82F6),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCardStatTile(
                  icon: Icons.schedule_rounded,
                  label: 'Reported Date',
                  value: inc.reportedDate,
                  color: const Color(0xFF6366F1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildCardStatTile(
                  icon: Icons.report_problem_outlined,
                  label: 'Type',
                  value: inc.type,
                  color: const Color(0xFFD97706),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCardStatTile(
                  icon: Icons.broken_image_outlined,
                  label: 'Damage Type',
                  value: inc.damageType,
                  color: const Color(0xFFDC2626),
                ),
              ),
            ],
          ),
          if (inc.remarks.isNotEmpty && inc.remarks != '—') ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.notes_rounded, size: 12, color: Color(0xFF64748B)),
                      SizedBox(width: 4),
                      Text(
                        'REMARKS',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF64748B),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    inc.remarks,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (inc.images.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.photo_library_outlined, size: 12, color: Color(0xFF64748B)),
                const SizedBox(width: 4),
                Text(
                  'PHOTOS (${inc.images.length})',
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                    letterSpacing: 0.3,
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: () => showDepsImagePreviewDialog(
                    context,
                    inc.images.first,
                  ),
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.visibility_outlined, size: 12, color: Color(0xFF2563EB)),
                        SizedBox(width: 3),
                        Text(
                          'View Image',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: inc.images.map((img) {
                  final fullUrl = resolveDepsImageUrl(img);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => showDepsImagePreviewDialog(context, fullUrl),
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F172A),
                                border: Border.all(color: const Color(0xFFCBD5E1)),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Image.network(
                                fullUrl,
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Container(
                                    width: 56,
                                    height: 56,
                                    color: const Color(0xFFF1F5F9),
                                    child: const Center(
                                      child: SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) => Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE2E8F0),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.broken_image_outlined,
                                    size: 22,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 3,
                            bottom: 3,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(
                                Icons.zoom_in,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCardStatTile({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                    letterSpacing: 0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value.isNotEmpty ? value : '—',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final double width;

  const _HeaderCell(this.text, {required this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _DataCell extends StatelessWidget {
  final String text;
  final double width;

  const _DataCell(this.text, {required this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF334155),
          fontSize: 12,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
