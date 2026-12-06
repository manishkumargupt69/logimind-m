import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/cn_form_controller.dart';

class ReviewStep extends StatelessWidget {
  final CnFormController controller;

  const ReviewStep({super.key, required this.controller});

  String _fmtDate(DateTime? d) {
    if (d == null) return '-';
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  String _fmtIso(dynamic v) {
    final raw = v?.toString().trim();
    if (raw == null || raw.isEmpty) return '-';
    final d = DateTime.tryParse(raw);
    if (d == null) return raw;
    return _fmtDate(d);
  }

  num _numOrZero(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v;
    final s = v.toString().replaceAll(',', '').trim();
    if (s.isEmpty) return 0;
    return num.tryParse(s) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      children: [
        Expanded(
          child: Obx(() {
            final charges = controller.charges.toList();
            final instructions = controller.instructions.toList();
            final invoices = controller.invoices.toList();
            final documents = controller.documents.toList();
            final shipments = controller.shipments.toList();
            final jobs = controller.executionPlanRows.toList();
            final articles = controller.articles.toList();

            final totalArticles = articles.length;
            final totalShipments = shipments.length;
            final totalCharges = charges.length;
            final totalInstructions = instructions.length;
            final totalInvoices = invoices.length;
            final totalDocuments = documents.length;
            final totalJobs = jobs.length;

            final articleQty = articles.fold<num>(
              0,
              (sum, a) => sum + (a.quantity),
            );
            final articleValue = articles.fold<num>(
              0,
              (sum, a) => sum + (a.totalPrice),
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionCard(
                    title: 'Basic Information',
                    trailing: Text(
                      'CN Date: ${_fmtDate(controller.cnDate.value)}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: _InfoGrid(
                      items: [
                        _InfoItem('CN Type', controller.cnType.value ?? '-'),
                        _InfoItem('Customer', controller.customer.value ?? '-', isFullWidth: true),
                        _InfoItem('Booking', controller.booking.value ?? '-'),
                        _InfoItem('Contract', controller.contract.value ?? '-'),
                        _InfoItem('Consignor', controller.consignor.value ?? '-', isFullWidth: true),
                        _InfoItem('Consignee', controller.consignee.value ?? '-', isFullWidth: true),
                        _InfoItem('Consignor Address', controller.consignorAddressController.text.trim(), isFullWidth: true),
                        _InfoItem('Consignee Address', controller.consigneeAddressController.text.trim(), isFullWidth: true),
                        _InfoItem('Serving Branch', controller.servingBranch.value ?? '-'),
                        _InfoItem('Delivery Branch', controller.deliveryBranch.value ?? '-'),
                        _InfoItem('Service', controller.service.value ?? '-'),
                        _InfoItem('Sub Services', controller.selectedSubServices.isEmpty ? '-' : controller.selectedSubServices.join(', '), isFullWidth: true),
                        _InfoItem('Pickup Date', _fmtDate(controller.pickupDate.value)),
                        _InfoItem('RDD', _fmtDate(controller.rddDate.value)),
                        _InfoItem('EDD', _fmtDate(controller.eddDate.value)),
                        _InfoItem('Risk Cover', controller.riskCover.value ?? '-'),
                        _InfoItem('Risk Cover Amount', controller.riskCoverAmountController.text.trim()),
                        _InfoItem('Load Weight', controller.loadWeightController.text.trim()),
                        _InfoItem('Load Weight UOM', controller.loadWeightUom.value ?? '-'),
                        _InfoItem('Vehicle Type', controller.vehicleType.value ?? '-'),
                        _InfoItem('Drop By Consignor', controller.dropByConsignor.value ? 'Yes' : 'No'),
                        _InfoItem('Consignee Pickup', controller.consigneePickup.value ? 'Yes' : 'No'),
                        _InfoItem('Remarks', controller.remarksController.text.trim(), isFullWidth: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'Goods Info',
                    trailing: Text(
                      '$totalShipments items',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: shipments.isEmpty
                        ? const _EmptyInline(text: 'No shipment added')
                        : _Table(
                            columns: const [
                              '#',
                              'Shipment',
                              'Qty',
                              'Weight',
                              'Goods Value',
                              'HSN',
                              'Contains',
                              'Hazardous',
                            ],
                            rows: List.generate(shipments.length, (i) {
                              final s = shipments[i];
                              return [
                                '${i + 1}',
                                (s['ghuName'] ?? '-').toString(),
                                (s['quantity'] ?? '-').toString(),
                                (s['weight'] ?? '-').toString(),
                                (s['goodsValue'] ?? '-').toString(),
                                (s['hsnCode'] ?? '-').toString(),
                                (s['contains'] ?? '-').toString(),
                                (s['hazardous'] ?? '-').toString(),
                              ];
                            }),
                          ),
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'Charges & Amounts',
                    trailing: Text(
                      'Total: ${controller.totalChargeAmount.toStringAsFixed(2)}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _InfoGrid(
                          items: [
                            _InfoItem('Total Charges', totalCharges.toString()),
                            _InfoItem('Charge Value', controller.totalChargeValue.toStringAsFixed(2)),
                            _InfoItem('Tax Value', controller.totalTaxValue.toStringAsFixed(2)),
                            _InfoItem('Total Amount', controller.totalChargeAmount.toStringAsFixed(2)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        charges.isEmpty
                            ? const _EmptyInline(text: 'No charge added')
                            : _Table(
                                columns: const [
                                  '#',
                                  'Charge Type',
                                  'Chargeable',
                                  'Rate Basis',
                                  'Rate',
                                  'Charge Value',
                                  'Tax %',
                                  'Tax Value',
                                  'Total',
                                ],
                                rows: List.generate(charges.length, (i) {
                                  final c = charges[i];
                                  return [
                                    '${i + 1}',
                                    (c['chargeName'] ?? '-').toString(),
                                    (c['chargeable'] ?? '-').toString(),
                                    (c['rateBasis'] ?? '-').toString(),
                                    _numOrZero(c['chargeRate']).toStringAsFixed(2),
                                    _numOrZero(c['chargeValue']).toStringAsFixed(2),
                                    _numOrZero(c['taxRate']).toStringAsFixed(2),
                                    _numOrZero(c['taxValue']).toStringAsFixed(2),
                                    _numOrZero(c['totalAmount']).toStringAsFixed(2),
                                  ];
                                }),
                              ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'Articles',
                    trailing: Text(
                      '$totalArticles items',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _InfoGrid(
                          items: [
                            _InfoItem('Total Articles', totalArticles.toString()),
                            _InfoItem('Total Qty', articleQty.toString()),
                            _InfoItem('Total Value', articleValue.toStringAsFixed(2)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        articles.isEmpty
                            ? const _EmptyInline(text: 'No article selected')
                            : _Table(
                                columns: const [
                                  '#',
                                  'Category',
                                  'Article Name',
                                  'Location',
                                  'Qty',
                                  'Unit Price',
                                  'Total',
                                ],
                                rows: List.generate(articles.length, (i) {
                                  final a = articles[i];
                                  return [
                                    '${i + 1}',
                                    a.articleCategory,
                                    '${a.articleName} (${a.articleCode})',
                                    a.articleLocation,
                                    a.quantity.toString(),
                                    a.unitPrice.toStringAsFixed(2),
                                    a.totalPrice.toStringAsFixed(2),
                                  ];
                                }),
                              ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'Special Instructions',
                    trailing: Text(
                      '$totalInstructions items',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: instructions.isEmpty
                        ? const _EmptyInline(text: 'No instruction added')
                        : _Table(
                            columns: const [
                              '#',
                              'Type',
                              'Name',
                              'Description',
                            ],
                            rows: List.generate(instructions.length, (i) {
                              final it = instructions[i];
                              return [
                                '${i + 1}',
                                (it['instructionType'] ?? '-').toString(),
                                (it['instructionName'] ?? '-').toString(),
                                (it['description'] ?? '-').toString(),
                              ];
                            }),
                          ),
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'Invoices',
                    trailing: Text(
                      '$totalInvoices items',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: invoices.isEmpty
                        ? const _EmptyInline(text: 'No invoice added')
                        : _Table(
                            columns: const [
                              '#',
                              'Invoice No',
                              'Invoice Date',
                              'Value',
                              'e-Waybill',
                              'Expiry Date',
                            ],
                            rows: List.generate(invoices.length, (i) {
                              final inv = invoices[i];
                              return [
                                '${i + 1}',
                                (inv['invoiceNumber'] ?? '-').toString(),
                                _fmtIso(inv['invoiceDate']),
                                _numOrZero(inv['value']).toStringAsFixed(2),
                                (inv['eWaybill'] ?? '-').toString(),
                                _fmtIso(inv['expiryDate']),
                              ];
                            }),
                          ),
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'Documents',
                    trailing: Text(
                      '$totalDocuments items',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: documents.isEmpty
                        ? const _EmptyInline(text: 'No document added')
                        : _Table(
                            columns: const [
                              '#',
                              'Document Type',
                              'Document Number',
                              'Description',
                              'Files',
                            ],
                            rows: List.generate(documents.length, (i) {
                              final d = documents[i];
                              final files = (d['files'] is List)
                                  ? (d['files'] as List)
                                  : const [];
                              final fileCount = files.length;
                              return [
                                '${i + 1}',
                                (d['transactionDocument'] ?? '-').toString(),
                                (d['documentNumber'] ?? '-').toString(),
                                (d['description'] ?? '-').toString(),
                                fileCount.toString(),
                              ];
                            }),
                          ),
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'Booking Execution Plan',
                    trailing: Text(
                      '$totalJobs jobs',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: jobs.isEmpty
                        ? const _EmptyInline(text: 'No jobs available')
                        : _Table(
                            columns: const [
                              '#',
                              'Service',
                              'SubService',
                              'Job',
                              'Job Type',
                              'Job Location',
                              'Status',
                              'Mandatory',
                            ],
                            rows: List.generate(jobs.length, (i) {
                              final j = jobs[i];
                              return [
                                '${i + 1}',
                                (j['serviceName'] ?? '-').toString(),
                                (j['subServiceName'] ?? '-').toString(),
                                (j['jobName'] ?? '-').toString(),
                                (j['jobType'] ?? '-').toString(),
                                (j['jobLocation'] ?? '-').toString(),
                                (j['status'] ?? '-').toString(),
                                (j['mandatory'] == true) ? 'Yes' : 'No',
                              ];
                            }),
                          ),
                  ),
                  const SizedBox(height: 90),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;

  const _SectionCard({
    required this.title,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F091E42), // very soft shadow
            blurRadius: 8,
            spreadRadius: -2,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: scheme.primary,
                    ),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _InfoItem {
  final String label;
  final String value;
  final bool isFullWidth;
  const _InfoItem(this.label, this.value, {this.isFullWidth = false});
}

class _InfoGrid extends StatelessWidget {
  final List<_InfoItem> items;
  const _InfoGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final bool isDesktop = width > 900;
        final bool isTablet = width > 600 && width <= 900;

        return Wrap(
          spacing: 12,
          runSpacing: 10,
          children: items.map((it) {
            final val = it.value.trim().isEmpty ? '-' : it.value.trim();

            // Calculate width dynamically
            double itemWidth;
            if (it.isFullWidth) {
              itemWidth = width;
            } else {
              if (isDesktop) {
                // 3 columns on desktop
                itemWidth = (width - 24) / 3;
              } else if (isTablet) {
                // 3 columns on tablet
                itemWidth = (width - 24) / 3;
              } else {
                // 2 columns on mobile!
                itemWidth = (width - 12) / 2;
              }
            }

            return SizedBox(
              width: itemWidth,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC), // Slate-50 background
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFFE2E8F0), // Slate-200 border
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      it.label.toUpperCase(),
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: scheme.primary,
                        letterSpacing: 0.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      val,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _EmptyInline extends StatelessWidget {
  final String text;
  const _EmptyInline({required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Table extends StatelessWidget {
  final List<String> columns;
  final List<List<String>> rows;

  const _Table({required this.columns, required this.rows});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final table = DataTable(
      headingRowHeight: 36,
      dataRowMinHeight: 36,
      dataRowMaxHeight: 48,
      horizontalMargin: 12,
      columnSpacing: 16,
      headingRowColor: WidgetStatePropertyAll(
        scheme.primary.withValues(alpha: 0.06),
      ),
      showBottomBorder: true,
      dividerThickness: 1,
      columns: columns
          .map((c) => DataColumn(
                label: Text(
                  c.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: scheme.primary,
                  ),
                ),
              ))
          .toList(),
      rows: rows.map((r) {
        return DataRow(
          cells: r
              .map(
                (v) => DataCell(
                  Text(
                    v.isEmpty ? '-' : v,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                ),
              )
              .toList(),
        );
      }).toList(),
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 980),
          child: table,
        ),
      ),
    );
  }
}
