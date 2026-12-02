import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../models/booking_request_model.dart';
import '../repositories/booking_request_repository.dart';

/// Shows the Trip List dialog for a booking request.
void showTripListDialog(BuildContext context, BookingRequestModel booking) {
  final bookingNo = booking.bookingNo ?? booking.displayBookingNo;
  final cleanBookingNo = bookingNo.replaceAll('#', '').trim();

  showCommonFormDialog(
    context: context,
    title: 'Trip List - $cleanBookingNo',
    showCloseIcon: true,
    showFooter: true,
    showCloseButton: true,
    closeButtonText: 'Close',
    content: _TripListDialogContent(
      bookingId: booking.id,
      cleanBookingNo: cleanBookingNo,
    ),
  );
}

class _TripListDialogContent extends StatefulWidget {
  final String bookingId;
  final String cleanBookingNo;

  const _TripListDialogContent({
    required this.bookingId,
    required this.cleanBookingNo,
  });

  @override
  State<_TripListDialogContent> createState() => _TripListDialogContentState();
}

class _TripListDialogContentState extends State<_TripListDialogContent> {
  final BookingRequestRepository _repository = BookingRequestRepository();

  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _tripItems = [];

  @override
  void initState() {
    super.initState();
    _fetchTripData();
  }

  String _formatDate(dynamic dateVal) {
    if (dateVal == null) return '—';
    final str = dateVal.toString().trim();
    if (str.isEmpty || str == 'null' || str == '-') return '—';
    try {
      final dt = DateTime.tryParse(str);
      if (dt != null) {
        return DateFormat('dd-MMM-yyyy').format(dt.toLocal());
      }
    } catch (_) {}
    return str;
  }

  Future<void> _fetchTripData() async {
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
            _errorMessage = 'Failed to load trip list details.';
          });
        }
        return;
      }

      final rawTrips = (details['trips'] as List?) ?? [];
      final rawJobs = (details['bookingJobs'] as List?) ?? [];

      final List<Map<String, dynamic>> parsedItems = [];

      if (rawTrips.isNotEmpty) {
        for (final t in rawTrips) {
          if (t is Map) {
            final map = Map<String, dynamic>.from(t);
            parsedItems.add({
              'tripNumber': map['tripNumber']?.toString() ??
                  map['tripNo']?.toString() ??
                  map['code']?.toString() ??
                  '—',
              'origin': map['origin']?.toString() ??
                  map['from']?.toString() ??
                  map['pickupLocation']?.toString() ??
                  '—',
              'destination': map['destination']?.toString() ??
                  map['to']?.toString() ??
                  map['deliveryLocation']?.toString() ??
                  '—',
              'vehicleNumber': (map['vehicle'] is Map
                      ? map['vehicle']['vehicleNumber']
                      : null)
                  ?.toString() ??
                  map['vehicleNumber']?.toString() ??
                  '—',
              'driverName': (map['driver'] is Map
                      ? (map['driver']['name'] ?? map['driver']['driverName'])
                      : null)
                  ?.toString() ??
                  map['driverName']?.toString() ??
                  '—',
              'status': (map['tripStatus'] is Map
                      ? map['tripStatus']['codeValue']
                      : null)
                  ?.toString() ??
                  map['status']?.toString() ??
                  'In_Progress',
              'startDate': _formatDate(map['startDate'] ?? map['createdAt']),
              'jobName': map['tripName']?.toString() ?? '',
            });
          }
        }
      }

      // If no trips array or empty, fallback to transport jobs from bookingJobs
      if (parsedItems.isEmpty && rawJobs.isNotEmpty) {
        for (final j in rawJobs) {
          if (j is Map) {
            final jobType = j['jobType']?.toString().toUpperCase();
            final from = j['from']?.toString();
            final to = j['to']?.toString();

            // Include transport jobs
            if (jobType == 'TRANSPORT' || (from != null && from.isNotEmpty)) {
              parsedItems.add({
                'tripNumber': j['tripNumber']?.toString() ??
                    j['tripNo']?.toString() ??
                    '—',
                'origin': from ?? '—',
                'destination': to ?? '—',
                'vehicleNumber': (j['vehicle'] is Map
                        ? j['vehicle']['vehicleNumber']
                        : null)
                    ?.toString() ??
                    j['vehicleNumber']?.toString() ??
                    '—',
                'driverName': (j['driver'] is Map
                        ? (j['driver']['name'] ?? j['driver']['driverName'])
                        : null)
                    ?.toString() ??
                    j['driverName']?.toString() ??
                    '—',
                'status': j['status']?.toString() ?? 'In_Progress',
                'startDate': _formatDate(j['startDate'] ?? j['createdAt']),
                'jobName': j['jobName']?.toString() ??
                    j['descriptions']?.toString() ??
                    '',
              });
            }
          }
        }
      }

      // Only show In_Progress items matching browser behavior
      final inProgressItems = parsedItems.where((item) {
        final st = (item['status']?.toString() ?? '')
            .replaceAll('_', ' ')
            .trim()
            .toLowerCase();
        return st == 'in progress';
      }).toList();

      if (mounted) {
        setState(() {
          _tripItems = inProgressItems;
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
                onPressed: _fetchTripData,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_tripItems.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32.0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.alt_route_rounded, size: 40, color: Colors.grey.shade400),
              const SizedBox(height: 8),
              Text(
                'No trips found for this booking.',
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
        for (int i = 0; i < _tripItems.length; i++) ...[
          _buildTripCard(_tripItems[i], i),
          if (i < _tripItems.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildTripCard(Map<String, dynamic> item, int index) {
    final tripNumber = item['tripNumber']?.toString() ?? '—';
    final origin = item['origin']?.toString() ?? '—';
    final destination = item['destination']?.toString() ?? '—';
    final vehicleNumber = item['vehicleNumber']?.toString() ?? '—';
    final driverName = item['driverName']?.toString() ?? '—';
    final status = item['status']?.toString() ?? 'In_Progress';
    final startDate = item['startDate']?.toString() ?? '—';
    final jobName = item['jobName']?.toString() ?? '';

    final title = (tripNumber != '—' && tripNumber.isNotEmpty)
        ? 'Trip: $tripNumber'
        : (jobName.isNotEmpty ? jobName : 'Trip #${index + 1}');

    return CommonItemCard(
      index: index + 1,
      title: title,
      subtitle: (origin != '—' || destination != '—')
          ? '$origin → $destination'
          : null,
      tag: CommonCardBadge.status(status),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildInfoItem('Trip Number', tripNumber),
              ),
              Expanded(
                child: _buildInfoItem('Status', status),
              ),
            ],
          ),
          if (startDate != '—') ...[
            const SizedBox(height: 8),
            _buildInfoItem('Start Date', startDate),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem('Vehicle Number', vehicleNumber),
              ),
              Expanded(
                child: _buildInfoItem('Driver Name', driverName),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildInfoItem('Origin', origin),
          const SizedBox(height: 6),
          _buildInfoItem('Destination', destination),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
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
            fontWeight: FontWeight.w600,
            color: Color(0xFF0F172A),
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
