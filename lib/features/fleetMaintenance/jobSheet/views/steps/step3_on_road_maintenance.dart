import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/job_sheet_form_controller.dart';
import 'steps_shared_widgets.dart';

class Step3OnRoadMaintenance extends GetView<JobSheetFormController> {
  const Step3OnRoadMaintenance({super.key});

  Widget _buildInfoColContent(
      String title,
      String value, {
        CrossAxisAlignment align = CrossAxisAlignment.start,
      }) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
          maxLines: 1, // Forces to a single line with ...
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  void _showOrmDetailsDialog(BuildContext context, Map<String, dynamic> orm) {
    final ormId = orm['id']?.toString() ?? '';
    final ormNo = orm['ormNumber'] ?? orm['ormId'] ?? '';

    showDialog(
      context: context,
      builder: (context) {
        final colorScheme = Theme.of(context).colorScheme;

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: FutureBuilder<Map<String, dynamic>?>(
            future: controller.fetchOrmDetails(ormId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(
                  height: 300,
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (snapshot.hasError || snapshot.data == null) {
                return SizedBox(
                  height: 200,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 40),
                        const SizedBox(height: 12),
                        const Text('Failed to load ORM details.'),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final data = snapshot.data!;
              final parts = data['parts'] as List? ?? [];
              final attachments = data['attachments'] as List? ?? [];

              // Group attachments by category folder (documentType)
              final groupedAttachments = <String, List<dynamic>>{};
              for (var att in attachments) {
                final docType = att['documentType']?.toString() ?? 'Other';
                groupedAttachments.putIfAbsent(docType, () => []).add(att);
              }

              return Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.65,
                  maxWidth: MediaQuery.of(context).size.width * 0.95,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Premium Colored Title Bar
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '$ormNo',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => Navigator.of(context).pop(),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close, size: 16, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Parts List',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                            const SizedBox(height: 8),
                            if (parts.isEmpty)
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey.shade200),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Center(
                                  child: Text(
                                    'No parts requested for this ORM.',
                                    style: TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                ),
                              )
                            else
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: parts.length,
                                itemBuilder: (context, index) {
                                  final part = parts[index];
                                  final groupName = part['itemGroup']?['nameCode']?.toString() ?? '';
                                  final subGroupName = part['itemSubGroup']?['nameCode']?.toString() ?? '';
                                  final displaySubGroup = subGroupName.isNotEmpty ? subGroupName : groupName;
                                  final itemName = part['item']?['nameCode']?.toString() ?? '—';
                                  final qty = part['qty']?.toString() ?? '—';
                                  final returnRequired = part['oldPartsReturnRequired'] == true;

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.grey.shade200),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: colorScheme.primary.withOpacity(0.12),
                                            borderRadius: const BorderRadius.only(
                                              topLeft: Radius.circular(12),
                                              topRight: Radius.circular(12),
                                            ),
                                          ),
                                          width: double.infinity,
                                          child: Text(
                                            itemName,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                              color: colorScheme.primary,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: Column(
                                            children: [
                                              _buildPartRowInline('Item Sub Group:', displaySubGroup),
                                              const SizedBox(height: 8),
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Row(
                                                    children: [
                                                      const Text(
                                                        'Old Parts Return: ',
                                                        style: TextStyle(
                                                          fontSize: 11,
                                                          fontWeight: FontWeight.bold,
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                      Text(
                                                        returnRequired ? 'Required' : 'Not Required',
                                                        style: const TextStyle(
                                                          fontSize: 11,
                                                          fontWeight: FontWeight.bold,
                                                          color: Colors.black87,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      const Text(
                                                        'Qty: ',
                                                        style: TextStyle(
                                                          fontSize: 11,
                                                          fontWeight: FontWeight.bold,
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                      Text(
                                                        qty,
                                                        style: const TextStyle(
                                                          fontSize: 11,
                                                          fontWeight: FontWeight.bold,
                                                          color: Colors.black87,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),

                            const SizedBox(height: 20),

                            const Text(
                              'Uploaded Files',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                            const SizedBox(height: 8),
                            if (groupedAttachments.isEmpty)
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey.shade200),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Center(
                                  child: Text(
                                    'No uploaded files found for this ORM.',
                                    style: TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                ),
                              )
                            else
                              ...groupedAttachments.entries.map((entry) {
                                final folderName = entry.key;
                                final files = entry.value;

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  elevation: 0,
                                  color: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(color: Colors.grey.shade200),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 10,
                                        ),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFF1F3FB),
                                          borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(11),
                                            topRight: Radius.circular(11),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.folder_open,
                                                  size: 18,
                                                  color: Colors.blue,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  folderName,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 13,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.grey.shade200,
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                '${files.length} Files',
                                                style: const TextStyle(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black54,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      ListView.separated(
                                        shrinkWrap: true,
                                        physics: const NeverScrollableScrollPhysics(),
                                        padding: const EdgeInsets.all(12),
                                        itemCount: files.length,
                                        separatorBuilder: (context, index) =>
                                        const Divider(height: 16, color: Color(0xFFF3F4F6)),
                                        itemBuilder: (context, idx) {
                                          final file = files[idx];
                                          final imgUrl = file['signedUrl'] ?? file['attachmentUrl'] ?? '';
                                          final docNo = file['documentNumber'] ?? '—';
                                          final rawSize = file['fileSize'] ?? file['size'] ?? file['length'];
                                          int sizeVal = 0;
                                          if (rawSize != null) {
                                            if (rawSize is int) {
                                              sizeVal = rawSize;
                                            } else if (rawSize is double) {
                                              sizeVal = rawSize.toInt();
                                            } else {
                                              sizeVal = int.tryParse(rawSize.toString()) ?? 0;
                                            }
                                          }
                                          final sizeStr = '${(sizeVal / 1024).toStringAsFixed(1)} KB';

                                          final isImage = imgUrl.isNotEmpty;

                                          return GestureDetector(
                                            onTap: isImage
                                                ? () => showImagePreviewDialog(context, imgUrl, docNo)
                                                : null,
                                            behavior: HitTestBehavior.opaque,
                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 50,
                                                  height: 50,
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFFF1EEFA),
                                                    borderRadius: BorderRadius.circular(6),
                                                  ),
                                                  child: imgUrl.isNotEmpty
                                                      ? ClipRRect(
                                                    borderRadius: BorderRadius.circular(6),
                                                    child: Image.network(
                                                      imgUrl,
                                                      fit: BoxFit.cover,
                                                      errorBuilder: (c, o, s) =>
                                                      const Icon(
                                                        Icons.broken_image,
                                                        size: 20,
                                                      ),
                                                    ),
                                                  )
                                                      : Icon(
                                                    Icons.insert_drive_file_outlined,
                                                    color: colorScheme.primary,
                                                    size: 24,
                                                  ),
                                                ),
                                                const SizedBox(width: 12),

                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        docNo,
                                                        style: const TextStyle(
                                                          fontWeight: FontWeight.w600,
                                                          fontSize: 12,
                                                          color: Colors.black87,
                                                        ),
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        sizeStr,
                                                        style: const TextStyle(
                                                          fontSize: 10,
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                );
                              }),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildPartRowInline(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildPartDetailCol(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildPopupDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value.toString(),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          const Divider(height: 12),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
              child: Obx(() {
                if (controller.isLoadingOrms.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.orms.isEmpty) {
                  return const Center(
                        child: Text(
                          'No ORM history records found for this vehicle.',
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                  );
                }
                return ListView.separated(
                  itemCount: controller.orms.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, idx) {
                    final orm = controller.orms[idx];
                    final isVerified =
                        (orm['status'] is Map && orm['status']['codeValue'] == 'Verified') ||
                            orm['ormStatus'] == 'Verified' ||
                            (orm['verifiedDate'] != null && orm['verifiedDate'].toString().isNotEmpty);

                    final dateRaw = orm['ormDate'] ?? orm['createdAt'] ?? '';
                    String dateText = '—';
                    if (dateRaw.toString().isNotEmpty) {
                      final parsed = DateTime.tryParse(dateRaw.toString());
                      if (parsed != null) {
                        dateText = DateFormat('dd/MM/yyyy HH:mm').format(parsed);
                      }
                    }

                    final rawNumber = orm['ormNumber'] ?? orm['ormId'] ?? '';
                    final displayTextNum = rawNumber.toString().startsWith('ORM')
                        ? rawNumber.toString()
                        : 'ORM$rawNumber';

                    final rawStatus = orm['status'] is Map
                        ? (orm['status']['codeValue']?.toString() ?? 'Approved')
                        : (orm['ormStatus']?.toString() ?? orm['status']?.toString() ?? 'Approved');

                    final statusUpper = rawStatus.toUpperCase();
                    Color badgeBgColor = Colors.grey.shade100;
                    Color badgeTextColor = Colors.grey.shade700;

                    if (statusUpper == 'APPROVED' || statusUpper == 'VERIFIED') {
                      badgeBgColor = const Color(0xFFDCFCE7);
                      badgeTextColor = const Color(0xFF166534);
                    } else if (statusUpper == 'PENDING' || statusUpper == 'DRAFT') {
                      badgeBgColor = const Color(0xFFFEF9C3);
                      badgeTextColor = const Color(0xFF854D0E);
                    } else if (statusUpper == 'REJECTED' || statusUpper == 'CANCELLED') {
                      badgeBgColor = const Color(0xFFFEE2E2);
                      badgeTextColor = const Color(0xFF991B1B);
                    }

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x40091E42),
                            blurRadius: 8,
                            spreadRadius: -2,
                            offset: Offset(0, 4),
                          ),
                          BoxShadow(
                            color: Color(0x14091E42),
                            blurRadius: 0,
                            spreadRadius: 1,
                            offset: Offset(0, 0),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: const BoxDecoration(
                              color: Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(16),
                                topRight: Radius.circular(16),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        displayTextNum,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: colorScheme.primary,
                                          fontSize: 14,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            dateText,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey.shade600,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: badgeBgColor,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              statusUpper,
                                              style: TextStyle(
                                                color: badgeTextColor,
                                                fontSize: 8.5,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isVerified)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.green.withOpacity(0.12),
                                          borderRadius: BorderRadius.circular(4),
                                          border: Border.all(
                                            color: Colors.green.withOpacity(0.5),
                                          ),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.check_circle_outline,
                                              size: 14,
                                              color: Colors.green,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              'Verified',
                                              style: TextStyle(
                                                color: Colors.green,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    else
                                      ElevatedButton.icon(
                                        onPressed: () => controller.verifyOrm(orm),
                                        icon: const Icon(Icons.check, size: 12),
                                        label: const Text(
                                          'Verify',
                                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          minimumSize: Size.zero,
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                        ),
                                      ),
                                    const SizedBox(width: 8),
                                    Container(
                                      height: 30,
                                      width: 50,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: Colors.grey.shade300),
                                      ),
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(6),
                                          onTap: () => _showOrmDetailsDialog(context, orm),
                                          child: Icon(
                                            Icons.visibility_outlined,
                                            color: colorScheme.primary,
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Divider(height: 1, thickness: 1, color: Colors.grey.shade200),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 1,
                                      child: _buildInfoColContent(
                                        'TYPE',
                                        orm['ormType'] is Map
                                            ? (orm['ormType']['codeValue']?.toString() ?? '-')
                                            : (orm['ormType']?.toString() ?? '-'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      flex: 1,
                                      child: _buildInfoColContent(
                                        'NATURE',
                                        orm['ormNature'] is Map
                                            ? (orm['ormNature']['codeValue']?.toString() ?? '-')
                                            : (orm['ormNature']?.toString() ?? '-'),
                                        align: CrossAxisAlignment.end,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),

                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: _buildInfoColContent(
                                        'LOCATION',
                                        orm['ormPlace'] ?? '-',
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    const Expanded(
                                      flex: 1,
                                      child: SizedBox.shrink(),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      flex: 1,
                                      child: _buildInfoColContent(
                                        'REQUESTED',
                                        '₹${orm['approxAmount'] ?? orm['requestedAmount'] ?? '0.00'}',
                                        align: CrossAxisAlignment.end,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),

                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: _buildInfoColContent(
                                        'MAINTENANCE SUPERVISOR',
                                        '${orm['verifiedBy'] ?? '-'} ${(orm['verifiedDate'] != null && orm['verifiedDate'].toString().isNotEmpty) ? '(${orm['verifiedDate']})' : ''}',
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    const Expanded(
                                      flex: 1,
                                      child: SizedBox.shrink(),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      flex: 1,
                                      child: _buildInfoColContent(
                                        'APPROVED',
                                        '₹${orm['approvedAmount'] ?? '—'}',
                                        align: CrossAxisAlignment.end,
                                      ),
                                    ),
                                  ],
                                ),

                                if (orm['driverComments'] != null && orm['driverComments'].toString().isNotEmpty && orm['driverComments'] != '-') ...[
                                  const SizedBox(height: 12),
                                  const Divider(height: 1),
                                  const SizedBox(height: 12),
                                  _buildInfoColContent(
                                    'DRIVER COMMENTS',
                                    orm['driverComments'] ?? '-',
                                  ),
                                ],
                                if (orm['fleetSupervisorRemarks'] != null && orm['fleetSupervisorRemarks'].toString().isNotEmpty && orm['fleetSupervisorRemarks'] != '-') ...[
                                  const SizedBox(height: 12),
                                  const Divider(height: 1),
                                  const SizedBox(height: 12),
                                  _buildInfoColContent(
                                    'FLEET REMARKS',
                                    orm['fleetSupervisorRemarks'] ?? '-',
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }),
            ),
        ],
      ),
    );
  }
}
