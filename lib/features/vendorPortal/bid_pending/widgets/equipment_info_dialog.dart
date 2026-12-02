part of '../views/bid_pending_screen.dart';

class _EquipmentInfoDialog extends StatefulWidget {
  final _EquipmentDetailRow row;
  final VoidCallback onSaved;

  const _EquipmentInfoDialog({required this.row, required this.onSaved});

  @override
  State<_EquipmentInfoDialog> createState() => _EquipmentInfoDialogState();
}

class _EquipmentInfoDialogState extends State<_EquipmentInfoDialog> {
  late List<_EquipmentInfoEntry> _entries;

  @override
  void initState() {
    super.initState();
    _entries = widget.row.entries.map((e) {
      final copy = _EquipmentInfoEntry();
      copy.srNo.text = e.srNo.text;
      copy.operatorName.text = e.operatorName.text;
      copy.operatorContact.text = e.operatorContact.text;
      return copy;
    }).toList();
    if (_entries.isEmpty) _entries.add(_EquipmentInfoEntry());
  }

  @override
  void dispose() {
    for (final e in _entries) {
      e.dispose();
    }
    super.dispose();
  }

  void _addEntry() {
    if (_entries.length >= widget.row.maxQty) return;
    setState(() => _entries.add(_EquipmentInfoEntry()));
  }

  void _removeEntry(int index) {
    setState(() {
      _entries[index].dispose();
      _entries.removeAt(index);
    });
  }

  void _save() {
    for (final e in widget.row.entries) {
      e.dispose();
    }
    widget.row.entries = _entries.map((e) {
      final saved = _EquipmentInfoEntry();
      saved.srNo.text = e.srNo.text;
      saved.operatorName.text = e.operatorName.text;
      saved.operatorContact.text = e.operatorContact.text;
      return saved;
    }).toList();
    widget.onSaved();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final atMax = _entries.length >= widget.row.maxQty;

    return CommonFormDialog(
      title: 'Equipment Details',
      topContent: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
        child: Text(
          widget.row.equipmentName,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: scheme.primary,
          ),
        ),
      ),
      contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      content: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _entries.length,
        itemBuilder: (context, i) {
          final e = _entries[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: theme.dividerColor.withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Equipment #${i + 1} SR No',
                        isRequired: true,
                        hintText: 'e.g. EQ001',
                        controller: e.srNo,
                        textCapitalization: TextCapitalization.characters,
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
                        label: 'Operator Name',
                        hintText: 'e.g. Suresh',
                        controller: e.operatorName,
                        textCapitalization: TextCapitalization.words,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CustomTextField(
                        label: 'Operator Contact',
                        hintText: '10-digit number',
                        controller: e.operatorContact,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(10),
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
      bottomContent: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
        child: Row(
          children: [
            OutlinedButton.icon(
              onPressed: atMax ? null : _addEntry,
              icon: Icon(Icons.add,
                  size: 16,
                  color: atMax
                      ? scheme.onSurface.withValues(alpha: 0.35)
                      : scheme.primary),
              label: Text(
                'Add Equipment',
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
                    borderRadius: BorderRadius.circular(17)),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 8),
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
                        'Maximum equipment count reached.',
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
      showCloseButton: true,
      closeButtonText: 'Close',
      onClose: () => Navigator.pop(context),
      showSaveAndCloseButton: true,
      saveAndCloseButtonText: 'Save Details',
      onSaveAndClose: _save,
    );
  }
}
