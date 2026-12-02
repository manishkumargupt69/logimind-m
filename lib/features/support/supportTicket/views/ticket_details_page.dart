import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../widgets/sub_widgets/support_helpers.dart';

class TicketDetailsPage extends StatelessWidget {
  final Map<String, dynamic> ticket;

  const TicketDetailsPage({
    super.key,
    required this.ticket,
  });

  Widget _envBadge(String text) {
    Color bg;
    Color textColor;
    Color dotColor;

    final lower = text.toLowerCase().trim();
    if (lower == 'prod' || lower == 'production') {
      bg = const Color(0xFFECFDF5);
      textColor = const Color(0xFF047857);
      dotColor = const Color(0xFF10B981);
    } else if (lower == 'dev' || lower == 'development') {
      bg = const Color(0xFFFFF1F2);
      textColor = const Color(0xFFBE123C);
      dotColor = const Color(0xFFF43F5E);
    } else {
      bg = const Color(0xFFFFFBEB);
      textColor = const Color(0xFFB45309);
      dotColor = const Color(0xFFF59E0B);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            text.toUpperCase(),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: textColor,
              fontSize: 9.5,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;

    String getValue(String key, {String? subKey}) {
      if (subKey != null && ticket[key] is Map) {
        return ticket[key][subKey]?.toString() ?? 'N/A';
      }
      return ticket[key]?.toString() ?? 'N/A';
    }

    final ticketNo = getValue('ticketNumber');
    final appEnv = getValue('appEnvironment', subKey: 'codeValue');
    final application = getValue('application', subKey: 'applicationName');
    final appUrl = getValue('appUrl');
    final department = ticket['department'] is Map
        ? getValue('department', subKey: 'nameCode')
        : (getValue('departmentId') == 'N/A' ? 'N/A' : getValue('departmentId'));
    final type = getValue('type');
    final summary = getValue('typeSummary');
    final details = getValue('typeDetails');
    final subProcess = getValue('subProcess', subKey: 'nameCode');
    final process = getValue('process', subKey: 'nameCode');
    final priority = getValue('priority', subKey: 'codeValue');
    final severity = getValue('severity', subKey: 'codeValue');
    final status = getValue('status', subKey: 'codeValue');
    final assignedTo = getValue('assignedTo', subKey: 'nameCode');
    final reportedBy = getValue('reportedBy', subKey: 'nameCode');
    final createdDate = SupportHelpers.getTimeAgo(getValue('createdAt'));
    final dueDateRaw = getValue('dueDate');
    final dueDate = dueDateRaw != 'N/A' ? SupportHelpers.formatDate(dueDateRaw) : 'N/A';
    final problemType = getValue('problemType', subKey: 'name');
    final rca = getValue('RCA');
    final solutionProvide = getValue('solutionProvide');
    final remarks = getValue('remarks');

    final statusColor = SupportHelpers.getStatusColor(status);
    final priorityColor = SupportHelpers.getPriorityColor(priority);

    return CommonCustomDetailsPage(
      appBarTitle: '#$ticketNo - ${'ticket_details'.tr}',
      backgroundColor: isDark ? AppColors.black : const Color(0xFFF8FAFC),
      children: [
        // 1. Reference Header Overview (JobSheet / CN Details pattern)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'SUPPORT • TICKET DETAILS',
              style: TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    '#$ticketNo',
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.w900,
                      fontSize: 22,
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (appEnv != 'N/A' && appEnv.isNotEmpty)
                      _envBadge(appEnv),
                    if (status != 'N/A' && status.isNotEmpty)
                      CommonCardBadge.dot(
                        label: status.toUpperCase(),
                        color: statusColor,
                      ),
                    if (priority != 'N/A' && priority.isNotEmpty)
                      CommonCardBadge.dot(
                        label: priority.toUpperCase(),
                        color: priorityColor,
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),

        // 2. Summary & Quick Context Banner Card
        Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.03),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (summary != 'N/A' && summary.isNotEmpty) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.subject_rounded,
                      size: 16,
                      color: primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        summary,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : const Color(0xFF1E293B),
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'APPLICATION',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF94A3B8),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          application != 'N/A' ? application : '—',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : const Color(0xFF1E293B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 22,
                    width: 1,
                    color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'DEPARTMENT',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF94A3B8),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          department != 'N/A' ? department : '—',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : const Color(0xFF1E293B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 22,
                    width: 1,
                    color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'TYPE',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF94A3B8),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          type != 'N/A' ? type.toUpperCase() : '—',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: primaryColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 3. Basic Information Card
        _buildSectionCard(
          context: context,
          title: 'basic_info'.tr.toUpperCase(),
          icon: Icons.person_outline,
          isDark: isDark,
          children: [
            _buildDetailRow('reported_by'.tr, reportedBy, isDark: isDark),
            _buildDetailRow(
              'status'.tr,
              status,
              isDark: isDark,
              valueColor: statusColor,
            ),
            _buildDetailRow(
              'priority'.tr,
              priority,
              isDark: isDark,
              valueColor: priorityColor,
            ),
            _buildDetailRow(
              'severity'.tr,
              severity,
              isDark: isDark,
              valueColor: AppColors.error,
            ),
            _buildDetailRow('created_at'.tr, createdDate, isDark: isDark),
            _buildDetailRow('due_date'.tr, dueDate, isDark: isDark),
            _buildDetailRow('department'.tr, department, isDark: isDark),
            _buildDetailRow('assigned_to'.tr, assignedTo, isDark: isDark),
          ],
        ),

        const SizedBox(height: 14),

        // 4. System Context Card
        _buildSectionCard(
          context: context,
          title: 'system_context'.tr.toUpperCase(),
          icon: Icons.computer_outlined,
          isDark: isDark,
          children: [
            _buildDetailRow('application'.tr, application, isDark: isDark),
            _buildDetailRow('app_environment'.tr, appEnv, isDark: isDark),
            _buildDetailRow('app_url'.tr, appUrl, isDark: isDark),
            _buildDetailRow('process'.tr, process, isDark: isDark),
            _buildDetailRow('sub_process'.tr, subProcess, isDark: isDark),
          ],
        ),

        const SizedBox(height: 14),

        // 5. Issue Description Card
        _buildSectionCard(
          context: context,
          title: 'issue_description'.tr.toUpperCase(),
          icon: Icons.notes_outlined,
          isDark: isDark,
          children: [
            _buildDetailRow('issue_type'.tr, type, isDark: isDark),
            _buildDetailRow('problem_type'.tr, problemType, isDark: isDark),
            _buildDetailRow('summary'.tr, summary, isDark: isDark),
            _buildDetailRow('details'.tr, details, isDark: isDark, isBold: false),
          ],
        ),

        // 6. Resolution Info Card (if any)
        if ((rca != 'N/A' && rca.isNotEmpty) ||
            (solutionProvide != 'N/A' && solutionProvide.isNotEmpty) ||
            (remarks != 'N/A' && remarks.isNotEmpty)) ...[
          const SizedBox(height: 14),
          _buildSectionCard(
            context: context,
            title: 'resolution_info'.tr.toUpperCase(),
            icon: Icons.check_circle_outline,
            isDark: isDark,
            children: [
              _buildDetailRow('RCA', rca, isDark: isDark),
              _buildDetailRow('Solution Provide', solutionProvide, isDark: isDark),
              _buildDetailRow('remarks'.tr, remarks, isDark: isDark, isBold: false),
            ],
          ),
        ],

        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSectionCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required List<Widget> children,
    required bool isDark,
  }) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.03),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Icon(icon, size: 16, color: theme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            thickness: 1,
            color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    required bool isDark,
    Color? valueColor,
    bool isBold = true,
  }) {
    if (value.isEmpty || value == 'N/A') return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 9.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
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
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                color: valueColor ?? (isDark ? Colors.white : const Color(0xFF1E293B)),
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
