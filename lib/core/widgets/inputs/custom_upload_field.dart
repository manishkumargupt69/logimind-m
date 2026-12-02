import 'dart:io';
import 'package:flutter/material.dart';

class CustomUploadField extends StatelessWidget {
  final String label;
  final List<File> files;
  final VoidCallback onTap;
  final ValueChanged<int> onRemove;
  final bool isRequired;

  const CustomUploadField({
    super.key,
    required this.label,
    required this.files,
    required this.onTap,
    required this.onRemove,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cleanLabel = label.replaceAll('*', '').trim().toUpperCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                RichText(
                  text: TextSpan(
                    text: cleanLabel,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                      letterSpacing: 1.1,
                      color: theme.colorScheme.primary,
                    ),
                    children: [
                      if (isRequired)
                        TextSpan(
                          text: ' *',
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    files.isEmpty ? 'Select files to upload' : '${files.length} files selected',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: files.isEmpty ? Colors.grey.shade400 : const Color(0xFF1E293B),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.cloud_upload_outlined,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
        if (files.isNotEmpty) ...[
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(8),
              itemCount: files.length,
              separatorBuilder: (context, index) =>
              const Divider(height: 12, color: Color(0xFFF3F4F6)),
              itemBuilder: (context, idx) {
                final file = files[idx];
                final name = file.path.split('/').last.split('\\').last;

                int size = 0;
                bool exists = false;
                try {
                  exists = file.existsSync();
                  if (exists) {
                    size = file.lengthSync();
                  }
                } catch (e) {
                  // Fallback if filesystem check fails
                }

                final sizeStr = exists
                    ? '${(size / 1024).toStringAsFixed(1)} KB'
                    : 'Attachment';

                return Row(
                  children: [
                    // Preview thumbnail
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1EEFA),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: file.path.startsWith('http')
                            ? Image.network(
                          file.path,
                          fit: BoxFit.cover,
                          errorBuilder: (c, o, s) => const Icon(
                            Icons.insert_drive_file_outlined,
                            color: Colors.grey,
                            size: 20,
                          ),
                        )
                            : (exists
                            ? Image.file(
                          file,
                          fit: BoxFit.cover,
                          errorBuilder: (c, o, s) => const Icon(
                            Icons.insert_drive_file_outlined,
                            color: Colors.grey,
                            size: 20,
                          ),
                        )
                            : const Icon(
                          Icons.insert_drive_file_outlined,
                          color: Colors.grey,
                          size: 20,
                        )),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            sizeStr,
                            style: const TextStyle(
                              fontSize: 9,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.grey,
                        size: 18,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => onRemove(idx),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}