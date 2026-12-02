import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/widgets/inputs/custom_text_field.dart';

class StnDateFieldWidget extends StatefulWidget {
  final String label;
  final Rx<DateTime?> date;
  final bool enabled;
  final bool isRequired;

  const StnDateFieldWidget({
    super.key,
    required this.label,
    required this.date,
    this.enabled = true,
    this.isRequired = false,
  });

  @override
  State<StnDateFieldWidget> createState() => _StnDateFieldWidgetState();
}

class _StnDateFieldWidgetState extends State<StnDateFieldWidget> {
  late final TextEditingController _textController;
  Worker? _worker;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.date.value == null
          ? ""
          : DateFormat('dd-MMM-yyyy').format(widget.date.value!),
    );
    _worker = ever(widget.date, (v) {
      if (mounted) {
        _textController.text =
            v == null ? "" : DateFormat('dd-MMM-yyyy').format(v);
      }
    });
  }

  @override
  void didUpdateWidget(covariant StnDateFieldWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.date != widget.date) {
      _worker?.dispose();
      _textController.text = widget.date.value == null
          ? ""
          : DateFormat('dd-MMM-yyyy').format(widget.date.value!);
      _worker = ever(widget.date, (v) {
        if (mounted) {
          _textController.text =
              v == null ? "" : DateFormat('dd-MMM-yyyy').format(v);
        }
      });
    }
  }

  @override
  void dispose() {
    _worker?.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: _textController,
      label: widget.label.tr,
      hintText: "Select ${widget.label}".tr,
      isRequired: widget.isRequired,
      readOnly: true,
      suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
      onTap: !widget.enabled
          ? null
          : () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: widget.date.value ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              );
              if (picked != null) widget.date.value = picked;
            },
    );
  }
}
