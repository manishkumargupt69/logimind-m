import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/bid_completed_controller.dart';
import '../models/bid_detail_model.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';
import 'package:transportation/features/vendorPortal/bid_pending/controllers/bid_pending_controller.dart';

void openCompletedResponseSheet(BuildContext context, BidListItem bid) {
  openCompletedResponseDialog(context, bid);
}

void openCompletedResponseDialog(BuildContext context, BidListItem bid) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) => Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: _CompletedResponseDialog(bid: bid),
    ),
  );
}

// ── Dialog widget ──────────────────────────────────────────────────────────────

class _CompletedResponseDialog extends StatefulWidget {
  final BidListItem bid;
  const _CompletedResponseDialog({required this.bid});

  @override
  State<_CompletedResponseDialog> createState() =>
      _CompletedResponseDialogState();
}

class _CompletedResponseDialogState extends State<_CompletedResponseDialog> {
  bool _loading = true;
  BidDetailModel? _model;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final c = Get.find<BidCompletedController>();
      final result = await c.fetchBidDetails(widget.bid.id);
      if (mounted) {
        setState(() {
          _model = result;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
        maxWidth: MediaQuery.of(context).size.width * 0.95,
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Header Bar (JobSheet style) ──────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Response',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_model == null)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'Could not load bid details.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            Flexible(
              child: _ResponseBody(
                model: _model!,
                fallback: widget.bid,
                bottomInset: bottomInset,
              ),
            ),
        ],
      ),
    );
  }
}

// ── Body — interactive, bound to BidDetailModel ───────────────────────────────

class _ResponseBody extends StatefulWidget {
  final BidDetailModel model;
  final BidListItem fallback;
  final double bottomInset;

  const _ResponseBody({
    required this.model,
    required this.fallback,
    required this.bottomInset,
  });

  @override
  State<_ResponseBody> createState() => _ResponseBodyState();
}

class _ResponseBodyState extends State<_ResponseBody> {
  late bool _interested;
  bool _submitting = false;

  late final TextEditingController _priceCtrl;
  late final TextEditingController _remarksCtrl;
  late final TextEditingController _vehicleCtrl;
  late final TextEditingController _driverNameCtrl;
  late final TextEditingController _driverCodeCtrl;
  late final TextEditingController _driverMobileCtrl;

  List<_CompletedHandlerMutable> _handlerMutables = [];

  @override
  void initState() {
    super.initState();
    final vi = widget.model.supplier?.myVehicleInfo;
    _interested = widget.model.supplier?.interested ?? true;
    final existingPrice =
        widget.model.supplier?.response?.price ?? widget.model.supplier?.price;
    _priceCtrl = TextEditingController(
      text: existingPrice != null ? existingPrice.toString() : '',
    );
    _remarksCtrl = TextEditingController(
      text: widget.model.supplier?.remark ?? '',
    );
    _vehicleCtrl = TextEditingController(text: vi?.vehicleNumber ?? '');
    _driverNameCtrl = TextEditingController(text: vi?.driverName ?? '');
    _driverCodeCtrl = TextEditingController(text: vi?.driverCode ?? '');
    _driverMobileCtrl = TextEditingController(text: vi?.driverContact ?? '');

    if (widget.model.bidType.toUpperCase() == 'HANDLER') {
      _handlerMutables = widget.model.details.map((item) {
        final m = _CompletedHandlerMutable(
          tripHandlerDetailId:
              item.response?.tripHandlerDetailId ?? item.detailId ?? '',
          maxHandlers: item.handlerCount ?? 1,
          initialPrice: item.response?.price?.toString() ?? '',
          initialRemarks: item.response?.remarks ?? '',
        );
        m.entries = item.handlerInfo.map((h) {
          final e = _CompletedHandlerEntry();
          e.name.text = h.handlerName ?? '';
          e.mobile.text = h.mobileNumber ?? '';
          e.empCode.text = h.empCode ?? '';
          return e;
        }).toList();
        return m;
      }).toList();
    }
  }

  @override
  void dispose() {
    _priceCtrl.dispose();
    _remarksCtrl.dispose();
    _vehicleCtrl.dispose();
    _driverNameCtrl.dispose();
    _driverCodeCtrl.dispose();
    _driverMobileCtrl.dispose();
    for (final m in _handlerMutables) {
      m.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final model = widget.model;
    if (model.bidId.isEmpty) return;
    setState(() => _submitting = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final nav = Navigator.of(context);
    final bidType = model.bidType.toUpperCase();
    try {
      final c = Get.find<BidCompletedController>();
      String? error;

      if (bidType == 'HANDLER') {
        final responseItems = _handlerMutables.map((m) {
          return <String, dynamic>{
            'tripHandlerDetailId': m.tripHandlerDetailId,
            if (m.priceCtrl.text.trim().isNotEmpty)
              'price': num.tryParse(m.priceCtrl.text.trim()),
            'remarks': m.remarksCtrl.text.trim(),
            'handlerInfo': m.entries
                .where((e) => e.name.text.trim().isNotEmpty)
                .map(
                  (e) => {
                    'handlerName': e.name.text.trim(),
                    'mobileNumber': e.mobile.text.trim(),
                    'empCode': e.empCode.text.trim(),
                  },
                )
                .toList(),
          };
        }).toList();
        error = await c.submitHandlerResponse(
          bidId: model.bidId,
          interested: _interested,
          remark: model.supplier?.remark ?? '',
          response: responseItems,
        );
      } else {
        final existingPrice =
            widget.model.supplier?.response?.price ?? widget.model.supplier?.price;
        final finalPrice = existingPrice is num
            ? existingPrice
            : num.tryParse(_priceCtrl.text.trim());
        final finalRemark = (widget.model.supplier?.remark != null &&
                widget.model.supplier!.remark!.trim().isNotEmpty)
            ? widget.model.supplier!.remark!.trim()
            : _remarksCtrl.text.trim();

        error = await c.submitVehicleDetails(
          bidId: model.bidId,
          interested: _interested,
          vehicleNumber: _vehicleCtrl.text.trim(),
          driverName: _driverNameCtrl.text.trim(),
          driverCode: _driverCodeCtrl.text.trim(),
          driverContact: _driverMobileCtrl.text.trim(),
          remark: finalRemark,
          price: finalPrice,
        );
      }

      if (!mounted) return;
      if (error == null) {
        nav.pop();
        c.fetchBids(resetPage: true);
        messenger?.showSnackBar(
          SnackBar(
            content: const Text('Response submitted successfully'),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      } else {
        messenger?.showSnackBar(SnackBar(content: Text(error)));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  // ── date helpers ──────────────────────────────────────────────────
  static String _fmt(String? raw) {
    final v = (raw ?? '').trim();
    if (v.isEmpty) return '-';
    try {
      return DateFormat(
        'dd-MMM-yyyy, HH:mm',
      ).format(DateFormat('yyyy-MM-dd HH:mm:ss').parse(v, true).toLocal());
    } catch (_) {
      try {
        return DateFormat(
          'dd-MMM-yyyy, HH:mm',
        ).format(DateTime.parse(v.replaceFirst(' ', 'T')).toLocal());
      } catch (_) {
        return v;
      }
    }
  }

  static String _fmtShort(String? raw) {
    final v = (raw ?? '').trim();
    if (v.isEmpty) return '-';
    try {
      return DateFormat(
        'dd-MMM-yyyy',
      ).format(DateFormat('yyyy-MM-dd HH:mm:ss').parse(v, true).toLocal());
    } catch (_) {
      try {
        return DateFormat(
          'dd-MMM-yyyy',
        ).format(DateTime.parse(v.replaceFirst(' ', 'T')).toLocal());
      } catch (_) {
        return v;
      }
    }
  }

  static bool _isExpired(String? raw) {
    if (raw == null || raw.isEmpty) return false;
    try {
      return DateTime.parse(
        raw.replaceFirst(' ', 'T'),
      ).toLocal().isBefore(DateTime.now());
    } catch (_) {
      return false;
    }
  }

  static String _or(String? v) =>
      (v == null || v.trim().isEmpty) ? '-' : v.trim();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final model = widget.model;

    final bidType = model.bidType.toUpperCase();
    final isExpired = _isExpired(model.lastResponseDate);
    final supplier = model.supplier;
    final supplierResp = supplier?.response;

    final showVehicleForm =
        _interested && bidType == 'VEHICLE' && supplier != null;
    // For HANDLER/EQUIPMENT the overall supplier response bar doesn't apply
    // (price/remarks are per detail-row). Only show it for VEHICLE type.
    final showResponseBar = supplier != null && bidType == 'VEHICLE';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Full-width Deadline banner (edge-to-edge directly below header) ────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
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
                'Deadline: ${_fmt(model.lastResponseDate)}  Hrs.',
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

        // ── Scrollable Body with standard padding ────
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(14, 12, 14, 22 + widget.bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // ── Bid chips row ────────────────────────────────
              Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (bidType.isNotEmpty)
              _Chip(
                text: bidType,
                bg: scheme.primaryContainer,
                fg: scheme.onPrimaryContainer,
                icon: Icons.local_shipping_outlined,
              ),
            Text(
              model.bidNumber,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // ── Source → Destination ────────────────────────────────────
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
                    _or(model.source),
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
              padding: const EdgeInsets.symmetric(horizontal: 10),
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
                    _or(model.destination),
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

        // ── Additional Vehicle Info ────────────────────────────────
        if (bidType == 'VEHICLE') ...[
          _InfoGrid(
            theme: theme,
            scheme: scheme,
            tiles: [
              _Tile(
                'MODE',
                _or(model.mode),
                flex: 6,
                alignment: CrossAxisAlignment.start,
              ),
              _Tile(
                'VEHICLE TYPE',
                _or(model.vehicleType),
                flex: 6,
                alignment: CrossAxisAlignment.end,
              ),
              _Tile(
                'LEG BEHAVIOR',
                _or(model.legBehavior),
                flex: 12,
                alignment: CrossAxisAlignment.start,
              ),
              _Tile(
                'TOTAL WEIGHT',
                _or(model.totalWeight),
                flex: 6,
                alignment: CrossAxisAlignment.start,
              ),
              _Tile(
                'TOTAL VOLUME',
                _or(model.totalVolume),
                flex: 6,
                alignment: CrossAxisAlignment.end,
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],

        // ── Customer Remark & Asking Price ──
        if ((model.remark != null &&
                model.remark!.trim().isNotEmpty &&
                model.remark!.trim() != '-') ||
            model.askingPrice != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (model.remark != null &&
                    model.remark!.trim().isNotEmpty &&
                    model.remark!.trim() != '-') ...[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('CUSTOMER REMARK', style: _lbl(theme, scheme)),
                        const SizedBox(height: 2),
                        Text(
                          model.remark!.trim(),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (model.askingPrice != null) ...[
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('ASKING PRICE', style: _lbl(theme, scheme)),
                        const SizedBox(height: 2),
                        Text(
                          '₹${model.askingPrice}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ] else if (model.askingPrice != null) ...[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ASKING PRICE', style: _lbl(theme, scheme)),
                      const SizedBox(height: 2),
                      Text(
                        '₹${model.askingPrice}',
                        style: theme.textTheme.bodyMedium?.copyWith(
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

        // ── INTERESTED + REMARKS ────────────────────────────────────
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('INTERESTED', style: _lbl(theme, scheme)),
                    if (isExpired) ...[
                      const SizedBox(width: 6),
                      _LockedBadge(),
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
                        value: _interested,
                        onChanged: isExpired
                            ? null
                            : (v) =>
                                  setState(() => _interested = v ?? false),
                        materialTapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Interested',
                      style: theme.textTheme.bodySmall?.copyWith(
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
                  TextFormField(
                    initialValue: supplier?.remark,
                    readOnly: true,
                    enabled: false,
                    maxLines: 1,
                    style: theme.textTheme.bodySmall,
                    decoration: InputDecoration(
                      hintText: 'Enter your overall remark (optional)',
                      hintStyle: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant.withValues(
                          alpha: 0.6,
                        ),
                      ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: theme.dividerColor.withValues(alpha: 0.4),
                        ),
                      ),
                      filled: true,
                      fillColor: scheme.surfaceContainerHighest.withValues(
                        alpha: 0.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // ── Your Response inline bar ─────────────────────────────────
        if (showResponseBar) ...[
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              border: Border.all(
                color: theme.dividerColor.withValues(alpha: 0.5),
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                Wrap(
                  children: [
                    Icon(Icons.send_outlined, size: 14, color: scheme.primary),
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
                    controller: _priceCtrl,
                    readOnly: isExpired,
                    keyboardType: const TextInputType.numberWithOptions(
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
                      prefixStyle: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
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
                          color: theme.dividerColor.withValues(alpha: 0.4),
                        ),
                      ),
                      filled: isExpired,
                      fillColor: scheme.surfaceContainerHighest.withValues(
                        alpha: 0.4,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // ASK price chip
                if (model.askingPrice != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: scheme.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      'ASK ₹${model.askingPrice}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                // Score ranking
                if (supplierResp?.scoreRanking != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.tertiaryContainer.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      'SCORE RANKING  #${supplierResp!.scoreRanking}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: scheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                // REMARKS (always locked for VEHICLE)
                SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('REMARKS', style: _lbl(theme, scheme)),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.lock_outline,
                            size: 12,
                            color: Color(0xFFF57C00),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      TextField(
                        controller: _remarksCtrl,
                        readOnly: true,
                        style: theme.textTheme.bodySmall,
                        decoration: InputDecoration(
                          hintText: '-',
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
                              color: theme.dividerColor.withValues(alpha: 0.4),
                            ),
                          ),
                          filled: true,
                          fillColor: scheme.surfaceContainerHighest.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // ── Deadline warning banner ──────────────────────────────────
          if (isExpired)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFFCA28)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_outlined,
                    size: 13,
                    color: Color(0xFFF57C00),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Deadline passed — rates & remarks are locked.'
                      ' Vehicle & driver details can still be updated.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF7B4F00),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
        const SizedBox(height: 12),

        // ── Handler details ─────────────────────────────────────────
        if (bidType == 'HANDLER' && model.details.isNotEmpty) ...[
          _HandlerDetailsView(
            model: widget.model,
            details: model.details,
            mutableHandlers: _handlerMutables,
            onChanged: () => setState(() {}),
            theme: theme,
            scheme: scheme,
          ),
          const SizedBox(height: 12),
        ],

        // ── Equipment details ───────────────────────────────────────
        if (bidType == 'EQUIPMENT' && model.details.isNotEmpty) ...[
          _EquipmentDetailsView(
            details: model.details,
            theme: theme,
            scheme: scheme,
          ),
          const SizedBox(height: 12),
        ],

        // ── GOODS AND SERVICES details ──────────────────────────────
        if (bidType == 'GOODS_AND_SERVICES' && model.details.isNotEmpty) ...[
          _GoodsAndServicesDetailsView(
            details: model.details,
            theme: theme,
            scheme: scheme,
          ),
          const SizedBox(height: 12),
        ],

        // ── Vehicle & Driver Details form ───────────────────────────
        if (showVehicleForm) ...[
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
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _Field(
                        label: 'Vehicle Number',
                        hint: 'e.g. DL-01-AB-1234',
                        controller: _vehicleCtrl,
                        textCapitalization: TextCapitalization.characters,
                        theme: theme,
                        scheme: scheme,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Field(
                        label: 'Driver Name',
                        hint: 'e.g. Ramesh Kumar',
                        controller: _driverNameCtrl,
                        textCapitalization: TextCapitalization.words,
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
                      child: _Field(
                        label: 'Driver Code',
                        hint: 'e.g. DRV001',
                        controller: _driverCodeCtrl,
                        theme: theme,
                        scheme: scheme,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Field(
                        label: 'Driver Mobile',
                        hint: '10-digit number',
                        controller: _driverMobileCtrl,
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
          ),
        ),

        // ── Footer buttons (JobSheet style) ──────────────────────
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            border: Border(top: BorderSide(color: Colors.grey.shade200)),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left Side: Close Button
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                  foregroundColor: Colors.grey.shade700,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 0,
                  ),
                ),
                child: const Text(
                  'Close',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Right Side: Submit Bid Button
              ElevatedButton(
                onPressed: _submitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: scheme.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 0,
                  ),
                ),
                child: _submitting
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Submit Bid',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static TextStyle? _lbl(ThemeData t, ColorScheme s) =>
      t.textTheme.bodySmall?.copyWith(
        fontSize: 9,
        fontWeight: FontWeight.w800,
        color: s.onSurfaceVariant,
        letterSpacing: 0.5,
      );
}

// ── Labeled text field ────────────────────────────────────────────────────────

class _Field extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;
  final ThemeData theme;
  final ColorScheme scheme;

  const _Field({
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

// ── Handler details section ───────────────────────────────────────────────────

class _HandlerDetailsView extends StatelessWidget {
  final List<BidDetailItem> details;
  final BidDetailModel model;
  final List<_CompletedHandlerMutable> mutableHandlers;
  final VoidCallback onChanged;
  final ThemeData theme;
  final ColorScheme scheme;

  const _HandlerDetailsView({
    required this.model,
    required this.details,
    required this.mutableHandlers,
    required this.onChanged,
    required this.theme,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.people_alt_outlined, size: 15, color: scheme.primary),
            const SizedBox(width: 6),
            Text(
              'Handler Details',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...details.asMap().entries.map(
          (e) => _HandlerItemCard(
            item: e.value,
            model: model,
            mutable: mutableHandlers.length > e.key
                ? mutableHandlers[e.key]
                : null,
            onChanged: onChanged,
            theme: theme,
            scheme: scheme,
          ),
        ),
      ],
    );
  }
}

class _HandlerItemCard extends StatelessWidget {
  final BidDetailItem item;
  final BidDetailModel model;
  final _CompletedHandlerMutable? mutable;
  final VoidCallback? onChanged;
  final ThemeData theme;
  final ColorScheme scheme;

  const _HandlerItemCard({
    required this.model,
    required this.item,
    required this.theme,
    required this.scheme,
    this.mutable,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final resp = item.response;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Header Bar ──────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.06),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.location ?? 'Location',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF1E3A8A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (item.roleName != null && item.roleName!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          item.roleName!,
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (item.handlerCount != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0E7FF),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${item.handlerCount} Handlers',
                      style: const TextStyle(
                        color: Color(0xFF3730A3),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // ── Card Body ──────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _InfoGrid(
                  theme: theme,
                  scheme: scheme,
                  bordered: false,
                  tiles: [
                    _Tile('TIME FROM', _ResponseBodyState._fmt(item.timeFrom)),
                    _Tile('TIME TO', _ResponseBodyState._fmt(item.timeTo)),
                    if (item.askingPrice != null)
                      _Tile('ASKING PRICE', '₹${item.askingPrice}'),
                    if (resp != null) ...[
                      if (resp.scoreRanking != null)
                        _Tile('SCORE RANKING', '#${resp.scoreRanking}'),
                      if (resp.price != null)
                        _Tile('YOUR PRICE', '₹${resp.price}'),
                      if (resp.ranking != null) _Tile('RANKING', resp.ranking!),
                      if (resp.remarks != null)
                        _Tile('YOUR REMARKS', resp.remarks!),
                    ],
                  ],
                ),
                if (mutable != null && model.supplier!.interested == true) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await showDialog<void>(
                          context: context,
                          builder: (_) => _CompletedHandlerPersonsDialog(
                            mutable: mutable!,
                            onSaved: onChanged ?? () {},
                          ),
                        );
                        onChanged?.call();
                      },
                      icon: const Icon(Icons.people_alt_outlined, size: 16),
                      label: Builder(
                        builder: (context) {
                          final count = mutable!.entries.length;
                          final max = mutable!.maxHandlers;
                          return Text.rich(
                            TextSpan(
                              children: [
                                const TextSpan(
                                  text: 'Add / Edit  ',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                TextSpan(
                                  text: '$count / $max',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: count >= max
                                        ? scheme.primary
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: scheme.primary.withValues(alpha: 0.04),
                        foregroundColor: scheme.primary,
                        side: BorderSide(
                          color: scheme.primary.withValues(alpha: 0.3),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ] else if (item.handlerInfo.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Handler Persons (${item.handlerInfo.length})',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ...item.handlerInfo.map(
                    (h) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 14,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              h.displayText,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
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
          ),
        ],
      ),
    );
  }
}

// ── Equipment details section ─────────────────────────────────────────────────

class _EquipmentDetailsView extends StatelessWidget {
  final List<BidDetailItem> details;
  final ThemeData theme;
  final ColorScheme scheme;

  const _EquipmentDetailsView({
    required this.details,
    required this.theme,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.construction_outlined,
              size: 15,
              color: scheme.primary,
            ),
            const SizedBox(width: 6),
            Text(
              'Equipment Details',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...details.map((item) {
          final resp = item.response;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Header Bar ────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.06),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          item.equipmentName ?? 'Equipment',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Color(0xFF1E3A8A),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (item.equipmentCode != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE0E7FF),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item.equipmentCode!,
                            style: const TextStyle(
                              color: Color(0xFF3730A3),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                      if (item.quantity != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Qty: ${item.quantity}',
                            style: TextStyle(
                              color: scheme.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // ── Card Body ────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _InfoGrid(
                        theme: theme,
                        scheme: scheme,
                        bordered: false,
                        tiles: [
                          _Tile(
                            'TIME FROM',
                            _ResponseBodyState._fmt(item.timeFrom),
                          ),
                          _Tile(
                            'TIME TO',
                            _ResponseBodyState._fmt(item.timeTo),
                          ),
                          if (item.askingPrice != null)
                            _Tile('ASKING PRICE', '₹${item.askingPrice}'),
                          if (resp != null) ...[
                            if (resp.scoreRanking != null)
                              _Tile('SCORE RANKING', '#${resp.scoreRanking}'),
                            if (resp.price != null)
                              _Tile('YOUR PRICE', '₹${resp.price}'),
                            if (resp.ranking != null)
                              _Tile('RANKING', resp.ranking!),
                            if (resp.remarks != null)
                              _Tile('YOUR REMARKS', resp.remarks!),
                          ],
                        ],
                      ),
                      if (item.equipmentInfo.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Equipments (${item.equipmentInfo.length})',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ...item.equipmentInfo.map(
                          (eq) => Container(
                            margin: const EdgeInsets.only(bottom: 4),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest.withValues(
                                alpha: 0.4,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  eq.equipmentSrNo ?? '-',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  eq.operatorName ?? '-',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

// ── Goods and Services details section ───────────────────────────────────────

class _GoodsAndServicesDetailsView extends StatelessWidget {
  final List<BidDetailItem> details;
  final ThemeData theme;
  final ColorScheme scheme;

  const _GoodsAndServicesDetailsView({
    required this.details,
    required this.theme,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.inventory_2_outlined, size: 15, color: scheme.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'GOODS AND SERVICES',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            _LockedBadge(label: 'Locked'),
          ],
        ),
        const SizedBox(height: 10),
        ...details.map((item) {
          final resp = item.response;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: theme.dividerColor.withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _ResponseBodyState._or(item.itemName),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                _InfoGrid(
                  theme: theme,
                  scheme: scheme,
                  bordered: false,
                  tiles: [
                    _Tile('QTY', item.quantity?.toString() ?? '-'),
                    _Tile('UOM', _ResponseBodyState._or(item.uom)),
                    if (item.specifications != null &&
                        item.specifications!.trim().isNotEmpty)
                      _Tile('SPECS', item.specifications!),
                    _Tile(
                      'EXP. DELIVERY',
                      _ResponseBodyState._fmtShort(item.expectedDeliveryDate),
                    ),
                    if (resp != null) ...[
                      if (resp.price != null)
                        _Tile('PRICE', '₹${resp.price}'),
                      if (resp.scoreRanking != null)
                        _Tile('SCORE RANKING', resp.scoreRanking.toString()),
                      if (resp.remarks != null)
                        _Tile('REMARKS', resp.remarks!),
                    ],
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

// ── Shared small widgets ──────────────────────────────────────────────────────

class _Tile {
  final String label;
  final String value;
  final int flex;
  final CrossAxisAlignment alignment;
  const _Tile(
    this.label,
    this.value, {
    this.flex = 6,
    this.alignment = CrossAxisAlignment.start,
  });
}

class _InfoGrid extends StatelessWidget {
  final ThemeData theme;
  final ColorScheme scheme;
  final List<_Tile> tiles;
  final bool bordered;

  const _InfoGrid({
    required this.theme,
    required this.scheme,
    required this.tiles,
    this.bordered = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: bordered
          ? BoxDecoration(
              color: scheme.surfaceContainerLowest,
              border: Border.all(
                color: theme.dividerColor.withValues(alpha: 0.5),
              ),
              borderRadius: BorderRadius.circular(10),
            )
          : null,
      padding: bordered
          ? const EdgeInsets.symmetric(horizontal: 14, vertical: 12)
          : EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalWidth = constraints.maxWidth;
          return Wrap(
            spacing: 8,
            runSpacing: 10,
            children: tiles.map((t) {
              final double itemWidth;
              if (t.flex == 12) {
                itemWidth = totalWidth;
              } else if (t.flex == 4) {
                itemWidth = (totalWidth - 16) / 3;
              } else {
                itemWidth = (totalWidth - 8) / 2;
              }

              final isEnd = t.alignment == CrossAxisAlignment.end;
              final isCenter = t.alignment == CrossAxisAlignment.center;

              return SizedBox(
                width: itemWidth,
                child: Column(
                  crossAxisAlignment: t.alignment,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      t.label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurfaceVariant,
                        letterSpacing: 0.4,
                      ),
                      textAlign: isEnd
                          ? TextAlign.right
                          : (isCenter ? TextAlign.center : TextAlign.left),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      t.value,
                      maxLines: t.flex == 12 ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: isEnd
                          ? TextAlign.right
                          : (isCenter ? TextAlign.center : TextAlign.left),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                        color: scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  final IconData? icon;

  const _Chip({
    required this.text,
    required this.bg,
    required this.fg,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: fg.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Handler person entry (mutable) ────────────────────────────────────────────

class _CompletedHandlerEntry {
  final TextEditingController name = TextEditingController();
  final TextEditingController mobile = TextEditingController();
  final TextEditingController empCode = TextEditingController();

  void dispose() {
    name.dispose();
    mobile.dispose();
    empCode.dispose();
  }
}

class _CompletedHandlerMutable {
  final String tripHandlerDetailId;
  final int maxHandlers;
  final TextEditingController priceCtrl;
  final TextEditingController remarksCtrl;
  List<_CompletedHandlerEntry> entries;

  _CompletedHandlerMutable({
    required this.tripHandlerDetailId,
    required this.maxHandlers,
    String initialPrice = '',
    String initialRemarks = '',
  }) : priceCtrl = TextEditingController(text: initialPrice),
       remarksCtrl = TextEditingController(text: initialRemarks),
       entries = [];

  void dispose() {
    priceCtrl.dispose();
    remarksCtrl.dispose();
    for (final e in entries) {
      e.dispose();
    }
  }
}

// ── Handler persons dialog ────────────────────────────────────────────────────

class _CompletedHandlerPersonsDialog extends StatefulWidget {
  final _CompletedHandlerMutable mutable;
  final VoidCallback onSaved;

  const _CompletedHandlerPersonsDialog({
    required this.mutable,
    required this.onSaved,
  });

  @override
  State<_CompletedHandlerPersonsDialog> createState() =>
      _CompletedHandlerPersonsDialogState();
}

class _CompletedHandlerPersonsDialogState
    extends State<_CompletedHandlerPersonsDialog> {
  late List<_CompletedHandlerEntry> _entries;

  @override
  void initState() {
    super.initState();
    _entries = widget.mutable.entries.map((e) {
      final copy = _CompletedHandlerEntry();
      copy.name.text = e.name.text;
      copy.mobile.text = e.mobile.text;
      copy.empCode.text = e.empCode.text;
      return copy;
    }).toList();
    if (_entries.isEmpty) _entries.add(_CompletedHandlerEntry());
  }

  @override
  void dispose() {
    for (final e in _entries) {
      e.dispose();
    }
    super.dispose();
  }

  void _addEntry() {
    if (_entries.length >= widget.mutable.maxHandlers) return;
    setState(() => _entries.add(_CompletedHandlerEntry()));
  }

  void _removeEntry(int index) {
    setState(() {
      _entries[index].dispose();
      _entries.removeAt(index);
    });
  }

  void _save() {
    for (final e in widget.mutable.entries) {
      e.dispose();
    }
    widget.mutable.entries = _entries.map((e) {
      final saved = _CompletedHandlerEntry();
      saved.name.text = e.name.text;
      saved.mobile.text = e.mobile.text;
      saved.empCode.text = e.empCode.text;
      return saved;
    }).toList();
    widget.onSaved();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final atMax = _entries.length >= widget.mutable.maxHandlers;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Header ──────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Handler Details',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 16, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          // ── Price & Remarks fields ───────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Price
                Expanded(
                  child: CustomTextField(
                    label: 'PRICE (₹)',
                    hintText: 'e.g. 5000',
                    controller: widget.mutable.priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Remarks
                Expanded(
                  child: CustomTextField(
                    label: 'REMARKS',
                    hintText: 'Optional',
                    controller: widget.mutable.remarksCtrl,
                  ),
                ),
              ],
            ),
          ),
          // ── Entry list ───────────────────────────────────────────
          Flexible(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              shrinkWrap: true,
              itemCount: _entries.length,
              itemBuilder: (context, i) {
                final e = _entries[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest.withValues(
                      alpha: 0.35,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: theme.dividerColor.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: CustomTextField(
                              label: 'Handler #${i + 1} Name',
                              isRequired: true,
                              hintText: 'e.g. Ramesh Kumar',
                              controller: e.name,
                              textCapitalization: TextCapitalization.words,
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => _removeEntry(i),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              height: 38,
                              width: 38,
                              decoration: BoxDecoration(
                                color: scheme.error.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: scheme.error.withValues(alpha: 0.2),
                                ),
                              ),
                              child: Icon(
                                Icons.delete_outline,
                                color: scheme.error,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              label: 'Mobile Number',
                              isRequired: true,
                              hintText: '10-digit number',
                              controller: e.mobile,
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(10),
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: CustomTextField(
                              label: 'Emp Code',
                              hintText: 'e.g. EMP001',
                              controller: e.empCode,
                              textCapitalization:
                                  TextCapitalization.characters,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          // ── Add button & Max count message in same line ──────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: Row(
              children: [
                OutlinedButton.icon(
                  onPressed: atMax ? null : _addEntry,
                  icon: Icon(
                    Icons.add,
                    size: 16,
                    color: atMax
                        ? scheme.onSurface.withValues(alpha: 0.35)
                        : scheme.primary,
                  ),
                  label: Text(
                    'Add Handler',
                    style: TextStyle(
                      color: atMax
                          ? scheme.onSurface.withValues(alpha: 0.35)
                          : scheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: atMax
                          ? scheme.outline.withValues(alpha: 0.3)
                          : scheme.primary.withValues(alpha: 0.5),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                  ),
                ),
                if (atMax) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.info_outline, size: 13, color: scheme.error),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'Maximum handler count reached.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.error,
                              fontSize: 10.5,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          // ── Footer buttons (JobSheet style) ──────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left Side: Close Button
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                    foregroundColor: Colors.grey.shade700,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 0,
                    ),
                  ),
                  child: const Text(
                    'Close',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                // Right Side: Save Details Button
                ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: scheme.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 0,
                    ),
                  ),
                  child: const Text(
                    'Save Details',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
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

class _LockedBadge extends StatelessWidget {
  final String label;

  const _LockedBadge({this.label = 'LOCKED'});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 0),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3CD),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFFCA28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_outline, size: 11, color: Color(0xFFF57C00)),
          const SizedBox(width: 3),
          Text(
            'LOCKED',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: const Color(0xFFF57C00),
            ),
          ),
        ],
      ),
    );
  }
}
