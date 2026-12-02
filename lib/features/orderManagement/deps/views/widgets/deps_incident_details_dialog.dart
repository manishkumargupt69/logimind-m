import 'package:flutter/material.dart';
import '../../../../../core/utils/formatting_utils.dart';
import '../../../../../core/widgets/dialogs/common_form_dialog.dart';
import 'deps_document_preview_helper.dart';
import 'deps_serials_dialog.dart';

bool _hasValue(dynamic value) => FormattingUtils.hasValue(value);

String? _formatDateString(dynamic raw) => FormattingUtils.formatDateString(raw);

void showIncidentDetailsDialog(BuildContext context, Map<String, dynamic> inc) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  final incNumber = inc['depsIncidentNumber']?.toString();
  final depsType = inc['depsType'] ?? 'Damage';
  final reason = inc['depsReasonName']?.toString();
  final location = inc['incidentLocation']?.toString();
  final event = inc['incidentEvent']?.toString();
  final reportingDt = _formatDateString(
    inc['reportingDateTime'] ?? inc['incidentReportingDateTime'],
  );
  final incidentDt = _formatDateString(inc['incidentDateTime']);
  final pkgQty = inc['incidentPkgQty'];
  final claimAmt = inc['claimAmount']?.toString() ?? inc['incidentClaimAmount']?.toString();
  final invoiceValue = inc['cnInvoiceValue']?.toString();
  final sealStatus = inc['sealStatus']?.toString();
  final reportedBy = inc['reportedBy']?.toString() ?? inc['incidentReportedBy']?.toString();
  final description = inc['itemDescription']?.toString() ?? inc['incidentDescription']?.toString();
  final serialsList = (inc['packageSerials'] as List?)?.map((e) => e.toString()).toList() ??
      (inc['packageNumbers'] as List?)?.map((e) => e.toString()).toList() ??
      [];

  final investigator = inc['investigatorName']?.toString();
  final finding = inc['investigationFindingName']?.toString() ?? inc['investigationFinding']?['codeValue']?.toString();
  final incidentStatus = inc['incidentStatusName']?.toString() ?? inc['depsIncidentStatus']?['codeValue']?.toString();
  final assessedAmt = inc['assessedClaimAmount']?.toString();
  final recoveryAmt = inc['recoverySettledAmount']?.toString();
  final settlementMode = inc['settlementModeName']?.toString() ?? inc['recoverySettlementMode']?['codeValue']?.toString();
  final findingRemarks = inc['findingRemarks']?.toString() ?? inc['investigationFindingRemarks']?.toString();
  final supervisorRemarks = inc['supervisorRemarks']?.toString();

  final responsiblePersons = (inc['responsiblePersons'] as List?) ?? [];
  final rawAttachments = (inc['attachments'] as List?) ?? (inc['photosVideos'] as List?) ?? [];
  final List<Map<String, dynamic>> attachments = [];
  for (final a in rawAttachments) {
    if (a is Map) {
      final map = Map<String, dynamic>.from(a);
      final urlObj = map['attachmentUrl'] ?? map['url'] ?? map['signedUrl'] ?? map['publicUrl'];
      String? fileUrl;
      if (urlObj is Map) {
        fileUrl = urlObj['signedUrl']?.toString() ?? urlObj['publicUrl']?.toString() ?? urlObj['url']?.toString();
      } else if (urlObj is String && urlObj.trim().isNotEmpty && urlObj.trim() != 'null') {
        fileUrl = urlObj.trim();
      }
      final directSigned = map['signedUrl'] ?? map['publicUrl'];
      if ((fileUrl == null || fileUrl.isEmpty || fileUrl == 'null') &&
          directSigned is String &&
          directSigned.trim().isNotEmpty &&
          directSigned.trim() != 'null') {
        fileUrl = directSigned.trim();
      }

      if (fileUrl != null && fileUrl.isNotEmpty && fileUrl != 'null') {
        map['filePath'] = map['filePath'] ?? fileUrl;
        map['url'] = map['url'] ?? fileUrl;
        attachments.add(map);
      }
    }
  }

  Widget buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
              fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            textAlign: TextAlign.end,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // Build Incident Info rows
  final List<Widget> incidentInfoRows = [];
  if (_hasValue(incNumber)) incidentInfoRows.add(buildDetailRow('Incident Number', incNumber!));
  if (_hasValue(location)) incidentInfoRows.add(buildDetailRow('Location', location!));
  if (_hasValue(event)) incidentInfoRows.add(buildDetailRow('Event', event!));
  if (_hasValue(incidentDt)) incidentInfoRows.add(buildDetailRow('Incident Date/Time', incidentDt!));
  if (_hasValue(reportingDt)) incidentInfoRows.add(buildDetailRow('Reporting Date/Time', reportingDt!));
  if (_hasValue(reportedBy)) incidentInfoRows.add(buildDetailRow('Reported By', reportedBy!));
  if (_hasValue(sealStatus)) incidentInfoRows.add(buildDetailRow('Seal Status', sealStatus!));

  // Build Cargo rows
  final List<Widget> cargoRows = [];
  if (pkgQty != null && _hasValue(pkgQty)) cargoRows.add(buildDetailRow('Incident Pkg Qty', '$pkgQty'));
  if (_hasValue(invoiceValue)) cargoRows.add(buildDetailRow('CN Invoice Value', '₹$invoiceValue'));
  if (serialsList.isNotEmpty) {
    cargoRows.add(
      InkWell(
        onTap: () => showSerialsDialog(
          context,
          serialsList,
          incNumber != null && incNumber.isNotEmpty ? incNumber : depsType,
        ),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.qr_code_rounded, size: 16, color: theme.primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    'Package Serials (${serialsList.length})',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: theme.primaryColor,
                    ),
                  ),
                ],
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 12, color: theme.primaryColor),
            ],
          ),
        ),
      ),
    );
  }
  if (_hasValue(description)) cargoRows.add(buildDetailRow('Description', description!));

  final rawInvestigatorId = inc['investigatorId'];
  final investigatorId = rawInvestigatorId?.toString().trim();
  final hasInvestigator = investigatorId != null &&
      investigatorId.isNotEmpty &&
      investigatorId != 'null';

  // Build Investigation rows
  final List<Widget> investigationRows = [];
  if (hasInvestigator) {
    if (_hasValue(investigator)) investigationRows.add(buildDetailRow('Investigator', investigator!));
    if (_hasValue(finding)) investigationRows.add(buildDetailRow('Finding', finding!));
    if (_hasValue(incidentStatus)) investigationRows.add(buildDetailRow('Status', incidentStatus!));
    if (_hasValue(assessedAmt)) investigationRows.add(buildDetailRow('Assessed Claim', '₹$assessedAmt'));
    if (_hasValue(recoveryAmt)) investigationRows.add(buildDetailRow('Settled / Recovery', '₹$recoveryAmt'));
    if (_hasValue(settlementMode)) investigationRows.add(buildDetailRow('Settlement Mode', settlementMode!));
    if (_hasValue(findingRemarks)) investigationRows.add(buildDetailRow('Finding Remarks', findingRemarks!));
    if (_hasValue(supervisorRemarks)) investigationRows.add(buildDetailRow('Supervisor Remarks', supervisorRemarks!));
  }

  showCommonFormDialog(
    context: context,
    title: 'Incident Details',
    headerColor: theme.primaryColor,
    showCloseIcon: true,
    showFooter: true,
    showCloseButton: true,
    closeButtonText: 'Close',
    showSaveButton: false,
    showSaveAndCloseButton: false,
    content: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Chip
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: theme.primaryColor.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: theme.primaryColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    incNumber != null && incNumber.isNotEmpty
                        ? '$incNumber • $depsType'
                        : depsType,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (_hasValue(reason)) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'REASON',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          reason!,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
                if (_hasValue(claimAmt)) ...[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'CLAIM AMOUNT',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '₹$claimAmt',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Incident Info
          if (incidentInfoRows.isNotEmpty) ...[
            Text(
              'INCIDENT INFORMATION',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: theme.primaryColor,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade900 : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  for (int i = 0; i < incidentInfoRows.length; i++) ...[
                    if (i > 0) const Divider(height: 12),
                    incidentInfoRows[i],
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Cargo / Package Details
          if (cargoRows.isNotEmpty) ...[
            Text(
              'CARGO & PACKAGE DETAILS',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: theme.primaryColor,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade900 : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  for (int i = 0; i < cargoRows.length; i++) ...[
                    if (i > 0) const Divider(height: 12),
                    cargoRows[i],
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Investigation Details
          if (investigationRows.isNotEmpty) ...[
            Text(
              'INVESTIGATION & SETTLEMENT',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: theme.primaryColor,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade900 : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  for (int i = 0; i < investigationRows.length; i++) ...[
                    if (i > 0) const Divider(height: 12),
                    investigationRows[i],
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Responsible Persons
          if (responsiblePersons.isNotEmpty) ...[
            Text(
              'RESPONSIBLE PERSONS (${responsiblePersons.length})',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: theme.primaryColor,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: responsiblePersons.length,
              separatorBuilder: (context, index) => const SizedBox(height: 6),
              itemBuilder: (ctx, i) {
                final p = responsiblePersons[i];
                final rRole = p['roleName'] ?? '—';
                final rUser = p['userName'] ?? '—';
                final rPct = p['recoveryPercentage'] ?? '0';
                final rAmt = p['recoveryAmount'] ?? '0';
                final rRem = p['remarks'] ?? '';
                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey.shade900 : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$rRole — $rUser',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      const SizedBox(height: 2),
                      Text('Recovery: $rPct% (₹$rAmt)',
                          style: const TextStyle(fontSize: 11, color: Colors.blue, fontWeight: FontWeight.w600)),
                      if (rRem.isNotEmpty)
                        Text('Remarks: $rRem',
                            style: const TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
          ],

          // Attachments
          if (attachments.isNotEmpty) ...[
            Text(
              'ATTACHMENTS (${attachments.length})',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: theme.primaryColor,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: attachments.length,
              separatorBuilder: (context, index) => const SizedBox(height: 6),
              itemBuilder: (ctx, i) {
                final a = attachments[i];
                final docType = a['transactionDocument'] ?? a['documentType'] ?? 'Attachment';
                final docNum = a['documentNumber'] ?? '';
                final fName = a['fileName'] ?? a['name'] ?? '';
                return InkWell(
                  onTap: () => DepsDocumentPreviewHelper.openDocument(context, a),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey.shade900 : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.attachment, size: 20, color: theme.primaryColor),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(docType,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              if (docNum.isNotEmpty)
                                Text('Doc #: $docNum',
                                    style: const TextStyle(fontSize: 10, color: Colors.grey)),
                              if (fName.isNotEmpty)
                                Text('File: $fName',
                                    style: const TextStyle(fontSize: 10, color: Colors.grey)),
                            ],
                          ),
                        ),
                        Icon(Icons.open_in_new, size: 16, color: theme.primaryColor),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    ),
  );
}
