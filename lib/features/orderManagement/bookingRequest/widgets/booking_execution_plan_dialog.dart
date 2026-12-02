import 'package:flutter/material.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../models/booking_request_model.dart';
import '../repositories/booking_request_repository.dart';

/// Shows the Booking Execution Plan dialog for a booking request.
void showExecutionPlanDialog(
  BuildContext context,
  BookingRequestModel booking,
) {
  final bookingNo = booking.bookingNo ?? booking.displayBookingNo;
  final cleanBookingNo = bookingNo.replaceAll('#', '').trim();

  showCommonFormDialog(
    context: context,
    title: 'Booking Execution Plan - $cleanBookingNo',
    showCloseIcon: true,
    showFooter: true,
    showCloseButton: true,
    closeButtonText: 'Close',
    content: _ExecutionPlanDialogContent(
      bookingId: booking.id,
      cleanBookingNo: cleanBookingNo,
    ),
  );
}

class _ExecutionPlanDialogContent extends StatefulWidget {
  final String bookingId;
  final String cleanBookingNo;

  const _ExecutionPlanDialogContent({
    required this.bookingId,
    required this.cleanBookingNo,
  });

  @override
  State<_ExecutionPlanDialogContent> createState() =>
      _ExecutionPlanDialogContentState();
}

class _ExecutionPlanDialogContentState
    extends State<_ExecutionPlanDialogContent> {
  final BookingRequestRepository _repository = BookingRequestRepository();

  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _jobs = [];
  int _totalServices = 0;
  int _totalJobs = 0;
  int _totalTasks = 0;

  @override
  void initState() {
    super.initState();
    _fetchExecutionPlan();
  }

  Future<void> _fetchExecutionPlan() async {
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
            _errorMessage = 'Failed to load execution plan details.';
          });
        }
        return;
      }

      final rawJobs = (details['bookingJobs'] as List?) ?? [];
      final jobs = rawJobs
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      // Sort by sequence if available
      jobs.sort((a, b) {
        final seqA = (a['sequence'] as num?)?.toInt() ?? 0;
        final seqB = (b['sequence'] as num?)?.toInt() ?? 0;
        return seqA.compareTo(seqB);
      });

      // Calculate summary metrics
      final uniqueServices = <String>{};
      int taskCount = 0;

      for (final job in jobs) {
        final sName = job['serviceName']?.toString().trim();
        if (sName != null && sName.isNotEmpty) {
          uniqueServices.add(sName);
        }
        final tasks = (job['bookingTask'] as List?) ?? [];
        taskCount += tasks.length;
      }

      if (mounted) {
        setState(() {
          _jobs = jobs;
          _totalServices = uniqueServices.length;
          _totalJobs = jobs.length;
          _totalTasks = taskCount;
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
                onPressed: _fetchExecutionPlan,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_jobs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32.0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.account_tree_outlined, size: 40, color: Colors.grey.shade400),
              const SizedBox(height: 8),
              Text(
                'No execution plan jobs found for this booking.',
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
        // Metric summary row
        _buildMetricsHeader(),
        const SizedBox(height: 14),

        // List of jobs
        for (int i = 0; i < _jobs.length; i++) ...[
          _buildJobCard(_jobs[i], i),
          if (i < _jobs.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildMetricsHeader() {
    return Row(
      children: [
        Expanded(
          child: _buildMetricTile(
            count: '$_totalServices',
            label: 'Total Services',
            icon: Icons.business_center_rounded,
            iconBgColor: const Color(0xFFEEF2FF),
            iconColor: const Color(0xFF4F46E5),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile(
            count: '$_totalJobs',
            label: 'Total Jobs',
            icon: Icons.list_alt_rounded,
            iconBgColor: const Color(0xFFF5F3FF),
            iconColor: const Color(0xFF7C3AED),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile(
            count: '$_totalTasks',
            label: 'Total Tasks',
            icon: Icons.task_alt_rounded,
            iconBgColor: const Color(0xFFEFF6FF),
            iconColor: const Color(0xFF2563EB),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricTile({
    required String count,
    required String label,
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 14, color: iconColor),
          ),
          const SizedBox(height: 4),
          Text(
            count,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 9,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildJobCard(Map<String, dynamic> job, int index) {
    final sequence = job['sequence']?.toString() ?? '${index + 1}';
    final jobName = job['jobName']?.toString() ?? 'Job';
    final service = job['serviceName']?.toString() ?? '—';
    final subService = job['subServiceName']?.toString() ?? '—';
    final jobType = job['jobType']?.toString() ?? '—';
    final legBehavior = job['legBehavior']?.toString();
    final jobLocation = job['jobLocation']?.toString() ?? '—';
    final from = job['from']?.toString();
    final to = job['to']?.toString();
    final status = job['status']?.toString() ?? 'Not_Due';

    final tasks = (job['bookingTask'] as List?) ?? [];

    return CommonItemCard(
      index: int.tryParse(sequence) ?? (index + 1),
      title: jobName,
      subtitle: (subService != '—') ? subService : service,
      tag: CommonCardBadge.status(status),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildInfoItem('Service', service),
              ),
              Expanded(
                child: _buildInfoItem('Job Type', jobType),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  'Leg Behaviour',
                  (legBehavior != null && legBehavior.isNotEmpty)
                      ? legBehavior
                      : '—',
                ),
              ),
              Expanded(
                child: _buildInfoItem('Job Location', jobLocation),
              ),
            ],
          ),
          if (from != null && from.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildInfoItem('From', from),
          ],
          if (to != null && to.isNotEmpty) ...[
            const SizedBox(height: 6),
            _buildInfoItem('To', to),
          ],
          if (tasks.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.checklist_rounded,
                    size: 14,
                    color: Color(0xFF475569),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${tasks.length} Tasks defined',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF334155),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
