import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/utils/formatting_utils.dart';
import 'package:transportation/core/widgets/cards/common_card.dart';
import 'package:transportation/core/widgets/pages/common_custom_details_page.dart';
import 'package:transportation/core/widgets/dialogs/common_confirmation_dialog.dart';
import '../controllers/cn_details_controller.dart';
import '../models/cn_model.dart';
import 'cn_form_screen.dart';
import '../widgets/cn_confirm_helper.dart';

class CnDetailsPage extends StatelessWidget {
  final CnModel? model;
  final Map<String, dynamic>? data;

  const CnDetailsPage({
    super.key,
    this.model,
    this.data,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;

    final item = model ??
        (data != null
            ? CnModel.fromJson(data!)
            : const CnModel(id: ''));

    final id = item.id;
    final number = item.displayGcNumber;
    final status = item.displayStatus;
    final isConfirmed = item.isConfirmed;
    final customerName = item.displayCustomerName;
    final billingParty = item.billingPartyDisplay;
    final customerRefNo = FormattingUtils.s(item.customerRefNo);
    final customerContract = item.customerContractDisplay;
    final consigneeName = FormattingUtils.s(item.consigneeName);
    final consignorName = FormattingUtils.s(item.consignorName);
    final consignorAddress = FormattingUtils.s(item.consignorAddress).isNotEmpty
        ? FormattingUtils.s(item.consignorAddress)
        : FormattingUtils.s(FormattingUtils.map(item.consignor)?['address']);
    final consigneeAddress = FormattingUtils.s(item.consigneeAddress).isNotEmpty
        ? FormattingUtils.s(item.consigneeAddress)
        : FormattingUtils.s(FormattingUtils.map(item.consignee)?['address']);

    final cnType = item.displayType;
    final gcDate = item.formattedDate;
    final pickupDate = item.formattedPickupDate;
    final expectedDeliveryDate = item.formattedEdd;
    final rdd = item.formattedRdd;

    final service = item.serviceDisplay;
    final subService = item.subServicesDisplay;
    final riskType = FormattingUtils.s(item.riskType).isNotEmpty
        ? FormattingUtils.s(item.riskType)
        : FormattingUtils.s(FormattingUtils.map(item.riskCover)?['codeValue']);
    final deliveryType = FormattingUtils.s(FormattingUtils.map(item.deliveryType)?['deliveryType']).isNotEmpty
        ? FormattingUtils.s(FormattingUtils.map(item.deliveryType)?['deliveryType'])
        : FormattingUtils.s(item.deliveryType);
    final loadType = FormattingUtils.s(FormattingUtils.map(item.loadType)?['loadType']).isNotEmpty
        ? FormattingUtils.s(FormattingUtils.map(item.loadType)?['loadType'])
        : FormattingUtils.s(item.loadType);
    final vehicleType = item.vehicleTypeDisplay;

    final bookingBranch = FormattingUtils.s(FormattingUtils.map(item.bookingBranch)?['branchName']).isNotEmpty
        ? FormattingUtils.s(FormattingUtils.map(item.bookingBranch)?['branchName'])
        : FormattingUtils.s(FormattingUtils.map(item.bookingBranch)?['nameCode']);
    final originBranch = item.originBranchName;
    final deliveryBranch = item.deliveryBranchName;

    final freightCharge = item.formattedFreightCharge;
    final taxAmount = item.formattedTaxAmount;
    final totalAmount = item.formattedTotalAmount;
    final needPickup = item.needPickupText;
    final remarks = FormattingUtils.s(item.remarks);

    final createdBy = FormattingUtils.s(item.createdBy);
    final createdAt = item.formattedCreatedAt;

    final chargesList = item.charges.whereType<Map>().toList();
    final articlesList = item.articles.whereType<Map>().toList();
    final shipmentList = item.shipmentDetails.whereType<Map>().toList();
    final invoicesList = item.invoices.whereType<Map>().toList();
    final instructionsList = item.instructions.whereType<Map>().toList();

    return CommonCustomDetailsPage(
      appBarTitle: 'CN Details',
      appBarActions: [
        if (!isConfirmed && !item.isDraft && id.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.check_circle_outline, color: Colors.white),
            tooltip: 'Confirm CN',
            onPressed: () => _confirmCn(context, id, number, item),
          ),
        if (id.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.white),
            tooltip: 'Edit CN',
            onPressed: () => Get.to(
              () => const CnFormScreen(),
              arguments: {'mode': 'edit', 'id': id},
            ),
          ),
      ],
      children: [
        // 1. Reference Header Overview
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ORDER MANAGEMENT • CONSIGNMENT NOTE',
              style: TextStyle(
                color: Colors.grey,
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
                    number.isNotEmpty ? number : 'No CN',
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (cnType.isNotEmpty) ...[
                      CommonCardBadge.dot(
                        label: cnType.toUpperCase(),
                        color: cnType.toLowerCase() == 'commercial'
                            ? const Color(0xFF047857)
                            : const Color(0xFF1D4ED8),
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (status.isNotEmpty)
                      CommonCardBadge.status(status),
                  ],
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 16),

        // 2. Basic Information Card
        _buildSectionCard(
          context: context,
          title: 'Basic Information',
          icon: Icons.info_outline,
          rows: [
            _buildDetailRow('CN Number', number.isNotEmpty ? number : '—', isDark),
            if (cnType.isNotEmpty)
              _buildDetailRow('CN Type', cnType, isDark),
            _buildDetailRow('CN Date', gcDate.isNotEmpty ? gcDate : '—', isDark),
            _buildDetailRow('Customer Name', customerName.isNotEmpty ? customerName : '—', isDark),
            if (customerContract.isNotEmpty)
              _buildDetailRow('Customer Contract', customerContract, isDark),
            if (billingParty.isNotEmpty)
              _buildDetailRow('Billing Party', billingParty, isDark),
            if (customerRefNo.isNotEmpty)
              _buildDetailRow('Customer Ref No', customerRefNo, isDark),
            _buildDetailRow('Consignor Name', consignorName.isNotEmpty ? consignorName : '—', isDark),
            _buildDetailRow('Consignee Name', consigneeName.isNotEmpty ? consigneeName : '—', isDark),
          ],
        ),

        const SizedBox(height: 16),

        // 3. Dates & Schedule Card
        _buildSectionCard(
          context: context,
          title: 'Dates & Schedule',
          icon: Icons.calendar_today_outlined,
          rows: [
            _buildDetailRow('Pickup Date & Time', pickupDate.isNotEmpty ? pickupDate : '—', isDark),
            _buildDetailRow('Expected Delivery (EDD)', expectedDeliveryDate.isNotEmpty ? expectedDeliveryDate : '—', isDark),
            _buildDetailRow('Requested Delivery (RDD)', rdd.isNotEmpty ? rdd : '—', isDark),
          ],
        ),

        const SizedBox(height: 16),

        // 4. Transport & Service Details Card
        _buildSectionCard(
          context: context,
          title: 'Transport & Service Details',
          icon: Icons.local_shipping_outlined,
          rows: [
            _buildDetailRow('Service', service.isNotEmpty ? service : '—', isDark),
            _buildDetailRow('Sub Service', subService.isNotEmpty ? subService : '—', isDark),
            _buildDetailRow('Risk Type', riskType.isNotEmpty ? riskType : '—', isDark),
            _buildDetailRow('Delivery Type', deliveryType.isNotEmpty ? deliveryType : '—', isDark),
            _buildDetailRow('Load Type', loadType.isNotEmpty ? loadType : '—', isDark),
            _buildDetailRow('Vehicle Type', vehicleType.isNotEmpty ? vehicleType : '—', isDark),
          ],
        ),

        const SizedBox(height: 16),

        // 5. Addresses Card
        _buildSectionCard(
          context: context,
          title: 'Addresses',
          icon: Icons.location_on_outlined,
          rows: [
            _buildDetailRow('Consignor Address', consignorAddress.isNotEmpty ? consignorAddress : '—', isDark),
            _buildDetailRow('Consignee Address', consigneeAddress.isNotEmpty ? consigneeAddress : '—', isDark),
          ],
        ),

        const SizedBox(height: 16),

        // 6. Branches Card
        _buildSectionCard(
          context: context,
          title: 'Branches',
          icon: Icons.storefront_outlined,
          rows: [
            _buildDetailRow('Booking Branch', bookingBranch.isNotEmpty ? bookingBranch : '—', isDark),
            _buildDetailRow('Origin Branch', originBranch.isNotEmpty ? originBranch : '—', isDark),
            _buildDetailRow('Delivery Branch', deliveryBranch.isNotEmpty ? deliveryBranch : '—', isDark),
          ],
        ),

        const SizedBox(height: 16),

        // 7. Amounts & Charges Card
        _buildSectionCard(
          context: context,
          title: 'Amounts & Charges',
          icon: Icons.payments_outlined,
          rows: [
            _buildDetailRow('Freight Charge', freightCharge.isNotEmpty && freightCharge != '-' ? '₹$freightCharge' : '—', isDark),
            _buildDetailRow('Tax Amount', taxAmount.isNotEmpty && taxAmount != '-' ? '₹$taxAmount' : '—', isDark),
            _buildDetailRow('Total Amount', totalAmount.isNotEmpty && totalAmount != '-' ? '₹$totalAmount' : '—', isDark),
            _buildDetailRow('Need Pickup Request', needPickup.isNotEmpty ? needPickup : '—', isDark),
          ],
        ),

        // 8. Charges Breakdown (if any)
        if (chargesList.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildSectionCard(
            context: context,
            title: 'Charges Breakdown',
            icon: Icons.receipt_long_outlined,
            content: Column(
              children: chargesList.map((charge) {
                final cName = FormattingUtils.s(charge['chargeName']).isNotEmpty
                    ? FormattingUtils.s(charge['chargeName'])
                    : FormattingUtils.s(FormattingUtils.map(charge['includingCharge'])?['nameCode']);
                final cVal = FormattingUtils.money(FormattingUtils.asNum(charge['totalAmount'] ?? charge['chargeValue']));
                final cRate = FormattingUtils.s(charge['chargeRate']);
                final taxVal = FormattingUtils.money(FormattingUtils.asNum(charge['taxValue']));

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cName.isNotEmpty ? cName : 'Charge',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white70 : const Color(0xFF334155),
                              ),
                            ),
                            if (taxVal.isNotEmpty && taxVal != '-') ...[
                              const SizedBox(height: 2),
                              Text(
                                'Tax: ₹$taxVal',
                                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (cRate.isNotEmpty && cRate != '0')
                        Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: Text(
                            '@ $cRate',
                            style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                          ),
                        ),
                      Text(
                        '₹$cVal',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],

        // 9. Articles List (if any)
        if (articlesList.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildSectionCard(
            context: context,
            title: 'Articles',
            icon: Icons.inventory_2_outlined,
            content: Column(
              children: articlesList.map((art) {
                final aName = FormattingUtils.s(art['articleName']).isNotEmpty
                    ? FormattingUtils.s(art['articleName'])
                    : 'Article';
                final aQty = FormattingUtils.s(art['quantity'] ?? '1');
                final aUnit = FormattingUtils.money(FormattingUtils.asNum(art['unitPrice']));
                final aTotal = FormattingUtils.money(FormattingUtils.asNum(art['totalPrice']));

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              aName,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : const Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Qty: $aQty ${aUnit.isNotEmpty && aUnit != '-' ? '• Unit: ₹$aUnit' : ''}',
                              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                      if (aTotal.isNotEmpty && aTotal != '0' && aTotal != '-')
                        Text(
                          '₹$aTotal',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],

        // 10. Shipment Details (if any)
        if (shipmentList.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildSectionCard(
            context: context,
            title: 'Shipment Details',
            icon: Icons.local_shipping_outlined,
            content: Column(
              children: shipmentList.map((ship) {
                final gName = FormattingUtils.s(ship['ghuName']).isNotEmpty
                    ? FormattingUtils.s(ship['ghuName'])
                    : FormattingUtils.s(ship['ghuDescription']);
                final gQty = FormattingUtils.s(ship['quantity']);
                final gWt = FormattingUtils.s(ship['weight'] ?? ship['totalWeight']);
                final gWtUom = FormattingUtils.s(ship['weightUom']);
                final gVal = FormattingUtils.money(FormattingUtils.asNum(ship['goodsValue']));

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              gName.isNotEmpty ? gName : 'Shipment Item',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : const Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              [
                                if (gQty.isNotEmpty) 'Qty: $gQty',
                                if (gWt.isNotEmpty) 'Wt: $gWt $gWtUom'.trim(),
                              ].join(' • '),
                              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                      if (gVal.isNotEmpty && gVal != '-' && gVal != '0')
                        Text(
                          '₹$gVal',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],

        // 11. Invoices (if any)
        if (invoicesList.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildSectionCard(
            context: context,
            title: 'Invoices',
            icon: Icons.receipt_outlined,
            content: Column(
              children: invoicesList.map((inv) {
                final invNo = FormattingUtils.s(inv['invoiceNumber']);
                final invDate = FormattingUtils.formatDateTime(inv['invoiceDate']);
                final invVal = FormattingUtils.money(FormattingUtils.asNum(inv['value']));
                final ewb = FormattingUtils.s(inv['eWaybill']);

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              invNo.isNotEmpty ? 'Inv #$invNo' : 'Invoice',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : const Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              [
                                if (invDate.isNotEmpty) invDate,
                                if (ewb.isNotEmpty) 'EWB: $ewb',
                              ].join(' • '),
                              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                      if (invVal.isNotEmpty && invVal != '-' && invVal != '0')
                        Text(
                          '₹$invVal',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],

        // 12. Instructions (if any)
        if (instructionsList.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildSectionCard(
            context: context,
            title: 'Instructions',
            icon: Icons.note_outlined,
            content: Column(
              children: instructionsList.map((inst) {
                final iType = FormattingUtils.s(inst['instructionType']).isNotEmpty
                    ? FormattingUtils.s(inst['instructionType'])
                    : FormattingUtils.s(inst['instructionName']);
                final iDesc = FormattingUtils.s(inst['description']);

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 5, right: 8),
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: primaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (iType.isNotEmpty)
                              Text(
                                iType,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white70 : const Color(0xFF475569),
                                ),
                              ),
                            if (iDesc.isNotEmpty)
                              Text(
                                iDesc,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],

        // 13. Remarks (if any)
        if (remarks.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildSectionCard(
            context: context,
            title: 'Remarks',
            icon: Icons.notes_outlined,
            content: Text(
              remarks,
              style: TextStyle(
                fontSize: 12.5,
                color: isDark ? Colors.white70 : const Color(0xFF334155),
                height: 1.4,
              ),
            ),
          ),
        ],

        // 14. Audit Information Card
        const SizedBox(height: 16),
        _buildSectionCard(
          context: context,
          title: 'Audit Details',
          icon: Icons.history_outlined,
          rows: [
            if (createdBy.isNotEmpty)
              _buildDetailRow('Created By', createdBy, isDark),
            if (createdAt.isNotEmpty)
              _buildDetailRow('Created At', createdAt, isDark),
          ],
        ),

        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildSectionCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    List<Widget>? rows,
    Widget? content,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.02),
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
                Icon(icon, size: 17, color: theme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9)),
          Padding(
            padding: const EdgeInsets.all(14),
            child: content ?? Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows ?? []),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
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
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmCn(BuildContext context, String gcId, String gcNumber, CnModel item) async {
    await CnConfirmHelper.confirmCn(
      context,
      gcId: gcId,
      gcNumber: gcNumber,
      item: item,
      data: data,
    );
  }
}
