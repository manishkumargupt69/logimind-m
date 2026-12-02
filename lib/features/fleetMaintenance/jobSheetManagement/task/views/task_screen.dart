import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/media/common_audio_player.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/task_controller.dart';
import '../models/task_model.dart';
import 'widgets/task_action_dialog.dart';

class TaskScreen extends GetView<TaskController> {
  const TaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          controller.stopAudio();
        }
      },
      child: Obx(() {
        final totalRecords = controller.totalRecords.value > 0
            ? controller.totalRecords.value
            : controller.tasks.length;

        return CommonModulePage(
          backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
          title: 'Mechanic Tasks',
          subtitle: 'Total $totalRecords records',
          showSearch: true,
          isSearchActive: controller.searchQuery.value.isNotEmpty,
          onSearchClosed: () {
            controller.searchQuery.value = '';
            controller.refreshTasks();
          },
          searchBar: CommonSearchBar(
            hintText: 'Search by Vehicle or Job Sheet...',
            initialValue: controller.searchQuery.value,
            onSearch: (value) {
              controller.searchQuery.value = value;
              controller.refreshTasks();
            },
            onClear: () {
              controller.searchQuery.value = '';
              controller.refreshTasks();
            },
          ),
          showRefresh: true,
          onRefresh: controller.refreshTasks,
          body: CommonPagedListView<MechanicTask>(
            controller: controller,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            emptyTitle: 'No tasks assigned yet',
            emptyIcon: Icons.task_alt,
            emptySubtitle: 'Try modifying your search or click refresh.',
            emptyAction: controller.searchQuery.value.isNotEmpty
                ? OutlinedButton(
                    onPressed: () {
                      controller.searchQuery.value = '';
                      controller.refreshTasks();
                    },
                    child: const Text('Clear Search'),
                  )
                : null,
            itemBuilder: (context, task, index) {
              return _buildTaskCard(context, task);
            },
          ),
        );
      }),
    );
  }

  Widget _buildTaskCard(BuildContext context, MechanicTask task) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CommonCard(
        header: CommonCardHeader(
          title: task.jobSheet?.vehicleNumber ?? '--',
          subtitle: (task.jobSheet?.jobSheetNumber != null && (task.jobSheet?.jobSheetNumber ?? '').isNotEmpty)
              ? task.jobSheet!.jobSheetNumber
              : null,
          date: _formatDate(task.jobSheet?.vehicleInDate),
          actions: [
            CommonCardBadge.status(task.status?.codeValue ?? '--'),
            const SizedBox(width: 8),
            CommonCardMenuButton<String>(
              onSelected: (value) {
                if (value == 'audio_details') {
                  controller.fetchJobSheetAudioDetails(task);
                  _showAudioDetailsDialog(context, task);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  value: 'audio_details',
                  height: 38,
                  child: Row(
                    children: [
                      const Icon(Icons.audio_file_outlined, size: 16, color: Color(0xFF1D4ED8)),
                      const SizedBox(width: 8),
                      Text(
                        'Audio Notes & Details',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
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
            // Work Item
            CommonCardMetaText(
              label: 'Work Item',
              value: task.workItem?.itemName ?? '—',
            ),
            const SizedBox(height: 12),

            // Time Blocks Grid
            IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(child: _buildTimeBlock(context, "START DATE", task.startDate)),
                  _verticalDivider(context),
                  Expanded(child: _buildTimeBlock(context, "END DATE", task.endDate)),
                  _verticalDivider(context),
                  Expanded(child: _buildTimeBlock(context, "HOLD DATE", task.holdDate)),
                  _verticalDivider(context),
                  Expanded(child: _buildTimeBlock(context, "RESUME DATE", task.resumeDate)),
                ],
              ),
            ),

            // Footer Action Buttons
            if (task.status?.codeValue?.toLowerCase() != 'completed') ...[
              const SizedBox(height: 12),
              const Divider(height: 1, thickness: 0.5),
              const SizedBox(height: 10),
              _buildActionButtons(context, task),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, MechanicTask task) {
    final status = task.status?.codeValue?.toLowerCase();

    if (status == 'pending') {
      return _actionButton("Start Task", Icons.play_arrow, () {
        TaskActionDialog.show(
          context,
          id: task.id,
          title: "Start Task",
          showDateTime: true,
          onSubmit: controller.handleStart,
        );
      });
    }

    if (status == 'started' || status == 'resumed') {
      return Row(
        children: [
          Expanded(
            child: _actionButton("End Task", Icons.stop, () {
              TaskActionDialog.show(
                context,
                id: task.id,
                title: "End Task",
                showDateTime: true,
                onSubmit: controller.handleEnd,
              );
            }),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _actionButton("Hold", Icons.pause, () {
              TaskActionDialog.show(
                context,
                id: task.id,
                title: "Hold Task",
                showDateTime: false,
                onSubmit: controller.handleHold,
              );
            }),
          ),
        ],
      );
    }

    if (status == 'hold' || status == 'onhold') {
      return Row(
        children: [
          Expanded(
            child: _actionButton("End Task", Icons.stop, () {
              TaskActionDialog.show(
                context,
                id: task.id,
                title: "End Task",
                showDateTime: true,
                onSubmit: controller.handleEnd,
              );
            }),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _actionButton("Resume", Icons.play_arrow_outlined, () {
              TaskActionDialog.show(
                context,
                id: task.id,
                title: "Resume Task",
                showDateTime: false,
                onSubmit: controller.handleResume,
              );
            }),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  void _showAudioDetailsDialog(BuildContext context, MechanicTask task) {
    showCommonFormDialog(
      context: context,
      title: 'Job Sheet Details',
      barrierDismissible: true,
      showFooter: false,
      onClose: () => controller.stopAudio(),
      children: [
        Obx(() {
          if (controller.isLoadingAudioDetails.value) {
            return const SizedBox(
              height: 150,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final hasInstruction = controller.instructionAudioPath.value.isNotEmpty;
          final hasComplaint = controller.driverComplaintAudioPath.value.isNotEmpty;

          if (!hasInstruction && !hasComplaint) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No audio notes available for this task.',
                  style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasInstruction) ...[
                _buildAudioSection(
                  context,
                  title: 'Instruction Audio',
                  audioPath: controller.instructionAudioPath.value,
                ),
                const SizedBox(height: 20),
              ],
              if (hasComplaint) ...[
                _buildAudioSection(
                  context,
                  title: 'Driver Complaint Audio',
                  audioPath: controller.driverComplaintAudioPath.value,
                ),
                const SizedBox(height: 12),
              ],
            ],
          );
        }),
      ],
    ).then((_) {
      controller.stopAudio();
    });
  }

  Widget _buildAudioSection(BuildContext context, {required String title, required String audioPath}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: TextStyle(
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Obx(() {
          final isCurrent = controller.currentlyPlayingPath.value == audioPath;
          return CommonAudioPlayer(
            path: audioPath,
            isPlaying: isCurrent && controller.audioPlayerState.value == PlayerState.playing,
            duration: isCurrent ? controller.audioDuration.value : Duration.zero,
            position: isCurrent ? controller.audioPosition.value : Duration.zero,
            onPlayPause: (path) => controller.playAudio(path),
            onSeek: (newPos) => controller.seekAudio(newPos),
          );
        }),
      ],
    );
  }

  Widget _actionButton(String label, IconData icon, VoidCallback onTap) {
    return CustomButton(
      text: label,
      icon: icon,
      onPressed: onTap,
      height: 44,
    );
  }

  Widget _verticalDivider(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return VerticalDivider(
      width: 1,
      thickness: 0.5,
      color: isDark ? Colors.white24 : Colors.black.withValues(alpha: 0.08),
    );
  }

  Widget _buildTimeBlock(BuildContext context, String label, String? dateStr) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasData = dateStr != null && dateStr.isNotEmpty && dateStr != '--';
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: TextStyle(
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          hasData ? _formatDate(dateStr) : '—',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          hasData ? _formatTime(dateStr) : '—',
          style: TextStyle(
            fontSize: 10,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }



  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '--';
    try {
      DateTime dt = DateTime.parse(dateStr).toLocal();
      return DateFormat('dd MMM yy').format(dt);
    } catch (_) {
      return dateStr;
    }
  }

  String _formatTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '--';
    try {
      DateTime dt = DateTime.parse(dateStr).toLocal();
      return DateFormat('hh:mm a').format(dt);
    } catch (_) {
      return '--';
    }
  }
}
