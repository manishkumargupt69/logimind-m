import 'dart:io';
import 'package:flutter/material.dart';
import '../dialogs/image_preview_dialog.dart';

/// Represents an already-saved remote attachment displayed in [CustomUploadField].
class UploadAttachmentItem {
  final String url;
  final String title;
  final String? subtitle;
  final String statusText;

  const UploadAttachmentItem({
    required this.url,
    required this.title,
    this.subtitle,
    this.statusText = 'Saved document',
  });
}

class CustomUploadField extends StatelessWidget {
  final String label;
  final List<File> files;
  final VoidCallback onTap;
  final ValueChanged<int> onRemove;
  final bool isRequired;
  final String? subtitle;
  final bool isWarningSubtitle;
  final String uploadedFilesTitle;
  final List<UploadAttachmentItem> existingFiles;
  final ValueChanged<int>? onRemoveExisting;
  final bool isLoading;
  final String? helperText;

  const CustomUploadField({
    super.key,
    required this.label,
    required this.files,
    required this.onTap,
    required this.onRemove,
    this.isRequired = false,
    this.subtitle,
    this.isWarningSubtitle = false,
    this.uploadedFilesTitle = 'Uploaded Files',
    this.existingFiles = const [],
    this.onRemoveExisting,
    this.isLoading = false,
    this.helperText,
  });

  bool _isImagePath(String path) {
    final cleanPath = path.split('?').first.toLowerCase();
    return cleanPath.endsWith('.jpg') ||
        cleanPath.endsWith('.jpeg') ||
        cleanPath.endsWith('.png') ||
        cleanPath.endsWith('.webp') ||
        cleanPath.endsWith('.gif') ||
        path.toLowerCase().contains('image');
  }

  bool _isPdfPath(String path) {
    return path.split('?').first.toLowerCase().endsWith('.pdf');
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Widget _buildFileFallbackIcon(String path) {
    if (_isPdfPath(path)) {
      return Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Icon(
          Icons.picture_as_pdf,
          color: Colors.red,
          size: 24,
        ),
      );
    }
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Icon(
        Icons.insert_drive_file_outlined,
        color: Color(0xFF64748B),
        size: 22,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cleanLabel = label.replaceAll('*', '').trim();
    final showRequiredStar = isRequired || label.contains('*');
    final totalCount = existingFiles.length + files.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Upload Files Button Box (matches Upload POD popup)
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Color(0xFF2563EB),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, size: 16, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RichText(
                        text: TextSpan(
                          text: cleanLabel.isEmpty ? 'Upload Files' : cleanLabel,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                          children: [
                            if (showRequiredStar)
                              TextSpan(
                                text: ' *',
                                style: TextStyle(
                                  color: Colors.red.shade600,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        subtitle ?? 'Tap to choose camera or files',
                        style: TextStyle(
                          fontSize: 11,
                          color: isWarningSubtitle
                              ? Colors.red.shade400
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Existing & Uploaded Files Section
        if (isLoading) ...[
          const SizedBox(height: 16),
          const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ] else if (totalCount > 0) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                uploadedFilesTitle,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$totalCount file${totalCount > 1 ? 's' : ''}',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF475569),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Existing / Saved Attachments
          ...existingFiles.asMap().entries.map((entry) {
            final idx = entry.key;
            final item = entry.value;
            final url = item.url;
            final isImg = url.isNotEmpty && _isImagePath(url);
            final isNetwork = url.startsWith('http');
            final previewTitle = (item.subtitle != null && item.subtitle!.isNotEmpty)
                ? item.subtitle!
                : item.title;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: url.isNotEmpty && isImg
                        ? () => showImagePreviewDialog(context, url, previewTitle)
                        : null,
                    borderRadius: BorderRadius.circular(6),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: isImg
                          ? (isNetwork
                              ? Image.network(
                                  url,
                                  width: 44,
                                  height: 44,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    width: 44,
                                    height: 44,
                                    color: const Color(0xFFE2E8F0),
                                    child: const Icon(
                                      Icons.image_not_supported_outlined,
                                      size: 22,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                )
                              : Image.file(
                                  File(url),
                                  width: 44,
                                  height: 44,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      _buildFileFallbackIcon(url),
                                ))
                          : _buildFileFallbackIcon(url),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.folder_outlined,
                              size: 14,
                              color: Color(0xFF64748B),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                item.title.isNotEmpty ? item.title : 'Document',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E293B),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (item.subtitle != null &&
                                item.subtitle!.trim().isNotEmpty) ...[
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '(#${item.subtitle!.trim()})',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF64748B),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.statusText,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF10B981),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onRemoveExisting != null)
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: Colors.red,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      onPressed: () => onRemoveExisting!(idx),
                    ),
                ],
              ),
            );
          }),

          // Newly Selected Files
          ...files.asMap().entries.map((entry) {
            final idx = entry.key;
            final file = entry.value;
            final isNetwork = file.path.startsWith('http');
            final filename = file.path
                .split('?')
                .first
                .split('/')
                .last
                .split('\\')
                .last;
            final isImg = _isImagePath(file.path);

            int size = 0;
            bool exists = false;
            if (!isNetwork) {
              try {
                exists = file.existsSync();
                if (exists) {
                  size = file.lengthSync();
                }
              } catch (_) {}
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isNetwork
                    ? const Color(0xFFF8FAFC)
                    : const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isNetwork
                      ? const Color(0xFFE2E8F0)
                      : const Color(0xFFBBF7D0),
                ),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: isImg && (isNetwork || exists)
                        ? () => showImagePreviewDialog(context, file.path, filename)
                        : null,
                    borderRadius: BorderRadius.circular(6),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: isImg
                          ? (isNetwork
                              ? Image.network(
                                  file.path,
                                  width: 44,
                                  height: 44,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      _buildFileFallbackIcon(file.path),
                                )
                              : (exists
                                  ? Image.file(
                                      file,
                                      width: 44,
                                      height: 44,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) =>
                                          _buildFileFallbackIcon(file.path),
                                    )
                                  : _buildFileFallbackIcon(file.path)))
                          : _buildFileFallbackIcon(file.path),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          filename.isNotEmpty ? filename : 'Document',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isNetwork
                              ? 'Saved document'
                              : (exists ? _formatFileSize(size) : 'Attachment'),
                          style: TextStyle(
                            fontSize: isNetwork ? 10 : 11,
                            color: isNetwork
                                ? const Color(0xFF10B981)
                                : const Color(0xFF64748B),
                            fontWeight:
                                isNetwork ? FontWeight.w500 : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: Colors.red,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    onPressed: () => onRemove(idx),
                  ),
                ],
              ),
            );
          }),
        ],

        if (helperText != null && helperText!.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            helperText!,
            style: TextStyle(
              fontSize: 11,
              fontStyle: FontStyle.italic,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ],
    );
  }
}
