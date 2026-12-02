import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/utils/formatting_utils.dart';
import '../../../../core/widgets/cards/common_card.dart';
import '../../../../core/widgets/pages/common_custom_details_page.dart';
import '../controllers/deps_controller.dart';
import 'widgets/deps_add_investigation_dialog.dart';
import 'widgets/deps_document_preview_helper.dart';
import 'widgets/deps_serials_dialog.dart';

class _CardFieldItem {
  final String label;
  final dynamic value; // String or Widget

  _CardFieldItem(this.label, this.value);
}

bool _hasValue(dynamic value) => FormattingUtils.hasValue(value);

String? _formatDateString(dynamic raw) => FormattingUtils.formatDateString(raw);

Widget _buildFieldGrid(List<_CardFieldItem> fields, ThemeData theme, bool isDark) {
  if (fields.isEmpty) return const SizedBox.shrink();

  final List<Widget> rows = [];
  for (int i = 0; i < fields.length; i += 2) {
    if (i > 0) {
      rows.add(const SizedBox(height: 10));
    }
    final left = fields[i];
    final right = (i + 1 < fields.length) ? fields[i + 1] : null;

    if (right != null) {
      rows.add(
        CommonCardRow(
          leftLabel: left.label,
          leftValue: left.value,
          rightLabel: right.label,
          rightValue: right.value,
          rightAlignRightColumn: true,
          valueFontSize: 11.5,
        ),
      );
    } else {
      rows.add(
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    left.label,
                    style: const TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF94A3B8),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (left.value is Widget)
                    left.value as Widget
                  else
                    Text(
                      left.value.toString(),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: rows,
  );
}

class DepsDetailView extends StatefulWidget {
  const DepsDetailView({super.key});

  @override
  State<DepsDetailView> createState() => _DepsDetailViewState();
}

class _DepsDetailViewState extends State<DepsDetailView> {
  late String depsId;
  bool _isPartyInfoExpanded = true;
  final Set<int> _collapsedIncidentIndices = {};

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is String) {
      depsId = args;
    } else if (args is Map) {
      depsId = args['id']?.toString() ?? '';
    } else {
      depsId = Get.parameters['id'] ?? '';
    }

    final controller = Get.find<DepsController>();

    if (depsId.isNotEmpty) {
      controller.loadDepsDetail(depsId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final controller = Get.find<DepsController>();

    return Obx(() {
      if (controller.isLoadingDetailView.value) {
        return Scaffold(
          appBar: AppBar(
            title: Text('deps_details'.tr),
            centerTitle: true,
          ),
          body: const Center(
            child: CircularProgressIndicator(),
          ),
        );
      }

      final details = controller.detailViewData.value;
      if (details == null) {
        return CommonCustomDetailsPage(
          appBarTitle: 'deps_details'.tr,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 12),
                Text('failed_to_load_deps'.tr),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    if (depsId.isNotEmpty) {
                      controller.loadDepsDetail(depsId);
                    }
                  },
                  child: Text('retry'.tr),
                ),
              ],
            ),
          ),
        );
      }

      final caseNumber = details['depsCaseNumber']?.toString() ?? '—';
      final status = details['depsCaseStatus']?['codeValue']?.toString() ??
          details['status']?.toString() ??
          'Open';

      final cnObj = details['cn'] as Map<String, dynamic>?;
      final gcNumber = cnObj?['gcNumber']?.toString() ?? details['gcNumber']?.toString();

      final brObj = details['bookingRequest'] as Map<String, dynamic>?;
      final bookingNo = brObj?['bookingNo']?.toString() ?? details['bookingNo']?.toString();

      String? subtitleText;
      if (_hasValue(gcNumber) && _hasValue(bookingNo)) {
        subtitleText = 'CN: $gcNumber  •  BR: $bookingNo';
      } else if (_hasValue(gcNumber)) {
        subtitleText = 'CN: $gcNumber';
      } else if (_hasValue(bookingNo)) {
        subtitleText = 'BR: $bookingNo';
      }

      final bookingBranch = details['bookingBranch']?['branchName']?.toString() ??
          details['bookingBranch']?['nameCode']?.toString() ??
          details['bookingBranchName']?.toString() ??
          '—';
      final deliveryBranch = details['deliveryBranch']?['branchName']?.toString() ??
          details['deliveryBranch']?['nameCode']?.toString() ??
          details['deliveryBranchName']?.toString() ??
          '—';

      final customer = details['customer']?['nameCode']?.toString() ??
          details['customer']?['name']?.toString() ??
          details['customerName']?.toString();
      final consignor = details['consignor']?['nameCode']?.toString() ??
          details['consignor']?['name']?.toString() ??
          details['consignorName']?.toString();
      final consignee = details['consignee']?['nameCode']?.toString() ??
          details['consignee']?['name']?.toString() ??
          details['consigneeName']?.toString();

      final partyRows = <Widget>[];
      if (_hasValue(customer)) partyRows.add(_buildInfoRow('customer_label'.tr, customer!));
      if (_hasValue(consignor)) partyRows.add(_buildInfoRow('consignor_label'.tr, consignor!));
      if (_hasValue(consignee)) partyRows.add(_buildInfoRow('consignee_label'.tr, consignee!));

      final rawIncidents = details['incidents'] as List? ?? [];

      double totalClaim = 0;
      double totalSettled = 0;
      for (final inc in rawIncidents) {
        if (inc is Map) {
          totalClaim += double.tryParse(inc['incidentClaimAmount']?.toString() ?? '0') ?? 0;
          totalSettled += double.tryParse(inc['recoverySettledAmount']?.toString() ??
                  inc['assessedClaimAmount']?.toString() ??
                  '0') ??
              0;
        }
      }

      return CommonCustomDetailsPage(
        appBarTitle: 'deps_details'.tr,
        appBarActions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh',
            onPressed: () {
              controller.loadDepsDetail(depsId);
            },
          ),
        ],
        children: [
          // 1. Header Overview Card
          CommonCard(
            header: CommonCardHeader(
              title: caseNumber,
              leading: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          caseNumber,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : theme.primaryColor,
                            fontSize: 18.0,
                            letterSpacing: 0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      CommonCardBadge.status(status),
                    ],
                  ),
                  if (subtitleText != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      subtitleText,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Route Row: Booking Branch -> Delivery Branch
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'booking_branch'.tr,
                            style: const TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF94A3B8),
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            bookingBranch,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : const Color(0xFF1E293B),
                            ),
                            softWrap: true,
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        Icons.east_rounded,
                        size: 16,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'delivery_branch'.tr,
                            style: const TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF94A3B8),
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            deliveryBranch,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : const Color(0xFF1E293B),
                            ),
                            softWrap: true,
                            textAlign: TextAlign.end,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Financial Stats Row
                CommonCardStatsRow(
                  items: [
                    CommonCardStatItem(
                      label: 'claim_amount'.tr,
                      value: '₹${totalClaim.toStringAsFixed(2)}',
                      alignment: CrossAxisAlignment.start,
                    ),
                    CommonCardStatItem(
                      label: 'settled_amount'.tr,
                      value: '₹${totalSettled.toStringAsFixed(2)}',
                      alignment: CrossAxisAlignment.center,
                    ),
                    CommonCardStatItem(
                      label: 'incidents'.tr,
                      value: '${rawIncidents.length}',
                      alignment: CrossAxisAlignment.end,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2. Party Information Card (Foldable / Unfoldable)
          if (partyRows.isNotEmpty) ...[
            CommonCard(
              header: InkWell(
                onTap: () {
                  setState(() {
                    _isPartyInfoExpanded = !_isPartyInfoExpanded;
                  });
                },
                child: CommonCardHeader(
                  title: 'party_information'.tr,
                  titleFontSize: 13,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  actions: [
                    Icon(
                      _isPartyInfoExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: isDark ? Colors.white70 : theme.primaryColor,
                      size: 24,
                    ),
                  ],
                ),
              ),
              child: _isPartyInfoExpanded
                  ? Column(
                      children: [
                        for (int i = 0; i < partyRows.length; i++) ...[
                          if (i > 0) const Divider(height: 16),
                          partyRows[i],
                        ],
                      ],
                    )
                  : null,
            ),
            const SizedBox(height: 14),
          ],

          // 3. Incidents Section
          Text(
            'INCIDENTS (${rawIncidents.length})',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: theme.primaryColor,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),

          if (rawIncidents.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade900 : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const Center(
                child: Text('No incidents logged for this DEPS case.'),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: rawIncidents.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final inc = rawIncidents[index] as Map<String, dynamic>;
                return _buildIncidentDetailCard(context, inc, index, theme, isDark);
              },
            ),
          const SizedBox(height: 20),
        ],
      );
    });
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.end,
            softWrap: true,
          ),
        ),
      ],
    );
  }

  Widget _buildIncidentDetailCard(
    BuildContext context,
    Map<String, dynamic> inc,
    int index,
    ThemeData theme,
    bool isDark,
  ) {
    final incidentNo = index + 1;
    final incNumber = inc['depsIncidentNumber']?.toString();
    final rawInvestigatorId = inc['investigatorId'];
    final investigatorId = rawInvestigatorId?.toString().trim();
    final hasInvestigator = investigatorId != null &&
        investigatorId.isNotEmpty &&
        investigatorId != 'null';

    final isCollapsed = _collapsedIncidentIndices.contains(index);

    final depsType = inc['depsType'] ?? 'Damage';
    final location = inc['incidentLocation']?.toString();
    final event = inc['incidentEvent']?.toString();
    final reportingDt = _formatDateString(
      inc['incidentReportingDateTime'] ?? inc['reportingDateTime'],
    );
    final incidentDt = _formatDateString(inc['incidentDateTime']);
    final pkgQty = inc['incidentPkgQty'];
    final invoiceVal = inc['cnInvoiceValue']?.toString();
    final sealStatus = inc['sealStatus']?.toString();
    final reportedBy = inc['incidentReportedBy']?.toString() ?? inc['reportedBy']?.toString();
    final desc = inc['incidentDescription']?.toString() ?? inc['itemDescription']?.toString();
    final serialsList = (inc['packageNumbers'] as List?)?.map((e) => e.toString()).toList() ??
        (inc['packageSerials'] as List?)?.map((e) => e.toString()).toList() ??
        [];

    final investigator = inc['investigatorName']?.toString() ?? inc['investigator']?['nameCode']?.toString();
    final finding = inc['investigationFinding']?['codeValue']?.toString() ?? inc['investigationFindingName']?.toString();
    final status = inc['depsIncidentStatus']?['codeValue']?.toString() ?? inc['incidentStatusName']?.toString();
    final assessedAmt = inc['assessedClaimAmount']?.toString();
    final recoveryAmt = inc['recoverySettledAmount']?.toString();
    final settlementMode = inc['recoverySettlementMode']?['codeValue']?.toString() ?? inc['settlementModeName']?.toString();
    final findingRemarks = inc['investigationFindingRemarks']?.toString() ?? inc['findingRemarks']?.toString();
    final supervisorRemarks = inc['supervisorRemarks']?.toString();

    // 1. General Incident Fields
    final List<_CardFieldItem> generalFields = [];

    if (_hasValue(location)) generalFields.add(_CardFieldItem('LOCATION', location!));
    if (_hasValue(event)) generalFields.add(_CardFieldItem('EVENT', event!));
    if (_hasValue(incidentDt)) generalFields.add(_CardFieldItem('INCIDENT DATE', incidentDt!));
    if (_hasValue(reportingDt)) generalFields.add(_CardFieldItem('REPORTING DATE', reportingDt!));
    if (_hasValue(reportedBy)) generalFields.add(_CardFieldItem('REPORTED BY', reportedBy!));
    if (_hasValue(sealStatus)) generalFields.add(_CardFieldItem('SEAL STATUS', sealStatus!));
    if (_hasValue(invoiceVal)) generalFields.add(_CardFieldItem('CN INVOICE VALUE', '₹$invoiceVal'));

    if (serialsList.isNotEmpty) {
      generalFields.add(
        _CardFieldItem(
          'PKG QTY / SERIALS',
          InkWell(
            onTap: () => showSerialsDialog(
              context,
              serialsList,
              incNumber != null && incNumber.isNotEmpty ? incNumber : '#$incidentNo $depsType',
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.qr_code_rounded, size: 15, color: theme.primaryColor),
                const SizedBox(width: 4),
                Text(
                  '${pkgQty ?? 1} (${serialsList.length} Serials)',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: theme.primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } else if (pkgQty != null && _hasValue(pkgQty)) {
      generalFields.add(_CardFieldItem('PKG QTY', '$pkgQty'));
    }

    // 2. Investigation Fields
    final List<_CardFieldItem> investigationFields = [];

    if (_hasValue(investigator)) investigationFields.add(_CardFieldItem('INVESTIGATOR', investigator!));
    if (_hasValue(finding)) investigationFields.add(_CardFieldItem('FINDING', finding!));
    if (_hasValue(assessedAmt)) investigationFields.add(_CardFieldItem('ASSESSED CLAIM', '₹$assessedAmt'));
    if (_hasValue(recoveryAmt)) investigationFields.add(_CardFieldItem('SETTLED AMOUNT', '₹$recoveryAmt'));
    if (_hasValue(settlementMode)) investigationFields.add(_CardFieldItem('SETTLEMENT MODE', settlementMode!));
    if (_hasValue(findingRemarks)) investigationFields.add(_CardFieldItem('FINDING REMARKS', findingRemarks!));

    final bool showInvestigationSection = hasInvestigator &&
        (investigationFields.isNotEmpty ||
            _hasValue(status) ||
            _hasValue(supervisorRemarks));

    final responsiblePersons = (inc['responsiblePersons'] as List?) ?? [];
    final rawPhotosVideos = (inc['photosVideos'] as List?) ?? (inc['attachments'] as List?) ?? [];
    final List<Map<String, dynamic>> photosVideos = [];
    for (final pv in rawPhotosVideos) {
      if (pv is Map) {
        final map = Map<String, dynamic>.from(pv);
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
          photosVideos.add(map);
        }
      }
    }

    return CommonCard(
      header: InkWell(
        onTap: () {
          setState(() {
            if (_collapsedIncidentIndices.contains(index)) {
              _collapsedIncidentIndices.remove(index);
            } else {
              _collapsedIncidentIndices.add(index);
            }
          });
        },
        child: CommonCardHeader(
          title: incNumber != null && incNumber.isNotEmpty
              ? incNumber
              : 'Incident #$incidentNo',
          titleFontSize: 14,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          leading: Row(
            children: [
              Text(
                incNumber != null && incNumber.isNotEmpty
                    ? incNumber
                    : 'Incident #$incidentNo',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  color: isDark ? Colors.white : theme.primaryColor,
                ),
              ),
              const SizedBox(width: 8),
              CommonCardBadge.type(depsType),
            ],
          ),
          actions: [
            if (!hasInvestigator)
              InkWell(
                onTap: () {
                  showDepsAddInvestigationDialog(
                    context: context,
                    depsId: depsId,
                    incident: inc,
                    onSaved: () {
                      Get.find<DepsController>().loadDepsDetail(depsId);
                    },
                  );
                },
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: theme.primaryColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, size: 14, color: theme.primaryColor),
                      const SizedBox(width: 4),
                      Text(
                        'Investigation Details',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: theme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(width: 6),
            Icon(
              isCollapsed
                  ? Icons.keyboard_arrow_down_rounded
                  : Icons.keyboard_arrow_up_rounded,
              color: isDark ? Colors.white70 : theme.primaryColor,
              size: 22,
            ),
          ],
        ),
      ),
      child: isCollapsed
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Incident Info Grid
                if (generalFields.isNotEmpty)
                  _buildFieldGrid(generalFields, theme, isDark),

                if (_hasValue(desc)) ...[
                  if (generalFields.isNotEmpty) const SizedBox(height: 10),
                  CommonCardMetaText(
                    label: 'DESCRIPTION',
                    value: desc!,
                    labelFontSize: 8.5,
                    valueFontSize: 11.5,
                  ),
                ],

                // Investigation & Settlement section
                if (showInvestigationSection) ...[
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'INVESTIGATION & SETTLEMENT',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: theme.primaryColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                      if (_hasValue(status)) CommonCardBadge.status(status!),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? theme.primaryColor.withValues(alpha: 0.08)
                          : theme.primaryColor.withValues(alpha: 0.03),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: theme.primaryColor.withValues(alpha: 0.15),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (investigationFields.isNotEmpty)
                          _buildFieldGrid(investigationFields, theme, isDark),
                        if (_hasValue(supervisorRemarks)) ...[
                          if (investigationFields.isNotEmpty) const SizedBox(height: 8),
                          CommonCardMetaText(
                            label: 'SUPERVISOR REMARKS',
                            value: supervisorRemarks!,
                            labelFontSize: 8.5,
                            valueFontSize: 11.0,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],

                // Responsible Persons
                if (responsiblePersons.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'RESPONSIBLE PERSONS (${responsiblePersons.length})',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: theme.primaryColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: responsiblePersons.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 4),
                    itemBuilder: (context, i) {
                      final p = responsiblePersons[i];
                      final rRole = p['roleName'] ?? p['role']?['name'] ?? '—';
                      final rUser = p['userName'] ?? p['user']?['nameCode'] ?? '—';
                      final rPct = p['recoveryPercentage'] ?? '0';
                      final rAmt = p['recoveryAmount'] ?? '0';
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.black12 : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '$rRole — $rUser',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                                softWrap: true,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$rPct% (₹$rAmt)',
                              style: const TextStyle(fontSize: 11, color: Colors.blue, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],

                // Attachments
                if (photosVideos.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'ATTACHMENTS (${photosVideos.length})',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: theme.primaryColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: photosVideos.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 4),
                    itemBuilder: (context, i) {
                      final att = photosVideos[i];
                      final docType = att['documentType'] ?? att['transactionDocument'] ?? 'Attachment';
                      final docNum = att['documentNumber'] ?? '';
                      final fName = att['name'] ?? att['fileName'] ?? '';
                      return InkWell(
                        onTap: () => DepsDocumentPreviewHelper.openDocument(context, att),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.black12 : Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.attachment, size: 16, color: theme.primaryColor),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      docType,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                                      softWrap: true,
                                    ),
                                    if (docNum.isNotEmpty || fName.isNotEmpty)
                                      Text(
                                        '$docNum  $fName',
                                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                                        softWrap: true,
                                      ),
                                  ],
                                ),
                              ),
                              Icon(Icons.open_in_new, size: 14, color: theme.primaryColor),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
    );
  }
}
