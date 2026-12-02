import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/features/notification/controllers/notification_controller.dart';
import 'package:transportation/features/settings/setting_controller.dart';

class NotificationScreen extends GetView<NotificationController> {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settingController = Get.find<SettingController>();
    final c = controller;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Obx(() {
      final isSelMode = c.isSelectionMode.value;
      final selectedCount = c.selectedIds.length;
      final allSelected = c.items.isNotEmpty &&
          c.items.every((e) => c.selectedIds.contains(e.id));
      final scale = settingController.fontSizeMultiplier.value;
      final gapLarge = 22.0 * scale;
      final gapSmall = 8.0 * scale;

      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          elevation: 0,
          centerTitle: !isSelMode,
          leading: isSelMode
              ? IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: c.clearSelection,
                )
              : IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
          title: isSelMode
              ? Text(
                  '$selectedCount selected',
                  style: context.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                )
              : Text(
                  'notification'.tr,
                  style: context.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
          actions: isSelMode
              ? [
                  IconButton(
                    icon: Icon(
                      allSelected ? Icons.deselect : Icons.select_all,
                    ),
                    tooltip: allSelected ? 'Deselect All' : 'Select All',
                    onPressed: allSelected ? c.clearSelection : c.selectAll,
                  ),
                  IconButton(
                    icon: const Icon(Icons.done_all),
                    tooltip: 'Mark as Read',
                    onPressed: selectedCount > 0 ? c.markSelectedRead : null,
                  ),
                ]
              : [
                  Builder(builder: (_) {
                    final unread = c.unread.value;
                    final icon = IconButton(
                      onPressed: () => c.fetchAll(),
                      icon: const Icon(Icons.refresh),
                    );
                    if (unread <= 0) return icon;
                    return Badge.count(count: unread, child: icon);
                  }),
                  PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'refresh') c.fetchAll();
                      if (v == 'mark_all') c.markAllRead();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'mark_all',
                        child: Text('Mark All as Read'),
                      ),
                      PopupMenuItem(
                        value: 'refresh',
                        child: Text('Refresh'),
                      ),
                    ],
                  ),
                ],
        ),
        body: Builder(builder: (_) {
          if (c.isLoading.value && c.items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (c.items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _EmptyBell(scale: scale),
                    SizedBox(height: gapLarge),
                    Text(
                      'No Notification to show',
                      style: context.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: scheme.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: gapSmall),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20 * scale),
                      child: Text(
                        'You currently have no notifications. We will notify you when something new happens!',
                        textAlign: TextAlign.center,
                        style: context.textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: 160 * scale,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: const Text('Explore'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final timeline = _buildTimeline(c);
          return RefreshIndicator(
            onRefresh: c.fetchAll,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
              itemCount: timeline.length,
              itemBuilder: (ctx, i) {
                final entry = timeline[i];
                if (entry is _TimelineHeader) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                    child: Text(
                      entry.label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  );
                }
                final item = entry as _TimelineItem;
                final isSelected = c.selectedIds.contains(item.id);

                if (isSelMode) {
                  return _NotificationRow(
                    key: ValueKey('sel_${item.id}'),
                    item: item,
                    isSelectionMode: true,
                    isSelected: isSelected,
                    onTap: () => c.toggleSelection(item.id),
                  );
                }

                return Dismissible(
                  key: ValueKey(item.id),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 18),
                    color: Colors.red,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => c.removeById(item.id),
                  child: _NotificationRow(
                    key: ValueKey('row_${item.id}'),
                    item: item,
                    isSelectionMode: false,
                    isSelected: false,
                    onTap: () => _openDetailsSheet(context, c, item),
                    onLongPress: () => c.enterSelectionMode(item.id),
                  ),
                );
              },
            ),
          );
        }),
      );
    });
  }
}

List<Object> _buildTimeline(NotificationController c) {
  final now = DateTime.now();
  final list = c.items.toList();
  list.sort((a, b) {
    final ad = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    final bd = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    return bd.compareTo(ad);
  });

  final out = <Object>[];
  String? current;
  for (final it in list) {
    final label = _groupLabel(it.createdAt, now);
    if (label != current) {
      current = label;
      out.add(_TimelineHeader(label));
    }
    out.add(
      _TimelineItem(
        id: it.id,
        subject: it.subject,
        message: it.message,
        createdAt: it.createdAt,
        createdAtRaw: it.createdAtRaw,
        read: it.read,
      ),
    );
  }
  return out;
}

String _groupLabel(DateTime? dt, DateTime now) {
  if (dt == null) return 'Earlier';
  final today = DateTime(now.year, now.month, now.day);
  final d = DateTime(dt.year, dt.month, dt.day);
  final diff = today.difference(d).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  return '${_month(dt.month)} ${dt.day}, ${dt.year}';
}

String _month(int m) {
  const names = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  if (m < 1 || m > 12) return '-';
  return names[m - 1];
}

String _timeLabel(DateTime? dt) {
  if (dt == null) return '';
  int hour = dt.hour;
  final am = hour < 12;
  hour = hour % 12;
  if (hour == 0) hour = 12;
  final mm = dt.minute.toString().padLeft(2, '0');
  return '$hour:$mm ${am ? 'AM' : 'PM'}';
}

void _openDetailsSheet(
  BuildContext context,
  NotificationController c,
  _TimelineItem item,
) {
  c.markRead(item.id);
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (ctx) {
      final t = Theme.of(ctx);
      final scheme = t.colorScheme;
      final time = item.createdAt != null ? _timeLabel(item.createdAt) : '';
      final date = item.createdAt != null
          ? '${_month(item.createdAt!.month)} ${item.createdAt!.day}, ${item.createdAt!.year}'
          : item.createdAtRaw;
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 12,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.subject.isEmpty ? 'Notification' : item.subject,
                      style: t.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                [date, if (time.isNotEmpty) time]
                    .where((s) => s.isNotEmpty)
                    .join(' • '),
                style: t.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                item.message.isEmpty ? '-' : item.message,
                style: t.textTheme.bodyMedium?.copyWith(
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    c.removeById(item.id);
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _TimelineHeader {
  final String label;
  const _TimelineHeader(this.label);
}

class _TimelineItem {
  final String id;
  final String subject;
  final String message;
  final DateTime? createdAt;
  final String createdAtRaw;
  final bool read;

  const _TimelineItem({
    required this.id,
    required this.subject,
    required this.message,
    required this.createdAt,
    required this.createdAtRaw,
    required this.read,
  });
}

class _EmptyBell extends StatelessWidget {
  final double scale;
  const _EmptyBell({required this.scale});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final size = 120.0 * scale;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(36),
            ),
          ),
          Icon(
            Icons.notifications_none_rounded,
            size: 64 * scale,
            color: scheme.onSurfaceVariant,
          ),
          Positioned(
            right: 22 * scale,
            top: 26 * scale,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '0',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  final _TimelineItem item;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isSelectionMode;
  final bool isSelected;

  const _NotificationRow({
    super.key,
    required this.item,
    required this.onTap,
    this.onLongPress,
    this.isSelectionMode = false,
    this.isSelected = false,
  });

  String _timeLabel(DateTime? dt) {
    if (dt == null) return '';
    int hour = dt.hour;
    final am = hour < 12;
    hour = hour % 12;
    if (hour == 0) hour = 12;
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hour:$mm ${am ? 'AM' : 'PM'}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final title = item.subject.isEmpty ? 'Notification' : item.subject;
    final subtitle = item.message.isEmpty ? '-' : item.message;
    final time = item.createdAt != null ? _timeLabel(item.createdAt) : '';

    final avatarBg = item.read
        ? scheme.surfaceContainerHighest.withValues(alpha: 0.7)
        : scheme.primary.withValues(alpha: 0.12);
    final avatarFg = item.read ? scheme.onSurfaceVariant : scheme.primary;

    final rowBg = isSelected
        ? scheme.primary.withValues(alpha: 0.08)
        : theme.scaffoldBackgroundColor;

    return Material(
      color: rowBg,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isSelectionMode)
                Padding(
                  padding: const EdgeInsets.only(right: 12, top: 4),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected ? scheme.primary : Colors.transparent,
                      border: Border.all(
                        color: isSelected
                            ? scheme.primary
                            : scheme.onSurfaceVariant.withValues(alpha: 0.5),
                        width: 2,
                      ),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check,
                            size: 14, color: Colors.white)
                        : null,
                  ),
                )
              else
                Container(
                  width: 46,
                  height: 46,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: avatarBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    item.read
                        ? Icons.notifications_none_rounded
                        : Icons.notifications_active_rounded,
                    color: avatarFg,
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: item.read
                                  ? FontWeight.w700
                                  : FontWeight.w900,
                            ),
                          ),
                        ),
                        if (!item.read && !isSelectionMode)
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        Text(
                          time,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Divider(
                      height: 1,
                      color: scheme.outlineVariant.withValues(alpha: 0.6),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
