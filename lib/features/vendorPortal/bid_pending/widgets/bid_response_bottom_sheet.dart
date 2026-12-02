part of '../views/bid_pending_screen.dart';

void _openResponseBottomSheet(BuildContext context, BidListItem bid) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) => _BidResponseBottomSheet(bid: bid),
  );
}

class _BidResponseBottomSheet extends StatefulWidget {
  final BidListItem bid;

  const _BidResponseBottomSheet({required this.bid});

  @override
  State<_BidResponseBottomSheet> createState() =>
      _BidResponseBottomSheetState();
}

class _BidResponseBottomSheetState extends State<_BidResponseBottomSheet> {
  late final TextEditingController askingPriceController;
  late final TextEditingController remarksController;
  late final TextEditingController vehicleNumberController;
  late final TextEditingController driverNameController;
  late final TextEditingController driverCodeController;
  late final TextEditingController driverMobileController;
  bool interested = false;
  bool loadingDetails = false;
  bool _submitting = false;
  BidListItem? _enrichedBid;
  List<_EquipmentDetailRow> _equipmentRows = [];
  List<_HandlerDetailRow> _handlerRows = [];

  @override
  void initState() {
    super.initState();
    askingPriceController = TextEditingController();
    remarksController = TextEditingController();
    vehicleNumberController = TextEditingController();
    driverNameController = TextEditingController();
    driverCodeController = TextEditingController();
    driverMobileController = TextEditingController();
    _loadDetails();
  }

  @override
  void dispose() {
    askingPriceController.dispose();
    remarksController.dispose();
    vehicleNumberController.dispose();
    driverNameController.dispose();
    driverCodeController.dispose();
    driverMobileController.dispose();
    for (final r in _equipmentRows) {
      r.dispose();
    }
    for (final r in _handlerRows) {
      r.dispose();
    }
    super.dispose();
  }

  Future<void> _loadDetails() async {
    try {
      setState(() => loadingDetails = true);
      final controller = Get.find<BidPendingController>();
      final details = await controller.fetchBidDetails(widget.bid);
      final data = details ?? <String, dynamic>{};

      askingPriceController.text =
          (data['askingPrice'] ?? widget.bid.askingPrice)?.toString() ?? '';
      remarksController.text = '';
      vehicleNumberController.text = data['vehicleNumber']?.toString() ?? '';
      driverNameController.text = data['driverName']?.toString() ?? '';
      driverMobileController.text = data['driverContact']?.toString() ?? '';
      driverCodeController.text = data['driverCode']?.toString() ?? '';

      final supplier = data['supplier'];
      if (supplier is Map) {
        final interestedRaw = supplier['interested'];
        if (interestedRaw is bool) interested = interestedRaw;

        final supplierRemark = supplier['remark'];
        if (supplierRemark != null &&
            supplierRemark.toString().trim().isNotEmpty) {
          remarksController.text = supplierRemark.toString();
        }
        final price = supplier['price'];
        if (price != null && price.toString().trim().isNotEmpty) {
          askingPriceController.text = price.toString();
        }
        final myVehicleInfo = supplier['myVehicleInfo'];
        if (myVehicleInfo is Map) {
          final vNumber = myVehicleInfo['vehicleNumber']?.toString() ?? '';
          final dName = myVehicleInfo['driverName']?.toString() ?? '';
          final dContact = myVehicleInfo['driverContact']?.toString() ?? '';
          final dCode = myVehicleInfo['driverCode']?.toString() ?? '';
          if (vNumber.isNotEmpty) vehicleNumberController.text = vNumber;
          if (dName.isNotEmpty) driverNameController.text = dName;
          if (dContact.isNotEmpty) driverMobileController.text = dContact;
          if (dCode.isNotEmpty) driverCodeController.text = dCode;
        }
      }

      final b = widget.bid;
      String? str(String key) {
        final v = data[key]?.toString().trim();
        return (v == null || v.isEmpty || v.toLowerCase() == 'null') ? null : v;
      }

      _enrichedBid = BidListItem(
        id: b.id,
        bidNumber: b.bidNumber,
        bidType: b.bidType,
        tripNumber: str('tripNumber') ?? b.tripNumber,
        rfqNumber: b.rfqNumber,
        askingPrice: data['askingPrice'] is num
            ? data['askingPrice'] as num
            : num.tryParse(data['askingPrice']?.toString() ?? '') ??
                  b.askingPrice,
        bidDate: b.bidDate,
        createdAt: b.createdAt,
        lastResponseDate: str('lastResponseDate') ?? b.lastResponseDate,
        status: b.status,
        bidSuppliers: b.bidSuppliers,
        source: str('source') ?? b.source,
        destination: str('destination') ?? b.destination,
        startDate: str('startDate') ?? b.startDate,
        endDate: str('endDate') ?? b.endDate,
        mode: str('mode') ?? b.mode,
        vehicleType: str('vehicleType') ?? b.vehicleType,
        legBehavior: str('legBehavior') ?? b.legBehavior,
        totalWeight: str('totalWeight') ?? b.totalWeight,
        totalVolume: str('totalVolume') ?? b.totalVolume,
        customerRemark: str('remark') ?? b.customerRemark,
      );

      final rawDetails = data['details'];
      final detailBidType = (widget.bid.bidType ?? '').toUpperCase();

      if (rawDetails is List && detailBidType == 'HANDLER') {
        for (final r in _handlerRows) {
          r.dispose();
        }
        _handlerRows = rawDetails.whereType<Map>().map((d) {
          final resp = d['response'];
          final scoreRanking = resp is Map
              ? int.tryParse(resp['scoreRanking']?.toString() ?? '')
              : null;
          final detailId = (d['tripHandlerDetailId'] ?? d['detailId'] ?? d['id'])?.toString() ?? '';
          final row = _HandlerDetailRow(
            detailId: detailId,
            location: d['location']?.toString() ?? '',
            role: (d['roleName'] ?? d['role'])?.toString() ?? '',
            maxHandlers:
                int.tryParse(
                  (d['handlerCount'] ?? d['quantity'])?.toString() ?? '',
                ) ??
                1,
            timeFrom: d['timeFrom']?.toString() ?? '',
            timeTo: d['timeTo']?.toString() ?? '',
            askingPrice: d['askingPrice'] is num
                ? d['askingPrice'] as num
                : num.tryParse(d['askingPrice']?.toString() ?? ''),
            scoreRanking: scoreRanking,
          );
          if (resp is Map) {
            final rPrice = resp['price'];
            if (rPrice != null) row.priceController.text = rPrice.toString();
            final rRemark = (resp['remarks'] ?? resp['remark'])?.toString().trim() ?? '';
            if (rRemark.isNotEmpty) row.remarksController.text = rRemark;
          }
          final handlerInfo =
              d['handlerPersons'] ?? d['handlerInfo'] ?? d['handlers'];
          if (handlerInfo is List && handlerInfo.isNotEmpty) {
            row.entries = handlerInfo.whereType<Map>().map((e) {
              final entry = _HandlerPersonEntry();
              entry.handlerName.text =
                  (e['employeeName'] ?? e['handlerName'])?.toString() ?? '';
              entry.mobileNumber.text =
                  (e['employeeContact'] ?? e['mobileNumber'])?.toString() ?? '';
              entry.empCode.text = e['empCode']?.toString() ?? '';
              return entry;
            }).toList();
          }
          return row;
        }).toList();
      }

      if (rawDetails is List && detailBidType == 'EQUIPMENT') {
        for (final r in _equipmentRows) {
          r.dispose();
        }
        _equipmentRows = rawDetails.whereType<Map>().map((d) {
          final detailId = (d['tripEquipmentDetailId'] ?? d['detailId'] ?? d['id'])?.toString() ?? '';
          final row = _EquipmentDetailRow(
            detailId: detailId,
            equipmentId: d['equipmentId']?.toString() ?? '',
            equipmentName: d['equipmentName']?.toString() ?? '',
            equipmentCode: d['equipmentCode']?.toString() ?? '',
            maxQty: int.tryParse(d['quantity']?.toString() ?? '') ?? 1,
            location: d['location']?.toString() ?? '',
            timeFrom: d['timeFrom']?.toString() ?? '',
            timeTo: d['timeTo']?.toString() ?? '',
            askingPrice: d['askingPrice'] is num
                ? d['askingPrice'] as num
                : num.tryParse(d['askingPrice']?.toString() ?? ''),
          );
          final resp = d['response'];
          if (resp is Map) {
            final rPrice = resp['price'];
            if (rPrice != null) {
              row.priceController.text = rPrice.toString();
            }
            final rRemark = (resp['remarks'] ?? resp['remark'])?.toString().trim() ?? '';
            if (rRemark.isNotEmpty) row.remarksController.text = rRemark;
          }
          final eqInfo = d['equipmentInfo'];
          if (eqInfo is List && eqInfo.isNotEmpty) {
            row.entries = eqInfo.whereType<Map>().map((e) {
              final entry = _EquipmentInfoEntry();
              entry.srNo.text = e['equipmentSrNo']?.toString() ?? '';
              entry.operatorName.text = e['operatorName']?.toString() ?? '';
              entry.operatorContact.text =
                  e['operatorContact']?.toString() ?? '';
              return entry;
            }).toList();
          }
          return row;
        }).toList();
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => loadingDetails = false);
    }
  }

  Future<void> _submitBid(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    setState(() => _submitting = true);

    final bid = _enrichedBid ?? widget.bid;
    final bidType = (bid.bidType ?? '').toUpperCase();
    final controller = Get.find<BidPendingController>();

    List<Map<String, dynamic>>? equipmentResponse;
    if (bidType == 'EQUIPMENT') {
      equipmentResponse = _equipmentRows.map((r) {
        return <String, dynamic>{
          'tripEquipmentDetailId': r.detailId,
          'price': num.tryParse(r.priceController.text.trim()) ?? 0,
          'remarks': r.remarksController.text.trim(),
          'equipmentInfo': r.entries
              .where((e) => e.srNo.text.trim().isNotEmpty || e.operatorName.text.trim().isNotEmpty)
              .map(
                (e) => {
                  'equipmentSrNo': e.srNo.text.trim(),
                  'operatorName': e.operatorName.text.trim(),
                  'operatorContact': e.operatorContact.text.trim(),
                },
              )
              .toList(),
        };
      }).toList();
    }

    List<Map<String, dynamic>>? handlerResponse;
    if (bidType == 'HANDLER') {
      handlerResponse = _handlerRows.map((r) {
        return <String, dynamic>{
          'tripHandlerDetailId': r.detailId,
          'price': num.tryParse(r.priceController.text.trim()) ?? 0,
          'remarks': r.remarksController.text.trim(),
          'handlerInfo': r.entries
              .where((e) => e.handlerName.text.trim().isNotEmpty || e.mobileNumber.text.trim().isNotEmpty)
              .map(
                (e) => {
                  'employeeName': e.handlerName.text.trim(),
                  'employeeContact': e.mobileNumber.text.trim(),
                  'empCode': e.empCode.text.trim(),
                },
              )
              .toList(),
        };
      }).toList();
    }

    final error = await controller.submitResponse(
      item: bid,
      interested: interested,
      remark: remarksController.text.trim(),
      price: askingPriceController.text.trim(),
      vehicleNumber: vehicleNumberController.text.trim(),
      driverName: driverNameController.text.trim(),
      driverCode: driverCodeController.text.trim(),
      driverContact: driverMobileController.text.trim(),
      equipmentResponse: equipmentResponse,
      handlerResponse: handlerResponse,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (error == null) {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Bid submitted successfully'),
          backgroundColor: colorScheme.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      navigator.pop();
      controller.fetchBids(resetPage: true);
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  static String _or(String? v) =>
      (v == null || v.trim().isEmpty) ? '-' : v.trim();

  static TextStyle? _lbl(ThemeData t, ColorScheme s) =>
      t.textTheme.bodySmall?.copyWith(
        fontSize: 9,
        fontWeight: FontWeight.w800,
        color: s.onSurfaceVariant,
        letterSpacing: 0.5,
      );

  bool _isExpired(String? lastResponseDate) {
    final v = (lastResponseDate ?? '').trim();
    if (v.isEmpty) return false;
    try {
      final d = DateFormat('yyyy-MM-dd HH:mm:ss').parse(v, true).toLocal();
      return DateTime.now().isAfter(d);
    } catch (_) {
      try {
        final d = DateTime.parse(v.replaceFirst(' ', 'T')).toLocal();
        return DateTime.now().isAfter(d);
      } catch (_) {
        return false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bid = _enrichedBid ?? widget.bid;
    final bidType = (bid.bidType ?? '').trim().toUpperCase();
    final bidNumber = (bid.bidNumber ?? '').trim();
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isExpired = _isExpired(bid.lastResponseDate);

    return CommonFormDialog(
      title: 'Response',
      onClose: () => Navigator.of(context).pop(),
      topContent: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: isExpired
              ? scheme.errorContainer
              : scheme.surfaceContainerHighest,
          border: Border(
            bottom: BorderSide(
              color: isExpired
                  ? scheme.error.withValues(alpha: 0.5)
                  : theme.dividerColor,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_month_outlined,
              size: 13,
              color: isExpired
                  ? scheme.onErrorContainer
                  : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Text(
              'Deadline: ${_formatDate(bid.lastResponseDate)}  Hrs.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: isExpired
                    ? scheme.onErrorContainer
                    : scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (isExpired) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: scheme.error,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'EXPIRED',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onError,
                    fontWeight: FontWeight.w900,
                    fontSize: 9,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      contentPadding: EdgeInsets.fromLTRB(
        14,
        12,
        14,
        22 + bottomInset,
      ),
      content: loadingDetails
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Bid chips row ────────────────────────────────
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (bidType.isNotEmpty)
                            _PendingChip(
                              text: bidType,
                              bg: scheme.primaryContainer,
                              fg: scheme.onPrimaryContainer,
                              icon: Icons.local_shipping_outlined,
                            ),
                          Text(
                            bidNumber,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // ── Source → Destination ─────────────────────────
                      Row(
                        children: [
                          // ── Source ──
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'SOURCE',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                    color: scheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _or(bid.source),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF1E293B),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),

                          // ── Center Arrow Badge ──
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: scheme.primary.withValues(alpha: 0.08),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.arrow_forward_rounded,
                                size: 14,
                                color: scheme.primary,
                              ),
                            ),
                          ),

                          // ── Destination ──
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'DESTINATION',
                                  textAlign: TextAlign.end,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                    color: scheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _or(bid.destination),
                                  textAlign: TextAlign.end,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF1E293B),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // ── Additional Trip info (if vehicle mode/weights or trip number) ──
                      if (bidType == 'VEHICLE') ...[
                        _PendingInfoGrid(
                          theme: theme,
                          scheme: scheme,
                          tiles: [
                            if (bid.tripNumber != null && bid.tripNumber!.isNotEmpty)
                              _PendingTile(
                                'TRIP NUMBER',
                                _or(bid.tripNumber),
                                flex: 6,
                                alignment: CrossAxisAlignment.start,
                              ),
                            if (bid.rfqNumber != null && bid.rfqNumber!.isNotEmpty)
                              _PendingTile(
                                'RFQ NUMBER',
                                _or(bid.rfqNumber),
                                flex: 6,
                                alignment: CrossAxisAlignment.end,
                              ),
                            _PendingTile(
                              'MODE',
                              _or(bid.mode),
                              flex: 6,
                              alignment: CrossAxisAlignment.start,
                            ),
                            _PendingTile(
                              'VEHICLE TYPE',
                              _or(bid.vehicleType),
                              flex: 6,
                              alignment: CrossAxisAlignment.end,
                            ),
                            _PendingTile(
                              'LEG BEHAVIOR',
                              _or(bid.legBehavior),
                              flex: 12,
                              alignment: CrossAxisAlignment.start,
                            ),
                            _PendingTile(
                              'TOTAL WEIGHT',
                              _or(bid.totalWeight),
                              flex: 6,
                              alignment: CrossAxisAlignment.start,
                            ),
                            _PendingTile(
                              'TOTAL VOLUME',
                              _or(bid.totalVolume),
                              flex: 6,
                              alignment: CrossAxisAlignment.end,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],

                      // ── Customer Remark & Asking Price ───
                      if ((bid.customerRemark != null &&
                              bid.customerRemark!.trim().isNotEmpty &&
                              bid.customerRemark!.trim() != '-') ||
                          bid.askingPrice != null) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (bid.customerRemark != null &&
                                  bid.customerRemark!.trim().isNotEmpty &&
                                  bid.customerRemark!.trim() != '-') ...[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'CUSTOMER REMARK',
                                        style: _lbl(theme, scheme),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        bid.customerRemark!.trim(),
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (bid.askingPrice != null) ...[
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'ASKING PRICE',
                                        style: _lbl(theme, scheme),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '₹${bid.askingPrice}',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              color: scheme.primary,
                                            ),
                                      ),
                                    ],
                                  ),
                                ],
                              ] else if (bid.askingPrice != null) ...[
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'ASKING PRICE',
                                      style: _lbl(theme, scheme),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '₹${bid.askingPrice}',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            color: scheme.primary,
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],

                      // ── Interested + Remarks row ─────────────────────
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'INTERESTED',
                                    style: _lbl(theme, scheme),
                                  ),
                                  if (isExpired) ...[
                                    const SizedBox(width: 6),
                                    const _PendingLockedBadge(),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: Checkbox(
                                      value: interested,
                                      onChanged: isExpired
                                          ? null
                                          : (v) => setState(
                                              () => interested = v ?? false,
                                            ),
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Interested',
                                    style: theme.textTheme.bodySmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: scheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('REMARKS', style: _lbl(theme, scheme)),
                                    const SizedBox(height: 6),
                                    TextField(
                                      controller: remarksController,
                                      maxLines: 1,
                                      style: theme.textTheme.bodySmall,
                                      decoration: InputDecoration(
                                        hintText: 'Enter your remark',
                                        hintStyle: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant
                                                  .withValues(alpha: 0.6),
                                            ),
                                        isDense: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 10,
                                            ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          borderSide: BorderSide(
                                            color: theme.dividerColor
                                                .withValues(alpha: 0.4),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                      // ── Your Response bar (VEHICLE only) ─────────────
                      if (bidType == 'VEHICLE') ...[
                        Container(
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerLowest,
                            border: Border.all(
                              color: theme.dividerColor.withValues(alpha: 0.5),
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              Wrap(
                                children: [
                                  Icon(
                                    Icons.send_outlined,
                                    size: 14,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Your Response',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w900,
                                      color: scheme.primary,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 10),
                              // PRICE field
                              Wrap(
                                children: [
                                  Text('PRICE', style: _lbl(theme, scheme)),
                                  const SizedBox(width: 4),
                                  if (isExpired)
                                    const Icon(
                                      Icons.lock_outline,
                                      size: 12,
                                      color: Color(0xFFF57C00),
                                    ),
                                ],
                              ),
                              const SizedBox(width: 4),
                              SizedBox(
                                width: 100,
                                height: 25,
                                child: TextField(
                                  controller: askingPriceController,
                                  readOnly: isExpired,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: isExpired
                                        ? scheme.onSurfaceVariant
                                        : scheme.onSurface,
                                  ),
                                  decoration: InputDecoration(
                                    prefixText: '₹ ',
                                    prefixStyle: theme.textTheme.bodySmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 8,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                    disabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(7),
                                      borderSide: BorderSide(
                                        color: theme.dividerColor.withValues(
                                          alpha: 0.4,
                                        ),
                                      ),
                                    ),
                                    filled: isExpired,
                                    fillColor: scheme.surfaceContainerHighest
                                        .withValues(alpha: 0.4),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              // ASK price chip
                              if (bid.askingPrice != null) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scheme.primary.withValues(
                                      alpha: 0.12,
                                    ),
                                    borderRadius: BorderRadius.circular(7),
                                    border: Border.all(
                                      color: scheme.primary.withValues(
                                        alpha: 0.3,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    'ASK ₹${bid.askingPrice}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w900,
                                      color: scheme.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // ── Equipment section ────────────────────────────
                      if (bidType == 'EQUIPMENT' &&
                          _equipmentRows.isNotEmpty) ...[
                        _EquipmentSection(
                          rows: _equipmentRows,
                          interested: interested,
                          onChanged: () => setState(() {}),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // ── Handler section ──────────────────────────────
                      if (bidType == 'HANDLER' && _handlerRows.isNotEmpty) ...[
                        _HandlerSection(
                          rows: _handlerRows,
                          interested: interested,
                          onChanged: () => setState(() {}),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // ── Vehicle & Driver form ────────────────────────
                      if (bidType == 'VEHICLE' && interested) ...[
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: theme.dividerColor.withValues(alpha: 0.5),
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.directions_car_outlined,
                                    size: 15,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Vehicle & Driver Details',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      '(optional)',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _PendingField(
                                      label: 'Vehicle Number',
                                      hint: 'e.g. DL-01-AB-1234',
                                      controller: vehicleNumberController,
                                      textCapitalization:
                                          TextCapitalization.characters,
                                      theme: theme,
                                      scheme: scheme,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _PendingField(
                                      label: 'Driver Name',
                                      hint: 'e.g. Ramesh Kumar',
                                      controller: driverNameController,
                                      textCapitalization:
                                          TextCapitalization.words,
                                      theme: theme,
                                      scheme: scheme,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: _PendingField(
                                      label: 'Driver Code',
                                      hint: 'e.g. DRV001',
                                      controller: driverCodeController,
                                      theme: theme,
                                      scheme: scheme,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _PendingField(
                                      label: 'Driver Mobile',
                                      hint: '10-digit number',
                                      controller: driverMobileController,
                                      keyboardType: TextInputType.phone,
                                      theme: theme,
                                      scheme: scheme,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
      showCloseButton: true,
      closeButtonText: 'Close',
      onCloseButton: () => Navigator.pop(context),
      showSaveAndCloseButton: !loadingDetails,
      saveAndCloseButtonText: interested ? 'Submit Bid' : 'Done',
      isSavingAndClosing: _submitting,
      onSaveAndClose: () async {
        if (!interested) {
          Navigator.pop(context);
          return;
        }
        await _submitBid(context);
      },
    );
  }
}

// ── Labeled text field (small form field) ──────────────────────────────────────

class _PendingField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;
  final ThemeData theme;
  final ColorScheme scheme;

  const _PendingField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.theme,
    required this.scheme,
    this.keyboardType = TextInputType.text,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          style: theme.textTheme.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 11,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: theme.dividerColor.withValues(alpha: 0.6),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
