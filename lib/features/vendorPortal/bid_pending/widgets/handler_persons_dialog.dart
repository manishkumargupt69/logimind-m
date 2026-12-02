part of '../views/bid_pending_screen.dart';

class _HandlerPersonsDialog extends StatefulWidget {
  final _HandlerDetailRow row;
  final VoidCallback onSaved;

  const _HandlerPersonsDialog({required this.row, required this.onSaved});

  @override
  State<_HandlerPersonsDialog> createState() => _HandlerPersonsDialogState();
}

class _HandlerPersonsDialogState extends State<_HandlerPersonsDialog> {
  late List<_HandlerPersonEntry> _entries;

  @override
  void initState() {
    super.initState();
    _entries = widget.row.entries.map((e) {
      final copy = _HandlerPersonEntry();
      copy.handlerName.text = e.handlerName.text;
      copy.mobileNumber.text = e.mobileNumber.text;
      copy.empCode.text = e.empCode.text;
      return copy;
    }).toList();
    if (_entries.isEmpty) _entries.add(_HandlerPersonEntry());
  }

  @override
  void dispose() {
    for (final e in _entries) {
      e.dispose();
    }
    super.dispose();
  }

  void _addEntry() {
    if (_entries.length >= widget.row.maxHandlers) return;
    setState(() => _entries.add(_HandlerPersonEntry()));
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
      final saved = _HandlerPersonEntry();
      saved.handlerName.text = e.handlerName.text;
      saved.mobileNumber.text = e.mobileNumber.text;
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
    final atMax = _entries.length >= widget.row.maxHandlers;
    final location = widget.row.location.isEmpty
        ? 'Handler'
        : widget.row.location;

    return CommonFormDialog(
      title: 'Handler Details — $location',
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
                        controller: e.handlerName,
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
                        controller: e.mobileNumber,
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
      bottomContent: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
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
                    Icon(
                      Icons.info_outline,
                      size: 13,
                      color: scheme.error,
                    ),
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
      showCloseButton: true,
      closeButtonText: 'Close',
      onClose: () => Navigator.pop(context),
      showSaveAndCloseButton: true,
      saveAndCloseButtonText: 'Save Details',
      onSaveAndClose: _save,
    );
  }
}
