import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/utils/formatting_utils.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import '../models/cn_tracking_model.dart';
import '../../common/widgets/visibility_common_widgets.dart';

class CnTrackingCurrentMovementCard extends StatelessWidget {
  final CnTrackingCurrentMovementModel movement;

  const CnTrackingCurrentMovementCard({super.key, required this.movement});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    final tripNo = movement.tripNumber;
    final vehNo = movement.vehicle?.number;
    final vehType = movement.vehicle?.type;
    final execName = movement.deliveryExecutive?.name;
    final execContact = movement.deliveryExecutive?.contact;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: buildSectionWrapper(
        context,
        'cn_tracking_current_movement'.tr,
        Icons.directions_bus_rounded,
        [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                buildInfoRowGroup([
                  infoItem(context, 'cn_tracking_trip_no', tripNo),
                  infoItem(
                    context,
                    'cn_tracking_vehicle_no',
                    vehNo != null ? (vehType != null ? "$vehNo ($vehType)" : vehNo) : null,
                    alignment: Alignment.centerRight,
                  ),
                ]),
                buildInfoRowGroup([
                  infoItem(context, 'cn_tracking_location', movement.currentLocation),
                  infoItem(context, 'cn_tracking_destination', movement.nextDestination, alignment: Alignment.centerRight),
                ]),
                buildInfoRowGroup([
                  infoItem(context, 'cn_tracking_eta', movement.eta),
                  infoItem(context, 'cn_tracking_last_updated', movement.lastUpdated, alignment: Alignment.centerRight),
                ]),
                if (execName != null && execName.isNotEmpty) ...[
                  const Divider(height: 16),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: primaryColor.withValues(alpha: 0.12),
                        child: Icon(Icons.person_outline, size: 18, color: primaryColor),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'cn_tracking_delivery_exec'.tr,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: getSecondaryTextColor(context),
                              ),
                            ),
                            Text(
                              execName,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: getTextColor(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (execContact != null && execContact.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.phone_rounded, size: 14, color: Colors.green),
                              const SizedBox(width: 4),
                              Text(
                                execContact,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
        initiallyExpanded: false,
      ),
    );
  }
}

class CnTrackingShipmentDeliveryCard extends StatelessWidget {
  final CnTrackingShipmentModel? shipment;
  final CnTrackingDeliveryModel? delivery;

  const CnTrackingShipmentDeliveryCard({
    super.key,
    this.shipment,
    this.delivery,
  });

  @override
  Widget build(BuildContext context) {
    if (shipment == null && delivery == null) return const SizedBox.shrink();

    final weightStr = shipment?.totalWeight != null
        ? "${shipment!.totalWeight} ${shipment!.weightUom ?? 'KG'}".trim()
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: buildSectionWrapper(
        context,
        'cn_tracking_shipment_delivery_details'.tr,
        Icons.local_shipping_outlined,
        [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                if (shipment != null) ...[
                  buildInfoRowGroup([
                    infoItem(context, 'cn_tracking_total_packages', shipment?.totalPackages?.toString()),
                    infoItem(context, 'cn_tracking_total_weight', weightStr, alignment: Alignment.center),
                    infoItem(context, 'cn_tracking_total_volume', shipment?.totalVolume != null ? "${shipment?.totalVolume}" : null, alignment: Alignment.centerRight),
                  ]),
                ],
                if (delivery != null) ...[
                  buildInfoRowGroup([
                    infoItem(context, 'cn_tracking_rdd', FormattingUtils.formatDateString(delivery?.rdd)),
                    infoItem(context, 'cn_tracking_edd', FormattingUtils.formatDateString(delivery?.edd), alignment: Alignment.center),
                    infoItem(context, 'cn_tracking_pod_status', delivery?.podStatus ?? 'Pending', alignment: Alignment.centerRight),
                  ]),
                ],
              ],
            ),
          ),
        ],
        initiallyExpanded: false,
      ),
    );
  }
}

class CnTrackingJourneyTimelineCard extends StatelessWidget {
  final List<CnTrackingJourneyStepModel>? journey;

  const CnTrackingJourneyTimelineCard({super.key, required this.journey});

  @override
  Widget build(BuildContext context) {
    if (journey == null || journey!.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: getCardBorderColor(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.timeline_rounded, size: 18, color: primaryColor),
              const SizedBox(width: 8),
              Text(
                'cn_tracking_journey_tracking'.tr,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: getTextColor(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: journey!.length,
            itemBuilder: (context, index) {
              final step = journey![index];
              final isLast = index == journey!.length - 1;
              final isCurrent = (step.status ?? '').toLowerCase() == 'current';
              final isCompleted = (step.status ?? '').toLowerCase() == 'completed';

              Color stepColor;
              IconData stepIcon;
              if (isCurrent) {
                stepColor = primaryColor;
                stepIcon = Icons.radio_button_checked_rounded;
              } else if (isCompleted) {
                stepColor = Colors.green;
                stepIcon = Icons.check_circle_rounded;
              } else {
                stepColor = getSecondaryTextColor(context);
                stepIcon = Icons.radio_button_unchecked_rounded;
              }

              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 28,
                      child: Column(
                        children: [
                          Icon(stepIcon, size: 18, color: stepColor),
                          if (!isLast)
                            Expanded(
                              child: Container(
                                width: 2,
                                margin: const EdgeInsets.symmetric(vertical: 2),
                                color: stepColor.withValues(alpha: 0.3),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    step.title ?? '--',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: isCurrent ? primaryColor : getTextColor(context),
                                    ),
                                  ),
                                ),
                                if (step.dateTime != null && step.dateTime!.isNotEmpty)
                                  Text(
                                    FormattingUtils.formatDateString(step.dateTime) ?? step.dateTime!,
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w500,
                                      color: getSecondaryTextColor(context),
                                    ),
                                  ),
                              ],
                            ),
                            if (step.location != null && step.location!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(Icons.location_on_outlined, size: 12, color: getSecondaryTextColor(context)),
                                  const SizedBox(width: 3),
                                  Expanded(
                                    child: Text(
                                      step.location!,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: getSecondaryTextColor(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            if (step.description != null &&
                                step.description!.isNotEmpty &&
                                step.description != step.title) ...[
                              const SizedBox(height: 4),
                              Text(
                                step.description!,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w400,
                                  color: getTextColor(context).withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ],
                        ),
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
  }
}

class CnTrackingArticlesSection extends StatelessWidget {
  final List<CnTrackingArticleItemModel>? articles;

  const CnTrackingArticlesSection({super.key, required this.articles});

  @override
  Widget build(BuildContext context) {
    if (articles == null || articles!.isEmpty) return const SizedBox.shrink();

    return buildSectionWrapper(
      context,
      'cn_tracking_articles'.tr,
      Icons.inventory_2_outlined,
      articles!.map((art) {
        final titleStr = art.articleNumber != null && art.articleNumber!.isNotEmpty
            ? "${art.articleNumber}${art.description != null && art.description!.isNotEmpty ? ': ${art.description}' : ''}"
            : (art.description ?? 'cn_tracking_articles'.tr);

        return buildCardWrapper(
          context: context,
          title: titleStr,
          date: '',
          icon: Icons.category_outlined,
          children: [
            buildInfoRowGroup([
              infoItem(context, 'cn_tracking_category', art.articleCategory),
              infoItem(context, 'cn_tracking_quantity', art.quantity?.toString(), alignment: Alignment.centerRight),
            ]),
            buildInfoRowGroup([
              infoItem(context, 'cn_tracking_unit_price', FormattingUtils.hasValue(art.unitPrice) ? FormattingUtils.money(art.unitPrice!) : null),
              infoItem(context, 'cn_tracking_total_price', FormattingUtils.hasValue(art.totalPrice) ? FormattingUtils.money(art.totalPrice!) : null, alignment: Alignment.centerRight),
            ]),
          ],
        );
      }).toList(),
    );
  }
}

class CnTrackingDocumentsSection extends StatelessWidget {
  final List<CnTrackingDocumentModel>? documents;

  const CnTrackingDocumentsSection({super.key, required this.documents});

  @override
  Widget build(BuildContext context) {
    if (documents == null || documents!.isEmpty) return const SizedBox.shrink();

    return buildSectionWrapper(
      context,
      'cn_tracking_attachments'.tr,
      Icons.folder_outlined,
      documents!.map((doc) => InkWell(
        onTap: () {
          showCommonDialog(
            title: doc.name ?? doc.documentNumber ?? 'cn_tracking_doc_no'.tr,
            message: '${'cn_tracking_doc_no'.tr}: ${doc.documentNumber ?? '--'}\n${'cn_tracking_doc_type'.tr}: ${doc.type ?? '--'}\n${'cn_tracking_doc_status'.tr}: ${doc.status ?? 'Available'}\nDate: ${doc.date ?? '--'}',
            isError: false,
          );
        },
        borderRadius: BorderRadius.circular(10),
        child: buildCardWrapper(
          context: context,
          title: doc.name ?? doc.documentNumber ?? 'cn_tracking_attachments'.tr,
          date: doc.date ?? '',
          icon: Icons.description_outlined,
          children: [
            buildInfoRowGroup([
              infoItem(context, 'cn_tracking_doc_no', doc.documentNumber),
              infoItem(context, 'cn_tracking_doc_type', doc.type, alignment: Alignment.center),
              infoItem(context, 'cn_tracking_doc_status', doc.status, alignment: Alignment.centerRight),
            ]),
          ],
        ),
      )).toList(),
    );
  }
}

class CnTrackingSupportCard extends StatelessWidget {
  final CnTrackingSupportModel? support;

  const CnTrackingSupportCard({super.key, required this.support});

  @override
  Widget build(BuildContext context) {
    if (support == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;

    final name = support!.contactName;
    final phone = support!.phone;
    final email = support!.email;

    if ((name == null || name.isEmpty) &&
        (phone == null || phone.isEmpty) &&
        (email == null || email.isEmpty)) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: getCardBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.support_agent_rounded, size: 18, color: primaryColor),
              const SizedBox(width: 8),
              Text(
                'cn_tracking_support_contact'.tr,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: getTextColor(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (name != null && name.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: getTextColor(context),
                ),
              ),
            ),
          Row(
            children: [
              if (phone != null && phone.isNotEmpty) ...[
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.phone_outlined, size: 16, color: primaryColor),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            phone,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: getTextColor(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (phone != null && phone.isNotEmpty && email != null && email.isNotEmpty)
                const SizedBox(width: 8),
              if (email != null && email.isNotEmpty) ...[
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.email_outlined, size: 16, color: primaryColor),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: getTextColor(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
