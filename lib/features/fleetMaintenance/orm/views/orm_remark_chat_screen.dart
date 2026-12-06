import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/orm_remark_chat_controller.dart';

class OrmRemarkChatScreen extends StatelessWidget {
  final String ormId;
  final String ormNumber;
  final String vehicleNumber;

  const OrmRemarkChatScreen({
    super.key,
    required this.ormId,
    required this.ormNumber,
    required this.vehicleNumber,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      OrmRemarkChatController(
        ormId: ormId,
        ormNumber: ormNumber,
        vehicleNumber: vehicleNumber,
      ),
      tag: ormId,
    );

    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    const outgoingBubbleColor = Color(0xFFE3EDFF); // App primary light blue tint
    const outgoingBorderColor = Color(0xFFBFDBFE);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // App clean light background
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.8,
        iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'orm.remarksAndHistory'.tr,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '#$ormNumber • $vehicleNumber',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'common.refresh'.tr,
            onPressed: () => controller.fetchRemarks(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // 1. Message History List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.remarks.isEmpty) {
                return Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                  ),
                );
              }

              if (controller.remarks.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.08),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.forum_outlined,
                            size: 34,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'orm.noRemarksYet'.tr,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'orm.sendRemarkDesc'.tr,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.grey.shade600,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return RefreshIndicator(
                color: primaryColor,
                onRefresh: () => controller.fetchRemarks(),
                child: ListView.builder(
                  controller: controller.scrollCtrl,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  itemCount: controller.remarks.length,
                  itemBuilder: (context, index) {
                    final item = controller.remarks[index];
                    final isSelf = controller.isSelfMessage(item);

                    final showDateHeader = index == 0 ||
                        !_isSameDay(
                          controller.remarks[index - 1].createdAt,
                          item.createdAt,
                        );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (showDateHeader) _buildDateHeader(item.createdAt),
                        _buildMessageBubble(
                          context,
                          controller,
                          item,
                          isSelf,
                          primaryColor,
                          outgoingBubbleColor,
                          outgoingBorderColor,
                        ),
                        const SizedBox(height: 4),
                      ],
                    );
                  },
                ),
              );
            }),
          ),

          // 2. Selected Files Preview Strip
          Obx(() {
            if (controller.selectedFiles.isEmpty) {
              return const SizedBox.shrink();
            }
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Colors.grey.shade300, width: 0.6),
                ),
              ),
              child: SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.selectedFiles.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final file = controller.selectedFiles[i];
                    final name = file.path.split(RegExp(r'[/\\]')).last;
                    final isImg = _isLocalImage(file.path);

                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isImg)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Image.file(
                                file,
                                width: 32,
                                height: 32,
                                fit: BoxFit.cover,
                              ),
                            )
                          else
                            Icon(Icons.insert_drive_file_rounded,
                                size: 22, color: primaryColor),
                          const SizedBox(width: 6),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 130),
                            child: Text(
                              name,
                              style: const TextStyle(
                                  fontSize: 11.5, fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          InkWell(
                            onTap: () => controller.removeSelectedFile(i),
                            child: const Padding(
                              padding: EdgeInsets.all(2),
                              child: Icon(Icons.close,
                                  size: 16, color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            );
          }),

          // 3. Bottom Input Bar
          _buildInputBar(context, controller, primaryColor),
        ],
      ),
    );
  }

  // --- Date Header ---

  Widget _buildDateHeader(String rawDate) {
    String label = 'Today';
    try {
      final normalized = rawDate.contains(' ') && !rawDate.contains('T')
          ? rawDate.replaceFirst(' ', 'T')
          : rawDate;
      final dt = DateTime.tryParse(normalized);
      if (dt != null) {
        final now = DateTime.now();
        if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
          label = 'Today';
        } else if (dt.year == now.year &&
            dt.month == now.month &&
            dt.day == now.day - 1) {
          label = 'Yesterday';
        } else {
          label = DateFormat('dd MMM yyyy').format(dt);
        }
      }
    } catch (_) {}

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(7.5),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  // --- Message Bubble Router ---

  Widget _buildMessageBubble(
    BuildContext context,
    OrmRemarkChatController controller,
    OrmRemarkItem item,
    bool isSelf,
    Color primaryColor,
    Color outgoingBubbleColor,
    Color outgoingBorderColor,
  ) {
    final senderName = item.createdBy?.trim().isNotEmpty == true
        ? item.createdBy!.trim()
        : 'User';
    final role = item.createdByRole?.trim() ?? '';
    final timeStr = _formatTime(item.createdAt);
    final isPlaceholder = item.isPlaceholderRemark;
    final shouldShowRemark = item.remark.trim().isNotEmpty && !isPlaceholder;
    final isVoiceNote = item.isVoiceNote;

    // Check for audio attachment
    OrmRemarkAttachment? audioAtt;
    for (final a in item.attachments) {
      if (a.isAudio) {
        audioAtt = a;
        break;
      }
    }
    audioAtt ??= (isVoiceNote && item.attachments.isNotEmpty)
        ? item.attachments.first
        : null;

    // Voice Note Bubble
    if (isVoiceNote && (audioAtt != null || isPlaceholder)) {
      return _buildVoiceNoteBubble(
        context,
        controller,
        item,
        audioAtt,
        isSelf,
        senderName,
        role,
        timeStr,
        primaryColor,
        outgoingBubbleColor,
        outgoingBorderColor,
        shouldShowRemark ? item.remark : null,
      );
    }

    // Attachments (Images / Documents)
    if (item.attachments.isNotEmpty) {
      return Column(
        crossAxisAlignment:
            isSelf ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          for (final att in item.attachments)
            if (att.isImage)
              _buildImageAttachmentBubble(
                context,
                controller,
                item,
                att,
                isSelf,
                senderName,
                role,
                timeStr,
                primaryColor,
                outgoingBubbleColor,
                outgoingBorderColor,
                shouldShowRemark ? item.remark : null,
              )
            else
              _buildDocumentAttachmentBubble(
                context,
                controller,
                item,
                att,
                isSelf,
                senderName,
                role,
                timeStr,
                primaryColor,
                outgoingBubbleColor,
                outgoingBorderColor,
                shouldShowRemark ? item.remark : null,
              ),
        ],
      );
    }

    // Standard Text Message Bubble
    return _buildTextMessageBubble(
      context,
      item,
      isSelf,
      senderName,
      role,
      timeStr,
      primaryColor,
      outgoingBubbleColor,
      outgoingBorderColor,
    );
  }

  // --- Voice Note Bubble ---

  Widget _buildVoiceNoteBubble(
    BuildContext context,
    OrmRemarkChatController controller,
    OrmRemarkItem item,
    OrmRemarkAttachment? att,
    bool isSelf,
    String senderName,
    String role,
    String timeStr,
    Color primaryColor,
    Color outgoingBubbleColor,
    Color outgoingBorderColor,
    String? captionText,
  ) {
    final hasLocal = att != null &&
        att.localFilePath != null &&
        att.localFilePath!.isNotEmpty &&
        File(att.localFilePath!).existsSync();
    final String source = att != null
        ? (hasLocal ? att.localFilePath! : att.effectiveUrl)
        : '';

    return Align(
      alignment: isSelf ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth:
              (MediaQuery.of(context).size.width * 0.82).clamp(260.0, 310.0),
        ),
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelf ? outgoingBubbleColor : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(isSelf ? 12 : 3),
            topRight: Radius.circular(isSelf ? 3 : 12),
            bottomLeft: const Radius.circular(12),
            bottomRight: const Radius.circular(12),
          ),
          border: Border.all(
            color: isSelf ? outgoingBorderColor : const Color(0xFFE2E8F0),
            width: 0.8,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 1.5,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              isSelf ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Sender info for incoming
            if (!isSelf) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    senderName,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: primaryColor,
                    ),
                  ),
                  if (role.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                            color: const Color(0xFFBFDBFE), width: 0.8),
                      ),
                      child: Text(
                        role,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: primaryColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
            ],

            // Audio Player Controls & Waveform
            Obx(() {
              final isCurrent = source.isNotEmpty &&
                  controller.currentlyPlayingSource.value == source;
              final isPlaying = isCurrent &&
                  controller.audioPlayerState.value == PlayerState.playing;

              final Duration position =
                  isCurrent ? controller.audioPosition.value : Duration.zero;
              final Duration totalDuration = isCurrent &&
                      controller.audioDuration.value.inMilliseconds > 0
                  ? controller.audioDuration.value
                  : (controller.getDurationForSource(source) ?? Duration.zero);

              if (isSelf) {
                // Outgoing Voice Note: Avatar on left, Play button, Waveform
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildAvatarWithMic(
                      name: 'You',
                      isSelf: true,
                      primaryColor: primaryColor,
                      outgoingBubbleColor: outgoingBubbleColor,
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: source.isEmpty
                          ? null
                          : () => controller.togglePlayAudio(source,
                              isLocal: hasLocal),
                      borderRadius: BorderRadius.circular(24),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 32,
                          color: primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildWaveformScrubber(
                            context,
                            controller,
                            source,
                            position,
                            totalDuration,
                            isPlaying,
                            isSelf: true,
                            primaryColor: primaryColor,
                          ),
                          const SizedBox(height: 3),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatVoiceDuration(
                                    position, totalDuration, isPlaying),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF64748B),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    timeStr,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  Icon(
                                    Icons.done_all_rounded,
                                    size: 15,
                                    color: primaryColor,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              } else {
                // Incoming Voice Note: Play button on left, Waveform in middle, Avatar on right
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: source.isEmpty
                          ? null
                          : () => controller.togglePlayAudio(source,
                              isLocal: hasLocal),
                      borderRadius: BorderRadius.circular(24),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 32,
                          color: primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildWaveformScrubber(
                            context,
                            controller,
                            source,
                            position,
                            totalDuration,
                            isPlaying,
                            isSelf: false,
                            primaryColor: primaryColor,
                          ),
                          const SizedBox(height: 3),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatVoiceDuration(
                                    position, totalDuration, isPlaying),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF64748B),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                timeStr,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildAvatarWithMic(
                      name: senderName,
                      isSelf: false,
                      primaryColor: primaryColor,
                      outgoingBubbleColor: outgoingBubbleColor,
                    ),
                  ],
                );
              }
            }),

            // Optional text caption
            if (captionText != null && captionText.isNotEmpty) ...[
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  captionText,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // --- Text Message Bubble ---

  Widget _buildTextMessageBubble(
    BuildContext context,
    OrmRemarkItem item,
    bool isSelf,
    String senderName,
    String role,
    String timeStr,
    Color primaryColor,
    Color outgoingBubbleColor,
    Color outgoingBorderColor,
  ) {
    return Align(
      alignment: isSelf ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.only(left: 10, right: 10, top: 7, bottom: 6),
        decoration: BoxDecoration(
          color: isSelf ? outgoingBubbleColor : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(isSelf ? 12 : 3),
            topRight: Radius.circular(isSelf ? 3 : 12),
            bottomLeft: const Radius.circular(12),
            bottomRight: const Radius.circular(12),
          ),
          border: Border.all(
            color: isSelf ? outgoingBorderColor : const Color(0xFFE2E8F0),
            width: 0.8,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 1.5,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              isSelf ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Sender name on incoming
            if (!isSelf) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    senderName,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: primaryColor,
                    ),
                  ),
                  if (role.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                            color: const Color(0xFFBFDBFE), width: 0.8),
                      ),
                      child: Text(
                        role,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: primaryColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 3),
            ],

            // Message Body
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                item.remark,
                style: const TextStyle(
                  fontSize: 14.2,
                  color: Color(0xFF0F172A),
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(height: 2),

            // Timestamp + Double Check
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  timeStr,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFF64748B),
                  ),
                ),
                if (isSelf) ...[
                  const SizedBox(width: 3),
                  Icon(
                    Icons.done_all_rounded,
                    size: 15,
                    color: primaryColor,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- Document Attachment Bubble ---

  Widget _buildDocumentAttachmentBubble(
    BuildContext context,
    OrmRemarkChatController controller,
    OrmRemarkItem item,
    OrmRemarkAttachment att,
    bool isSelf,
    String senderName,
    String role,
    String timeStr,
    Color primaryColor,
    Color outgoingBubbleColor,
    Color outgoingBorderColor,
    String? captionText,
  ) {
    final docType = att.documentType ?? 'Document';
    final docNumber = att.documentNumber ?? '';
    final subtitle = att.displaySubtitle;
    final filename = att.effectiveUrl.isNotEmpty
        ? att.effectiveUrl.split('/').last.split('?').first
        : (att.localFilePath != null
            ? att.localFilePath!.split(Platform.pathSeparator).last
            : 'File');

    return Align(
      alignment: isSelf ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: isSelf ? outgoingBubbleColor : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(isSelf ? 12 : 3),
            topRight: Radius.circular(isSelf ? 3 : 12),
            bottomLeft: const Radius.circular(12),
            bottomRight: const Radius.circular(12),
          ),
          border: Border.all(
            color: isSelf ? outgoingBorderColor : const Color(0xFFE2E8F0),
            width: 0.8,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 1.5,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              isSelf ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isSelf) ...[
              Padding(
                padding: const EdgeInsets.only(left: 4, top: 2, bottom: 4),
                child: Text(
                  senderName,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isSelf
                    ? const Color(0xFFD6E4FF)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 42,
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.insert_drive_file_rounded,
                        color: primaryColor,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          docNumber.isNotEmpty ? docNumber : filename,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F172A),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle.isNotEmpty ? subtitle : docType,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.arrow_circle_down_rounded,
                    color: primaryColor,
                    size: 24,
                  ),
                ],
              ),
            ),
            if (captionText != null && captionText.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(left: 4, top: 5, right: 4),
                child: Text(
                  captionText,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.only(right: 4, bottom: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    timeStr,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  if (isSelf) ...[
                    const SizedBox(width: 3),
                    Icon(
                      Icons.done_all_rounded,
                      size: 15,
                      color: primaryColor,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Image Attachment Bubble ---

  Widget _buildImageAttachmentBubble(
    BuildContext context,
    OrmRemarkChatController controller,
    OrmRemarkItem item,
    OrmRemarkAttachment att,
    bool isSelf,
    String senderName,
    String role,
    String timeStr,
    Color primaryColor,
    Color outgoingBubbleColor,
    Color outgoingBorderColor,
    String? captionText,
  ) {
    final url = att.effectiveUrl;
    final localPath = att.localFilePath;
    final docType = att.documentType ?? 'Photo';
    final hasLocal = localPath != null &&
        localPath.isNotEmpty &&
        File(localPath).existsSync();

    return Align(
      alignment: isSelf ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isSelf ? outgoingBubbleColor : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(isSelf ? 12 : 3),
            topRight: Radius.circular(isSelf ? 3 : 12),
            bottomLeft: const Radius.circular(12),
            bottomRight: const Radius.circular(12),
          ),
          border: Border.all(
            color: isSelf ? outgoingBorderColor : const Color(0xFFE2E8F0),
            width: 0.8,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 1.5,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              isSelf ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isSelf) ...[
              Padding(
                padding: const EdgeInsets.only(left: 6, top: 4, bottom: 4),
                child: Text(
                  senderName,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
            GestureDetector(
              onTap: () {
                if (hasLocal) {
                  _showImageDialog(
                    context,
                    path: localPath,
                    title: docType,
                    isLocal: true,
                  );
                } else if (url.isNotEmpty) {
                  _showImageDialog(
                    context,
                    path: url,
                    title: docType,
                    isLocal: false,
                  );
                }
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  constraints: const BoxConstraints(
                    maxHeight: 240,
                    maxWidth: 260,
                    minWidth: 160,
                    minHeight: 120,
                  ),
                  color: Colors.grey.shade200,
                  child: hasLocal
                      ? Image.file(File(localPath), fit: BoxFit.cover)
                      : (url.isNotEmpty
                          ? Image.network(
                              url,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                return const Center(
                                  child: SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  ),
                                );
                              },
                              errorBuilder: (_, __, ___) => const Center(
                                child: Icon(Icons.broken_image,
                                    size: 32, color: Colors.grey),
                              ),
                            )
                          : const Center(
                              child: Icon(Icons.image,
                                  size: 32, color: Colors.grey),
                            )),
                ),
              ),
            ),
            if (captionText != null && captionText.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(left: 6, top: 4, right: 6),
                child: Text(
                  captionText,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.only(right: 4, bottom: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    timeStr,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  if (isSelf) ...[
                    const SizedBox(width: 3),
                    Icon(
                      Icons.done_all_rounded,
                      size: 15,
                      color: primaryColor,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Avatar with Mic Badge ---

  Widget _buildAvatarWithMic({
    required String name,
    required bool isSelf,
    required Color primaryColor,
    required Color outgoingBubbleColor,
  }) {
    final initial =
        name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'U';

    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor:
              isSelf ? primaryColor : const Color(0xFF0284C7),
          child: Text(
            initial,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        Positioned(
          right: -2,
          bottom: -2,
          child: Container(
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              color: isSelf ? outgoingBubbleColor : Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.mic_rounded,
              size: 13,
              color: primaryColor,
            ),
          ),
        ),
      ],
    );
  }

  // --- Audio Waveform Scrubber ---

  Widget _buildWaveformScrubber(
    BuildContext context,
    OrmRemarkChatController controller,
    String source,
    Duration position,
    Duration totalDuration,
    bool isPlaying, {
    required bool isSelf,
    required Color primaryColor,
  }) {
    final double maxMs = totalDuration.inMilliseconds > 0
        ? totalDuration.inMilliseconds.toDouble()
        : 1.0;
    final double currentMs =
        position.inMilliseconds.toDouble().clamp(0.0, maxMs);
    final double progress = totalDuration.inMilliseconds > 0
        ? (currentMs / maxMs).clamp(0.0, 1.0)
        : 0.0;

    final playedColor = primaryColor;
    final unplayedColor = isSelf
        ? primaryColor.withOpacity(0.3)
        : const Color(0xFF94A3B8).withOpacity(0.4);
    final thumbColor = primaryColor;

    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.maxWidth;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) {
            if (totalDuration.inMilliseconds > 0 && boxWidth > 0) {
              final fraction =
                  (details.localPosition.dx / boxWidth).clamp(0.0, 1.0);
              controller.seekAudio(
                source,
                Duration(
                    milliseconds:
                        (totalDuration.inMilliseconds * fraction).toInt()),
              );
            }
          },
          onHorizontalDragUpdate: (details) {
            if (totalDuration.inMilliseconds > 0 && boxWidth > 0) {
              final fraction =
                  (details.localPosition.dx / boxWidth).clamp(0.0, 1.0);
              controller.seekAudio(
                source,
                Duration(
                    milliseconds:
                        (totalDuration.inMilliseconds * fraction).toInt()),
              );
            }
          },
          child: SizedBox(
            height: 24,
            width: double.infinity,
            child: CustomPaint(
              painter: _AppWaveformPainter(
                progress: progress,
                playedColor: playedColor,
                unplayedColor: unplayedColor,
                thumbColor: thumbColor,
              ),
            ),
          ),
        );
      },
    );
  }

  // --- Bottom Input Bar ---

  Widget _buildInputBar(
    BuildContext context,
    OrmRemarkChatController controller,
    Color primaryColor,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200, width: 0.8),
        ),
      ),
      padding: EdgeInsets.only(
        left: 8,
        right: 8,
        top: 6,
        bottom: MediaQuery.of(context).padding.bottom + 6,
      ),
      child: Obx(() {
        // Voice recording state
        if (controller.isRecording.value) {
          final secs = controller.recordingSeconds.value;
          const waveHeights = <double>[
            10, 18, 12, 22, 14, 8, 20, 16, 10, 22, 14, 18, 10, 16, 12, 20
          ];

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFFECACA)),
            ),
            child: Row(
              children: [
                // Pulsing red dot
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: secs.isEven
                        ? const Color(0xFFDC2626)
                        : const Color(0xFFF87171),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatRecordingTimer(secs),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFDC2626),
                  ),
                ),
                const SizedBox(width: 12),
                // Animated waveform bars
                Expanded(
                  child: SizedBox(
                    height: 24,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(waveHeights.length, (i) {
                        final shift = (secs + i) % waveHeights.length;
                        final h = waveHeights[shift];
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: 3,
                          height: h,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF87171),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Cancel recording button
                InkWell(
                  onTap: () => controller.cancelRecording(),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFEE2E2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: Color(0xFFDC2626),
                      size: 19,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Send recording button
                InkWell(
                  onTap: () => controller.stopAndSendRecording(),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final sending = controller.isSending.value;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // White rounded text capsule
            Expanded(
              child: Container(
                constraints: const BoxConstraints(maxHeight: 120),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Attachment Button
                    IconButton(
                      icon: Icon(
                        Icons.attach_file_rounded,
                        color: primaryColor,
                        size: 24,
                      ),
                      tooltip: 'orm.attachDocOrPhoto'.tr,
                      onPressed: sending
                          ? null
                          : () => _showAttachmentPickerSheet(
                              context, controller),
                    ),
                    // Text Field
                    Expanded(
                      child: TextField(
                        controller: controller.messageCtrl,
                        minLines: 1,
                        maxLines: 4,
                        textCapitalization: TextCapitalization.sentences,
                        style: const TextStyle(
                          fontSize: 14.5,
                          color: Color(0xFF0F172A),
                        ),
                        decoration: InputDecoration(
                          hintText: 'orm.typeRemarkHint'.tr,
                          hintStyle: const TextStyle(
                            fontSize: 14.5,
                            color: Color(0xFF94A3B8),
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    // Camera quick button
                    IconButton(
                      icon: Icon(
                        Icons.camera_alt_rounded,
                        color: primaryColor,
                        size: 22,
                      ),
                      tooltip: 'orm.takePhoto'.tr,
                      onPressed: sending
                          ? null
                          : () => controller.pickFromCamera(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),

            // Floating Action Circle (Mic or Send)
            AnimatedBuilder(
              animation: controller.messageCtrl,
              builder: (context, _) {
                final hasText =
                    controller.messageCtrl.text.trim().isNotEmpty ||
                        controller.selectedFiles.isNotEmpty;

                return InkWell(
                  onTap: sending
                      ? null
                      : () {
                          if (hasText) {
                            controller.sendRemark();
                          } else {
                            controller.startRecording();
                          }
                        },
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: primaryColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withOpacity(0.25),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: sending
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Icon(
                              hasText
                                  ? Icons.send_rounded
                                  : Icons.mic_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                    ),
                  ),
                );
              },
            ),
          ],
        );
      }),
    );
  }

  // --- Attachment Picker Bottom Sheet ---

  void _showAttachmentPickerSheet(
    BuildContext context,
    OrmRemarkChatController controller,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'orm.attachDocOrPhoto'.tr,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildPickerItem(
                      icon: Icons.camera_alt_rounded,
                      color: const Color(0xFF0284C7),
                      label: 'orm.camera'.tr,
                      onTap: () {
                        Navigator.pop(ctx);
                        controller.pickFromCamera();
                      },
                    ),
                    _buildPickerItem(
                      icon: Icons.photo_library_rounded,
                      color: const Color(0xFF16A34A),
                      label: 'orm.gallery'.tr,
                      onTap: () {
                        Navigator.pop(ctx);
                        controller.pickFromGallery();
                      },
                    ),
                    _buildPickerItem(
                      icon: Icons.upload_file_rounded,
                      color: const Color(0xFF9333EA),
                      label: 'orm.document'.tr,
                      onTap: () {
                        Navigator.pop(ctx);
                        controller.pickDocument();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPickerItem({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Column(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Unified Image Preview Dialog ---

  void _showImageDialog(
    BuildContext context, {
    required String path,
    required String title,
    required bool isLocal,
  }) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) {
        return Dialog(
          insetPadding: const EdgeInsets.all(12),
          backgroundColor: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 28),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: InteractiveViewer(
                  maxScale: 4.0,
                  child: isLocal
                      ? Image.file(
                          File(path),
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            padding: const EdgeInsets.all(24),
                            color: Colors.white,
                            child: const Text('Failed to load local image'),
                          ),
                        )
                      : Image.network(
                          path,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            padding: const EdgeInsets.all(24),
                            color: Colors.white,
                            child: const Text('Failed to load image'),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Helpers ---

  String _formatVoiceDuration(
      Duration position, Duration totalDuration, bool isPlaying) {
    if (isPlaying || position.inMilliseconds > 0) {
      return _formatDurationShort(position);
    }
    if (totalDuration.inMilliseconds > 0) {
      return _formatDurationShort(totalDuration);
    }
    return '--:--';
  }

  String _formatDurationShort(Duration d) {
    final mins = d.inMinutes;
    final secs = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  String _formatRecordingTimer(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  bool _isSameDay(String rawA, String rawB) {
    try {
      final dtA = DateTime.tryParse(rawA.replaceFirst(' ', 'T'));
      final dtB = DateTime.tryParse(rawB.replaceFirst(' ', 'T'));
      if (dtA != null && dtB != null) {
        return dtA.year == dtB.year &&
            dtA.month == dtB.month &&
            dtA.day == dtB.day;
      }
    } catch (_) {}
    return false;
  }

  String _formatTime(String raw) {
    if (raw.isEmpty) return '';
    try {
      final normalized = raw.contains(' ') && !raw.contains('T')
          ? raw.replaceFirst(' ', 'T')
          : raw;
      final dt = DateTime.tryParse(normalized);
      if (dt != null) {
        return DateFormat('HH:mm').format(dt);
      }
    } catch (_) {}
    return raw;
  }

  bool _isLocalImage(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.gif');
  }
}

// --- Waveform Custom Painter ---

class _AppWaveformPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0
  final Color playedColor;
  final Color unplayedColor;
  final Color thumbColor;

  _AppWaveformPainter({
    required this.progress,
    required this.playedColor,
    required this.unplayedColor,
    required this.thumbColor,
  });

  static const List<double> _waveformHeights = [
    7, 12, 18, 10, 16, 22, 14, 8, 20, 16, 11, 24, 18, 13, 20, 15,
    9, 22, 18, 12, 24, 16, 10, 14, 18, 22, 16, 12, 8, 14, 19, 13, 7
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final barCount = _waveformHeights.length;
    const barWidth = 2.4;
    final totalBarWidth = barCount * barWidth;
    final spacing = (size.width - totalBarWidth) / (barCount - 1);

    final playedPaint = Paint()
      ..color = playedColor
      ..style = PaintingStyle.fill;

    final unplayedPaint = Paint()
      ..color = unplayedColor
      ..style = PaintingStyle.fill;

    final centerY = size.height / 2;

    for (int i = 0; i < barCount; i++) {
      final x = i * (barWidth + spacing);
      final barFraction = i / (barCount - 1);
      final h = (_waveformHeights[i] / 24.0) * size.height;
      final top = centerY - (h / 2);
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, top, barWidth, h),
        const Radius.circular(1.5),
      );

      if (barFraction <= progress) {
        canvas.drawRRect(rrect, playedPaint);
      } else {
        canvas.drawRRect(rrect, unplayedPaint);
      }
    }

    // Scrubber Circle Thumb
    final thumbX = (progress * size.width).clamp(4.0, size.width - 4.0);
    final thumbPaint = Paint()..color = thumbColor;
    canvas.drawCircle(Offset(thumbX, centerY), 4.5, thumbPaint);
  }

  @override
  bool shouldRepaint(covariant _AppWaveformPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.playedColor != playedColor ||
        oldDelegate.unplayedColor != unplayedColor ||
        oldDelegate.thumbColor != thumbColor;
  }
}
