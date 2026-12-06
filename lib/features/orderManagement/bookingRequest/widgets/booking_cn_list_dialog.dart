import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/widgets/dialogs/image_preview_dialog.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../models/booking_request_model.dart';
import '../repositories/booking_request_repository.dart';

/// Shows the CN List dialog for a booking request.
void showCnListDialog(BuildContext context, BookingRequestModel booking) {
  final bookingNo = booking.bookingNo ?? booking.displayBookingNo;
  final cleanBookingNo = bookingNo.replaceAll('#', '').trim();

  showCommonFormDialog(
    context: context,
    title: 'CN List - $cleanBookingNo',
    showCloseIcon: true,
    showFooter: true,
    showCloseButton: true,
    closeButtonText: 'Close',
    content: _CnListDialogContent(
      bookingId: booking.id,
      cleanBookingNo: cleanBookingNo,
    ),
  );
}

class _CnListDialogContent extends StatefulWidget {
  final String bookingId;
  final String cleanBookingNo;

  const _CnListDialogContent({
    required this.bookingId,
    required this.cleanBookingNo,
  });

  @override
  State<_CnListDialogContent> createState() => _CnListDialogContentState();
}

class _CnListDialogContentState extends State<_CnListDialogContent> {
  final BookingRequestRepository _repository = BookingRequestRepository();

  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _gcs = [];
  final Map<String, int> _depsCounts = {};

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final details = await _repository.fetchBookingDetails(widget.bookingId);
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
      final bookingNo = (details['bookingNo']?.toString() ?? widget.cleanBookingNo).trim();
      final gcs = rawGcs
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .where((e) {
            final no = (e['gcNumber'] ?? e['number'])?.toString().trim() ?? '';
            if (no.isEmpty) return false;
            if (no.toUpperCase().startsWith('BR')) return false;
            if (bookingNo.isNotEmpty && no == bookingNo) return false;
            return true;
          })
          .toList();

      // Concurrently fetch DEPS counts for each GC
      final counts = <String, int>{};
      await Future.wait(gcs.map((gc) async {
        final gcId = gc['id']?.toString() ?? '';
        if (gcId.isNotEmpty) {
          final depsData = await _repository.fetchDepsByCn(gcId);
          if (depsData != null) {
            final count = (depsData['depsCount'] as num?)?.toInt() ??
                (depsData['totalIncidents'] as num?)?.toInt() ??
                (depsData['incidents'] as List?)?.length ??
                0;
            counts[gcId] = count;
          } else {
            counts[gcId] = 0;
          }
        }
      }));

      if (mounted) {
        setState(() {
          _gcs = gcs;
          _depsCounts.addAll(counts);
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

  void _openDepsHistory(String gcId, String gcNumber) {
    showDepsHistoryDialog(context, gcId: gcId, gcNumber: gcNumber);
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
                onPressed: _fetchData,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_gcs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32.0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.inventory_2_outlined, size: 40, color: Colors.grey.shade400),
              const SizedBox(height: 8),
              Text(
                'No Consignment Notes (CN) found for this booking.',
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
        for (int i = 0; i < _gcs.length; i++) ...[
          _buildGcCard(_gcs[i], i),
          if (i < _gcs.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildGcCard(Map<String, dynamic> gc, int index) {
    final gcId = gc['id']?.toString() ?? '';
    final gcNumber = gc['gcNumber']?.toString() ?? '-';
    final gcDate = _formatDate(gc['gcDate'] ?? gc['createdAt']);
    final totalPackages = gc['totalPackages']?.toString() ?? '0';
    final totalWeight = gc['totalWeight']?.toString() ?? '0';
    final statusObj = gc['gcStatus'];
    final status = (statusObj is Map
            ? statusObj['codeValue']?.toString()
            : gc['status']?.toString()) ??
        'Confirmed';

    final depsCount = _depsCounts[gcId] ?? 0;

    return CommonItemCard(
      index: index + 1,
      title: gcNumber,
      subtitle: 'Date: $gcDate',
      tag: CommonCardBadge.status(status),
      actions: [
        InkWell(
          onTap: () => _openDepsHistory(gcId, gcNumber),
          borderRadius: BorderRadius.circular(6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFDC2626), // red warning button matching screenshot
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFDC2626).withValues(alpha: 0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.white,
                  size: 15,
                ),
                const SizedBox(width: 4),
                Text(
                  '($depsCount)',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildInfoColumn('Total Packages', totalPackages),
              ),
              Expanded(
                child: _buildInfoColumn('Total Wt.', '$totalWeight KG'),
              ),
              Expanded(
                child: _buildInfoColumn('Status', status),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

/// Shows the DEPS History dialog for a specific CN.
void showDepsHistoryDialog(
  BuildContext context, {
  required String gcId,
  required String gcNumber,
}) {
  showCommonFormDialog(
    context: context,
    title: 'DEPS History - $gcNumber',
    showCloseIcon: true,
    showFooter: true,
    showCloseButton: true,
    closeButtonText: 'Close',
    content: _DepsHistoryDialogContent(
      gcId: gcId,
      gcNumber: gcNumber,
    ),
  );
}

class _DepsHistoryDialogContent extends StatefulWidget {
  final String gcId;
  final String gcNumber;

  const _DepsHistoryDialogContent({
    required this.gcId,
    required this.gcNumber,
  });

  @override
  State<_DepsHistoryDialogContent> createState() =>
      _DepsHistoryDialogContentState();
}

class _DepsHistoryDialogContentState extends State<_DepsHistoryDialogContent> {
  final BookingRequestRepository _repository = BookingRequestRepository();

  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _depsData;
  List<Map<String, dynamic>> _incidents = [];

  @override
  void initState() {
    super.initState();
    _fetchDeps();
  }

  Future<void> _fetchDeps() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _repository.fetchDepsByCn(widget.gcId);
      if (data == null) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _errorMessage = 'No DEPS record found.';
          });
        }
        return;
      }

      final rawIncidents = (data['incidents'] as List?) ?? [];
      final incidents = rawIncidents
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      if (mounted) {
        setState(() {
          _depsData = data;
          _incidents = incidents;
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

  String _formatDateTime(dynamic dateVal) {
    if (dateVal == null) return '-';
    final str = dateVal.toString().trim();
    if (str.isEmpty || str == 'null' || str == '-') return '-';
    try {
      final dt = DateTime.tryParse(str);
      if (dt != null) {
        return DateFormat('dd-MMM-yyyy hh:mm a').format(dt.toLocal());
      }
    } catch (_) {}
    return str;
  }

  Widget _buildSeverityBadge(String? severity) {
    final sev = (severity ?? 'Normal').trim();
    Color bg = const Color(0xFFF1F5F9);
    Color fg = const Color(0xFF475569);

    if (sev.toLowerCase() == 'major') {
      bg = const Color(0xFFFEE2E2);
      fg = const Color(0xFFDC2626);
    } else if (sev.toLowerCase() == 'moderate') {
      bg = const Color(0xFFFEF3C7);
      fg = const Color(0xFFD97706);
    } else if (sev.toLowerCase() == 'minor') {
      bg = const Color(0xFFDBEAFE);
      fg = const Color(0xFF2563EB);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        sev,
        style: TextStyle(
          color: fg,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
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
              const Icon(Icons.info_outline, size: 36, color: Color(0xFF64748B)),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _fetchDeps,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_incidents.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32.0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.assignment_outlined, size: 40, color: Colors.grey.shade400),
              const SizedBox(height: 8),
              Text(
                'No DEPS incidents recorded for this CN.',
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
        for (int i = 0; i < _incidents.length; i++) ...[
          _buildIncidentCard(_incidents[i], i),
          if (i < _incidents.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildIncidentCard(Map<String, dynamic> inc, int index) {
    final caseNo = inc['depsCaseNumber']?.toString() ??
        _depsData?['depsCaseNumber']?.toString() ??
        '-';
    final incidentNo = inc['depsIncidentNumber']?.toString() ?? '-';
    final location = inc['incidentLocation']?.toString() ?? '';
    final event = inc['incidentEvent']?.toString() ?? '';
    final locationEvent = (location.isNotEmpty && event.isNotEmpty)
        ? '$event @ $location'
        : (event.isNotEmpty ? event : (location.isNotEmpty ? location : '-'));

    final incidentDate = _formatDateTime(inc['incidentDateTime']);
    final reportedDate = _formatDateTime(
        inc['reportDate'] ?? inc['incidentReportingDateTime']);
    final depsType = inc['depsType']?.toString() ?? 'Damage';
    final damageType = inc['damageType']?.toString() ?? '-';
    final severity = inc['damageSeverity']?.toString() ?? '-';
    final remarks = inc['damageRemark']?.toString() ??
        inc['incidentDescription']?.toString() ??
        '-';

    // Photos / Videos
    final rawPhotos = (inc['photosVideos'] as List?) ?? [];
    final List<String> imageUrls = [];
    for (final item in rawPhotos) {
      if (item is Map) {
        final signed = item['signedUrl']?.toString();
        final url = item['url']?.toString();
        if (signed != null && signed.trim().isNotEmpty && signed.trim() != 'null') {
          imageUrls.add(signed.trim());
        } else if (url != null && url.trim().isNotEmpty && url.trim() != 'null') {
          imageUrls.add(url.trim());
        }
      } else if (item is String && item.trim().isNotEmpty) {
        imageUrls.add(item.trim());
      }
    }

    return CommonItemCard(
      index: index + 1,
      title: 'Case: $caseNo',
      subtitle: 'Incident: $incidentNo',
      tag: _buildSeverityBadge(severity),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRow('Location / Event', locationEvent),
          const SizedBox(height: 6),
          _buildRow('Incident Date', incidentDate),
          const SizedBox(height: 6),
          _buildRow('Reported Date', reportedDate),
          const SizedBox(height: 6),
          _buildRow('Type', depsType),
          const SizedBox(height: 6),
          _buildRow('Damage Type', damageType),
          const SizedBox(height: 6),
          _buildRow('Severity', severity),
          const SizedBox(height: 6),
          _buildRow('Remarks', remarks),
          if (imageUrls.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text(
              'Images',
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: imageUrls.map((url) {
                return GestureDetector(
                  onTap: () => showImagePreviewDialog(
                    context,
                    url,
                    'DEPS Incident Photo',
                  ),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => const Icon(
                        Icons.broken_image,
                        size: 22,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const Text(
          ': ',
          style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F172A),
            ),
          ),
        ),
      ],
    );
  }
}
