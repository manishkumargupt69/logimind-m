import 'package:flutter/material.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'sub_widgets/support_helpers.dart';

class TicketCard extends StatelessWidget {
  final Map<String, dynamic> ticket;
  final bool showEditAction;
  final bool showAssignAction;
  final bool isReassignMode;

  // Decoupled callbacks for actions
  final VoidCallback onEditPressed;
  final VoidCallback onUpdatePressed;
  final VoidCallback onAssignPressed;
  final VoidCallback onViewDetailsPressed;
  final VoidCallback? onHistoryPressed;
  final VoidCallback? onChatPressed;

  const TicketCard({
    super.key,
    required this.ticket,
    this.showEditAction = true,
    this.showAssignAction = true,
    this.isReassignMode = false,
    required this.onEditPressed,
    required this.onUpdatePressed,
    required this.onAssignPressed,
    required this.onViewDetailsPressed,
    this.onHistoryPressed,
    this.onChatPressed,
  });

  Widget _envBadge(String text) {
    Color bg;
    Color textColor;
    Color dotColor;

    final lower = text.toLowerCase();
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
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
              fontWeight: FontWeight.bold,
              color: textColor,
              fontSize: 9.5,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _clickableStatusBadge(String status, VoidCallback onTap) {
    final statusColor = SupportHelpers.getStatusColor(status);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: statusColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              status.toUpperCase(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: statusColor,
                fontSize: 9.5,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.arrow_drop_down,
              size: 14,
              color: statusColor,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
    final type = getValue('type');
    final priority = getValue('priority', subKey: 'codeValue');
    final severity = getValue('severity', subKey: 'codeValue');
    final status = getValue('status', subKey: 'codeValue');
    final date = SupportHelpers.formatDate(getValue('createdAt'));
    final dueDateRaw = getValue('dueDate');
    final dueDate = dueDateRaw != 'N/A' ? SupportHelpers.formatDate(dueDateRaw) : 'N/A';
    final reportedBy = getValue('reportedBy', subKey: 'nameCode');
    final assignedTo = getValue('assignedTo', subKey: 'nameCode');
    final department = getValue('department', subKey: 'nameCode');

    int attachmentCount = 0;
    if (ticket['attachments'] is List) {
      attachmentCount = (ticket['attachments'] as List).length;
    }

    final isAssigned = ticket['assignedToId'] != null || (assignedTo != 'N/A' && assignedTo.isNotEmpty);

    return CommonCard(
      onTap: onViewDetailsPressed,
      header: CommonCardHeader(
        title: '#$ticketNo',
        titleFontSize: 18.5,
        titleColor: primaryColor,
        subtitle: department != 'N/A' ? department : null,
        subtitleColor: const Color(0xFF64748B),
        actions: [
          CommonCardMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'view':
                  onViewDetailsPressed();
                  break;
                case 'edit':
                  onEditPressed();
                  break;
                case 'assign':
                  onAssignPressed();
                  break;
                case 'history':
                  onHistoryPressed?.call();
                  break;
                case 'chat':
                  onChatPressed?.call();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'view',
                height: 38,
                child: Row(
                  children: [
                    Icon(Icons.visibility_outlined, size: 16, color: Color(0xFF1D4ED8)),
                    SizedBox(width: 8),
                    Text('View Details', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              if (showEditAction)
                const PopupMenuItem<String>(
                  value: 'edit',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 16, color: Color(0xFF2563EB)),
                      SizedBox(width: 8),
                      Text('Edit', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              if (showAssignAction)
                PopupMenuItem<String>(
                  value: 'assign',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(
                        (isAssigned || isReassignMode)
                            ? Icons.assignment_ind_outlined
                            : Icons.person_add_alt_1_outlined,
                        size: 16,
                        color: const Color(0xFF047857),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        (isAssigned || isReassignMode) ? 'Reassign' : 'Assign',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              if (onHistoryPressed != null)
                const PopupMenuItem<String>(
                  value: 'history',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.history, size: 16, color: Color(0xFFD97706)),
                      SizedBox(width: 8),
                      Text('History', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              if (onChatPressed != null)
                const PopupMenuItem<String>(
                  value: 'chat',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.chat_bubble_outline, size: 16, color: Color(0xFF0284C7)),
                      SizedBox(width: 8),
                      Text('Chat', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      bodyPadding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Application Name & Date
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  application,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (date != 'N/A') ...[
                const SizedBox(width: 12),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),

          // Row 2: Badges (Environment, Status, Attachments) (Left) & TYPE (Right)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (appEnv != 'N/A') ...[
                    _envBadge(appEnv),
                    const SizedBox(width: 6),
                  ],
                  _clickableStatusBadge(status, onUpdatePressed),
                  if (attachmentCount > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlueLight.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.attach_file, size: 12, color: AppColors.primary),
                          const SizedBox(width: 2),
                          Text(
                            '$attachmentCount',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                              fontSize: 9.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(width: 12),
              CommonCardMetaText(
                label: 'TYPE',
                value: type.toUpperCase(),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 3: Priority | Severity | Due Date
          Row(
            children: [
              // Priority Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PRIORITY',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      priority.toUpperCase(),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: SupportHelpers.getPriorityColor(priority),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 20,
                width: 1,
                color: const Color(0xFFE2E8F0),
              ),
              const SizedBox(width: 8),
              // Severity Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'SEVERITY',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      severity != 'N/A' ? severity.toUpperCase() : '—',
                      style: const TextStyle(
                        fontSize: 13.5,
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
              ),
              const SizedBox(width: 8),
              // Due Date Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'DUE DATE',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          dueDate != 'N/A' ? dueDate : '—',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        if (dueDate != 'N/A') ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.calendar_today, size: 12, color: Color(0xFF64748B)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 4: Reported By | Assigned To
          CommonCardRow(
            leftLabel: 'REPORTED BY',
            leftValue: reportedBy != 'N/A' ? reportedBy : '—',
            rightLabel: 'ASSIGNED TO',
            rightValue: assignedTo != 'N/A' ? assignedTo : 'UNASSIGNED',
            leftFlex: 3,
            rightFlex: 2,
            rightAlignRightColumn: true,
            showDivider: false,
            maxLines: 1,
            valueFontSize: 12,
          ),
        ],
      ),
    );
  }
}
